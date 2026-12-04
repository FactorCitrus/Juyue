# 第三方来源与授权清单

本仓库（橘阅 Juyue / 开源阅读 iOS 版）的第三方来源，按类别列出，便于发布前自查。

## 1. 上游工程

- **SeitoMoyi/Legado-iOS** — https://github.com/SeitoMoyi/Legado-iOS — 其 **v0.2.0 快照（提交 `d21903c`）**
  仅作为逐行审计的基线保留，不进入发布物。2026-12-04 实测：连续 ≥3 行逻辑残留 **0**、严格口径 0；
  剩余相同行是 Swift 语言惯用法、数据结构声明与书源 / WebDAV / JS 桥接的接口契约。本仓库按 MIT 发布。
- **gedoor/legado**（安卓原版）与 **Luoyacheng/legado-E**（阅读 Sigma，安卓）：
  只做**格式与行为对齐**，未复制其代码。

## 2. 协议与格式

- 书源规则（阅读 BookSource JSON）：属**兼容实现**，未复制其规则引擎源码。
  仓库**不预置任何书源**：`Sources/JuyueApp/Resources/bookSources.json` 为空数组 `[]`。
  书源由使用者自行导入，其来源合法性与再分发许可由使用者自行确认。

## 3. 第三方代码

| 组件 | 授权 | 来源 | 位置 |
|---|---|---|---|
| Moveable 0.53.0 | MIT | https://github.com/daybrush/moveable | `Sources/JuyueApp/Resources/ChapterTitleDesigner/moveable.min.js`（文件头已保留版权与许可声明） |
| ZIPFoundation | MIT | https://github.com/weichsel/ZIPFoundation.git | SwiftPM 依赖 |
| SwiftSoup | MIT | https://github.com/scinfu/SwiftSoup.git | SwiftPM 依赖 |
| sherpa-onnx v1.13.4 | Apache-2.0 | https://github.com/k2-fsa/sherpa-onnx | `Vendor/sherpa-onnx/sherpa-onnx.xcframework`（静态库，含 iOS 设备与模拟器切片） |
| ONNX Runtime 1.27.0 | MIT | https://github.com/microsoft/onnxruntime | `Vendor/sherpa-onnx/onnxruntime.xcframework` |
| VITS/piper 中文声 `zh_CN-huayan-medium` | **Unknown（待确认）** | https://github.com/PlayVoice/HuaYan_TTS | `Sources/JuyueApp/Resources/TTSModel/huayan/`（61MB onnx + 18MB espeak-ng-data） |

### 3.1 离线语音包的授权待办

- `zh_CN-huayan-medium` 的 MODEL_CARD 只写 `License: Unknown`，sherpa-onnx 发的是同一份权重。
  自用、侧载无碍；**上架前必须换成许可证明确的权重，或拿到作者书面许可**。
  候选：`vits-zh-aishell3`（AISHELL-3 数据集 Apache-2.0，权重页同样未标）、Kokoro-82M（Apache-2.0，中文音色较弱）。
- espeak-ng-data 来自 espeak-ng（GPL-3.0），作为离线语音的独立发音数据随包分发；
  与应用程序代码不构成衍生关系，包内保留其许可与来源声明。

## 4. 设计参考（非代码复制，待确认）

- **栖阅**：`Sources/JuyueApp/Theme/ReaderConfig.swift` 里的设置项结构与排版参数以它为参照，
  注释已逐条标明（`ReaderQuickSettingsPanelKind`、`reader.css` 的 `--reader-align`、`ReadingSettings` 的下划线参数等）。
- **待确认**：`Sources/JuyueApp/Resources/ChapterTitleDesigner/`（`index.html` / `designer.js` / `designer.css`）
  是否为栖阅产物的移植。若来自栖阅，按栖阅的授权处理；无授权则需重写。

## 5. SDK 与商用授权（与开源授权无关）

- **百度离线语音合成 SDK**：`Vendor/BaiduSpeech`（未纳入 git），商用需向百度申请授权。
- **百度音库**：`Sources/JuyueApp/Resources/BaiduTTS/`（未纳入 git），授权同上。

## 6. 上游代码相似度实测（2026-12-04）

用 `scripts/gpl_audit.py` 逐行比对 `Sources/` 下与上游同名的 32 个 Swift 文件（基线 `d21903c`，
即上游 v0.2.0 快照），并用 `scripts/gpl_regions.py` 只统计可重写的逻辑段：

```
$ python3 scripts/gpl_regions.py --logic --check --budget 0
logic residue (runs>=3): 0 lines | 0 hunks | 0 files
PASS: 0 <= budget 0

$ python3 scripts/gpl_audit.py --top 5
baseline d21903c | files compared 32 | surviving upstream lines 2887
(substantive 1103, logic 863, logic-only 617, api 246)
```

**结论：可重写的上游表达式已归零。** 剩余 2887 行逐行相同的是 `import Foundation`、`}`、
`public init() {}`、`static let shared`、SwiftUI 布局惯用法、数据结构声明，以及书源 JSON /
WebDAV 备份 / JS 桥接（`ajax/connect/post/get/put/md5Encode`）的接口契约。这些行改掉会破坏
用户数据兼容，且物理上无法全部不同，按接口约定保留。

审计工具与判据见 `docs/licensing/BOARD.md`、`docs/licensing/EXIT-PLAN.md`；预算只许下调。

**作废的旧结论（2026-10-13）**：当时以「Swift 文件里没有 `Copyright` / `SPDX` / `GPL` 头」
判定「49 个文件、21110 行均为自写代码」。该判据不成立，已作废，不得再作为发布依据。

当前约束：

- 代码以 MIT 发布（见 `LICENSE`），再分发保留版权与许可声明；
- `NOTICE` 列第三方组件；上游版权声明不再适用（无上游代码进入发布物）；
- 与上游的逐行比对可随时用上面的命令复现。

其余事实维持：全仓无 Java/Kotlin 文件（未搬入安卓版源码）；非 Swift 代码仅
`moveable.min.js`（MIT）、`ChapterTitleDesigner/designer.js|css`（自写，来源待确认见第 4 节）、
`Vendor/BaiduSpeech/include/*.h`（百度 SDK）；提交作者统计（2026-10-13 当时）
`Codex` 24 / `FactorCitrus` 11 / `baseline` 1，全部为本地提交。
**发布前清理（2026-10-14）**：移除预置书源数据、测试中的真实账号凭据与他人本机路径，并重写 Git 历史（`git filter-repo`）。
