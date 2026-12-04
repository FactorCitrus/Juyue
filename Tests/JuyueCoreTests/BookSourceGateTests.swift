import XCTest
@testable import JuyueCore

final class BookSourceGateTests: XCTestCase {
    private func makeSources() -> [BookSource] {
        [BookSource(bookSourceUrl: "https://example.test/s.json", bookSourceName: "测试源")]
    }

    /// 商店包：书源是用户自备数据，导入、WebDAV 恢复、设置回灌、升级旧数据都放行。
    func testStoreEditionPassesSources() {
        XCTAssertEqual(BookSourceGate.admitted(makeSources(), appStore: true)?.count, 1)
        XCTAssertEqual(BookSourceGate.admitted([], appStore: true)?.count, 0)
        XCTAssertNil(BookSourceGate.admitted(nil, appStore: true))
    }

    /// 侧载包：原样放行，不许多一层拷贝或过滤。
    func testSideloadEditionPassesThrough() {
        let admitted = BookSourceGate.admitted(makeSources(), appStore: false)
        XCTAssertEqual(admitted?.count, 1)
        XCTAssertEqual(admitted?.first?.bookSourceUrl, "https://example.test/s.json")
        XCTAssertNil(BookSourceGate.admitted(nil, appStore: false))
    }
}
