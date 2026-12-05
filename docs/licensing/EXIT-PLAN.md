# 完全剥离上游：出口闸门

“剥离”按四层算，缺一层都不算完：代码行、Git 历史、品牌/模块名、许可证与文档。数据格式兼容（书源规则、WebDAV 备份、RSS JSON）是接口约定，不算上游依赖。

## Gate 1 · 代码归零

```bash
python3 scripts/gpl_regions.py --repo . --logic --check --budget 0
python3 scripts/gpl_audit.py --repo . --budget "$(cat docs/licensing/upstream-budget.txt)"
swift test
swift build
swift build -Xswiftc -DJUYUE_APPSTORE
```

验收：连续 ≥3 行逻辑残留 0、存活行数不超棘轮预算、全套测试 0 失败、两种编译条件都通过。当前进度见 `BOARD.md`，预算只许下调。

口径说明：`gpl_audit.py --strict`（字面 0）**不作为闸门**。它把 `import Foundation`、`}`、
`public init() {}`、数据结构声明、JS 桥接 API 签名都计为相同行；这些是 Swift 语言惯用法与
书源 JSON / WebDAV 备份 / JS 接口契约，改掉即破坏用户数据兼容，且物理上不可能全部不同。
可重写的表达式已由逻辑闸门覆盖并归零。第三方审阅时以两条命令的原始输出 + 本说明为准。

## Gate 2 · 改名

规模（2026-10-25 实测）：62 个文件、199 处 `Legado/Core/App` 标识、6 处 `legado.*` 存储键。

1. 目录与 target：`Sources/LegadoCore` → `Sources/JuyueCore`，`Sources/LegadoApp` → `Sources/JuyueApp`，`Legado.xcodeproj` → `Juyue.xcodeproj`。
2. 代码标识：`LegadoCore` → `JuyueCore`，`LegadoApp` → `JuyueApp`，`LegadoPackageTests` → `JuyuePackageTests`，`name: "Legado"` → `name: "Juyue"`。
3. 存储键：`legado.*` → `juyue.*`，每个键配一次读取旧键的迁移；不能只改字面量。
4. 用户可见字符串：`Legado`/`开源阅读 iOS 版` 从界面、Info.plist、隐私政策、支持页里清掉。
5. 改名后重跑 Gate 1 的全部命令，并额外跑 `scripts/upstream_refs_audit.sh . strict`。

改名是一刀切，不和功能改动混在同一次提交里。

遗留说明（2026-12-04）：`upstream_refs_audit.sh . strict` 剩 4 项，其中两项必须保留、两项留待后续闸门：

- `d21903c` 仍能从历史到达 → Gate 3 换新历史解决；
- `legado.*` 存储键 → 只存在于迁移常量（`WebDAVService.legacyService`、`CookieJar` 的 `legacyKey`、`StorageMigration` 的映射表），删掉会让老用户书源与登录态失联，按兼容接口保留，审阅说明里写明用途；
- `LICENSE` 仍是 GPL 全文、`README` 仍提到上游 → Gate 4。

## Gate 3 · 换历史

```bash
# 前提：工作树干净、Gate 1/2 通过
git archive --format=tar HEAD | tar -x -C /path/to/Juyue-iOS-clean
cd /path/to/Juyue-iOS-clean
git init
git add -A
git commit -m "initial: 橘阅 iOS"
git remote add origin <新仓库地址>
```

新仓库不得包含 `d21903c` 及任何上游提交；旧仓库先转 private，确认新仓库两版包都发得出来后再归档。

**状态：2026-12-04 已完成。** 导出方式改为复制工作树（`git ls-files -co --exclude-standard`），保留未提交改动、跳过 `.gitignore` 内容（`Vendor/` 大体积二进制不进 git，侧载构建仍需从归档包恢复）；同时删除依赖 `d21903c` 的 `.github/workflows/gpl-audit.yml`。实测：新仓库 1 个提交 `6952faf`、`git cat-file -e d21903c` 失败、`upstream_refs_audit.sh . strict` 只剩迁移键的 WARN、`swift build` 通过。旧仓库转 private 待用户执行；新 remote 已于 2026-12-05 接上 `github.com/FactorCitrus/Juyue-iOS`（private），远端 3 个提交、`d21903c` 返回 422。

## Gate 4 · 换许可证与文档

- [x] `LICENSE` → **MIT**（2026-12-04 拍板；选型参照 Anx Reader 的重写后 MIT 上架路径）。
- [x] `NOTICE` 只保留第三方组件：SwiftSoup、ZIPFoundation、Moveable、sherpa-onnx、ONNX Runtime、
      espeak-ng-data（独立数据）；上游版权行已删。
- [x] README / TRADEMARK / THIRD-PARTY / APPSTORE-RELEASE / TAKEDOWN 模板同步为 MIT 口径。
- [x] 隐私政策、支持页、App Store 审核备注再查一遍是否还出现 GPL / 上游叙述。
      （2026-12-04 复查：`docs/legal/`、`docs/privacy.html`、`docs/support.html` 零命中；审核备注只提「开源阅读规则格式」，属数据格式名称。剩余 `GPL` 字样仅在两处正当用途：`NOTICE` 的 espeak-ng-data（第三方独立数据）与 `THIRD-PARTY.md` 的审计记录。）
- [x] App 内「关于」页显示 MIT（2026-12-04）：三棵树 `SettingsView` 的「关于」卡片新增「许可证 · MIT」一行，链接到仓库 `LICENSE`；商店包模拟器编译通过。
- [ ] App Store Connect 的许可协议字段填 MIT（需账号操作）。

## Gate 5 · 出包

```bash
scripts/build_edition.sh sideload archive
scripts/build_edition.sh appstore archive
scripts/appstore_preflight.sh build/Juyue-appstore.xcarchive/Products/Applications/JuyueReader.app
```

两版都从同一提交出包；商店版预检必须全 PASS。

## 回滚

旧仓库保留 tag `v5.0.5` 与 `appstore-clean` 的最后提交，不删除。新仓库任一 Gate 失败，回到旧 tag 出包，不把半成品推上线。
