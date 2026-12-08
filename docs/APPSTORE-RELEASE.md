# App Store 发布清单

## 分支与身份

- 商店分支：私有仓库 `FactorCitrus/Juyue-AppStore` 的 `main`（与门面仓 `Juyue` 同一源码树）+ Xcode `AppStore` 配置 / `JuyueReader` scheme
- Bundle ID：`com.factorcitrus.juyue.reader`
- 显示名：橘阅阅读器
- 版本：由 `VERSION` 与工程 build settings 决定
- 商店版与侧载版使用不同 Bundle ID，可并存，但数据不互通

## 发布前

- [ ] Xcode 选择 Apple Developer Team
- [ ] App Store Connect 新建 App，Bundle ID 用 `com.factorcitrus.juyue.reader`
- [ ] 填公开隐私政策 URL、支持 URL
- [ ] 准备 6.7 / 6.5 / 5.5 英寸截图，只使用公版书或自制样张
- [ ] 年龄分级、类别（图书）、出口合规
- [ ] 审核备注说明：不提供书籍内容或书源清单；用户可导入本地文件、自建 OPDS、自备书源；无账号、无分析、无广告
- [ ] Archive → Upload to App Store Connect

## 审核备注模板

> 橘阅阅读器是一个阅读工具。应用不内置、不提供、不搜索任何书籍内容，也不内置任何书源或书源清单。用户可导入自己拥有合法使用权的 TXT / EPUB / PDF，手动填写自建 OPDS / Calibre 服务器，或导入自己提供的书源文件（开源阅读规则格式的 JSON）；书源是用户自行提供的数据，应用不对外提供下载渠道，也不含预置书源。应用不创建账号、不收集分析数据、不展示广告。网络仅用于用户主动配置的 OPDS / WebDAV / 书源站点。

## 外部 TestFlight

- 内部测试：App Store Connect 用户，通常不需要 Beta App Review。
- 外部测试：需要 Beta App Review，隐私政策 URL 必填。
- 如审核询问 OPDS，说明它是用户自建书库的标准目录协议，不是内容商店。
- 如审核询问书源，说明它是用户手动导入的站点解析规则（JSON），应用不内置、不推荐、不提供获取渠道；商店版每次导入都会弹出使用须知，不落盘同意。

## 防克隆

- 先占 App Store 名称与 Bundle ID。
- 注册“橘阅”商标（建议中国区第 9、42 类）。
- 保留图标、截图、UI 的创作证据。
- 监控 App Store 搜索“橘阅”“Juyue”，发现冒用按 `TAKEDOWN-TEMPLATES.md` 处理。
- 可直接运行 `scripts/appstore-clone-check.sh` 查询中国区 App Store。
- 有服务端后再加 App Attest / DeviceCheck + 收据校验；纯本地版无法阻止界面克隆。

## 已知法律门槛

- 本仓库是 MIT。2026-12-04 起代码层 clean-room 审计归零，与 App Store 条款不冲突；GPL 全文已移除。
- 商店包与侧载包同一源码树，只是 Bundle ID、编译条件与 Info.plist 不同。
