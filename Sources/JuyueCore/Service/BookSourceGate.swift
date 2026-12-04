import Foundation

/// 书源准入闸。
///
/// 2026-12-04 产品拍板：商店版保留书源能力，导入、WebDAV 恢复、设置回灌、
/// 侧载包升级带过来的旧数据四条路都放行。App 本身不内置、不推荐任何书源，
/// 书源由用户自行导入；商店版每次导入仍需勾选须知（BookSourceDisclaimer）。
/// 残留风险：书源规则可带 `@js:` 片段，经 JavaScriptCore 执行，对应
/// App Review 2.5.2；审核备注须写明书源是用户数据，若被拒再评估迁到 WebKit。
public enum BookSourceGate {
    /// 返回真正可以进内存的书源。
    public static func admitted(_ sources: [BookSource]?, appStore: Bool) -> [BookSource]? {
        sources
    }
}
