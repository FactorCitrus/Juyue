import SwiftUI
#if canImport(JuyueCore)
import JuyueCore
#endif
#if canImport(UIKit)
import UIKit
#endif

enum AppThemeChoice: String, CaseIterable, Identifiable {
    case standard
    case lunarTerminal
    case classTrial

    var id: String { rawValue }

    var title: String {
        switch self {
        case .standard: return "标准"
        case .lunarTerminal: return "月面终端"
        case .classTrial: return "学级审判"
        }
    }

    var subtitle: String {
        switch self {
        case .standard: return "跟随系统外观"
        case .lunarTerminal: return "暖纸、墨色与氧化红"
        case .classTrial: return "黑白、品红与警示斜纹"
        }
    }
}

struct AppThemePalette {
    var background: Color
    var surface: Color
    var elevated: Color
    var ink: Color
    var secondaryInk: Color
    var divider: Color
    var accent: Color
    var danger: Color
    var success: Color
    var warning: Color
    var onAccent: Color
    /// 压在大块墨色面板上的字与图标：浅色主题墨块是黑的，字得是白的；
    /// 深色主题墨块翻成暖白，字就必须跟着压深。
    var onInk: Color
    /// 学级审判卡片背后的硬偏移块。浅色用墨色，深色改用强调色，
    /// 免得深色页面被一层层白块压得发灰。
    var offsetShadow: Color
}

struct AppThemeTypography {
    var title: Font
    var body: Font
    var label: Font
    var mono: Font
    var symbol: Font
    var readerBody: Font
}

struct AppThemeMetrics {
    var cornerRadius: CGFloat
    var borderWidth: CGFloat
    var gridSpacing: CGFloat
    var tileHeight: CGFloat
}

/// 主题自带的背景装饰。标准主题什么都不画，两个定制主题各有一套印刷/终端纹理。
enum AppThemeBackdropStyle {
    case plain
    case terminal
    case classTrial
}

struct AppThemeTokens {
    var choice: AppThemeChoice
    var palette: AppThemePalette
    var typography: AppThemeTypography
    var metrics: AppThemeMetrics
    var backdropStyle: AppThemeBackdropStyle
    var gridOpacity: Double
    var forcedColorScheme: ColorScheme?
    /// 这套令牌是不是深色变体。学级审判的图标砖、背景装饰要按它换配色。
    var isDark: Bool = false

    /// 定制主题用无分组线列表：卡片自己就是一块「纸样」，系统分组会打断细线节奏。
    var usesPlainLists: Bool { backdropStyle != .plain }

    /// 定制主题接管阅读页的底色和墨色；标准主题继续用阅读器自己的配色。
    var overridesReaderAppearance: Bool { backdropStyle != .plain }

    /// 学级审判要额外的拼贴版式：标题黑板、粗描边、偏移硬阴影。
    var isClassTrial: Bool { backdropStyle == .classTrial }

    /// 学级审判的深色变体：黑底白描线，强调色不变。
    var isDarkClassTrial: Bool { isClassTrial && isDark }

    /// 实心图标砖的底色。浅色主题是黑块；深色主题压到稍亮的深灰，
    /// 这样白描线和小准星还能分得清砖块的边界。
    var markBlock: Color { isDarkClassTrial ? palette.elevated : palette.ink }

    /// 图标砖内部的线条与网点色。
    var markLine: Color { isDarkClassTrial ? palette.ink : .white }

    static let standard = AppThemeTokens(
        choice: .standard,
        palette: AppThemePalette(
            background: systemGroupedBackground,
            surface: secondarySystemGroupedBackground,
            elevated: Color.primary.opacity(0.04),
            ink: .primary,
            secondaryInk: .secondary,
            divider: Color.primary.opacity(0.12),
            accent: .accentColor,
            danger: .red,
            success: .green,
            warning: .orange,
            onAccent: .white,
            onInk: systemGroupedBackground,
            offsetShadow: Color.primary.opacity(0.10)
        ),
        typography: AppThemeTypography(
            title: .system(size: 26, weight: .bold),
            body: .system(size: 15),
            label: .system(size: 11, weight: .semibold),
            mono: .system(size: 12, design: .monospaced),
            symbol: .system(size: 16, weight: .medium),
            readerBody: .system(size: 17)
        ),
        metrics: AppThemeMetrics(cornerRadius: 14, borderWidth: 1, gridSpacing: 28, tileHeight: 146),
        backdropStyle: .plain,
        gridOpacity: 0,
        forcedColorScheme: nil
    )

    static let lunarTerminal = AppThemeTokens(
        choice: .lunarTerminal,
        palette: AppThemePalette(
            background: Color(red: 0.851, green: 0.831, blue: 0.765),
            surface: Color(red: 0.906, green: 0.882, blue: 0.820),
            elevated: Color(red: 0.945, green: 0.925, blue: 0.871),
            ink: Color(red: 0.090, green: 0.090, blue: 0.082),
            secondaryInk: Color(red: 0.435, green: 0.416, blue: 0.369),
            divider: Color(red: 0.604, green: 0.580, blue: 0.522),
            accent: Color(red: 0.702, green: 0.227, blue: 0.169),
            danger: Color(red: 0.702, green: 0.227, blue: 0.169),
            success: Color(red: 0.247, green: 0.408, blue: 0.267),
            warning: Color(red: 0.553, green: 0.373, blue: 0.153),
            onAccent: Color(red: 0.965, green: 0.945, blue: 0.894),
            onInk: Color(red: 0.851, green: 0.831, blue: 0.765),
            offsetShadow: Color(red: 0.090, green: 0.090, blue: 0.082)
        ),
        typography: AppThemeTypography(
            title: .system(size: 25, weight: .bold),
            body: .system(size: 15),
            label: .system(size: 11, weight: .semibold, design: .monospaced),
            mono: .system(size: 12, design: .monospaced),
            symbol: .system(size: 16, weight: .regular),
            readerBody: .custom("Songti SC", size: 18)
        ),
        metrics: AppThemeMetrics(cornerRadius: 2, borderWidth: 1, gridSpacing: 28, tileHeight: 146),
        backdropStyle: .terminal,
        gridOpacity: 0.09,
        forcedColorScheme: .light
    )

    /// 学级审判：黑白拼贴 + 品红强调。纸面留白、粗黑描边、警示斜纹和网点，
    /// 字体改粗黑无衬线，卡片一律直角，跟另外两套主题拉开距离。
    static let classTrial = AppThemeTokens(
        choice: .classTrial,
        palette: AppThemePalette(
            background: Color(red: 0.965, green: 0.957, blue: 0.941),
            surface: Color(red: 1.0, green: 1.0, blue: 1.0),
            elevated: Color(red: 0.906, green: 0.906, blue: 0.906),
            ink: Color(red: 0.070, green: 0.066, blue: 0.062),
            secondaryInk: Color(red: 0.345, green: 0.337, blue: 0.325),
            divider: Color(red: 0.070, green: 0.066, blue: 0.062),
            accent: Color(red: 0.894, green: 0.000, blue: 0.353),
            danger: Color(red: 0.760, green: 0.063, blue: 0.290),
            success: Color(red: 0.122, green: 0.478, blue: 0.365),
            warning: Color(red: 0.651, green: 0.416, blue: 0.000),
            onAccent: Color(red: 1.0, green: 1.0, blue: 1.0),
            onInk: Color(red: 1.0, green: 1.0, blue: 1.0),
            offsetShadow: Color(red: 0.070, green: 0.066, blue: 0.062)
        ),
        typography: AppThemeTypography(
            title: .system(size: 27, weight: .black),
            body: .system(size: 15, weight: .medium),
            label: .system(size: 10, weight: .heavy, design: .monospaced),
            mono: .system(size: 11, weight: .semibold, design: .monospaced),
            symbol: .system(size: 16, weight: .bold),
            readerBody: .system(size: 17, weight: .regular)
        ),
        metrics: AppThemeMetrics(cornerRadius: 0, borderWidth: 2, gridSpacing: 22, tileHeight: 146),
        backdropStyle: .classTrial,
        gridOpacity: 0,
        forcedColorScheme: nil
    )

    /// 学级审判夜间：同一套拼贴语言翻到黑底。纸面变暖炭黑，墨色翻成暖白，
    /// 品红强调不动，卡片的硬偏移块改用强调色，避免整页铺满白块。
    static let classTrialDark = AppThemeTokens(
        choice: .classTrial,
        palette: AppThemePalette(
            background: Color(red: 0.078, green: 0.071, blue: 0.063),
            surface: Color(red: 0.129, green: 0.118, blue: 0.106),
            elevated: Color(red: 0.173, green: 0.157, blue: 0.145),
            ink: Color(red: 0.949, green: 0.933, blue: 0.906),
            secondaryInk: Color(red: 0.651, green: 0.620, blue: 0.576),
            divider: Color(red: 0.949, green: 0.933, blue: 0.906),
            accent: Color(red: 0.894, green: 0.000, blue: 0.353),
            danger: Color(red: 0.941, green: 0.298, blue: 0.420),
            success: Color(red: 0.361, green: 0.788, blue: 0.627),
            warning: Color(red: 0.910, green: 0.690, blue: 0.290),
            onAccent: Color(red: 1.0, green: 1.0, blue: 1.0),
            onInk: Color(red: 0.078, green: 0.071, blue: 0.063),
            offsetShadow: Color(red: 0.894, green: 0.000, blue: 0.353)
        ),
        typography: AppThemeTypography(
            title: .system(size: 27, weight: .black),
            body: .system(size: 15, weight: .medium),
            label: .system(size: 10, weight: .heavy, design: .monospaced),
            mono: .system(size: 11, weight: .semibold, design: .monospaced),
            symbol: .system(size: 16, weight: .bold),
            readerBody: .system(size: 17, weight: .regular)
        ),
        metrics: AppThemeMetrics(cornerRadius: 0, borderWidth: 2, gridSpacing: 22, tileHeight: 146),
        backdropStyle: .classTrial,
        gridOpacity: 0,
        forcedColorScheme: nil,
        isDark: true
    )

    private static var systemGroupedBackground: Color {
        #if os(iOS)
        Color(uiColor: .systemGroupedBackground)
        #else
        Color(nsColor: .windowBackgroundColor)
        #endif
    }

    private static var secondarySystemGroupedBackground: Color {
        #if os(iOS)
        Color(uiColor: .secondarySystemGroupedBackground)
        #else
        Color(nsColor: .controlBackgroundColor)
        #endif
    }
}

final class AppThemeManager: ObservableObject {
    static let shared = AppThemeManager()

    @Published var choice: AppThemeChoice {
        didSet {
            UserDefaults.standard.set(choice.rawValue, forKey: Self.key)
            applyPlatformAppearance()
        }
    }

    /// 根视图每次渲染时写入的「实际外观」。学级审判现在跟随外观模式，
    /// ReaderConfig、NieRPalette 这些读不到 SwiftUI 环境的模型靠它选对明暗。
    private(set) var activeColorScheme: ColorScheme = .light
    /// 验收调试注入（JUYUE_THEME）时渲染的主题可能与持久化选择不同。
    private(set) var renderedChoice: AppThemeChoice?

    private var lastAppearanceKey = ""
    private static let key = "app_theme_choice_v1"

    var theme: AppThemeTokens {
        Self.tokens(for: renderedChoice ?? choice, colorScheme: activeColorScheme)
    }

    /// 由主题根视图在每次布局前调用，保证 ReaderConfig 读到的明暗和界面一致。
    func syncAppearance(renderedChoice: AppThemeChoice?, colorScheme: ColorScheme) {
        activeColorScheme = colorScheme
        self.renderedChoice = renderedChoice
        let key = "\(renderedChoice?.rawValue ?? choice.rawValue)-\(colorScheme == .dark)"
        guard key != lastAppearanceKey else { return }
        lastAppearanceKey = key
        applyPlatformAppearance()
    }

    /// 学级审判把系统分段控件也改成黑/品红；切回其他主题时还原。
    private func applyPlatformAppearance() {
        #if canImport(UIKit)
        let tokens = Self.tokens(for: renderedChoice ?? choice, colorScheme: activeColorScheme)
        let appearance = UISegmentedControl.appearance()
        if tokens.isClassTrial {
            appearance.selectedSegmentTintColor = UIColor(tokens.palette.accent)
            appearance.backgroundColor = UIColor(tokens.palette.surface)
            appearance.setTitleTextAttributes([
                .foregroundColor: UIColor(tokens.palette.onAccent),
                .font: UIFont.systemFont(ofSize: 13, weight: .black)
            ], for: .selected)
            appearance.setTitleTextAttributes([
                .foregroundColor: UIColor(tokens.palette.ink),
                .font: UIFont.systemFont(ofSize: 13, weight: .semibold)
            ], for: .normal)
        } else {
            appearance.selectedSegmentTintColor = nil
            appearance.backgroundColor = nil
            appearance.setTitleTextAttributes([
                .foregroundColor: UIColor.label
            ], for: .selected)
            appearance.setTitleTextAttributes([
                .foregroundColor: UIColor.label
            ], for: .normal)
        }
        #endif
    }

    /// 主题选择器要预览每套配色，所以按 choice 取令牌，而不只看当前主题。
    /// 预览默认给浅色纸样；实际渲染时再按 colorScheme 取深色变体。
    static func tokens(for choice: AppThemeChoice, colorScheme: ColorScheme = .light) -> AppThemeTokens {
        switch choice {
        case .standard: return .standard
        case .lunarTerminal: return .lunarTerminal
        case .classTrial: return colorScheme == .dark ? .classTrialDark : .classTrial
        }
    }

    private init() {
        let stored = UserDefaults.standard.string(forKey: Self.key)
        choice = AppThemeChoice(rawValue: stored ?? "") ?? .standard
        applyPlatformAppearance()
    }
}

private struct AppThemeKey: EnvironmentKey {
    static let defaultValue = AppThemeTokens.standard
}

extension EnvironmentValues {
    var appTheme: AppThemeTokens {
        get { self[AppThemeKey.self] }
        set { self[AppThemeKey.self] = newValue }
    }
}

private struct AppThemedListModifier: ViewModifier {
    @Environment(\.appTheme) private var theme

    @ViewBuilder
    private func styledContent(_ content: Content) -> some View {
        if theme.usesPlainLists {
            content.listStyle(.plain)
        } else {
            content
        }
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 16.0, macOS 13.0, *) {
            styledContent(content)
                .scrollContentBackground(.hidden)
                .listRowBackground(theme.palette.surface)
                .background(AppThemeBackdrop())
                .appThemedPage()
        } else {
            styledContent(content)
                .listRowBackground(theme.palette.surface)
                .background(AppThemeBackdrop())
                .appThemedPage()
        }
    }
}

extension View {
    /// iPad 上把 NavigationView 固定成 push 栈；StackNavigationViewStyle 在 macOS 上不存在。
    @ViewBuilder
    func stackNavigationStyle() -> some View {
        #if os(iOS)
        navigationViewStyle(.stack)
        #else
        self
        #endif
    }

    func appThemedList() -> some View {
        modifier(AppThemedListModifier())
    }

    func appThemedRows() -> some View {
        modifier(AppThemedRowsModifier())
    }

    func appThemedPage() -> some View {
        modifier(AppThemedPageModifier())
    }
}

private struct AppThemedRowsModifier: ViewModifier {
    @Environment(\.appTheme) private var theme

    func body(content: Content) -> some View {
        content.listRowBackground(theme.palette.surface)
    }
}

private struct AppThemedPageModifier: ViewModifier {
    @Environment(\.appTheme) private var theme

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 16.0, macOS 13.0, *) {
            #if os(iOS)
            content
                .tint(theme.palette.accent)
                .toolbarBackground(theme.palette.surface, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
            #else
            content
                .tint(theme.palette.accent)
            #endif
        } else {
            content
                .tint(theme.palette.accent)
        }
    }
}

struct AppThemeBackdrop: View {
    @Environment(\.appTheme) private var theme

    var body: some View {
        GeometryReader { geo in
            ZStack {
                theme.palette.background
                LinearGradient(
                    colors: [
                        theme.palette.elevated.opacity(0.55),
                        theme.palette.background,
                        theme.palette.background.opacity(0.94)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [theme.palette.elevated.opacity(0.55), .clear],
                    center: .topTrailing,
                    startRadius: 10,
                    endRadius: 320
                )
                RadialGradient(
                    colors: [theme.palette.ink.opacity(0.035), .clear],
                    center: .bottomLeading,
                    startRadius: 20,
                    endRadius: 420
                )

                switch theme.backdropStyle {
                case .plain:
                    EmptyView()
                case .terminal:
                    terminalDecor(size: geo.size)
                case .classTrial:
                    classTrialDecor(size: geo.size)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
    }

    @ViewBuilder
    private func terminalDecor(size: CGSize) -> some View {
        Canvas { context, size in
            var grid = Path()
            for x in stride(from: 0.0, through: size.width, by: theme.metrics.gridSpacing) {
                grid.move(to: CGPoint(x: x, y: 0))
                grid.addLine(to: CGPoint(x: x, y: size.height))
            }
            for y in stride(from: 0.0, through: size.height, by: theme.metrics.gridSpacing) {
                grid.move(to: CGPoint(x: 0, y: y))
                grid.addLine(to: CGPoint(x: size.width, y: y))
            }
            context.stroke(grid, with: .color(theme.palette.ink.opacity(theme.gridOpacity)), lineWidth: 0.5)

            var scanlines = Path()
            for y in stride(from: 0.0, through: size.height, by: 4.0) {
                scanlines.move(to: CGPoint(x: 0, y: y))
                scanlines.addLine(to: CGPoint(x: size.width, y: y))
            }
            context.stroke(scanlines, with: .color(theme.palette.ink.opacity(0.018)), lineWidth: 0.5)

            var corners = Path()
            let inset: CGFloat = 14
            let arm: CGFloat = 26
            corners.move(to: CGPoint(x: inset, y: inset + arm))
            corners.addLine(to: CGPoint(x: inset, y: inset))
            corners.addLine(to: CGPoint(x: inset + arm, y: inset))
            corners.move(to: CGPoint(x: size.width - inset - arm, y: inset))
            corners.addLine(to: CGPoint(x: size.width - inset, y: inset))
            corners.addLine(to: CGPoint(x: size.width - inset, y: inset + arm))
            corners.move(to: CGPoint(x: inset, y: size.height - inset - arm))
            corners.addLine(to: CGPoint(x: inset, y: size.height - inset))
            corners.addLine(to: CGPoint(x: inset + arm, y: size.height - inset))
            corners.move(to: CGPoint(x: size.width - inset - arm, y: size.height - inset))
            corners.addLine(to: CGPoint(x: size.width - inset, y: size.height - inset))
            corners.addLine(to: CGPoint(x: size.width - inset, y: size.height - inset - arm))
            context.stroke(corners, with: .color(theme.palette.ink.opacity(0.16)), lineWidth: 0.8)

            var ticks = Path()
            let tickY = size.height - 34
            for index in 0..<14 {
                let height = CGFloat((index % 5) + 1) * 2.2
                let x = size.width - 34 - CGFloat(index) * 4
                ticks.addRect(CGRect(x: x, y: tickY - height, width: 2, height: height))
            }
            context.fill(ticks, with: .color(theme.palette.ink.opacity(0.08)))
        }

        Text("TERMINAL / READER")
            .font(.system(size: 9, weight: .medium, design: .monospaced))
            .tracking(3)
            .foregroundColor(theme.palette.ink.opacity(0.055))
            .rotationEffect(.degrees(-90))
            .position(x: size.width - 9, y: size.height * 0.52)
    }

    /// 学级审判：黑白拼贴。网点、警示斜纹、放射速度线和品红溅点，
    /// 全部压到低透明度；四角用粗黑裁切标记咬住画面。
    @ViewBuilder
    private func classTrialDecor(size: CGSize) -> some View {
        Canvas { context, size in
            var seed: UInt64 = 0x1CE_5EED_2026_0001
            func next() -> CGFloat {
                seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
                return CGFloat((seed >> 33) & 0xFFFFFF) / CGFloat(0xFFFFFF)
            }

            // 左上、右下两团网点
            var dots = Path()
            let spacing: CGFloat = 7
            let clusters: [(CGPoint, CGFloat)] = [
                (CGPoint(x: -20, y: -10), 260),
                (CGPoint(x: size.width + 10, y: size.height + 10), 300)
            ]
            var dotY: CGFloat = 0
            while dotY < size.height {
                var dotX: CGFloat = 0
                while dotX < size.width {
                    var intensity: CGFloat = 0
                    for (center, radius) in clusters {
                        let dx = dotX - center.x
                        let dy = dotY - center.y
                        let distance = sqrt(dx * dx + dy * dy)
                        intensity = max(intensity, max(0, 1 - distance / radius))
                    }
                    if intensity > 0.06, next() < intensity * 0.9 {
                        let radius = 0.6 + intensity * 1.6
                        dots.addEllipse(in: CGRect(x: dotX - radius, y: dotY - radius,
                                                   width: radius * 2, height: radius * 2))
                    }
                    dotX += spacing
                }
                dotY += spacing
            }
            context.fill(dots, with: .color(theme.palette.ink.opacity(theme.isDark ? 0.10 : 0.12)))

            // 右上角放射速度线：深色下白线与品红线交替，比纯白更透气
            var speed = Path()
            var accentSpeed = Path()
            let focus = CGPoint(x: size.width * 0.94, y: size.height * 0.06)
            for index in 0..<70 {
                let angle = CGFloat(index) / 70 * .pi * 0.62 + .pi * 0.42
                let inner = 40 + next() * 90
                let outer = inner + 160 + next() * 280
                let line = CGPoint(x: focus.x + cos(angle) * inner, y: focus.y + sin(angle) * inner)
                let end = CGPoint(x: focus.x + cos(angle) * outer, y: focus.y + sin(angle) * outer)
                if theme.isDark && index % 4 == 0 {
                    accentSpeed.move(to: line)
                    accentSpeed.addLine(to: end)
                } else {
                    speed.move(to: line)
                    speed.addLine(to: end)
                }
            }
            context.stroke(speed, with: .color(theme.palette.ink.opacity(theme.isDark ? 0.09 : 0.05)), lineWidth: 0.6)
            if theme.isDark {
                context.stroke(accentSpeed, with: .color(theme.palette.accent.opacity(0.10)), lineWidth: 0.6)
            }

            // 底部警示斜纹带：留出底部工具栏的位置。深色下换成低透明度品红，
            // 白色斜纹在黑底上太抢眼，会把底栏压住。
            var stripes = Path()
            let bandHeight: CGFloat = 12
            let bandY = size.height - bandHeight - 46
            let stripeWidth: CGFloat = 9
            var stripeX = -bandHeight
            while stripeX < size.width + bandHeight {
                stripes.move(to: CGPoint(x: stripeX, y: bandY + bandHeight))
                stripes.addLine(to: CGPoint(x: stripeX + stripeWidth, y: bandY + bandHeight))
                stripes.addLine(to: CGPoint(x: stripeX + stripeWidth + bandHeight, y: bandY))
                stripes.addLine(to: CGPoint(x: stripeX + bandHeight, y: bandY))
                stripes.closeSubpath()
                stripeX += stripeWidth * 2
            }
            context.fill(stripes, with: .color(theme.isDark
                ? theme.palette.accent.opacity(0.10)
                : theme.palette.ink.opacity(0.16)))

            // 品红溅点
            var splat = Path()
            for _ in 0..<7 {
                let cx = next() * size.width * 0.4
                let cy = size.height * 0.6 + next() * size.height * 0.36
                let radius = 2 + next() * 9
                splat.addEllipse(in: CGRect(x: cx, y: cy, width: radius, height: radius))
            }
            context.fill(splat, with: .color(theme.palette.accent.opacity(theme.isDark ? 0.18 : 0.10)))

            // 四角粗黑裁切标记
            var corners = Path()
            let inset: CGFloat = 10
            let arm: CGFloat = 22
            let thickness: CGFloat = 4
            corners.addRect(CGRect(x: inset, y: inset, width: arm, height: thickness))
            corners.addRect(CGRect(x: inset, y: inset, width: thickness, height: arm))
            corners.addRect(CGRect(x: size.width - inset - arm, y: inset, width: arm, height: thickness))
            corners.addRect(CGRect(x: size.width - inset - thickness, y: inset, width: thickness, height: arm))
            corners.addRect(CGRect(x: inset, y: size.height - inset - thickness, width: arm, height: thickness))
            corners.addRect(CGRect(x: inset, y: size.height - inset - arm, width: thickness, height: arm))
            corners.addRect(CGRect(x: size.width - inset - arm, y: size.height - inset - thickness, width: arm, height: thickness))
            corners.addRect(CGRect(x: size.width - inset - thickness, y: size.height - inset - arm, width: thickness, height: arm))
            context.fill(corners, with: .color(theme.palette.ink.opacity(theme.isDark ? 0.55 : 0.85)))
        }

        Text("CLASS TRIAL / 学级审判")
            .font(.system(size: 9, weight: .heavy, design: .monospaced))
            .tracking(2.4)
            .foregroundColor(theme.palette.ink.opacity(0.14))
            .rotationEffect(.degrees(-90))
            .position(x: size.width - 9, y: size.height * 0.42)

        Text("01")
            .font(.system(size: 96, weight: .black))
            .foregroundColor(theme.palette.accent.opacity(theme.isDark ? 0.10 : 0.07))
            .rotationEffect(.degrees(-8))
            .position(x: size.width * 0.82, y: size.height * 0.17)
    }
}

/// 定制主题的统一卡面：学级审判用直角 + 粗黑描边 + 偏移硬阴影；
/// 其余主题沿用圆角卡面。
struct AppThemePanelModifier: ViewModifier {
    @Environment(\.appTheme) private var theme

    @ViewBuilder
    func body(content: Content) -> some View {
        if theme.isClassTrial {
            content
                .background(theme.palette.surface)
                .overlay(
                    Rectangle()
                        .stroke(theme.palette.ink, lineWidth: 2)
                )
                .background(
                    Rectangle()
                        .fill(theme.palette.offsetShadow)
                        .offset(x: 4, y: 4)
                )
        } else {
            content
                .background(
                    RoundedRectangle(cornerRadius: theme.metrics.cornerRadius, style: .continuous)
                        .fill(theme.palette.surface)
                )
                .clipShape(RoundedRectangle(cornerRadius: theme.metrics.cornerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: theme.metrics.cornerRadius, style: .continuous)
                        .stroke(theme.palette.divider, lineWidth: theme.metrics.borderWidth)
                )
        }
    }
}

extension View {
    func appThemePanel() -> some View {
        modifier(AppThemePanelModifier())
    }

    /// 页面底色：标准主题铺平色，定制主题铺满装饰背景。
    func appThemePageBackground() -> some View {
        modifier(AppThemePageBackgroundModifier())
    }
}

struct AppThemePageBackgroundModifier: ViewModifier {
    @Environment(\.appTheme) private var theme

    @ViewBuilder
    func body(content: Content) -> some View {
        if theme.backdropStyle == .plain {
            content.background(theme.palette.background)
        } else {
            content.background(AppThemeBackdrop())
        }
    }
}

/// 通用分组卡片：设置、弹层、子菜单都能复用同一套主题页头和卡面。
struct AppThemeSection<Content: View>: View {
    @Environment(\.appTheme) private var theme

    let title: String
    let tag: String?
    let content: Content

    init(_ title: String, tag: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.tag = tag
        self.content = content()
    }

    @ViewBuilder
    var body: some View {
        if theme.isClassTrial {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 0) {
                    Text(title)
                        .font(.system(size: 12, weight: .black))
                        .foregroundColor(theme.palette.onInk)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(theme.palette.ink)
                    if let tag {
                        Text(tag)
                            .font(theme.typography.mono)
                            .foregroundColor(theme.palette.onAccent)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(theme.palette.accent)
                    }
                    Rectangle()
                        .fill(theme.palette.ink)
                        .frame(maxWidth: .infinity, maxHeight: 2)
                }
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(theme.palette.surface)
                    .overlay(
                        Rectangle()
                            .stroke(theme.palette.ink, lineWidth: 2)
                    )
                    .overlay(alignment: .bottomTrailing) {
                        Rectangle()
                            .fill(theme.palette.accent)
                            .frame(width: 34, height: 5)
                    }
            }
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(theme.typography.label)
                    .foregroundColor(theme.palette.secondaryInk)
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: theme.metrics.cornerRadius, style: .continuous)
                            .fill(theme.palette.surface)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: theme.metrics.cornerRadius, style: .continuous)
                            .stroke(theme.palette.divider, lineWidth: theme.metrics.borderWidth)
                    )
            }
        }
    }
}

struct TerminalPageHeader: View {
    @Environment(\.appTheme) private var theme

    let code: String
    let title: String
    let detail: String

    var body: some View {
        if theme.isClassTrial {
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(code)
                        .font(theme.typography.label)
                        .foregroundColor(theme.palette.accent)
                    Spacer()
                    Text("CLASS TRIAL")
                        .font(theme.typography.mono)
                        .foregroundColor(theme.palette.onInk.opacity(0.55))
                }

                Text(title)
                    .font(.system(size: 28, weight: .black))
                    .foregroundColor(theme.palette.onInk)

                Text(detail)
                    .font(theme.typography.mono)
                    .foregroundColor(theme.palette.onInk.opacity(0.62))
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.palette.ink)
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(theme.palette.accent)
                    .frame(width: 5)
            }
            .overlay(alignment: .bottom) {
                HStack(spacing: 0) {
                    Rectangle()
                        .fill(theme.palette.accent)
                        .frame(height: 4)
                    Rectangle()
                        .fill(theme.palette.onInk.opacity(0.16))
                        .frame(height: 4)
                }
            }
            .background(
                Rectangle()
                    .fill(theme.palette.accent)
                    .offset(x: 5, y: 5)
            )
        } else {
            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Text(code)
                        .font(theme.typography.label)
                    Spacer()
                    Text("MODULE")
                        .font(theme.typography.mono)
                }
                .foregroundColor(theme.palette.secondaryInk)

                Text(title)
                    .font(theme.typography.title)
                    .foregroundColor(theme.palette.ink)

                Text(detail)
                    .font(theme.typography.mono)
                    .foregroundColor(theme.palette.secondaryInk)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.palette.surface)
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(theme.palette.accent)
                    .frame(width: 3)
            }
            .overlay {
                Rectangle()
                    .stroke(theme.palette.divider, lineWidth: theme.metrics.borderWidth)
            }
        }
    }
}

struct TerminalInfoRow: View {
    @Environment(\.appTheme) private var theme

    let symbol: String
    let title: String
    var detail: String? = nil
    var value: String? = nil

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: symbol)
                .font(theme.typography.symbol)
                .foregroundColor(theme.isClassTrial ? theme.palette.onInk : theme.palette.accent)
                .frame(width: 28, height: 28)
                .background(theme.isClassTrial
                    ? theme.palette.ink
                    : theme.palette.accent.opacity(0.10))
                .overlay(alignment: .bottomTrailing) {
                    if theme.isClassTrial {
                        Rectangle()
                            .fill(theme.palette.accent)
                            .frame(width: 6, height: 6)
                    }
                }
                .overlay(
                    Rectangle()
                        .stroke(theme.palette.divider, lineWidth: theme.metrics.borderWidth)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(theme.typography.body)
                    .foregroundColor(theme.palette.ink)
                if let detail {
                    Text(detail)
                        .font(theme.typography.mono)
                        .foregroundColor(theme.palette.secondaryInk)
                        .lineLimit(2)
                }
            }

            Spacer(minLength: 8)

            if let value {
                Text(value)
                    .font(theme.typography.mono)
                    .foregroundColor(theme.palette.secondaryInk)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 3)
    }
}

struct TerminalStatusPill: View {
    @Environment(\.appTheme) private var theme

    let text: String
    var color: Color? = nil

    var body: some View {
        Text(text)
            .font(theme.typography.mono)
            .foregroundColor(theme.isClassTrial
                ? (color ?? theme.palette.onInk)
                : (color ?? theme.palette.secondaryInk))
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(theme.isClassTrial
                ? theme.palette.ink
                : (color ?? theme.palette.secondaryInk).opacity(0.10))
            .overlay(alignment: .leading) {
                if theme.isClassTrial {
                    Rectangle()
                        .fill(color ?? theme.palette.accent)
                        .frame(width: 3)
                }
            }
            .overlay(
                Rectangle()
                    .stroke((color ?? theme.palette.divider).opacity(0.7),
                            lineWidth: theme.metrics.borderWidth)
            )
    }
}

struct TerminalMetricCard: View {
    @Environment(\.appTheme) private var theme

    let label: String
    let value: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(label)
                    .font(theme.typography.label)
                    .foregroundColor(theme.palette.secondaryInk)
                Spacer()
                Image(systemName: symbol)
                    .font(theme.typography.symbol)
                    .foregroundColor(theme.palette.accent)
            }
            Text(value)
                .font(.system(size: 20, weight: .semibold, design: .monospaced))
                .foregroundColor(theme.palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(10)
        .frame(maxWidth: .infinity, minHeight: 78, alignment: .leading)
        .background(theme.palette.surface)
        .overlay(
            RoundedRectangle(cornerRadius: theme.metrics.cornerRadius, style: .continuous)
                .stroke(theme.palette.divider, lineWidth: theme.metrics.borderWidth)
        )
        .clipShape(RoundedRectangle(cornerRadius: theme.metrics.cornerRadius, style: .continuous))
    }
}

struct TerminalActionTile: View {
    @Environment(\.appTheme) private var theme

    let symbol: String
    let title: String
    let detail: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 7) {
                Image(systemName: symbol)
                    .font(theme.typography.symbol)
                    .foregroundColor(theme.palette.accent)
                Text(title)
                    .font(theme.typography.body.weight(.semibold))
                    .foregroundColor(theme.palette.ink)
                Text(detail)
                    .font(theme.typography.mono)
                    .foregroundColor(theme.palette.secondaryInk)
                    .lineLimit(1)
            }
            .padding(10)
            .frame(maxWidth: .infinity, minHeight: 92, alignment: .leading)
            .background(theme.palette.surface)
            .overlay(
                RoundedRectangle(cornerRadius: theme.metrics.cornerRadius, style: .continuous)
                    .stroke(theme.palette.divider, lineWidth: theme.metrics.borderWidth)
            )
            .clipShape(RoundedRectangle(cornerRadius: theme.metrics.cornerRadius, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

public enum ReaderTheme: String, CaseIterable, Identifiable {
    case white = "默认白"
    case parchment = "复古羊皮纸"
    case eyeCare = "护眼绿"
    case dark = "夜间暗黑"

    public var id: String { rawValue }

    public var backgroundColor: Color {
        switch self {
        case .white: return Color(red: 0.98, green: 0.98, blue: 0.98)
        case .parchment: return Color(red: 0.95, green: 0.90, blue: 0.82)
        // 取自安卓阅读器护眼绿的实测值
        case .eyeCare: return Color(red: 188.0 / 255.0, green: 200.0 / 255.0, blue: 150.0 / 255.0)
        case .dark: return Color(red: 0.12, green: 0.12, blue: 0.12)
        }
    }

    public var textColor: Color {
        switch self {
        case .white: return Color(red: 0.15, green: 0.15, blue: 0.15)
        case .parchment: return Color(red: 0.22, green: 0.18, blue: 0.15)
        // 两张安卓截图取样一致：背景 rgb(188,200,150)、正文 rgb(68,77,43)
        case .eyeCare: return Color(red: 68.0 / 255.0, green: 77.0 / 255.0, blue: 43.0 / 255.0)
        case .dark: return Color(red: 0.80, green: 0.80, blue: 0.80)
        }
    }
}

public enum PageMode: String, CaseIterable, Identifiable {
    case scroll = "连续滚动"
    case pageByPage = "左右翻页"
    case cover = "覆盖翻页"
    case slide = "滑动翻页"
    case simulation = "仿真翻页"
    case none = "无动画"

    public var id: String { rawValue }

    /// 按页翻的模式（左右、仿真）共用分页逻辑。
    public var isPaged: Bool { self != .scroll }
}

/// 正文字重档位
public enum ReaderWeight: String, CaseIterable, Identifiable {
    case light = "细"
    case regular = "中"
    case bold = "粗"

    public var id: String { rawValue }

    public var level: Int {
        switch self {
        case .light: return 0
        case .regular: return 1
        case .bold: return 2
        }
    }

    public static func from(level: Int) -> ReaderWeight {
        switch level {
        case 0: return .light
        case 2: return .bold
        default: return .regular
        }
    }
}

/// 简繁转换
public enum ChineseConversion: String, CaseIterable, Identifiable {
    case none = "原文"
    case simplified = "转简体"
    case traditional = "转繁体"

    public var id: String { rawValue }

    var transform: StringTransform? {
        switch self {
        case .none: return nil
        case .simplified: return StringTransform("Traditional-Simplified")
        case .traditional: return StringTransform("Simplified-Traditional")
        }
    }

    public func apply(_ text: String) -> String {
        guard let transform else { return text }
        return text.applyingTransform(transform, reverse: false) ?? text
    }
}

/// 阅读器设置卡片的三个面板
/// （quick / spacing / tts）。原来所有设置堆成一长条，滑半天找不到东西。
public enum ReaderQuickPanel: String, CaseIterable, Identifiable {
    case quick = "快捷"
    case spacing = "排版"
    case tts = "朗读"

    public var id: String { rawValue }

    public var symbolName: String {
        switch self {
        case .quick: return "slider.horizontal.3"
        case .spacing: return "text.alignleft"
        case .tts: return "speaker.wave.2"
        }
    }
}

public extension ReaderTheme {
    /// 每套主题一个强调色，设置面板的滑块、选中态都用它，
    /// 免得所有控件都是同一个灰。
    var accentColor: Color {
        switch self {
        case .white: return Color(red: 0.18, green: 0.44, blue: 0.84)
        case .parchment: return Color(red: 0.72, green: 0.47, blue: 0.20)
        case .eyeCare: return Color(red: 0.30, green: 0.50, blue: 0.24)
        case .dark: return Color(red: 0.56, green: 0.73, blue: 0.96)
        }
    }

    /// 落在 accentColor 上的字色：夜间主题的强调色偏亮，反色用深墨。
    var onAccentColor: Color {
        switch self {
        case .dark: return Color(red: 0.08, green: 0.10, blue: 0.14)
        default: return .white
        }
    }
}

/// 页眉页脚每栏能填什么。
///
/// 页眉页脚每栏可填的条目；前 6 个的 rawValue 是已存配置的键，不要改，
/// 免得老用户的已存配置解不出来。
public enum ReaderBarContent: String, CaseIterable, Identifiable {
    case none = "无"
    case bookName = "书名"
    case chapterTitle = "标题"
    case shortChapterTitle = "短标题"
    case progress = "进度(%)"
    case pageInfo = "页码"
    case pagePercent = "页进度"
    case pageNumberLabel = "第 N 页"
    case bookPercent = "总进度"
    case bookPercentBar = "总进度条"
    case time = "时间"
    case clockWithSeconds = "时间(秒)"
    case date = "日期"
    case weekday = "星期"
    case userDate = "自定义日期"
    case batteryLevel = "电量(%)"
    case batteryIcon = "电量图标"
    case batteryGlyphWithPercent = "图标+电量"
    case batteryBar = "电量条"
    case chapterCount = "共 N 章"
    case chaptersShort = "N 章"
    case chapterWordCount = "本章字数"
    case pageWordCount = "本页字数"
    case bookWordCount = "全书字数"
    case elapsedReadingTime = "阅读时长"
    case remainingReadingTime = "剩余时间"
    case userText = "自定义"

    public var id: String { rawValue }

    /// 电量与进度条这类要画图形，不能只当文本塞进 HStack
    public var isGraphical: Bool {
        switch self {
        case .batteryIcon, .batteryGlyphWithPercent, .batteryBar, .bookPercentBar:
            return true
        default:
            return false
        }
    }

    /// 选择器分组：一屏 24 个芯片太密，按类别分开找起来快
    public var group: ReaderBarGroup {
        switch self {
        case .none, .bookName, .chapterTitle, .shortChapterTitle, .chapterCount, .chaptersShort,
             .chapterWordCount, .pageWordCount, .bookWordCount:
            return .book
        case .progress, .pageInfo, .pagePercent, .pageNumberLabel, .bookPercent, .bookPercentBar:
            return .progress
        case .time, .clockWithSeconds, .date, .weekday, .userDate,
             .elapsedReadingTime, .remainingReadingTime:
            return .time
        case .batteryLevel, .batteryIcon, .batteryGlyphWithPercent, .batteryBar:
            return .device
        case .userText:
            return .custom
        }
    }
}

public enum ReaderBarGroup: String, CaseIterable, Identifiable {
    case book = "书籍"
    case progress = "进度"
    case time = "时间"
    case device = "设备"
    case custom = "自定义"

    public var id: String { rawValue }

    public var items: [ReaderBarContent] {
        ReaderBarContent.allCases.filter { $0.group == self }
    }
}

/// 每页顶部那行章节标题怎么放
public enum ReaderTitleAlignment: String, CaseIterable, Identifiable {
    case leading = "靠左"
    case center = "居中"
    case hidden = "隐藏"

    public var id: String { rawValue }
}

/// 正文对齐方式，默认两端对齐。
public enum ReaderTextAlignment: String, CaseIterable, Identifiable {
    case justify = "两端"
    case leading = "靠左"
    case center = "居中"
    case trailing = "靠右"

    public var id: String { rawValue }

    /// 只有两端对齐要额外做二次分配，其余交给 Text 自己排。
    public var isJustify: Bool { self == .justify }
}

/// 下划线线型。
public enum ReaderUnderlinePattern: String, CaseIterable, Identifiable {
    case solid = "实线"
    case dot = "点线"
    case dash = "虚线"
    case dashDot = "点划线"

    public var id: String { rawValue }

    /// `Text.LineStyle` 要 iOS 16 / macOS 13 才有，低版本走不带线型的分支
    @available(iOS 16.0, macOS 13.0, *)
    public var lineStyle: Text.LineStyle.Pattern {
        switch self {
        case .solid: return .solid
        case .dot: return .dot
        case .dash: return .dash
        case .dashDot: return .dashDot
        }
    }
}

public class ReaderConfig: ObservableObject {
    public static let shared = ReaderConfig()

    private static let defaults = UserDefaults.standard

    // MARK: - 字号与行距
    @Published public var fontSize: CGFloat = 18.0 {
        didSet {
            persist(fontSize, "reader_font_size")
            // 行距、段距按比例跟着字号走，否则字号调大后行距/段距在视觉上会越来越紧
            if oldValue > 0, oldValue != fontSize {
                if lineSpacing > 0 {
                    lineSpacing = lineSpacing * fontSize / oldValue
                }
                if paragraphSpacing > 0 {
                    paragraphSpacing = min(30, paragraphSpacing * fontSize / oldValue)
                }
            }
        }
    }
    @Published public var lineSpacing: CGFloat = 8.0 { didSet { persist(lineSpacing, "reader_line_spacing") } }

    /// 行高相对字号的倍数，只用于界面换算。实际行高仍是 fontSize * 1.25 + lineSpacing，
    /// 排版口径不动，旧配置也就无需迁移。
    public var lineHeightMultiple: CGFloat {
        guard fontSize > 0 else { return 1.25 }
        return 1.25 + lineSpacing / fontSize
    }

    public func setLineHeightMultiple(_ multiple: CGFloat) {
        let clamped = min(max(multiple, 1.3), 2.4)
        lineSpacing = min(max((clamped - 1.25) * fontSize, 0), 40)
    }
    /// 阅读页「下载缓存」一次往后缓存多少章
    @Published public var cachedChapterCount: Int = 20 {
        didSet { Self.defaults.set(cachedChapterCount, forKey: "reader_cached_chapters") }
    }
    /// 下载缓存是否一次下完整本书（忽略章数上限）
    @Published public var cachedAllChapters: Bool = false {
        didSet { Self.defaults.set(cachedAllChapters, forKey: "reader_cached_all_chapters") }
    }
    /// 实验：音量上/下键翻页。实现见 ReaderView 的 VolumeKeyPagerBridge。
    @Published public var volumeKeyPaging: Bool = false {
        didSet { Self.defaults.set(volumeKeyPaging, forKey: "reader_volume_key_paging") }
    }
    /// 音量键方向反转：默认音量上加页、下减页，打开后对调。
    @Published public var volumeKeyReversed: Bool = false {
        didSet { Self.defaults.set(volumeKeyReversed, forKey: "reader_volume_key_reversed") }
    }

    // MARK: - 排版
    /// 字间距
    @Published public var letterSpacing: CGFloat = 0.5 { didSet { persist(letterSpacing, "reader_letter_spacing") } }
    /// 段间距
    @Published public var paragraphSpacing: CGFloat = 12.0 { didSet { persist(paragraphSpacing, "reader_paragraph_spacing") } }
    // MARK: - 热评卡片
    /// 热评正文相对正文的字号比例
    @Published public var reviewFontScale: CGFloat = 0.82 { didSet { persist(reviewFontScale, "review_font_scale") } }
    /// 热评卡片左右内边距
    @Published public var reviewInset: CGFloat = 12.0 { didSet { persist(reviewInset, "review_inset") } }
    /// 卡片底色/边框的不透明度，文字始终满不透明
    @Published public var reviewCardOpacity: CGFloat = 1.0 { didSet { persist(reviewCardOpacity, "review_card_opacity") } }
    /// 0 纸面卡 / 1 左线卡 / 2 无框
    @Published public var reviewCardStyle: Int = 0 { didSet { Self.defaults.set(reviewCardStyle, forKey: "review_card_style") } }
    /// 0 左对齐 / 1 居中
    @Published public var reviewAlignment: Int = 0 { didSet { Self.defaults.set(reviewAlignment, forKey: "review_alignment") } }
    /// 0 尼尔墨色 / 1 氧化红 / 2 跟随正文
    @Published public var reviewTextColorMode: Int = 0 { didSet { Self.defaults.set(reviewTextColorMode, forKey: "review_text_color_mode") } }
    /// 热评文字在卡片里的垂直偏移：正数往下。2.5 是行框上下留白看起来对称的位置
    @Published public var reviewTextDrop: CGFloat = 2.5 { didSet { persist(reviewTextDrop, "review_text_drop") } }
    /// 左右页边距
    @Published public var horizontalPadding: CGFloat = 24.0 { didSet { persist(horizontalPadding, "reader_horizontal_padding") } }
    /// 上下左右分开调（旧的两个键只用来做一次性迁移）
    @Published public var paddingTop: CGFloat = 24.0 { didSet { persist(paddingTop, "reader_padding_top") } }
    @Published public var paddingBottom: CGFloat = 24.0 { didSet { persist(paddingBottom, "reader_padding_bottom") } }
    @Published public var paddingLeft: CGFloat = 24.0 { didSet { persist(paddingLeft, "reader_padding_left") } }
    @Published public var paddingRight: CGFloat = 24.0 { didSet { persist(paddingRight, "reader_padding_right") } }
    /// 页眉/页脚离屏幕边缘的距离
    @Published public var headerOffset: CGFloat = 0.0 { didSet { persist(headerOffset, "reader_header_offset") } }
    @Published public var footerOffset: CGFloat = 0.0 { didSet { persist(footerOffset, "reader_footer_offset") } }
    /// 页眉页脚电量图标的自绘样式（ReaderBatteryIconStyle 的 rawValue）
    @Published public var batteryIconStyle: Int = ReaderBatteryIconStyle.classic.rawValue {
        didSet { Self.defaults.set(batteryIconStyle, forKey: "reader_battery_icon_style") }
    }

    public var batteryIconStyleValue: ReaderBatteryIconStyle {
        ReaderBatteryIconStyle(rawValue: batteryIconStyle) ?? .classic
    }

    /// 页眉那一行离屏幕上沿的实际距离，0 = 贴屏幕上沿（顶到灵动岛那条上面）
    public var headerGap: CGFloat { max(0, headerOffset) }
    /// 页脚那一行离屏幕下沿的实际距离，0 = 贴屏幕下沿
    public var footerGap: CGFloat { max(0, footerOffset) }

    /// 页末匀空白：一页排不满时，把剩下的高度匀进段间距，正文看起来铺满整页。
    /// 关掉之后页末留白全堆在底部，段间距就是你设的那个值。
    @Published public var justifyLastPage: Bool = true {
        didSet { Self.defaults.set(justifyLastPage, forKey: "reader_justify_last_page") }
    }

    /// 阅读设置面板的不透明度：调布局时把它调低，能看见被面板挡住的正文变化。
    @Published public var panelOpacity: Double = 0.92 {
        didSet { Self.defaults.set(panelOpacity, forKey: "reader_panel_opacity") }
    }

    /// 面板是两层底色叠出来的，想得到总不透明度 v，每层得用 1-√(1-v)。
    public var panelLayerOpacity: Double {
        let v = max(0.0, min(1.0, panelOpacity))
        return 1 - (1 - v).squareRoot()
    }
    /// 阅读页亮度：1 = 原始，越小越暗（盖一层黑，不去动系统亮度）
    @Published public var brightness: Double = 1.0 { didSet { Self.defaults.set(brightness, forKey: "reader_brightness") } }
    /// 自动夜间：22:00–07:00 用暗黑主题，白天回到原来的主题
    @Published public var autoNight: Bool = false { didSet { Self.defaults.set(autoNight, forKey: "reader_auto_night") } }
    /// 上下边距
    @Published public var verticalPadding: CGFloat = 24.0 { didSet { persist(verticalPadding, "reader_vertical_padding") } }
    /// 首行缩进，按字数算
    @Published public var firstLineIndent: CGFloat = 2 { didSet { persist(firstLineIndent, "reader_first_line_indent") } }
    /// 正文加粗
    @Published public var boldText: Bool = false { didSet { Self.defaults.set(boldText, forKey: "reader_bold_text") } }
    /// 正文字体（PostScript 名）
    @Published public var fontName: String = ReaderFont.default.postScriptName {
        didSet { Self.defaults.set(fontName, forKey: "reader_font_name") }
    }
    /// 字重档位：细 / 中 / 粗
    @Published public var weightLevel: Int = 1 {
        didSet { Self.defaults.set(weightLevel, forKey: "reader_weight_level") }
    }
    /// 简繁转换
    @Published public var chineseConversion: ChineseConversion = .none {
        didSet { Self.defaults.set(chineseConversion.rawValue, forKey: "reader_chinese_conversion") }
    }

    public var weight: ReaderWeight {
        get { ReaderWeight.from(level: weightLevel) }
        set { weightLevel = newValue.level }
    }

    // MARK: - 正文对齐与段落
    /// 正文对齐，默认两端对齐
    @Published public var textAlignment: ReaderTextAlignment = .justify {
        didSet { Self.defaults.set(textAlignment.rawValue, forKey: "reader_text_alignment") }
    }
    /// 段落之间的分隔线数量，0 表示不加
    @Published public var paragraphSeparatorLines: Int = 0 {
        didSet { Self.defaults.set(paragraphSeparatorLines, forKey: "reader_paragraph_separator_lines") }
    }
    /// 段落分隔线的颜色，空字符串表示跟随正文色
    @Published public var paragraphSeparatorColorHex: String = "" {
        didSet { Self.defaults.set(paragraphSeparatorColorHex, forKey: "reader_paragraph_separator_hex") }
    }

    // MARK: - 正文下划线
    @Published public var underlineEnabled: Bool = false {
        didSet { Self.defaults.set(underlineEnabled, forKey: "reader_underline_enabled") }
    }
    @Published public var underlinePattern: ReaderUnderlinePattern = .solid {
        didSet { Self.defaults.set(underlinePattern.rawValue, forKey: "reader_underline_pattern") }
    }
    /// 空字符串表示跟随正文色
    @Published public var underlineColorHex: String = "" {
        didSet { Self.defaults.set(underlineColorHex, forKey: "reader_underline_hex") }
    }

    public var underlineColor: Color? {
        underlineColorHex.isEmpty ? nil : Color(hex: underlineColorHex)
    }

    public var paragraphSeparatorColor: Color {
        Color(hex: paragraphSeparatorColorHex) ?? textColor.opacity(0.18)
    }

    // MARK: - 章节标题
    /// 标题字号 = 正文字号 × 该系数，默认 1.18
    @Published public var chapterTitleScale: CGFloat = 1.18 {
        didSet { persist(chapterTitleScale, "reader_chapter_title_scale") }
    }
    /// 标题到正文的距离
    @Published public var chapterTitleSpacing: CGFloat = 28.0 {
        didSet { persist(chapterTitleSpacing, "reader_chapter_title_spacing") }
    }
    /// 上一章尾部到下一章标题的距离
    @Published public var chapterTopSpacing: CGFloat = 18.0 {
        didSet { persist(chapterTopSpacing, "reader_chapter_top_spacing") }
    }
    /// 章节正文底部留白
    @Published public var chapterBottomSpacing: CGFloat = 36.0 {
        didSet { persist(chapterBottomSpacing, "reader_chapter_bottom_spacing") }
    }

    // MARK: - 章节标题设计器产物（设计器导出的 JSON）
    /// 设计器工程 JSON，下次打开设计器回灌用
    @Published public var chapterTitleProjectJSON: String = "" {
        didSet { Self.defaults.set(chapterTitleProjectJSON, forKey: "reader_title_designer_project") }
    }
    /// 渲染用 HTML 片段（`<style>…</style>` + HTML）
    @Published public var chapterTitleHTMLTemplate: String = "" {
        didSet { Self.defaults.set(chapterTitleHTMLTemplate, forKey: "reader_title_designer_html") }
    }
    /// 设计画布高度，渲染时按这个比例缩放
    @Published public var chapterTitleCanvasHeight: Double = 0 {
        didSet { Self.defaults.set(chapterTitleCanvasHeight, forKey: "reader_title_designer_height") }
    }
    /// 有没有已经设计好的标题
    public var hasDesignedChapterTitle: Bool { !chapterTitleHTMLTemplate.isEmpty }

    /// 设计器要按当前配色切明暗主题
    public var isDarkAppearance: Bool {
        theme == .dark
    }

    // MARK: - 阅读背景图
    @Published public var backgroundImageEnabled: Bool = false {
        didSet { Self.defaults.set(backgroundImageEnabled, forKey: "reader_bg_image_enabled") }
    }
    /// 背景图绝对路径。用路径而不是资源名，才能用相册或文件里选的图
    @Published public var backgroundImagePath: String = "" {
        didSet { Self.defaults.set(backgroundImagePath, forKey: "reader_bg_image_path") }
    }

    // MARK: - 页眉页脚内容参数
    /// 「短标题」留几个字
    @Published public var shortTitleLength: Int = 6 {
        didSet { Self.defaults.set(shortTitleLength, forKey: "reader_short_title_length") }
    }
    /// 「自定义日期」的格式串
    @Published public var customDatePattern: String = "M月d日" {
        didSet { Self.defaults.set(customDatePattern, forKey: "reader_custom_date_pattern") }
    }
    /// 「自定义」栏文字
    @Published public var customBarText: String = "" {
        didSet { Self.defaults.set(customBarText, forKey: "reader_custom_bar_text") }
    }

    // MARK: - 页眉页脚
    @Published public var titleAlignment: ReaderTitleAlignment = .leading {
        didSet { Self.defaults.set(titleAlignment.rawValue, forKey: "reader_title_alignment") }
    }
    @Published public var headerEnabled: Bool = false {
        didSet { Self.defaults.set(headerEnabled, forKey: "reader_header_enabled") }
    }
    /// 一栏能塞几个组件就塞几个，顺序就是显示顺序；空数组等于这一栏不画。
    @Published public var headerLeft: [ReaderBarContent] = [.bookName] {
        didSet { Self.persistBar(headerLeft, key: "reader_header_left") }
    }
    @Published public var headerCenter: [ReaderBarContent] = [] {
        didSet { Self.persistBar(headerCenter, key: "reader_header_center") }
    }
    @Published public var headerRight: [ReaderBarContent] = [.progress] {
        didSet { Self.persistBar(headerRight, key: "reader_header_right") }
    }
    @Published public var footerEnabled: Bool = true {
        didSet { Self.defaults.set(footerEnabled, forKey: "reader_footer_enabled") }
    }
    @Published public var footerLeft: [ReaderBarContent] = [.chapterTitle] {
        didSet { Self.persistBar(footerLeft, key: "reader_footer_left") }
    }
    @Published public var footerCenter: [ReaderBarContent] = [] {
        didSet { Self.persistBar(footerCenter, key: "reader_footer_center") }
    }
    @Published public var footerRight: [ReaderBarContent] = [.pageInfo] {
        didSet { Self.persistBar(footerRight, key: "reader_footer_right") }
    }

    /// 一栏多个组件用逗号拼着存；老的「单个值」也在这条路径上解出来。
    private static func persistBar(_ items: [ReaderBarContent], key: String) {
        defaults.set(items.map { $0.rawValue }.joined(separator: ","), forKey: key)
    }

    private static func loadBar(_ key: String, fallback: [ReaderBarContent]) -> [ReaderBarContent] {
        guard let raw = defaults.string(forKey: key) else { return fallback }
        let parts = raw.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }
        let parsed = parts.compactMap { ReaderBarContent(rawValue: $0) }.filter { $0 != .none }
        return parsed
    }
    /// 页眉页脚和正文之间的分隔线：按用户要求默认关掉（同色背景下那条线显得多余），
    /// 想要的人可以在排版设置里打开「显示分隔线」
    @Published public var barDivider: Bool = false {
        didSet { Self.defaults.set(barDivider, forKey: "reader_bar_divider") }
    }

    /// 智能分段：有些书源把整章塞成一行，没有空行就分不出段落，
    /// 开着重排时按句末标点把它切成正常段落。已经分好段的正文不受影响
    @Published public var smartParagraphs: Bool = true {
        didSet { Self.defaults.set(smartParagraphs, forKey: "reader_smart_paragraphs") }
    }

    /// 自动分段时先合并硬换行：只对整章没有空行分隔的正文生效，
    /// 免得把已经分好段的书再搅一遍。
    @Published public var autoParagraphMerge: Bool = true {
        didSet { Self.defaults.set(autoParagraphMerge, forKey: "reader_auto_paragraph_merge") }
    }

    /// 自动分段的目标段长（字）
    @Published public var paragraphTargetLength: Int = 100 {
        didSet { Self.defaults.set(paragraphTargetLength, forKey: "reader_paragraph_target_length") }
    }

    /// 插图显示模式：0 适应宽度 / 1 原始尺寸 / 2 铺满宽度
    @Published public var imageDisplayMode: Int = 0 {
        didSet { Self.defaults.set(imageDisplayMode, forKey: "reader_image_display_mode") }
    }

    /// 插图最大宽度（占正文宽度的百分比）
    @Published public var imageMaxWidthPercent: CGFloat = 100 {
        didSet { Self.defaults.set(Double(imageMaxWidthPercent), forKey: "reader_image_max_width_percent") }
    }

    /// 漫画/PDF 自动裁掉四周白边
    @Published public var comicTrimBorders: Bool = false {
        didSet { Self.defaults.set(comicTrimBorders, forKey: "reader_comic_trim_borders") }
    }

    /// 标点禁则：行首不出现句读/收尾类标点，行尾不出现开引号、开括号。
    /// 按页翻走 CoreText 断行，连续模式走 TextKit 的 word joiner，两套都听这个开关
    @Published public var punctuationKinsoku: Bool = true {
        didSet { Self.defaults.set(punctuationKinsoku, forKey: "reader_punctuation_kinsoku") }
    }

    /// 共享布局：开着就是所有书共用一套排版；关掉后每本书各存一份。
    @Published public var sharedLayout: Bool = true {
        didSet { Self.defaults.set(sharedLayout, forKey: "reader_shared_layout") }
    }

    /// 与书无关的排版快照，用于按书存取
    public struct LayoutSnapshot: Codable, Equatable {
        public var fontSize: Double
        public var lineSpacing: Double
        public var letterSpacing: Double
        public var paragraphSpacing: Double
        public var horizontalPadding: Double
        public var verticalPadding: Double
        public var paddingTop: Double?
        public var paddingBottom: Double?
        public var paddingLeft: Double?
        public var paddingRight: Double?
        public var firstLineIndent: Double
        public var weightLevel: Int
        public var fontName: String
        public var chineseConversion: String
        public var theme: String
        public var useCustomColors: Bool
        public var customBackgroundHex: String
        public var customTextHex: String
        public var titleAlignment: String
        public var headerEnabled: Bool
        public var footerEnabled: Bool
        public var barDivider: Bool
        // 后加的键一律可选，老备份解出来是 nil 就用默认值
        public var textAlignment: String?
        public var paragraphSeparatorLines: Int?
        public var underlineEnabled: Bool?
        public var underlinePattern: String?
        public var underlineColorHex: String?
        public var chapterTitleScale: Double?
        public var chapterTitleSpacing: Double?
        public var chapterTopSpacing: Double?
        public var chapterBottomSpacing: Double?
        public var backgroundImageEnabled: Bool?
        public var backgroundImagePath: String?
        // 页脚栏内容与偏移同样要进快照，否则按书布局/备份恢复会把新设置冲掉
        public var footerOffset: Double?
        public var batteryIconStyle: Int?
        public var footerLeft: [String]?
        public var footerCenter: [String]?
        public var footerRight: [String]?
    }

    public var layoutSnapshot: LayoutSnapshot {
        LayoutSnapshot(
            fontSize: Double(fontSize),
            lineSpacing: Double(lineSpacing),
            letterSpacing: Double(letterSpacing),
            paragraphSpacing: Double(paragraphSpacing),
            horizontalPadding: Double(horizontalPadding),
            verticalPadding: Double(verticalPadding),
            paddingTop: Double(paddingTop),
            paddingBottom: Double(paddingBottom),
            paddingLeft: Double(paddingLeft),
            paddingRight: Double(paddingRight),
            firstLineIndent: Double(firstLineIndent),
            weightLevel: weightLevel,
            fontName: fontName,
            chineseConversion: chineseConversion.rawValue,
            theme: theme.rawValue,
            useCustomColors: useCustomColors,
            customBackgroundHex: customBackgroundHex,
            customTextHex: customTextHex,
            titleAlignment: titleAlignment.rawValue,
            headerEnabled: headerEnabled,
            footerEnabled: footerEnabled,
            barDivider: barDivider,
            textAlignment: textAlignment.rawValue,
            paragraphSeparatorLines: paragraphSeparatorLines,
            underlineEnabled: underlineEnabled,
            underlinePattern: underlinePattern.rawValue,
            underlineColorHex: underlineColorHex,
            chapterTitleScale: Double(chapterTitleScale),
            chapterTitleSpacing: Double(chapterTitleSpacing),
            chapterTopSpacing: Double(chapterTopSpacing),
            chapterBottomSpacing: Double(chapterBottomSpacing),
            backgroundImageEnabled: backgroundImageEnabled,
            backgroundImagePath: backgroundImagePath,
            footerOffset: Double(footerOffset),
            batteryIconStyle: batteryIconStyle,
            footerLeft: footerLeft.map { $0.rawValue },
            footerCenter: footerCenter.map { $0.rawValue },
            footerRight: footerRight.map { $0.rawValue }
        )
    }

    public func apply(_ snapshot: LayoutSnapshot) {
        fontSize = CGFloat(snapshot.fontSize)
        lineSpacing = CGFloat(snapshot.lineSpacing)
        letterSpacing = CGFloat(snapshot.letterSpacing)
        paragraphSpacing = CGFloat(snapshot.paragraphSpacing)
        horizontalPadding = CGFloat(snapshot.horizontalPadding)
        verticalPadding = CGFloat(snapshot.verticalPadding)
        paddingTop = CGFloat(snapshot.paddingTop ?? snapshot.verticalPadding)
        paddingBottom = CGFloat(snapshot.paddingBottom ?? snapshot.verticalPadding)
        paddingLeft = CGFloat(snapshot.paddingLeft ?? snapshot.horizontalPadding)
        paddingRight = CGFloat(snapshot.paddingRight ?? snapshot.horizontalPadding)
        firstLineIndent = CGFloat(snapshot.firstLineIndent)
        weightLevel = snapshot.weightLevel
        fontName = snapshot.fontName
        chineseConversion = ChineseConversion(rawValue: snapshot.chineseConversion) ?? .none
        theme = ReaderTheme(rawValue: snapshot.theme) ?? .parchment
        useCustomColors = snapshot.useCustomColors
        customBackgroundHex = snapshot.customBackgroundHex
        customTextHex = snapshot.customTextHex
        titleAlignment = ReaderTitleAlignment(rawValue: snapshot.titleAlignment) ?? .leading
        headerEnabled = snapshot.headerEnabled
        // footerLeft 等是后加的字段，老快照里全是 nil，说明它没记下当时的页脚设置，
        // 这时别再用旧 footerEnabled 把用户当前的页脚开关冲掉。
        let snapshotKnowsFooter = snapshot.footerLeft != nil || snapshot.footerCenter != nil
            || snapshot.footerRight != nil || snapshot.footerOffset != nil
        if snapshotKnowsFooter { footerEnabled = snapshot.footerEnabled }
        barDivider = snapshot.barDivider
        textAlignment = ReaderTextAlignment(rawValue: snapshot.textAlignment ?? "") ?? .justify
        paragraphSeparatorLines = snapshot.paragraphSeparatorLines ?? 0
        underlineEnabled = snapshot.underlineEnabled ?? false
        underlinePattern = ReaderUnderlinePattern(rawValue: snapshot.underlinePattern ?? "") ?? .solid
        underlineColorHex = snapshot.underlineColorHex ?? ""
        chapterTitleScale = CGFloat(snapshot.chapterTitleScale ?? 1.18)
        chapterTitleSpacing = CGFloat(snapshot.chapterTitleSpacing ?? 28)
        chapterTopSpacing = CGFloat(snapshot.chapterTopSpacing ?? 18)
        chapterBottomSpacing = CGFloat(snapshot.chapterBottomSpacing ?? 36)
        backgroundImageEnabled = snapshot.backgroundImageEnabled ?? false
        backgroundImagePath = snapshot.backgroundImagePath ?? ""
        if let v = snapshot.footerOffset { footerOffset = CGFloat(v) }
        if let v = snapshot.batteryIconStyle { batteryIconStyle = v }
        if let v = snapshot.footerLeft {
            footerLeft = v.compactMap { ReaderBarContent(rawValue: $0) }.filter { $0 != .none }
        }
        if let v = snapshot.footerCenter {
            footerCenter = v.compactMap { ReaderBarContent(rawValue: $0) }.filter { $0 != .none }
        }
        if let v = snapshot.footerRight {
            footerRight = v.compactMap { ReaderBarContent(rawValue: $0) }.filter { $0 != .none }
        }
    }

    /// 按书存排版用的稳定 key。String.hashValue 每个进程随机，跨启动永远读不回来。
    private static func layoutKey(_ bookUrl: String) -> String {
        "reader_layout_\(CryptoUtils.md5(bookUrl))"
    }

    public func saveLayout(for bookUrl: String) {
        guard !sharedLayout, !bookUrl.isEmpty else { return }
        guard let data = try? JSONEncoder().encode(layoutSnapshot) else { return }
        Self.defaults.set(data, forKey: Self.layoutKey(bookUrl))
    }

    public func loadLayout(for bookUrl: String) {
        guard !sharedLayout, !bookUrl.isEmpty else { return }
        guard let data = Self.defaults.data(forKey: Self.layoutKey(bookUrl)),
              let snapshot = try? JSONDecoder().decode(LayoutSnapshot.self, from: data) else { return }
        apply(snapshot)
    }

    /// 旧版按书 key 是进程随机哈希（纯数字），换成 md5 后永远读不回来，清掉免得越积越多。
    private static func purgeLegacyLayoutKeys() {
        let prefix = "reader_layout_"
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix(prefix) {
            let suffix = key.dropFirst(prefix.count)
            if suffix.count != 32 || !suffix.allSatisfy(\.isHexDigit) {
                defaults.removeObject(forKey: key)
            }
        }
    }

    /// 当前字体，找不到就退回默认
    public var font: ReaderFont {
        let candidate = ReaderFont.font(named: fontName)
        return candidate.isAvailable ? candidate : ReaderFont.default
    }

    // MARK: - 配色
    @Published public var theme: ReaderTheme = .parchment { didSet { Self.defaults.set(theme.rawValue, forKey: "reader_theme") } }
    @Published public var useCustomColors: Bool = false { didSet { Self.defaults.set(useCustomColors, forKey: "reader_custom_colors") } }
    @Published public var customBackgroundHex: String = "#F2ECE0" { didSet { Self.defaults.set(customBackgroundHex, forKey: "reader_bg_hex") } }
    @Published public var customTextHex: String = "#2E2721" { didSet { Self.defaults.set(customTextHex, forKey: "reader_text_hex") } }

    // MARK: - 翻页
    @Published public var pageMode: PageMode = .scroll { didSet { Self.defaults.set(pageMode.rawValue, forKey: "reader_page_mode") } }

    /// 真正用到的背景色：开了自定义就用自定义，否则用主题色。
    public var backgroundColor: Color {
        guard useCustomColors, let custom = Color(hex: customBackgroundHex) else {
            return theme.backgroundColor
        }
        return custom
    }

    public var textColor: Color {
        guard useCustomColors, let custom = Color(hex: customTextHex) else {
            return theme.textColor
        }
        return custom
    }

    /// 阅读页真正使用的纸色与墨色。显式开了「自定义颜色」就以用户选择为准，
    /// 否则跟随阅读主题；界面主题只决定阅读页以外的外观。
    public var pageBackgroundColor: Color { backgroundColor }

    public var pageTextColor: Color { textColor }

    public init() {
        let d = Self.defaults
        if let savedMode = d.string(forKey: "reader_page_mode"), let mode = PageMode(rawValue: savedMode) {
            pageMode = mode
        }
        if let savedTheme = d.string(forKey: "reader_theme"), let t = ReaderTheme(rawValue: savedTheme) {
            theme = t
        }
        if d.object(forKey: "reader_font_size") != nil { fontSize = CGFloat(d.double(forKey: "reader_font_size")) }
        if d.object(forKey: "reader_line_spacing") != nil { lineSpacing = CGFloat(d.double(forKey: "reader_line_spacing")) }
        if d.object(forKey: "reader_cached_chapters") != nil { cachedChapterCount = d.integer(forKey: "reader_cached_chapters") }
        if d.object(forKey: "reader_cached_all_chapters") != nil { cachedAllChapters = d.bool(forKey: "reader_cached_all_chapters") }
        if d.object(forKey: "reader_volume_key_paging") != nil { volumeKeyPaging = d.bool(forKey: "reader_volume_key_paging") }
        if d.object(forKey: "reader_volume_key_reversed") != nil { volumeKeyReversed = d.bool(forKey: "reader_volume_key_reversed") }
        if d.object(forKey: "reader_letter_spacing") != nil { letterSpacing = CGFloat(d.double(forKey: "reader_letter_spacing")) }
        if d.object(forKey: "reader_paragraph_spacing") != nil { paragraphSpacing = CGFloat(d.double(forKey: "reader_paragraph_spacing")) }
        if d.object(forKey: "reader_justify_last_page") != nil { justifyLastPage = d.bool(forKey: "reader_justify_last_page") }
        if d.object(forKey: "reader_panel_opacity") != nil { panelOpacity = d.double(forKey: "reader_panel_opacity") }
        if d.object(forKey: "reader_horizontal_padding") != nil { horizontalPadding = CGFloat(d.double(forKey: "reader_horizontal_padding")) }
        if d.object(forKey: "reader_first_line_indent") != nil { firstLineIndent = CGFloat(d.double(forKey: "reader_first_line_indent")) }
        if d.object(forKey: "reader_bold_text") != nil { boldText = d.bool(forKey: "reader_bold_text") }
        if let name = d.string(forKey: "reader_font_name") { fontName = name }
        if d.object(forKey: "reader_weight_level") != nil { weightLevel = d.integer(forKey: "reader_weight_level") }
        if let v = d.string(forKey: "reader_chinese_conversion"), let c = ChineseConversion(rawValue: v) {
            chineseConversion = c
        }
        if d.object(forKey: "reader_vertical_padding") != nil { verticalPadding = CGFloat(d.double(forKey: "reader_vertical_padding")) }
        // 老版本只有上下/左右两个边距：没有新键就沿用旧值，之后互不影响
        let legacyVertical = CGFloat(d.object(forKey: "reader_vertical_padding") != nil ? d.double(forKey: "reader_vertical_padding") : Double(verticalPadding))
        let legacyHorizontal = CGFloat(d.object(forKey: "reader_horizontal_padding") != nil ? d.double(forKey: "reader_horizontal_padding") : Double(horizontalPadding))
        paddingTop = d.object(forKey: "reader_padding_top") != nil ? CGFloat(d.double(forKey: "reader_padding_top")) : legacyVertical
        paddingBottom = d.object(forKey: "reader_padding_bottom") != nil ? CGFloat(d.double(forKey: "reader_padding_bottom")) : legacyVertical
        paddingLeft = d.object(forKey: "reader_padding_left") != nil ? CGFloat(d.double(forKey: "reader_padding_left")) : legacyHorizontal
        paddingRight = d.object(forKey: "reader_padding_right") != nil ? CGFloat(d.double(forKey: "reader_padding_right")) : legacyHorizontal
        if d.object(forKey: "reader_header_offset") != nil { headerOffset = CGFloat(d.double(forKey: "reader_header_offset")) }
        // 老配置里可能存着超出滑块范围的数（滑块 range 一变就出这种脏值），
        // SwiftUI 的 Slider 拿到范围外的值会 trap，统一夹一次
        headerOffset = min(max(0, headerOffset), 160)
        footerOffset = min(max(0, footerOffset), 160)
        shortTitleLength = min(max(1, shortTitleLength), 20)
        paddingTop = min(max(0, paddingTop), 200)
        paddingBottom = min(max(0, paddingBottom), 200)
        paddingLeft = min(max(0, paddingLeft), 200)
        paddingRight = min(max(0, paddingRight), 200)
        paragraphSpacing = min(max(0, paragraphSpacing), 30)
        if d.object(forKey: "review_font_scale") != nil { reviewFontScale = CGFloat(d.double(forKey: "review_font_scale")) }
        if d.object(forKey: "review_inset") != nil { reviewInset = CGFloat(d.double(forKey: "review_inset")) }
        if d.object(forKey: "review_card_opacity") != nil { reviewCardOpacity = CGFloat(d.double(forKey: "review_card_opacity")) }
        if d.object(forKey: "review_card_style") != nil { reviewCardStyle = d.integer(forKey: "review_card_style") }
        if d.object(forKey: "review_alignment") != nil { reviewAlignment = d.integer(forKey: "review_alignment") }
        if d.object(forKey: "review_text_color_mode") != nil { reviewTextColorMode = d.integer(forKey: "review_text_color_mode") }
        if d.object(forKey: "review_text_drop") != nil { reviewTextDrop = CGFloat(d.double(forKey: "review_text_drop")) }
        reviewFontScale = min(max(0.65, reviewFontScale), 1.15)
        reviewInset = min(max(6, reviewInset), 28)
        reviewCardOpacity = min(max(0.2, reviewCardOpacity), 1)
        reviewCardStyle = min(max(0, reviewCardStyle), 2)
        reviewAlignment = min(max(0, reviewAlignment), 1)
        reviewTextColorMode = min(max(0, reviewTextColorMode), 2)
        reviewTextDrop = min(max(-2, reviewTextDrop), 6)
        lineSpacing = min(max(0, lineSpacing), 40)
        letterSpacing = min(max(0, letterSpacing), 4)
        firstLineIndent = min(max(0, firstLineIndent), 4)
        fontSize = min(max(12, fontSize), 32)
        if d.object(forKey: "reader_footer_offset") != nil { footerOffset = CGFloat(d.double(forKey: "reader_footer_offset")) }
        if d.object(forKey: "reader_brightness") != nil { brightness = d.double(forKey: "reader_brightness") }
        if d.object(forKey: "reader_auto_night") != nil { autoNight = d.bool(forKey: "reader_auto_night") }
        if let v = d.string(forKey: "reader_title_alignment"), let t = ReaderTitleAlignment(rawValue: v) { titleAlignment = t }
        if d.object(forKey: "reader_header_enabled") != nil { headerEnabled = d.bool(forKey: "reader_header_enabled") }
        headerLeft = Self.loadBar("reader_header_left", fallback: headerLeft)
        headerCenter = Self.loadBar("reader_header_center", fallback: headerCenter)
        headerRight = Self.loadBar("reader_header_right", fallback: headerRight)
        if d.object(forKey: "reader_footer_enabled") != nil { footerEnabled = d.bool(forKey: "reader_footer_enabled") }
        footerLeft = Self.loadBar("reader_footer_left", fallback: footerLeft)
        footerCenter = Self.loadBar("reader_footer_center", fallback: footerCenter)
        footerRight = Self.loadBar("reader_footer_right", fallback: footerRight)
        if d.object(forKey: "reader_bar_divider") != nil { barDivider = d.bool(forKey: "reader_bar_divider") }
        if d.object(forKey: "reader_battery_icon_style") != nil {
            batteryIconStyle = min(max(0, d.integer(forKey: "reader_battery_icon_style")), ReaderBatteryIconStyle.allCases.count - 1)
        }
        if d.object(forKey: "reader_smart_paragraphs") != nil { smartParagraphs = d.bool(forKey: "reader_smart_paragraphs") }
        if d.object(forKey: "reader_auto_paragraph_merge") != nil { autoParagraphMerge = d.bool(forKey: "reader_auto_paragraph_merge") }
        if d.object(forKey: "reader_paragraph_target_length") != nil {
            paragraphTargetLength = min(max(40, d.integer(forKey: "reader_paragraph_target_length")), 200)
        }
        if d.object(forKey: "reader_image_display_mode") != nil { imageDisplayMode = d.integer(forKey: "reader_image_display_mode") }
        if d.object(forKey: "reader_image_max_width_percent") != nil {
            imageMaxWidthPercent = CGFloat(min(max(30, d.double(forKey: "reader_image_max_width_percent")), 100))
        }
        if d.object(forKey: "reader_comic_trim_borders") != nil { comicTrimBorders = d.bool(forKey: "reader_comic_trim_borders") }
        if d.object(forKey: "reader_punctuation_kinsoku") != nil { punctuationKinsoku = d.bool(forKey: "reader_punctuation_kinsoku") }
        if d.object(forKey: "reader_shared_layout") != nil { sharedLayout = d.bool(forKey: "reader_shared_layout") }
        if d.object(forKey: "reader_custom_colors") != nil { useCustomColors = d.bool(forKey: "reader_custom_colors") }
        if let hex = d.string(forKey: "reader_bg_hex") { customBackgroundHex = hex }
        if let hex = d.string(forKey: "reader_text_hex") { customTextHex = hex }
        if let v = d.string(forKey: "reader_text_alignment"), let a = ReaderTextAlignment(rawValue: v) {
            textAlignment = a
        }
        if d.object(forKey: "reader_paragraph_separator_lines") != nil {
            paragraphSeparatorLines = d.integer(forKey: "reader_paragraph_separator_lines")
        }
        if let hex = d.string(forKey: "reader_paragraph_separator_hex") { paragraphSeparatorColorHex = hex }
        if d.object(forKey: "reader_underline_enabled") != nil { underlineEnabled = d.bool(forKey: "reader_underline_enabled") }
        if let v = d.string(forKey: "reader_underline_pattern"), let p = ReaderUnderlinePattern(rawValue: v) {
            underlinePattern = p
        }
        if let hex = d.string(forKey: "reader_underline_hex") { underlineColorHex = hex }
        if d.object(forKey: "reader_chapter_title_scale") != nil {
            chapterTitleScale = CGFloat(d.double(forKey: "reader_chapter_title_scale"))
        }
        if d.object(forKey: "reader_chapter_title_spacing") != nil {
            chapterTitleSpacing = CGFloat(d.double(forKey: "reader_chapter_title_spacing"))
        }
        if d.object(forKey: "reader_chapter_top_spacing") != nil {
            chapterTopSpacing = CGFloat(d.double(forKey: "reader_chapter_top_spacing"))
        }
        if d.object(forKey: "reader_chapter_bottom_spacing") != nil {
            chapterBottomSpacing = CGFloat(d.double(forKey: "reader_chapter_bottom_spacing"))
        }
        if d.object(forKey: "reader_bg_image_enabled") != nil { backgroundImageEnabled = d.bool(forKey: "reader_bg_image_enabled") }
        if let p = d.string(forKey: "reader_bg_image_path") { backgroundImagePath = p }
        if d.object(forKey: "reader_short_title_length") != nil {
            shortTitleLength = d.integer(forKey: "reader_short_title_length")
        }
        if let p = d.string(forKey: "reader_custom_date_pattern") { customDatePattern = p }
        if let t = d.string(forKey: "reader_custom_bar_text") { customBarText = t }
        if let p = d.string(forKey: "reader_title_designer_project") { chapterTitleProjectJSON = p }
        if let h = d.string(forKey: "reader_title_designer_html") { chapterTitleHTMLTemplate = h }
        if d.object(forKey: "reader_title_designer_height") != nil {
            chapterTitleCanvasHeight = d.double(forKey: "reader_title_designer_height")
        }

        AppLog.write("[阅读配置] 载入 字号=\(fontSize) 行距=\(lineSpacing) 亮度=\(brightness) 面板=\(panelOpacity) 标题=\(chapterTitleScale) 距顶=\(headerOffset) 距底=\(footerOffset) 主题=\(theme.rawValue) 模式=\(pageMode.rawValue)")
        // 所有滑块值统一夹回界面实际范围。旧版本存过越界值时，
        // SwiftUI Slider 一渲染就会 trap，点「界面」即闪退。
        headerOffset = min(max(0, headerOffset), 160)
        footerOffset = min(max(0, footerOffset), 120)
        brightness = min(max(0.2, brightness), 1.0)
        panelOpacity = min(max(0.25, panelOpacity), 1.0)
        chapterTitleScale = min(max(1.0, chapterTitleScale), 1.8)
        chapterTitleSpacing = min(max(0, chapterTitleSpacing), 48)
        chapterTopSpacing = min(max(0, chapterTopSpacing), 48)
        chapterBottomSpacing = min(max(0, chapterBottomSpacing), 72)
        shortTitleLength = min(max(2, shortTitleLength), 12)
        Self.purgeLegacyLayoutKeys()
    }

    private func persist(_ value: CGFloat, _ key: String) {
        Self.defaults.set(Double(value), forKey: key)
    }
}

/// 预设配色对（背景 + 文字），对应安卓那排色块
public enum ReaderPresetColor: String, CaseIterable, Identifiable {
    case paper = "米黄"
    case warm = "暖棕"
    case olive = "豆绿"
    case lilac = "浅紫"
    case night = "暗夜"
    case plain = "素白"

    public var id: String { rawValue }

    public var backgroundHex: String {
        switch self {
        case .paper: return "#F2E6CE"
        case .warm: return "#E8D6B8"
        case .olive: return "#BBC895"
        case .lilac: return "#E8D8F0"
        case .night: return "#12202E"
        case .plain: return "#F7F6F3"
        }
    }

    public var textHex: String {
        switch self {
        case .paper: return "#4A3F2F"
        case .warm: return "#5A4326"
        case .olive: return "#394321"
        case .lilac: return "#4A3560"
        case .night: return "#D6DEE6"
        case .plain: return "#23282D"
        }
    }
}

// MARK: - 页眉页脚取值

/// 页眉页脚格式化需要的全部输入。
/// 滚动阅读和仿真翻页两条路径共用同一套取值，免得同一栏在两处显示不一样。
public struct ReaderBarContext {
    public var bookName: String = ""
    public var chapterTitle: String = ""
    public var chapterIndex: Int = 0
    public var chapterCount: Int = 0
    public var pageIndex: Int = 0
    public var pageCount: Int = 0
    public var isPaged: Bool = false
    /// 全书进度 0...1
    public var bookProgress: Double = 0
    /// 本次阅读会话起点，没有就不显示时长
    public var sessionStart: Date?
    public var shortTitleLength: Int = 6
    public var customDatePattern: String = "M月d日"
    public var customBarText: String = ""
    /// 字数字符口径（不含空白）；0 表示还不知道，显示为空
    public var chapterCharCount: Int = 0
    public var pageCharCount: Int = 0
    public var bookCharCount: Int = 0

    public init() {}
}

public enum ReaderBarBattery {
    /// 设备电量 0...1，拿不到返回 nil（模拟器固定返回 -1）
    public static func level() -> Double? {
        #if canImport(UIKit)
        let device = UIDevice.current
        if !device.isBatteryMonitoringEnabled { device.isBatteryMonitoringEnabled = true }
        let level = device.batteryLevel
        return level < 0 ? nil : Double(level)
        #else
        return nil
        #endif
    }

    /// 是否正在充电，取不到监测状态时当作没充电
    public static var isCharging: Bool {
        #if canImport(UIKit)
        let device = UIDevice.current
        if !device.isBatteryMonitoringEnabled { device.isBatteryMonitoringEnabled = true }
        return device.batteryState == .charging
        #else
        return false
        #endif
    }

    /// 页脚文字用；拿不到电量时给占位符，别让整栏空掉
    public static var percentText: String {
        guard let level = level() else { return "--" }
        return "\(Int((level * 100).rounded()))%"
    }
}

/// 页眉页脚电量图标可选的几种自绘样式。
public enum ReaderBatteryIconStyle: Int, CaseIterable, Identifiable {
    case classic = 0
    case rounded = 1
    case segmented = 2
    case vertical = 3

    public var id: Int { rawValue }

    public var title: String {
        switch self {
        case .classic: return "细线"
        case .rounded: return "圆润"
        case .segmented: return "分段"
        case .vertical: return "竖立"
        }
    }
}

/// 页眉页脚的电量图形：外壳 + 正极凸点 + 按电量填充。
/// 系统 `battery.25` 这类符号在小字号下笔画太细，和本应用自绘的描边风格不搭。
struct ReaderBatteryGlyph: View {
    let level: Double?
    var charging: Bool = false
    var tint: Color
    var style: ReaderBatteryIconStyle = .classic

    private var clamped: Double { min(1, max(0, level ?? 0)) }

    private var fillColor: Color {
        guard let level else { return tint.opacity(0.35) }
        if charging { return .green }
        if level <= 0.2 { return .red }
        if level <= 0.35 { return .orange }
        return tint
    }

    var body: some View {
        Group {
            switch style {
            case .classic: classicBody
            case .rounded: roundedBody
            case .segmented: segmentedBody
            case .vertical: verticalBody
            }
        }
        .accessibilityLabel(level.map { "电量 \(Int(($0 * 100).rounded()))%" } ?? "电量未知")
    }

    /// 细线：17×9 薄描边，填充条按比例伸长，接近系统电量符号的比例
    private var classicBody: some View {
        HStack(spacing: 1.5) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .strokeBorder(tint.opacity(level == nil ? 0.5 : 0.75), lineWidth: 1)
                if charging {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 6.5, weight: .bold))
                        .foregroundColor(fillColor)
                        .frame(maxWidth: .infinity)
                } else if level != nil {
                    RoundedRectangle(cornerRadius: 1, style: .continuous)
                        .fill(fillColor)
                        .frame(width: max(1.5, 13.5 * CGFloat(clamped)), height: 5.5)
                        .offset(x: 1.75)
                } else {
                    RoundedRectangle(cornerRadius: 1, style: .continuous)
                        .fill(tint.opacity(0.3))
                        .frame(width: 6, height: 1.5)
                        .offset(x: 1.75)
                }
            }
            .frame(width: 17, height: 9)
            RoundedRectangle(cornerRadius: 0.6, style: .continuous)
                .fill(tint.opacity(level == nil ? 0.5 : 0.75))
                .frame(width: 1.5, height: 3.5)
        }
    }

    /// 圆润：18×10 厚一点的圆角外壳，填充条贴着内边
    private var roundedBody: some View {
        HStack(spacing: 1.4) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2.6, style: .continuous)
                    .strokeBorder(tint.opacity(level == nil ? 0.45 : 0.8), lineWidth: 1)
                if charging {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 7.5, weight: .bold))
                        .foregroundColor(fillColor)
                        .frame(maxWidth: .infinity)
                } else if let level {
                    GeometryReader { geo in
                        RoundedRectangle(cornerRadius: 1.4, style: .continuous)
                            .fill(fillColor)
                            .frame(width: max(2, (geo.size.width - 3) * CGFloat(min(1, max(0, level)))))
                            .padding(.vertical, 1.5)
                            .padding(.leading, 1.5)
                    }
                } else {
                    RoundedRectangle(cornerRadius: 1, style: .continuous)
                        .fill(tint.opacity(0.3))
                        .frame(width: 7, height: 1.5)
                        .padding(.leading, 3)
                }
            }
            .frame(width: 18, height: 10)
            RoundedRectangle(cornerRadius: 0.7, style: .continuous)
                .fill(tint.opacity(level == nil ? 0.45 : 0.8))
                .frame(width: 1.6, height: 4)
        }
    }

    /// 分段：外壳里分四格，按电量点亮，像老式电量格子
    private var segmentedBody: some View {
        HStack(spacing: 1.4) {
            ZStack {
                RoundedRectangle(cornerRadius: 2.2, style: .continuous)
                    .strokeBorder(tint.opacity(level == nil ? 0.45 : 0.8), lineWidth: 1)
                if charging {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 7.5, weight: .bold))
                        .foregroundColor(fillColor)
                } else if level != nil {
                    HStack(spacing: 1) {
                        ForEach(0..<4, id: \.self) { index in
                            RoundedRectangle(cornerRadius: 0.8, style: .continuous)
                                .fill(index < litSegments ? fillColor : tint.opacity(0.14))
                                .frame(width: 2.7, height: 5.6)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 1.7)
                } else {
                    RoundedRectangle(cornerRadius: 1, style: .continuous)
                        .fill(tint.opacity(0.3))
                        .frame(width: 7, height: 1.5)
                }
            }
            .frame(width: 18, height: 10)
            RoundedRectangle(cornerRadius: 0.7, style: .continuous)
                .fill(tint.opacity(level == nil ? 0.45 : 0.8))
                .frame(width: 1.6, height: 4)
        }
    }

    private var litSegments: Int {
        min(4, Int((clamped * 4).rounded(.up)))
    }

    /// 竖立：正极朝上的立式电池，填充从底部往上涨
    private var verticalBody: some View {
        VStack(spacing: 1) {
            RoundedRectangle(cornerRadius: 0.5, style: .continuous)
                .fill(tint.opacity(level == nil ? 0.45 : 0.8))
                .frame(width: 3.6, height: 1.3)
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .strokeBorder(tint.opacity(level == nil ? 0.5 : 0.8), lineWidth: 1)
                if charging {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 6.5, weight: .bold))
                        .foregroundColor(fillColor)
                } else if level != nil {
                    RoundedRectangle(cornerRadius: 1, style: .continuous)
                        .fill(fillColor)
                        .frame(width: 4.6, height: max(1.5, 9.4 * CGFloat(clamped)))
                        .padding(.bottom, 1.5)
                } else {
                    RoundedRectangle(cornerRadius: 1, style: .continuous)
                        .fill(tint.opacity(0.3))
                        .frame(width: 4.6, height: 1.5)
                        .padding(.bottom, 4)
                }
            }
            .frame(width: 7.6, height: 13)
        }
    }
}

/// `DateFormatter` 建一次要几百微秒，而页眉页脚每帧都会问一次时间。
/// 按格式串缓存住，不然翻页时每帧都在建格式化器。
private final class ReaderBarClock {
    static let shared = ReaderBarClock()
    private var cache: [String: DateFormatter] = [:]
    private let lock = NSLock()

    func string(for pattern: String) -> String {
        lock.lock()
        let formatter: DateFormatter
        if let cached = cache[pattern] {
            formatter = cached
        } else {
            let made = DateFormatter()
            made.locale = Locale(identifier: "zh_CN")
            made.dateFormat = pattern
            cache[pattern] = made
            formatter = made
        }
        lock.unlock()
        return formatter.string(from: Date())
    }
}

private func readerBarClock(_ pattern: String) -> String {
    ReaderBarClock.shared.string(for: pattern)
}

/// 把一栏显示项格式化成文字。图形项（电量图标、进度条）返回空串，由视图层单独画。
public func readerBarText(_ content: ReaderBarContent, _ ctx: ReaderBarContext) -> String {
    switch content {
    case .none, .bookPercentBar, .batteryIcon, .batteryBar:
        return ""
    case .bookName:
        return ctx.bookName
    case .chapterTitle:
        return ctx.chapterTitle
    case .shortChapterTitle:
        guard !ctx.chapterTitle.isEmpty else { return "" }
        let limit = max(2, ctx.shortTitleLength)
        return ctx.chapterTitle.count <= limit ? ctx.chapterTitle : String(ctx.chapterTitle.prefix(limit)) + "…"
    case .progress:
        guard ctx.chapterCount > 0 else { return "" }
        return String(format: "%.1f%%", Double(ctx.chapterIndex + 1) / Double(ctx.chapterCount) * 100)
    case .pageInfo, .pagePercent:
        if ctx.isPaged, ctx.pageCount > 0 { return "\(ctx.pageIndex + 1)/\(ctx.pageCount)" }
        guard ctx.chapterCount > 0 else { return "" }
        return "\(ctx.chapterIndex + 1)/\(ctx.chapterCount)"
    case .pageNumberLabel:
        guard ctx.isPaged, ctx.pageCount > 0 else { return "" }
        return "第 \(ctx.pageIndex + 1) 页"
    case .bookPercent:
        return ctx.bookProgress <= 0 ? "" : String(format: "%.1f%%", ctx.bookProgress * 100)
    case .time:
        return readerBarClock("HH:mm")
    case .clockWithSeconds:
        return readerBarClock("HH:mm:ss")
    case .date:
        return readerBarClock("yyyy-MM-dd")
    case .weekday:
        return readerBarClock("EEEE")
    case .userDate:
        return readerBarClock(ctx.customDatePattern)
    case .batteryLevel, .batteryGlyphWithPercent:
        return ReaderBarBattery.percentText
    case .chapterCount:
        return ctx.chapterCount > 0 ? "共 \(ctx.chapterCount) 章" : ""
    case .chaptersShort:
        return ctx.chapterCount > 0 ? "\(ctx.chapterCount)章" : ""
    case .chapterWordCount:
        return ctx.chapterCharCount > 0 ? "\(ctx.chapterCharCount) 字" : ""
    case .pageWordCount:
        return ctx.pageCharCount > 0 ? "\(ctx.pageCharCount) 字" : ""
    case .bookWordCount:
        return ctx.bookCharCount > 0 ? "\(ctx.bookCharCount) 字" : ""
    case .elapsedReadingTime:
        guard let start = ctx.sessionStart else { return "" }
        return barDurationText(Date().timeIntervalSince(start))
    case .remainingReadingTime:
        guard let start = ctx.sessionStart else { return "" }
        let elapsed = Date().timeIntervalSince(start)
        // 样本太少不外推，免得刚打开就报一个离谱的数字
        guard ctx.bookProgress > 0.02, elapsed > 60 else { return "" }
        let remaining = elapsed / ctx.bookProgress - elapsed
        guard remaining > 0, remaining < 24 * 3600 else { return "" }
        return "约剩 " + barDurationText(remaining)
    case .userText:
        return ctx.customBarText
    }
}

private func barDurationText(_ seconds: TimeInterval) -> String {
    let minutes = Int(seconds / 60)
    if minutes <= 0 { return "刚刚" }
    if minutes < 60 { return "\(minutes) 分" }
    return "\(minutes / 60) 时 \(minutes % 60) 分"
}

public extension Color {
    /// 支持 #RRGGBB / RRGGBB / #RGB
    init?(hex: String) {
        var value = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("#") { value.removeFirst() }
        if value.count == 3 {
            value = value.map { "\($0)\($0)" }.joined()
        }
        guard value.count == 6, let number = UInt32(value, radix: 16) else { return nil }
        self.init(
            red: Double((number & 0xFF0000) >> 16) / 255.0,
            green: Double((number & 0x00FF00) >> 8) / 255.0,
            blue: Double(number & 0x0000FF) / 255.0
        )
    }

    /// 转回 #RRGGBB，用于把取色器的结果存进 UserDefaults
    var hexString: String? {
        #if os(iOS)
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard ui.getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
        #else
        guard let ns = NSColor(self).usingColorSpace(.deviceRGB) else { return nil }
        let r = ns.redComponent, g = ns.greenComponent, b = ns.blueComponent
        #endif
        return String(
            format: "#%02X%02X%02X",
            Int((r * 255).rounded()),
            Int((g * 255).rounded()),
            Int((b * 255).rounded())
        )
    }
}

/// 替换净化规则：正文入库前按顺序跑一遍，全局规则 + 本书规则都会生效
public struct ReplaceRule: Codable, Identifiable, Equatable {
    public var id: UUID
    public var name: String
    public var pattern: String
    public var replacement: String
    /// 关掉就按纯文本替换，不把 pattern 当正则
    public var isRegex: Bool
    public var enabled: Bool
    /// nil = 全局；填 bookUrl = 只对那本书
    public var bookUrl: String?

    public init(
        id: UUID = UUID(),
        name: String = "",
        pattern: String = "",
        replacement: String = "",
        isRegex: Bool = true,
        enabled: Bool = true,
        bookUrl: String? = nil
    ) {
        self.id = id
        self.name = name
        self.pattern = pattern
        self.replacement = replacement
        self.isRegex = isRegex
        self.enabled = enabled
        self.bookUrl = bookUrl
    }

    public var isGlobal: Bool { bookUrl == nil }

    /// 只跑这一条：编辑页试跑和批量净化都走它
    public func apply(to text: String) -> String {
        guard enabled, !pattern.isEmpty else { return text }
        // 安卓的 @js: 替换要由 JS 引擎执行，当模板套用只会把脚本源码写进正文
        guard !replacement.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("@js:") else { return text }
        if isRegex {
            guard let regex = try? NSRegularExpression(pattern: pattern) else { return text }
            let range = NSRange(location: 0, length: (text as NSString).length)
            return regex.stringByReplacingMatches(in: text, options: [], range: range, withTemplate: replacement)
        }
        return text.replacingOccurrences(of: pattern, with: replacement)
    }
}

public final class ReplaceRuleStore: ObservableObject {
    public static let shared = ReplaceRuleStore()

    @Published public var rules: [ReplaceRule] {
        didSet { save() }
    }

    private let key = "reader_replace_rules_v1"
    private let migrationKey = "reader_replace_rules_migrated_v1"
    private let builtinMigrationKey = "reader_replace_rules_builtin_v1"

    /// 首次启动写入的「基础净化」规则，之后跟普通规则一样可编辑、可关闭、可删除
    private static let builtinRules: [ReplaceRule] = [
        ReplaceRule(
            name: "基础净化 · 去掉行首行尾空白",
            pattern: "(?m)^[\\t \u{00A0}\u{3000}]+|[\\t \u{00A0}\u{3000}]+$",
            replacement: ""
        ),
        ReplaceRule(
            name: "基础净化 · 合并连续空行",
            pattern: "(?:\\r?\\n){3,}",
            replacement: "\n\n"
        ),
        ReplaceRule(
            name: "基础净化 · 去掉不可见字符",
            pattern: "[\u{200B}-\u{200F}\u{FEFF}]",
            replacement: ""
        ),
        ReplaceRule(
            name: "基础净化 · 去掉网址",
            pattern: "(?i)(?:https?://|www\\.)[\\w\\-._~:/?#\\[\\]@!$&'()*+,;=%]+",
            replacement: ""
        ),
        ReplaceRule(
            name: "基础净化 · 去掉广告行",
            pattern: "(?m)^[^\\n]*(?:求月票|求推荐票|求收藏|求订阅|投推荐票|本站域名|最新网址|首发地址|无弹窗|手机用户请|正在手打中|请稍等片刻|本章未完|点击下一页|加入书签)[^\\n]*\\n?",
            replacement: ""
        ),
        ReplaceRule(
            name: "基础净化 · 去掉分隔线",
            pattern: "(?m)^[\\t ]*[*＊=_＝—－-]{3,}[\\t ]*\\n?",
            replacement: ""
        ),
        ReplaceRule(
            name: "基础净化 · 合并重复标点",
            pattern: "([。！？!?])\\1{2,}",
            replacement: "$1"
        )
    ]

    private init() {
        var list: [ReplaceRule] = []
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([ReplaceRule].self, from: data) {
            list = decoded
        }
        // 旧版「替换净化」的规则存在 TextPurifier 里，第一次启动并过来，之后只留一份
        if !UserDefaults.standard.bool(forKey: migrationKey) {
            for legacy in TextPurifier.shared.rules {
                let exists = list.contains {
                    $0.pattern == legacy.pattern
                        && $0.replacement == legacy.replacement
                        && $0.isRegex == legacy.isRegex
                }
                if !exists {
                    list.append(ReplaceRule(
                        name: legacy.name,
                        pattern: legacy.pattern,
                        replacement: legacy.replacement,
                        isRegex: legacy.isRegex,
                        enabled: legacy.enabled,
                        bookUrl: nil
                    ))
                }
            }
            UserDefaults.standard.set(true, forKey: migrationKey)
        }
        // 基础净化只播种一次：用户删掉/改掉的不会被重新塞回来
        if !UserDefaults.standard.bool(forKey: builtinMigrationKey) {
            for builtin in Self.builtinRules {
                let exists = list.contains {
                    $0.name == builtin.name && $0.pattern == builtin.pattern
                }
                if !exists { list.append(builtin) }
            }
            UserDefaults.standard.set(true, forKey: builtinMigrationKey)
        }
        // 早期版本把安卓的 @js: 规则原样存了下来，启用后正文会被脚本源码灌爆，先停用
        for index in list.indices where list[index].enabled
            && list[index].replacement.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("@js:") {
            list[index].enabled = false
        }
        rules = list
        // 初始化里的赋值不触发 didSet，停用结果要自己落盘
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(rules) {
            UserDefaults.standard.set(data, forKey: key)
        }
        pushGlobalRulesToPurifier()
    }

    /// 章节抓取在 Core 层，只能看到同步过去的全局规则；本书规则由阅读界面套用。
    private func pushGlobalRulesToPurifier() {
        TextPurifier.shared.rules = rules.filter(\.isGlobal).map {
            ReplacementRule(
                name: $0.name,
                pattern: $0.pattern,
                replacement: $0.replacement,
                isRegex: $0.isRegex,
                enabled: $0.enabled
            )
        }
    }

    public func globalRules() -> [ReplaceRule] {
        rules.filter { $0.isGlobal }
    }

    public func rules(for bookUrl: String?) -> [ReplaceRule] {
        rules.filter { $0.isGlobal || ($0.bookUrl != nil && $0.bookUrl == bookUrl) }
    }

    /// 对正文跑一遍净化，正则出错时跳过本条规则。
    public func apply(to text: String, bookUrl: String?) -> String {
        rules(for: bookUrl).reduce(text) { $1.apply(to: $0) }
    }
}

extension ReaderConfig {
    /// 一键把「排版」相关的值恢复默认（字体、主题、亮度不动，那些是个人偏好）
    public func resetLayoutToDefaults() {
        fontSize = 18
        lineSpacing = 8
        letterSpacing = 0
        paragraphSpacing = 12
        firstLineIndent = 2
        paddingTop = 24
        paddingBottom = 24
        paddingLeft = 16
        paddingRight = 16
        headerOffset = 0
        footerOffset = 0
        shortTitleLength = 6
        justifyLastPage = true
        barDivider = false
        smartParagraphs = true
        autoParagraphMerge = true
        paragraphTargetLength = 100
        imageDisplayMode = 0
        imageMaxWidthPercent = 100
        comicTrimBorders = false
        punctuationKinsoku = true
        titleAlignment = .center
        headerLeft = [.bookName]
        headerCenter = []
        headerRight = [.progress]
        footerLeft = [.chapterTitle]
        footerCenter = []
        footerRight = [.pageInfo]
    }

    /// 现成的排版风格，一键套用字号、行距、段距、缩进和左右边距
    public enum LayoutPreset: String, CaseIterable, Identifiable {
        case publication = "出版物"
        case webNovel = "网文"
        case compact = "紧凑"
        case large = "大字"
        public var id: String { rawValue }
    }

    public func applyLayoutPreset(_ preset: LayoutPreset) {
        switch preset {
        case .publication:
            applyLayout(fontSize: 18, lineHeight: 1.8, paragraphSpacing: 8, indent: 2, sidePadding: 20)
        case .webNovel:
            applyLayout(fontSize: 18, lineHeight: 1.65, paragraphSpacing: 12, indent: 2, sidePadding: 16)
        case .compact:
            applyLayout(fontSize: 16, lineHeight: 1.5, paragraphSpacing: 8, indent: 2, sidePadding: 14)
        case .large:
            applyLayout(fontSize: 22, lineHeight: 1.8, paragraphSpacing: 16, indent: 2, sidePadding: 16)
        }
    }

    /// 段距按 18 号字基准换算，换成别的字号时视觉比例保持不变
    private func applyLayout(fontSize size: CGFloat, lineHeight: CGFloat, paragraphSpacing spacing: CGFloat, indent: CGFloat, sidePadding: CGFloat) {
        fontSize = size
        setLineHeightMultiple(lineHeight)
        paragraphSpacing = min(max(spacing * size / 18, 0), 30)
        firstLineIndent = indent
        paddingLeft = sidePadding
        paddingRight = sidePadding
    }
}
