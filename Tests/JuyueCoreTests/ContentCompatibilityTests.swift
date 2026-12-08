import XCTest
@testable import JuyueCore

/// 书源兼容 P1：正文分页规划、`subContent` 兜底、常用 Java JS 桥。
final class ContentCompatibilityTests: XCTestCase {

    // MARK: 分页规划

    func testNextURLsSkipsVisitedAndDuplicates() {
        let urls = ContentPagination.nextURLs(
            candidates: [
                "https://example.com/2",
                " https://example.com/2 ",
                "https://example.com/1",
                "https://example.com/3"
            ],
            visited: ["https://example.com/1"],
            fetchedCount: 1
        )

        XCTAssertEqual(urls, ["https://example.com/2", "https://example.com/3"])
    }

    func testNextURLsRespectsPageLimit() {
        let candidates = (1...20).map { "https://example.com/\($0)" }

        let urls = ContentPagination.nextURLs(
            candidates: candidates,
            visited: ["https://example.com/0"],
            fetchedCount: 1
        )

        XCTAssertEqual(urls.count, 9)
        XCTAssertEqual(urls.first, "https://example.com/1")
        XCTAssertEqual(urls.last, "https://example.com/9")
    }

    func testNextURLsStopsWhenPageLimitReached() {
        XCTAssertTrue(
            ContentPagination.nextURLs(
                candidates: ["https://example.com/next"],
                visited: [],
                fetchedCount: ContentPagination.pageLimit
            ).isEmpty
        )
    }

    func testNextURLsStopsOnEmptyCandidates() {
        XCTAssertTrue(
            ContentPagination.nextURLs(candidates: [], visited: [], fetchedCount: 1).isEmpty
        )
        XCTAssertTrue(
            ContentPagination.nextURLs(
                candidates: ["   "],
                visited: [],
                fetchedCount: 1
            ).isEmpty
        )
    }

    func testPaginationDeadline() {
        let now = Date(timeIntervalSince1970: 1_000)
        XCTAssertEqual(ContentPagination.remaining(now.addingTimeInterval(5), now: now), 5)
        XCTAssertEqual(ContentPagination.remaining(now.addingTimeInterval(-5), now: now), 0)
    }

    // MARK: subContent 兜底

    func testContentRuleFallsBackToSubContent() {
        let analyzer = RuleAnalyzer(
            content: "<div id=\"main\"></div><div class=\"fallback\">备用正文</div>",
            baseUrl: "https://example.com/chapter/1"
        )
        var rule = ContentRule()
        rule.content = "#main"
        rule.subContent = ".fallback"

        XCTAssertEqual(ContentRuleExtractor.text(from: analyzer, rule: rule), "备用正文")
    }

    func testContentRulePrefersPrimaryContent() {
        let analyzer = RuleAnalyzer(
            content: "<div id=\"main\">主正文</div><div class=\"fallback\">备用正文</div>",
            baseUrl: "https://example.com/chapter/1"
        )
        var rule = ContentRule()
        rule.content = "#main"
        rule.subContent = ".fallback"

        XCTAssertEqual(ContentRuleExtractor.text(from: analyzer, rule: rule), "主正文")
    }

    func testContentRuleReturnsEmptyWhenBothMiss() {
        let analyzer = RuleAnalyzer(
            content: "<div id=\"other\">别的</div>",
            baseUrl: "https://example.com/chapter/1"
        )
        var rule = ContentRule()
        rule.content = "#main"
        rule.subContent = ".fallback"

        XCTAssertEqual(ContentRuleExtractor.text(from: analyzer, rule: rule), "")
    }

    // MARK: Java JS 桥

    func testEncodeURIKeepsReservedCharacters() {
        let engine = JSEngine()
        let value = engine.eval(script: "java.encodeURI('a b/中文?x=1&y=2')") as? String

        XCTAssertEqual(value, "a%20b/%E4%B8%AD%E6%96%87?x=1&y=2")
        XCTAssertNil(engine.lastError)
    }

    func testTimeFormatUTCUsesUTCAndExistingMillisecondRule() {
        let engine = JSEngine()
        let value = engine.eval(
            script: "java.timeFormatUTC(86400000, 'yyyy-MM-dd HH:mm:ss')"
        ) as? String

        XCTAssertEqual(value, "1970-01-02 00:00:00")
        XCTAssertNil(engine.lastError)
    }

    func testMessageDigestUpdateThenDigest() {
        let engine = JSEngine()
        let script = """
        var md = java.security.MessageDigest.getInstance('MD5');
        md.update(java.lang.String('abc').getBytes());
        md.digest().map(function(b){ var h = b.toString(16); return h.length < 2 ? '0' + h : h; }).join('')
        """
        let value = engine.eval(script: script) as? String

        XCTAssertEqual(value, "900150983cd24fb0d6963f7d28e17f72")
        XCTAssertNil(engine.lastError)
    }

    func testMessageDigestOneShotForSHA1AndSHA256() {
        let engine = JSEngine()
        let script = """
        var hex = function(bytes){ return bytes.map(function(b){ var h = b.toString(16); return h.length < 2 ? '0' + h : h; }).join(''); };
        hex(java.security.MessageDigest.getInstance('SHA-1').digest([97, 98, 99])) + '|' +
        hex(java.security.MessageDigest.getInstance('SHA-256').digest([97, 98, 99]))
        """
        let value = engine.eval(script: script) as? String

        XCTAssertEqual(
            value,
            "a9993e364706816aba3e25717850c26c9cd0d89d|ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        )
        XCTAssertNil(engine.lastError)
    }

    func testAjaxAllHandlesEmptyArrayWithoutReferenceError() {
        let engine = JSEngine()
        let count = engine.eval(script: "java.ajaxAll([]).length") as? NSNumber

        XCTAssertEqual(count?.intValue, 0)
        XCTAssertNil(engine.lastError)
    }

    // MARK: JSON 响应的 result 绑定

    func testJSONContentStillSupportsPropertyAccessInJS() {
        let analyzer = RuleAnalyzer(content: #"{"titleZh":"宙斯","titleJp":"ゼウス"}"#)

        XCTAssertEqual(analyzer.getString("<js>result.titleZh</js>"), "宙斯")
    }

    func testJSONContentCoercesBackToRawTextForStringScripts() {
        // 番茄聚合正文：先 hexDecodeToString(result)，非十六进制时原样返回再 JSON.parse。
        let json = #"{"book_id":"123","content":"正文"}"#
        let analyzer = RuleAnalyzer(content: json)

        XCTAssertEqual(
            analyzer.getString(#"<js>String(java.hexDecodeToString(result))</js>"#),
            json
        )
        XCTAssertEqual(
            analyzer.getString(#"<js>JSON.parse(result).content</js>"#),
            "正文"
        )
    }

    // MARK: 段评标记解析

    func testReviewCommentMarkersTolerateStrippedSeparators() {
        // 用户替换规则会把 U+001F 当控制字符清掉，标记只剩 count 紧挨 URL。
        let separated = "正文\u{E000}C\u{1F}99\u{1F}https://example.com/para?book_id=1\u{E001}"
        let stripped = "正文\u{E000}C5632https://example.com/para?book_id=1\u{E001}"

        for text in [separated, stripped] {
            let marker = ReviewMarkerParser.comments(in: text).first
            XCTAssertEqual(marker?.url, "https://example.com/para?book_id=1")
        }
        XCTAssertEqual(ReviewMarkerParser.comments(in: stripped).first?.count, 5632)
        XCTAssertEqual(ReviewMarkerParser.comments(in: separated).first?.count, 99)
    }

    func testReviewMarkerURLDecodesHTMLEntities() {
        let text = "正文\u{E000}C\u{1F}12\u{1F}https://example.com/para?a=1&amp;b=2\u{E001}"

        XCTAssertEqual(
            ReviewMarkerParser.comments(in: text).first?.url,
            "https://example.com/para?a=1&b=2"
        )
    }

    func testResidualReviewMarkersAreRemoved() {
        let text = "前文\u{E000}C5632https://example.com/para\u{E001}后文"

        XCTAssertEqual(
            ReviewMarkerParser.removingResidualMarkers(text),
            "前文后文"
        )
    }

    func testLongResidualMarkerIsRemovedEntirely() {
        // 旧兜底限 2000 字符，带 data: 内嵌图的神评卡会整段漏成 base64。
        let text = "前文\u{E000}G\u{1F}\(String(repeating: "A", count: 3000))\u{E001}后文"

        XCTAssertEqual(ReviewMarkerParser.removingResidualMarkers(text), "前文后文")
    }

    func testResidualMarkerWithoutTerminatorIsRemoved() {
        let text = "前文\u{E000}C5632https://example.com/para"

        XCTAssertEqual(ReviewMarkerParser.removingResidualMarkers(text), "前文")
    }

    func testReplaceRulesSkipReviewMarkers() {
        let marked = "正文\u{E000}C\u{1F}12\u{1F}https://example.com/para?a=1&amp;b=2\u{E001}结尾"
        let stripURL = { (text: String) in
            text.replacingOccurrences(
                of: "(?i)(?:https?://|www\\.)[\\w\\-._~:/?#\\[\\]@!$&'()*+,;=%]+",
                with: "",
                options: .regularExpression
            )
        }

        XCTAssertFalse(stripURL(marked).contains("https://example.com/para"))

        let protected = ReviewMarkerParser.applyingOutsideMarkers(marked, stripURL)
        XCTAssertEqual(protected, marked)
        XCTAssertEqual(
            ReviewMarkerParser.comments(in: protected).first?.url,
            "https://example.com/para?a=1&b=2"
        )
    }

    func testControlCharacterRuleLeavesMarkersIntact() {
        let marked = "正文\u{E000}C\u{1F}99\u{1F}https://example.com/p\u{E001}"
        let protected = ReviewMarkerParser.applyingOutsideMarkers(marked) {
            $0.replacingOccurrences(of: "\\p{Cc}", with: "", options: .regularExpression)
        }

        XCTAssertEqual(protected, marked)
        XCTAssertEqual(ReviewMarkerParser.comments(in: protected).first?.count, 99)
    }

    // MARK: 段落边界与一行多标记

    func testCleanHtmlKeepsDivParagraphBoundaries() {
        let first = "第一段正文\u{E000}C\u{1F}11\u{1F}https://example.com/p1\u{E001}"
        let second = "第二段正文\u{E000}C\u{1F}22\u{1F}https://example.com/p2\u{E001}"
        let html = "<div class=\"rs-native\">\(first)</div><div class=\"rs-native\">\(second)</div>"

        let cleaned = BookContentService.cleanHtml(html)

        XCTAssertTrue(cleaned.contains("\(first)\n\n\(second)"), cleaned)
        XCTAssertEqual(ReviewMarkerParser.comments(in: cleaned).count, 2)
    }

    func testReviewMarkersSplitOneLineIntoSegments() {
        let line = "第一段正文\u{E000}C\u{1F}11\u{1F}https://example.com/p1\u{E001}"
            + "第二段正文\u{E000}C\u{1F}22\u{1F}https://example.com/p2\u{E001}"
            + "第三段正文"

        let segments = ReviewMarkerParser.segments(in: line)

        XCTAssertEqual(segments.count, 3)
        XCTAssertEqual(segments[0].text, "第一段正文")
        XCTAssertEqual(segments[0].commentCount, 11)
        XCTAssertEqual(segments[0].commentURL, "https://example.com/p1")
        XCTAssertEqual(segments[1].text, "第二段正文")
        XCTAssertEqual(segments[1].commentCount, 22)
        XCTAssertEqual(segments[1].commentURL, "https://example.com/p2")
        XCTAssertEqual(segments[2].text, "第三段正文")
        XCTAssertEqual(segments[2].commentCount, 0)
    }

    func testReviewMarkersSplitChapterAndGodReviewInOneLine() {
        let godText = Data("好看".utf8).base64EncodedString()
        let line = "正文\u{E000}H\u{1F}https://example.com/ch\u{E001}"
            + "中段\u{E000}G\u{1F}\(godText)\u{1F}https://example.com/r1\u{E001}"
            + "尾"

        let segments = ReviewMarkerParser.segments(in: line)

        XCTAssertEqual(segments.count, 3)
        XCTAssertEqual(segments[0].text, "正文")
        XCTAssertEqual(segments[0].chapterURLs, ["https://example.com/ch"])
        XCTAssertEqual(segments[1].text, "中段")
        XCTAssertEqual(segments[1].godReviews.count, 1)
        XCTAssertEqual(segments[1].godReviews[0].text, "好看")
        XCTAssertEqual(segments[1].godReviews[0].url, "https://example.com/r1")
        XCTAssertEqual(segments[2].text, "尾")
    }

    // MARK: - 评论 URL 校验与残标记

    func testReviewURLCheckerRejectsEmptyAndNonHTTP() {
        XCTAssertTrue(ReviewMarkerParser.isUsableReviewURL("https://example.com/a"))
        XCTAssertTrue(ReviewMarkerParser.isUsableReviewURL(" HTTP://example.com "))
        XCTAssertFalse(ReviewMarkerParser.isUsableReviewURL(""))
        XCTAssertFalse(ReviewMarkerParser.isUsableReviewURL("javascript:alert(1)"))
        XCTAssertFalse(ReviewMarkerParser.isUsableReviewURL("ftp://example.com/a"))
        XCTAssertFalse(ReviewMarkerParser.isUsableReviewURL("//example.com/a"))
    }

    func testInvalidCommentMarkerURLDoesNotLeakMarker() {
        let line = "前文\u{E000}C\u{1F}5\u{1F}ftp://example.com/p\u{E001}后文"

        let segments = ReviewMarkerParser.segments(in: line)

        XCTAssertEqual(segments.count, 1)
        XCTAssertEqual(segments[0].text, "前文后文")
        XCTAssertEqual(segments[0].commentCount, 0)
        XCTAssertNil(segments[0].commentURL)
    }

    func testNonHTTPChapterMarkerIsDroppedAndCleaned() {
        let line = "正文\u{E000}H\u{1F}ftp://example.com/ch\u{E001}"

        let segments = ReviewMarkerParser.segments(in: line)

        XCTAssertEqual(segments.count, 1)
        XCTAssertEqual(segments[0].text, "正文")
        XCTAssertTrue(segments[0].chapterURLs.isEmpty)
    }

    // MARK: 番茄段评气泡

    /// 番茄书源把段评计数渲染成内联 SVG，src 后面还跟着一段没转义的 JSON。
    private func fanqieBubble(_ text: String, click: String) -> String {
        let svg = "<svg xmlns=\"http://www.w3.org/2000/svg\"><text>\(text)</text></svg>"
        let image = Data(svg.utf8).base64EncodedString()
        return "<img src=\"data:image/svg+xml;base64,\(image),"
            + "{\"style\":\"text\",\"type\":\"qd\",\"click\":\"\(click)\"}\">"
    }

    func testFanqieCommentBubbleDoesNotBecomeGodCard() {
        // 真实书源：fqShowCmt 只有 item/book/para 三个 id，没有可点地址。
        let tag = fanqieBubble("49", click: "fqShowCmt('item','book','para')")
        let cleaned = BookContentService.cleanHtml(BookContentService.preserveReviewMarkers("<p>正文\(tag)</p>"))

        XCTAssertTrue(cleaned.contains("正文"), cleaned)
        XCTAssertFalse(cleaned.contains("image"), cleaned)
        XCTAssertFalse(cleaned.contains("\u{E000}G"), cleaned)
        XCTAssertTrue(ReviewMarkerParser.segments(in: cleaned).flatMap(\.godReviews).isEmpty)
    }

    func testFanqie99PlusBubbleIsDroppedInsteadOfLeakingImage() {
        let tag = fanqieBubble("99+", click: "fqShowCmt('i','b','0')")
        let cleaned = BookContentService.cleanHtml(BookContentService.preserveReviewMarkers("<p>正文\(tag)</p>"))

        XCTAssertEqual(cleaned.trimmingCharacters(in: .whitespacesAndNewlines), "正文")
    }

    func testFanqieBubbleWithHTTPURLDowngradesToCommentMarker() {
        let tag = fanqieBubble("49", click: "showCmt('https://example.com/p?book_id=1')")
        let encoded = BookContentService.preserveReviewMarkers("<p>正文\(tag)</p>")

        XCTAssertFalse(encoded.contains("<img"), encoded)
        let segments = ReviewMarkerParser.segments(in: encoded)
        XCTAssertEqual(segments.first?.commentCount, 49)
        XCTAssertEqual(segments.first?.commentURL, "https://example.com/p?book_id=1")
        XCTAssertTrue(segments.flatMap(\.godReviews).isEmpty)
    }

    func testGodCardWithReviewTextStillEncodes() {
        let svg = "<svg xmlns=\"http://www.w3.org/2000/svg\"><text>这条评论写得真好</text></svg>"
        let image = Data(svg.utf8).base64EncodedString()
        let tag = "<img src=\"data:image/svg+xml;base64,\(image)\""
            + " onclick=\"showCmt('https://example.com/r1')\">"
        let encoded = BookContentService.preserveReviewMarkers("<p>正文\(tag)</p>")

        let review = ReviewMarkerParser.segments(in: encoded).first?.godReviews.first
        XCTAssertEqual(review?.text, "这条评论写得真好")
        XCTAssertEqual(review?.url, "https://example.com/r1")
    }

    func testNumericGodReviewWithUsableURLStillEncodes() {
        // 没有 qd 标记、正文恰好是数字，但有可点地址：按真神评处理，不降级。
        let svg = "<svg xmlns=\"http://www.w3.org/2000/svg\"><text>49</text></svg>"
        let image = Data(svg.utf8).base64EncodedString()
        let tag = "<img src=\"data:image/svg+xml;base64,\(image)\""
            + " onclick=\"showCmt('https://example.com/r49')\">"
        let encoded = BookContentService.preserveReviewMarkers("<p>正文\(tag)</p>")

        let segments = ReviewMarkerParser.segments(in: encoded)
        XCTAssertEqual(segments.first?.godReviews.first?.text, "49")
        XCTAssertEqual(segments.first?.godReviews.first?.url, "https://example.com/r49")
        XCTAssertEqual(segments.first?.commentCount, 0)
    }

    func testGodReviewURLDecodesHTMLEntities() {
        let godText = Data("好看".utf8).base64EncodedString()
        let line = "正文\u{E000}G\u{1F}\(godText)\u{1F}https://example.com/r?a=1&amp;b=2\u{E001}"

        let segments = ReviewMarkerParser.segments(in: line)

        XCTAssertEqual(segments[0].godReviews.first?.url, "https://example.com/r?a=1&b=2")
    }
}

// MARK: - ReviewService

final class ReviewServiceTests: XCTestCase {
    private func makeSource(rule: ReviewRule?) -> BookSource {
        BookSource(
            bookSourceUrl: "https://src.example",
            bookSourceName: "测试源",
            ruleReview: rule
        )
    }

    private func makeBook() -> Book {
        Book(bookUrl: "https://src.example/book/1", name: "书", author: "作者")
    }

    func testReviewErrorStatusMapping() {
        XCTAssertEqual(ReviewError.status(401), .auth)
        XCTAssertEqual(ReviewError.status(403), .auth)
        XCTAssertEqual(ReviewError.status(429), .rate)
        XCTAssertEqual(ReviewError.status(503), .server)
        XCTAssertEqual(ReviewError.status(404), .http(404))
    }

    func testReviewErrorRetryPolicy() {
        XCTAssertTrue(ReviewError.offline.isRetryable)
        XCTAssertTrue(ReviewError.timeout.isRetryable)
        XCTAssertTrue(ReviewError.server.isRetryable)
        XCTAssertFalse(ReviewError.auth.isRetryable)
        XCTAssertFalse(ReviewError.rate.isRetryable)
        XCTAssertFalse(ReviewError.parse.isRetryable)
        XCTAssertFalse(ReviewError.badURL.isRetryable)
    }

    func testReviewErrorClassifyURLError() {
        XCTAssertEqual(ReviewError.classify(URLError(.timedOut)), .timeout)
        XCTAssertEqual(ReviewError.classify(URLError(.notConnectedToInternet)), .offline)
        XCTAssertEqual(ReviewError.classify(DecodingError.dataCorrupted(
            .init(codingPath: [], debugDescription: "x")
        )), .parse)
    }

    func testReviewCachePolicyTTL() {
        let stored = Date(timeIntervalSince1970: 1_000_000)
        let now23h = stored.addingTimeInterval(23 * 3600)
        let now25h = stored.addingTimeInterval(25 * 3600)
        let now7h = stored.addingTimeInterval(7 * 3600)

        XCTAssertFalse(ReviewCachePolicy.isStale(storedAt: stored, kind: .paragraph, now: now23h))
        XCTAssertTrue(ReviewCachePolicy.isStale(storedAt: stored, kind: .chapter, now: now25h))
        XCTAssertFalse(ReviewCachePolicy.isStale(storedAt: stored, kind: .hot, now: stored.addingTimeInterval(5 * 3600)))
        XCTAssertTrue(ReviewCachePolicy.isStale(storedAt: stored, kind: .hot, now: now7h))
    }

    func testCapabilityResolver() {
        var rule = ReviewRule()
        rule.reviewUrl = "https://src.example/review"

        XCTAssertEqual(ReviewCapabilityResolver.resolve(source: makeSource(rule: nil), hasMarkers: false), .none)
        XCTAssertEqual(ReviewCapabilityResolver.resolve(source: makeSource(rule: rule), hasMarkers: false), .rule)
        XCTAssertEqual(ReviewCapabilityResolver.resolve(source: makeSource(rule: nil), hasMarkers: true), .marker)
        XCTAssertEqual(ReviewCapabilityResolver.resolve(source: makeSource(rule: rule), hasMarkers: true), .both)
    }

    func testMarkerProviderMapsEnvelope() throws {
        let json = """
        {"code":0,"data":{"comments":[{"comment_id":"c1","content":"好看","like_count":3,"reply_count":1,"create_time":"12-08","user":{"user_name":"A","user_avatar":"https://a/x.png"}}],"replies":[{"reply_id":"r1","content":"同感","user":{"user_name":"B"}}],"total":9,"has_more":true,"next_cursor":"abc"}}
        """

        let page = try MarkerReviewProvider.page(from: Data(json.utf8))

        XCTAssertEqual(page.items.count, 1)
        XCTAssertEqual(page.items[0].id, "c1")
        XCTAssertEqual(page.items[0].name, "A")
        XCTAssertEqual(page.items[0].likes, 3)
        XCTAssertEqual(page.items[0].replyCount, 1)
        XCTAssertEqual(page.replies.count, 1)
        XCTAssertEqual(page.total, 9)
        XCTAssertEqual(page.nextCursor, "abc")
        XCTAssertTrue(page.hasMore)
    }

    func testMarkerProviderEmptyDataIsEmptyPage() throws {
        let page = try MarkerReviewProvider.page(from: Data(#"{"code":0,"data":null}"#.utf8))
        XCTAssertTrue(page.items.isEmpty)
        XCTAssertFalse(page.hasMore)
    }

    func testMarkerProviderBadJSONThrowsParse() {
        XCTAssertThrowsError(try MarkerReviewProvider.page(from: Data("nope".utf8))) { error in
            XCTAssertEqual(error as? ReviewError, .parse)
        }
    }

    func testRuleProviderMapsHTMLList() throws {
        var rule = ReviewRule()
        rule.reviewUrl = "https://src.example/review"
        rule.contentRule = "class.review@text"
        let html = #"<div class="review">第一条</div><div class="review">第二条</div>"#

        let items = try RuleReviewProvider.items(
            fromBody: html,
            baseUrl: "https://src.example/chapter/1",
            source: makeSource(rule: rule)
        )

        XCTAssertEqual(items.map(\.content), ["第一条", "第二条"])
        XCTAssertTrue(items.allSatisfy { $0.id.hasPrefix("rule-") })
    }

    func testRuleProviderHotItemsUseListRule() {
        var hot = InlineHotReview()
        hot.listRule = "class.hot@li"
        hot.contentRule = "tag.p@text"
        let html = #"<ul class="hot"><li><p>热一</p></li><li><p>热二</p></li></ul>"#

        let items = RuleReviewProvider.hotItems(
            fromBody: html,
            baseUrl: "https://src.example/chapter/1",
            hot: hot,
            source: makeSource(rule: nil)
        )

        XCTAssertEqual(items.map(\.content), ["热一", "热二"])
        XCTAssertTrue(items.allSatisfy(\.isHot))
    }

    func testRuleProviderMissingContentRuleThrowsParse() {
        var rule = ReviewRule()
        rule.reviewUrl = "https://src.example/review"

        XCTAssertThrowsError(try RuleReviewProvider.items(
            fromBody: "<div>x</div>",
            baseUrl: nil,
            source: makeSource(rule: rule)
        )) { error in
            XCTAssertEqual(error as? ReviewError, .parse)
        }
    }
}
