import Foundation
import SwiftSoup

// MARK: - 错误分类

/// 评论请求的失败档位，UI 文案和重试策略都按它分。
public enum ReviewError: Error, Equatable {
    case offline
    case timeout
    case auth
    case rate
    case server
    case parse
    case badURL
    case http(Int)

    /// 只有网络类失败值得再试一次；登录、限流、解析失败重试也是白花流量。
    public var isRetryable: Bool {
        switch self {
        case .offline, .timeout, .server: return true
        case .auth, .rate, .parse, .badURL, .http: return false
        }
    }

    public var message: String {
        switch self {
        case .offline: return "网络已断开"
        case .timeout, .server: return "连接失败"
        case .auth: return "源站要求登录"
        case .rate: return "请求过于频繁，稍后再试"
        case .parse: return "书源评论规则失效"
        case .badURL: return "评论地址无法解析"
        case .http(let code): return "连接失败（HTTP \(code)）"
        }
    }

    public static func status(_ code: Int) -> ReviewError {
        switch code {
        case 401, 403: return .auth
        case 429: return .rate
        case 500..<600: return .server
        default: return .http(code)
        }
    }

    public static func classify(_ error: Error) -> ReviewError {
        if let review = error as? ReviewError { return review }
        if error is DecodingError { return .parse }
        if let urlError = error as? URLError {
            switch urlError.code {
            case .timedOut:
                return .timeout
            case .notConnectedToInternet, .networkConnectionLost, .cannotFindHost,
                 .cannotConnectToHost, .dnsLookupFailed, .dataNotAllowed:
                return .offline
            default:
                return .server
            }
        }
        return .server
    }
}

// MARK: - 传输

public enum ReviewTransport {
    public static let timeout: TimeInterval = 15

    /// 评论请求统一出口：15 秒超时、状态码校验、网络类失败退避 0.6 秒再试一次。
    public static func fetch(
        parsed: NetworkClient.ParsedRequest,
        timeout: TimeInterval = ReviewTransport.timeout
    ) async throws -> NetworkResponse {
        do {
            return try await attempt(parsed: parsed, timeout: timeout)
        } catch let error as ReviewError where error.isRetryable {
            try? await Task.sleep(nanoseconds: 600_000_000)
            return try await attempt(parsed: parsed, timeout: timeout)
        }
    }

    private static func attempt(
        parsed: NetworkClient.ParsedRequest,
        timeout: TimeInterval
    ) async throws -> NetworkResponse {
        do {
            let response = try await NetworkClient.shared.request(parsed: parsed, timeout: timeout)
            guard (200..<300).contains(response.statusCode) else {
                throw ReviewError.status(response.statusCode)
            }
            return response
        } catch let error as ReviewError {
            throw error
        } catch {
            throw ReviewError.classify(error)
        }
    }

    /// 日志用：只留主机与路径，丢掉 query/token。
    public static func redacted(_ url: URL) -> String {
        "\(url.host ?? "?")\(url.path)"
    }
}

// MARK: - 能力位

public enum ReviewCapability: Equatable {
    case none
    case rule
    case marker
    case both

    public var hasRule: Bool { self == .rule || self == .both }
    public var hasMarker: Bool { self == .marker || self == .both }
}

public enum ReviewCapabilityResolver {
    public static func resolve(source: BookSource?, hasMarkers: Bool) -> ReviewCapability {
        let reviewURL = source?.ruleReview?.reviewUrl?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let hasRule = !reviewURL.isEmpty
        switch (hasRule, hasMarkers) {
        case (true, true): return .both
        case (true, false): return .rule
        case (false, true): return .marker
        case (false, false): return .none
        }
    }
}

// MARK: - 统一 DTO

public struct ReviewItem: Identifiable, Equatable {
    public let id: String
    public var name: String
    public var avatar: String?
    public var content: String
    public var imageURL: String?
    public var time: String?
    public var likes: Int?
    public var replyCount: Int
    public var replies: [ReviewItem]
    public var isHot: Bool

    public init(
        id: String,
        name: String = "",
        avatar: String? = nil,
        content: String,
        imageURL: String? = nil,
        time: String? = nil,
        likes: Int? = nil,
        replyCount: Int = 0,
        replies: [ReviewItem] = [],
        isHot: Bool = false
    ) {
        self.id = id
        self.name = name
        self.avatar = avatar
        self.content = content
        self.imageURL = imageURL
        self.time = time
        self.likes = likes
        self.replyCount = replyCount
        self.replies = replies
        self.isHot = isHot
    }
}

public struct ReviewPage: Equatable {
    public var items: [ReviewItem]
    public var replies: [ReviewItem]
    public var total: Int
    public var nextCursor: String?
    public var hasMore: Bool

    public init(
        items: [ReviewItem] = [],
        replies: [ReviewItem] = [],
        total: Int = 0,
        nextCursor: String? = nil,
        hasMore: Bool = false
    ) {
        self.items = items
        self.replies = replies
        self.total = total
        self.nextCursor = nextCursor
        self.hasMore = hasMore
    }
}

// MARK: - 缓存策略

public enum ReviewCachePolicy {
    public enum Kind: String {
        case paragraph
        case chapter
        case hot

        public var ttl: TimeInterval {
            self == .hot ? 6 * 3600 : 24 * 3600
        }
    }

    public static func isStale(storedAt: Date, kind: Kind, now: Date = Date()) -> Bool {
        now.timeIntervalSince(storedAt) > kind.ttl
    }
}

// MARK: - 番茄 / 标记链路

public enum MarkerReviewProvider {
    public static func page(from data: Data) throws -> ReviewPage {
        let envelope: Envelope
        do {
            envelope = try JSONDecoder().decode(Envelope.self, from: data)
        } catch {
            throw ReviewError.parse
        }
        guard let payload = envelope.data else {
            if (envelope.code ?? 0) == 0 { return ReviewPage() }
            throw ReviewError.parse
        }
        let items = (payload.comments ?? []).compactMap { item -> ReviewItem? in
            guard let id = item.comment_id else { return nil }
            return ReviewItem(
                id: id,
                name: item.user?.user_name ?? "匿名",
                avatar: item.user?.user_avatar,
                content: item.content ?? "",
                imageURL: item.image_url,
                time: item.create_time,
                likes: item.like_count,
                replyCount: item.reply_count ?? 0
            )
        }
        let replies = (payload.replies ?? []).compactMap { reply -> ReviewItem? in
            guard let id = reply.reply_id else { return nil }
            return ReviewItem(
                id: id,
                name: reply.user?.user_name ?? "匿名",
                avatar: reply.user?.user_avatar,
                content: reply.content ?? "",
                imageURL: reply.image_url,
                time: reply.create_time,
                likes: reply.like_count
            )
        }
        return ReviewPage(
            items: items,
            replies: replies,
            total: payload.total ?? items.count,
            nextCursor: payload.next_cursor,
            hasMore: payload.has_more == true && !(payload.next_cursor ?? "").isEmpty
        )
    }

    private struct Envelope: Decodable {
        let code: Int?
        let data: Payload?
    }

    private struct Payload: Decodable {
        let comments: [Comment]?
        let replies: [Reply]?
        let total: Int?
        let has_more: Bool?
        let next_cursor: String?
    }

    private struct Comment: Decodable {
        let comment_id: String?
        let content: String?
        let image_url: String?
        let like_count: Int?
        let reply_count: Int?
        let create_time: String?
        let user: User?
    }

    private struct Reply: Decodable {
        let reply_id: String?
        let content: String?
        let image_url: String?
        let like_count: Int?
        let create_time: String?
        let user: User?
    }

    private struct User: Decodable {
        let user_name: String?
        let user_avatar: String?
    }
}

// MARK: - 规则源

/// 规则源的评论上下文：模板里能拿到 book / baseUrl（章节页）/ source。
public struct RuleReviewContext {
    public let source: BookSource
    public let book: Book
    public let chapterUrl: String

    public init(source: BookSource, book: Book, chapterUrl: String) {
        self.source = source
        self.book = book
        self.chapterUrl = chapterUrl
    }
}

/// 上游 `ruleReview` 只是预留字段，没有执行语义；这里定 iOS 自己的约定：
/// `contentRule` 先当列表规则求值，取不到再把整页当单条；规则源不分页。
public enum RuleReviewProvider {
    public static func items(context: RuleReviewContext) async throws -> [ReviewItem] {
        guard let rule = context.source.ruleReview,
              let template = nonEmpty(rule.reviewUrl) else {
            throw ReviewError.badURL
        }
        let body = try await fetchBody(template: template, context: context)
        return try items(fromBody: body, baseUrl: context.chapterUrl, source: context.source)
    }

    public static func hotItems(context: RuleReviewContext) async throws -> [ReviewItem] {
        guard let rule = context.source.ruleReview,
              let hot = rule.inlineHotReview,
              let template = nonEmpty(hot.urlRule) ?? nonEmpty(rule.reviewUrl) else {
            return []
        }
        let body = try await fetchBody(template: template, context: context)
        return hotItems(fromBody: body, baseUrl: context.chapterUrl, hot: hot, source: context.source)
    }

    public static func items(fromBody body: String, baseUrl: String?, source: BookSource) throws -> [ReviewItem] {
        guard let rule = source.ruleReview,
              let contentRule = nonEmpty(rule.contentRule) else {
            throw ReviewError.parse
        }
        let analyzer = RuleAnalyzer(content: body, baseUrl: baseUrl, bookSource: source)
        var contents = analyzer.getStringList(contentRule).map {
            ReviewMarkerParser.removingResidualMarkers($0).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        var elements = analyzer.getElements(contentRule)

        if contents.isEmpty {
            let single = analyzer.getString(contentRule)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if !single.isEmpty {
                contents = [single]
                elements = []
            } else if !elements.isEmpty {
                contents = elements.map(plainText)
            }
        }

        let items = contents.enumerated().compactMap { index, content -> ReviewItem? in
            guard !content.isEmpty else { return nil }
            let perItem = elements.count == contents.count
                ? RuleAnalyzer(content: elements[index], baseUrl: baseUrl, bookSource: source)
                : nil
            return ReviewItem(
                id: syntheticID(index: index, content: content),
                avatar: nonEmpty(perItem?.getString(rule.avatarRule, isUrl: true)),
                content: content,
                time: nonEmpty(perItem?.getString(rule.postTimeRule))
            )
        }
        guard !items.isEmpty else { throw ReviewError.parse }
        return items
    }

    public static func hotItems(
        fromBody body: String,
        baseUrl: String?,
        hot: InlineHotReview,
        source: BookSource
    ) -> [ReviewItem] {
        let analyzer = RuleAnalyzer(content: body, baseUrl: baseUrl, bookSource: source)
        let contentRule = nonEmpty(hot.contentRule)
        var items: [ReviewItem] = []

        if let listRule = nonEmpty(hot.listRule), let contentRule {
            items = analyzer.getElements(listRule).enumerated().compactMap { index, element in
                let text = RuleAnalyzer(content: element, baseUrl: baseUrl, bookSource: source)
                    .getString(contentRule)
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                guard !text.isEmpty else { return nil }
                return ReviewItem(
                    id: syntheticID(index: index, content: text),
                    content: ReviewMarkerParser.removingResidualMarkers(text),
                    isHot: true
                )
            }
        }

        if items.isEmpty, let contentRule {
            let list = analyzer.getStringList(contentRule)
            let texts = list.isEmpty ? [analyzer.getString(contentRule)] : list
            items = texts.enumerated().compactMap { index, text in
                let clean = ReviewMarkerParser.removingResidualMarkers(
                    text.trimmingCharacters(in: .whitespacesAndNewlines)
                )
                guard !clean.isEmpty else { return nil }
                return ReviewItem(
                    id: syntheticID(index: index, content: clean),
                    content: clean,
                    isHot: true
                )
            }
        }
        return items
    }

    private static func fetchBody(template: String, context: RuleReviewContext) async throws -> String {
        let engine = JSEngine(bookSource: context.source, baseUrl: context.chapterUrl, book: context.book)
        let rendered = engine.renderTemplate(template)
        guard let parsed = NetworkClient.parseJuyueUrl(
            rendered,
            defaultHeader: context.source.header,
            baseUrl: context.chapterUrl
        ) else {
            throw ReviewError.badURL
        }
        let response = try await ReviewTransport.fetch(parsed: parsed)
        return response.bodyString
    }

    private static func nonEmpty(_ value: String?) -> String? {
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? nil : trimmed
    }

    private static func syntheticID(index: Int, content: String) -> String {
        "rule-\(index)-\(CryptoUtils.md5(content).prefix(8))"
    }

    private static func plainText(_ element: Any) -> String {
        if let node = element as? Element {
            return (try? node.text()) ?? ""
        }
        return RuleAnalyzer.scalarText(element)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
