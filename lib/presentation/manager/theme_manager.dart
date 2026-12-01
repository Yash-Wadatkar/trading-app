import 'package:material_ui/material_ui.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';

abstract final class ThemeManager {
  static ThemeData dark() {
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.md),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: StyleManager.sansFamily,
      scaffoldBackgroundColor: ColorManager.background,
      colorScheme: const ColorScheme.dark(
        primary: ColorManager.accent,
        onPrimary: ColorManager.onAccent,
        secondary: ColorManager.accent,
        onSecondary: ColorManager.onAccent,
        surface: ColorManager.surface,
        onSurface: ColorManager.textPrimary,
        onSurfaceVariant: ColorManager.textSecondary,
        surfaceContainerHighest: ColorManager.surfaceRaised,
        error: ColorManager.loss,
        outline: ColorManager.outlineStrong,
        outlineVariant: ColorManager.outline,
      ),
      dividerTheme: const DividerThemeData(
        color: ColorManager.outline,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: ColorManager.background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        titleTextStyle: StyleManager.title,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ColorManager.surface,
        indicatorColor: ColorManager.accent.withValues(alpha: 0.16),
        labelTextStyle: WidgetStatePropertyAll(StyleManager.caption),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? ColorManager.accent
                : ColorManager.textMuted,
          ),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: ColorManager.surface,
        showDragHandle: true,
        dragHandleColor: ColorManager.outlineStrong,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: ColorManager.surface,
        titleTextStyle: StyleManager.headline,
        contentTextStyle: StyleManager.body.copyWith(
          color: ColorManager.textSecondary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ColorManager.surfaceRaised,
        contentTextStyle: StyleManager.label,
        actionTextColor: ColorManager.accent,
        shape: rounded,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ColorManager.surfaceRaised,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          borderSide: BorderSide.none,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 44),
          shape: rounded,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ColorManager.textPrimary,
          side: const BorderSide(color: ColorManager.outlineStrong),
          shape: rounded,
        ),
      ),
    );
  }
}
