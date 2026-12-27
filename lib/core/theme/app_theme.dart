import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 应用配色与视觉规范
///
/// Primary:    #2E7F76  主色（深青瓷玉 / Deep Jade）
/// Accent:     由主色派生的青绿高光
/// Surface:    中性灰白 / 深墨黑（用 neutral 变体消除色偏）
/// Error:      #D44A3F  错误色（暖红）
///
/// 设计取向：中性基底 + 单点青绿强调色，卡片走「细边框 + 大圆角 + 无阴影」，
/// 减少视觉噪音，让封面图和文字成为主角。
abstract final class AppTheme {
  AppTheme._();

  /// 主色种子 — 深青瓷玉
  static const Color seedColor = Color(0xFF2E7F76);

  /// 圆角规范
  static const double radiusCard = 16;
  static const double radiusControl = 14;
  static const double radiusSheet = 24;

  static ThemeData light() => fromColorScheme(_lightScheme());

  static ThemeData dark() => fromColorScheme(_darkScheme());

  static ColorScheme _lightScheme() {
    return ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
      dynamicSchemeVariant: DynamicSchemeVariant.neutral,
    ).copyWith(
      primary: const Color(0xFF1E746C),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFD3EEE9),
      onPrimaryContainer: const Color(0xFF06322D),
      surface: const Color(0xFFF6F7F7),
      onSurface: const Color(0xFF15191A),
      onSurfaceVariant: const Color(0xFF565F5E),
      outline: const Color(0xFF8A9493),
      outlineVariant: const Color(0xFFDDE3E2),
      error: const Color(0xFFD44A3F),
    );
  }

  static ColorScheme _darkScheme() {
    return ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
      dynamicSchemeVariant: DynamicSchemeVariant.neutral,
    ).copyWith(
      primary: const Color(0xFF7FD3C6),
      onPrimary: const Color(0xFF00352F),
      primaryContainer: const Color(0xFF154B45),
      onPrimaryContainer: const Color(0xFFAEEFE6),
      surface: const Color(0xFF0E1213),
      onSurface: const Color(0xFFE7EBEA),
      onSurfaceVariant: const Color(0xFFA6B0AF),
      outline: const Color(0xFF6C7675),
      outlineVariant: const Color(0xFF2B3333),
      error: const Color(0xFFFFB4AB),
    );
  }

  static ThemeData fromColorScheme(ColorScheme colorScheme) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final base = ThemeData(colorScheme: colorScheme, useMaterial3: true);
    final text = _textTheme(base.textTheme, colorScheme);
    final hairline = colorScheme.outlineVariant.withValues(alpha: isDark ? 0.9 : 0.85);

    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusCard),
      side: BorderSide(color: hairline, width: 0.7),
    );
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusControl),
    );

    return base.copyWith(
      scaffoldBackgroundColor: colorScheme.surface,
      canvasColor: colorScheme.surface,
      textTheme: text,
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: _appBarTheme(colorScheme, text),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: isDark ? colorScheme.surfaceContainerLow : const Color(0xFFFFFFFF),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        shape: cardShape,
        clipBehavior: Clip.antiAlias,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? colorScheme.surfaceContainerHigh : const Color(0xFFFFFFFF),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusSheet)),
        titleTextStyle: text.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
        contentTextStyle: text.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: colorScheme.surface,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: colorScheme.outlineVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radiusSheet)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? colorScheme.surfaceContainerLow : const Color(0xFFFFFFFF),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 62,
        indicatorColor: colorScheme.primary.withValues(alpha: isDark ? 0.24 : 0.12),
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 23,
            color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelSmall?.copyWith(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? colorScheme.surfaceContainerHigh : const Color(0xFFFFFFFF),
        selectedColor: colorScheme.primary.withValues(alpha: isDark ? 0.26 : 0.13),
        side: BorderSide(color: hairline, width: 0.7),
        shape: const StadiumBorder(),
        labelStyle: text.labelMedium?.copyWith(fontWeight: FontWeight.w500),
        secondaryLabelStyle: text.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: colorScheme.primary,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        showCheckmark: false,
        pressElevation: 0,
        elevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: controlShape,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shape: controlShape,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: controlShape,
          side: BorderSide(color: hairline, width: 0.8),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: controlShape,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusControl)),
        iconColor: colorScheme.onSurfaceVariant,
        minVerticalPadding: 10,
        titleTextStyle: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
        subtitleTextStyle: text.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: isDark ? colorScheme.surfaceContainerHigh : const Color(0xFFFFFFFF),
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          side: BorderSide(color: hairline, width: 0.7),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF232B2B) : const Color(0xFF22292A),
        contentTextStyle: text.bodyMedium?.copyWith(color: const Color(0xFFF1F4F3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusControl)),
        insetPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      ),
      dividerTheme: DividerThemeData(
        thickness: 0.7,
        space: 0.7,
        color: hairline,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearMinHeight: 2.5,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colorScheme.primary,
        selectionColor: colorScheme.primary.withValues(alpha: 0.22),
        selectionHandleColor: colorScheme.primary,
      ),
      iconTheme: IconThemeData(color: colorScheme.onSurfaceVariant, size: 22),
    );
  }

  /// 统一字阶：略微收紧行距与字重，标题更有层次，正文更透气。
  static TextTheme _textTheme(TextTheme base, ColorScheme scheme) {
    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.2,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.25,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.3,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        height: 1.35,
      ),
      titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w600, height: 1.35),
      bodyLarge: base.bodyLarge?.copyWith(fontSize: 15, height: 1.45),
      bodyMedium: base.bodyMedium?.copyWith(fontSize: 14, height: 1.45),
      bodySmall: base.bodySmall?.copyWith(fontSize: 12.5, height: 1.4),
      labelLarge: base.labelLarge?.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
      labelMedium: base.labelMedium?.copyWith(fontSize: 12.5, fontWeight: FontWeight.w500),
      labelSmall: base.labelSmall?.copyWith(fontSize: 11, fontWeight: FontWeight.w500),
    );
  }

  /// 全局沉浸式系统覆盖样式(状态栏透明、关闭对比遮罩)
  ///
  /// 供 [AppBarTheme.systemOverlayStyle] 与应用根级 `AnnotatedRegion` 共用,
  /// 确保没有 AppBar 的页面(启动页、首页)也保持一致。
  static SystemUiOverlayStyle systemUiOverlayStyle(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemStatusBarContrastEnforced: false,
    );
  }

  static AppBarTheme _appBarTheme(ColorScheme scheme, TextTheme text) {
    return AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 16,
      titleTextStyle: text.titleMedium?.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      iconTheme: IconThemeData(color: scheme.onSurface, size: 22),
      actionsIconTheme: IconThemeData(color: scheme.onSurface, size: 21),
      systemOverlayStyle: systemUiOverlayStyle(scheme.brightness),
    );
  }
}
