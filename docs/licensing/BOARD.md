# 重写看板（upstream-free）

基线 `d21903c`（只存在于归档的重写仓库，本仓库是全新历史；审计命令须用 `--repo` 指向归档仓库）；当前存活上游 **2887** 行 / 32 个文件；逻辑残留（连续 ≥3 行）**0** 行 / 0 段 / 0 文件（2026-12-04 实测）。`substantive 1103 / logic 863 / logic-only 617 / api 246`。

- **棘轮闸门**：`python3 scripts/gpl_audit.py --budget "$(cat docs/licensing/upstream-budget.txt)"`。
  预算当前 `2887`，只许下调；任何一批改动让存活行数上涨即 FAIL。
- **逻辑闸门**：`python3 scripts/gpl_regions.py --logic --check --budget "$(cat docs/licensing/logic-budget.txt)"`，
  预算当前 `0`，2026-12-04 起 PASS。
- **终局口径已修正**：`gpl_audit.py --strict`（字面 0）物理不可达——它把 `import Foundation`、`}`、
  数据结构声明、`public init() {}`、JS 桥接 API（`ajax/connect/post/get/put/md5Encode`）都算相同行，
  这些是语言惯用法与书源 JSON / WebDAV 备份 / JS 接口契约，改名即破坏兼容。闸门以逻辑闸门为准：
  「连续 ≥3 行逻辑残留 0」+「严格口径（去声明/API/字符串/UI 惯用法）0」均已达成。
  审计的 2887 行作为棘轮参照，只降不升。
- **许可证**：2026-12-04 起 `LICENSE` 为 MIT；Gate 4 文档已同步，见 `EXIT-PLAN.md`。

## 用户指定待办

- [x] **侧载版主题在商店版可用**（2026-10-25 核实）：统一源码后主题从未被 `isAppStoreClean` 拦截。`NieRTheme.swift`（252 行）与 `ReaderConfig.swift`（1578 行）全量编入商店包。**更正**：商店二进制里「换源」出现 **1** 次（`ReaderView.swift:3866` 的 `Text("换源")`），早先记的「0 次」是错的；商店版允许用户自带书源（`AppEdition.allowsBookSources = true`），换源入口属正常功能，不构成残留阻断。
- [x] **段评**（2026-10-25 用户拍板「段评可以带」）：商店二进制里「段评」7 处文案保留，解析层仍受 gate 控制。
- [x] **商店包百度 TTS 死界面**（2026-10-25 已修）：`TTSSettingsSheet` 三段 Section 改 `#if os(iOS) && !NO_BAIDU_TTS`，角色引擎选项过滤 `.baiduOnline`；商店二进制里「管理自备音色 / 加载 / 激活引擎 / 取 token / 诊断音库文件」全为 0。产物 `artifacts/store-tts-2026-10-25/`。
- [ ] **真机 UI 走查**：商店条件包在模拟器启动正常（书架 214 本），真机视觉待验收。

## 文件清单（2026-10-25 存档；逻辑残留列已全部归零，以工具输出为准）

> 下表「存活上游」仍是 10-25 的逐行口径，**逻辑残留列已过时**：2026-12-04 实测 32 个文件全部为 0。
> 本表保留下来只用于看哪几个文件的存活行最多（`ReaderView` / `BookDetailView` / `CategoryExploreView` / `SourceManagerView`）。

| 文件 | 行数 | 存活上游 | 逻辑残留 | 状态 |
|---|---:|---:|---:|---|
| `Sources/JuyueApp/Views/Reader/ReaderView.swift` | 9793 | 1709 | 279 | 待做（279） |
| `Sources/JuyueApp/Views/BookDetailView.swift` | 1227 | 492 | 136 | 待做（136） |
| `Sources/JuyueApp/Views/CategoryExploreView.swift` | 1011 | 444 | 81 | 待做（81） |
| `Sources/JuyueApp/Views/SourceManagerView.swift` | 1407 | 427 | 77 | 待做（77） |
| `Sources/JuyueApp/Views/SourceWebLoginView.swift` | 511 | 380 | 49 | 待做（49） |
| `Sources/JuyueApp/Views/SourceDetailView.swift` | 617 | 333 | 73 | 待做（73） |
| `Sources/JuyueCore/Service/BookContentService.swift` | 1721 | 321 | 0 | 已清零逻辑 |
| `Sources/JuyueApp/Services/BookStore.swift` | 1533 | 289 | 0 | 已清零逻辑 |
| `Sources/JuyueApp/Views/BookshelfView.swift` | 1744 | 218 | 72 | 待做（72） |
| `Sources/JuyueCore/Engine/JSEngine.swift` | 920 | 213 | 0 | 已清零逻辑 |
| `Sources/JuyueApp/Views/WebDAVSyncView.swift` | 728 | 184 | 15 | 待做（15） |
| `Sources/JuyueCore/Service/WebDAVService.swift` | 801 | 182 | 9 | 待做（9） |
| `Sources/JuyueCore/Service/BookSearchService.swift` | 347 | 172 | 14 | 待做（14） |
| `Sources/JuyueCore/Service/BookExploreService.swift` | 300 | 169 | 6 | 待做（6） |
| `Sources/JuyueApp/Services/SearchViewModel.swift` | 283 | 143 | 11 | 待做（11） |
| `Sources/JuyueCore/Models/Book.swift` | 337 | 142 | 0 | 已清零逻辑 |
| `Sources/JuyueCore/Models/BookSource.swift` | 311 | 134 | 0 | 已清零逻辑 |
| `Sources/JuyueApp/Views/SearchBookView.swift` | 600 | 130 | 0 | 已清零逻辑 |
| `Sources/JuyueApp/Services/AudioBookService.swift` | 668 | 124 | 3 | 待做（3） |
| `Sources/JuyueCore/Engine/RuleAnalyzer.swift` | 488 | 86 | 0 | 已清零逻辑 |
| `Sources/JuyueCore/Service/EpubParser.swift` | 449 | 64 | 3 | 待做（3） |
| `Sources/JuyueApp/JuyueApp.swift` | 530 | 58 | 0 | 已清零逻辑 |
| `Sources/JuyueApp/Views/SettingsView.swift` | 5167 | 58 | 3 | 待做（3） |
| `Sources/JuyueCore/Service/NetworkClient.swift` | 223 | 55 | 0 | 已清零逻辑 |
| `Sources/JuyueApp/Theme/ReaderConfig.swift` | 1578 | 44 | 0 | 已清零逻辑 |
| `Sources/JuyueApp/Views/EditSourceSheet.swift` | 800 | 39 | 0 | 已清零逻辑 |
| `Sources/JuyueApp/Views/ExploreBookListView.swift` | 258 | 38 | 0 | 已清零逻辑 |
| `Sources/JuyueCore/Engine/RuleTokenizer.swift` | 119 | 23 | 0 | 已清零逻辑 |
| `Sources/JuyueCore/Models/RuleModels.swift` | 157 | 23 | 0 | 已清零逻辑 |
| `Sources/JuyueCore/Utils/JSONPath.swift` | 133 | 23 | 0 | 已清零逻辑 |
| `Sources/JuyueCore/Utils/CryptoUtils.swift` | 28 | 14 | 0 | 已清零逻辑 |
| `Sources/JuyueCore/JuyueCore.swift` | 22 | 6 | 0 | 已清零逻辑 |

逻辑残留口径：`gpl_regions.py --logic`，连续 ≥3 行与上游相同且剔除声明、赋值、括号、`import`、注释、函数签名、`#if` 系列。
字段名与构造参数表属于数据格式契约，不改。

预算只许下调；每批提交前跑 `swift test` 与两种编译条件（`legado.sh check` / `legado.sh store`）。
