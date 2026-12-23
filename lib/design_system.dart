import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'theme_manager.dart';
import 'retro_lock.dart';

// =============================================================================
// STYLE SWITCH
// Retro keeps AppColors + VT323 exactly as before.
// Clean is a separate design language (the home page's): own palette [Pb],
// own font (Inter), own components (Pb* in ui_components.dart) and its own
// screen layouts. AppColors is never touched.
// =============================================================================
class AppStyle {
  final bool isClean;
  final bool isDark;

  const AppStyle._(this.isClean, this.isDark);

  static AppStyle get current => AppStyle._(ThemeManager.isClean, AppColors.isDark);

  /// Same as [current] + rebuild dependency on [AppStyleScope].
  static AppStyle of(BuildContext context) {
    context.dependOnInheritedWidgetOfExactType<_AppStyleInherited>();
    return current;
  }

  bool get isRetro => !isClean;

  T pick<T>(T retro, T clean) => isClean ? clean : retro;

  /// Clean font. Used by main.dart (getTextTheme).
  static TextTheme cleanTextTheme(TextTheme base) => base.apply(fontFamily: cleanFont);

  /// Inter, from assets/fonts (pubspec.yaml): there before the first page is drawn.
  static const String cleanFont = 'Inter';

  /// "CALCUL INTEGRAL" -> "Calcul integral". Leaves mixed-case text alone.
  static String sentence(String t) {
    final s = t.trim();
    if (s.isEmpty || s != s.toUpperCase() || s == s.toLowerCase()) return s;
    final lower = s.toLowerCase();
    return lower[0].toUpperCase() + lower.substring(1);
  }

  static List<BoxShadow> hardShadow(double offset) => [
        BoxShadow(color: AppColors.shadow, offset: Offset(offset, offset), blurRadius: 0),
      ];
}

// =============================================================================
// Pb — CLEAN PALETTE, the colours of the home page (HomeInk in home_kit.dart):
// warm greys with a drop of green by day, violet-blue by night. Tweak the Clean
// look here; every Pb* component and clean layout reads it.
// =============================================================================
class Pb {
  static bool get _d => AppColors.isDark;

  // Layout
  static const double containerMax = 1296;
  static const BorderRadius radius = BorderRadius.all(Radius.circular(12));

  // Surfaces
  static Color get page => _d ? const Color(0xFF151626) : const Color(0xFFF4F8F5);
  static Color get surface => _d ? const Color(0xFF1E1F31) : Colors.white;
  static Color get cardHeader => surface;
  static Color get gray => _d ? const Color(0xFF2C2D41) : const Color(0xFFEEF2F0);
  static Color get hoverBg => _d ? const Color(0xFF27283B) : const Color(0xFFF4F7F5);
  static Color get tableStripe => _d ? const Color(0xFF232437) : const Color(0xFFF8FAF9);
  static Color get border => _d ? const Color(0xFF303144) : const Color(0xFFE4EAE6);
  static Color get inputBorder => _d ? const Color(0xFF46485F) : const Color(0xFFCDD7D1);

  // Text
  static Color get text => _d ? const Color(0xFFECEDF6) : const Color(0xFF17231D);
  static Color get muted => _d ? const Color(0xFFA3A6BF) : const Color(0xFF5D6B64);
  static Color get link => _d ? const Color(0xFF4ADE80) : const Color(0xFF15803D);

  static Color get heading => text;
  static Color get inlineCode => text;
  static Color get codeChip => gray;

  // Chrome
  static Color get navbar => surface;
  static Color get hero => _d ? const Color(0xFF131423) : const Color(0xFF1B2A23);
  static Color get infoStrip => warningBg;
  static Color get infoStripText => warningText;
  static Color get postMeta => gray;

  // Code
  static Color get codeBg => _d ? const Color(0xFF191A2A) : const Color(0xFFF6F9F7);
  static Color get editorBg => _d ? const Color(0xFF191A2A) : Colors.white;
  static Color get editorGutter => _d ? const Color(0xFF1F2033) : const Color(0xFFF3F6F4);
  static Color get editorActiveLine => _d ? const Color(0xFF2D2F47) : const Color(0xFFE2E9E5);

  // Meaning
  static const Color primary = Color(0xFF15803D);
  static const Color secondary = Color(0xFF5D6B64);
  static const Color success = primary;
  static const Color danger = Color(0xFFDC3545);

  /// [c] as text or an icon: the same hue, darker by day and lighter by night,
  /// just until it can be read (4.5:1) on a card and on a tint of itself. The
  /// colours themselves stay for fills, bars and dots.
  static Color ink(Color c) => _inks[(c.value, _d)] ??= () {
        final back = Color.alphaBlend(c.withOpacity(0.14), gray).computeLuminance() + 0.05;
        var hsl = HSLColor.fromColor(c.withAlpha(255));
        while (true) {
          final now = hsl.toColor().computeLuminance() + 0.05;
          final l = hsl.lightness + (_d ? 0.015 : -0.015);
          if ((_d ? now / back : back / now) >= 4.5 || l <= 0 || l >= 1) return hsl.toColor();
          hsl = hsl.withLightness(l);
        }
      }();
  static final Map<(int, bool), Color> _inks = {};

  static Color get successBg => _d ? const Color(0xFF18322F) : const Color(0xFFE4F4EA);
  static Color get successText => _d ? const Color(0xFF82E2A8) : const Color(0xFF14532D);
  static Color get successBorder => _d ? const Color(0xFF275243) : const Color(0xFFC5E5D0);
  static Color get dangerBg => _d ? const Color(0xFF3A1F2E) : const Color(0xFFFDECEC);
  static Color get dangerText => _d ? const Color(0xFFFFA6AB) : const Color(0xFF8F1D23);
  static Color get dangerBorder => _d ? const Color(0xFF603142) : const Color(0xFFF6CDCF);
  static Color get infoBg => _d ? const Color(0xFF1C2C48) : const Color(0xFFE8F1FE);
  static Color get infoText => _d ? const Color(0xFF9FC8FF) : const Color(0xFF1E4684);
  static Color get infoBorder => _d ? const Color(0xFF2F4771) : const Color(0xFFCADDFA);
  static Color get warningBg => _d ? const Color(0xFF383021) : const Color(0xFFFFF5DC);
  static Color get warningText => _d ? const Color(0xFFF8D27A) : const Color(0xFF6B4A00);
  static Color get warningBorder => _d ? const Color(0xFF5C4C2B) : const Color(0xFFF3DFAE);
  static Color get secondaryBg => gray;
  static Color get secondaryText => _d ? const Color(0xFFD5D7E8) : const Color(0xFF3D4A43);
  static Color get secondaryBorder => _d ? const Color(0xFF3D3F58) : const Color(0xFFDBE3DE);

  // Type helpers (font family comes from the theme: Inter)
  static TextStyle body([double size = 16]) => TextStyle(fontSize: size, color: text, height: 1.6);

  static TextStyle mono(double size, {Color? color, double height = 1.5}) =>
      TextStyle(fontFamily: 'IMCode', fontFamilyFallback: const ['monospace'], fontSize: size, color: color ?? text, height: height);

  static InputDecoration input({String? hint}) {
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: c, width: w));
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: muted, fontSize: 15.5),
      filled: true,
      fillColor: surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: b(inputBorder),
      enabledBorder: b(inputBorder),
      focusedBorder: b(link, 1.4),
    );
  }
}

// =============================================================================
// SCOPE — mount once in MaterialApp.builder.
// AppColors / ThemeManager are static getters, so a toggle marks the whole
// subtree dirty once. State (scroll, editor text, inputs) is preserved.
// =============================================================================
class AppStyleScope extends StatefulWidget {
  final Widget child;
  const AppStyleScope({super.key, required this.child});

  @override
  State<AppStyleScope> createState() => _AppStyleScopeState();
}

class _AppStyleScopeState extends State<AppStyleScope> {
  final Listenable _source = Listenable.merge([ThemeManager.themeNotifier, ThemeManager.styleNotifier]);

  @override
  void initState() {
    super.initState();
    _source.addListener(_onChanged);
  }

  @override
  void dispose() {
    _source.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (!mounted) return;
    setState(() {});
    void rebuild(Element el) {
      el.markNeedsBuild();
      el.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }

  @override
  Widget build(BuildContext context) {
    return _AppStyleInherited(
      isClean: ThemeManager.isClean,
      isDark: AppColors.isDark,
      child: RetroLock(locked: !ThemeManager.isClean, child: widget.child),
    );
  }
}

class _AppStyleInherited extends InheritedWidget {
  final bool isClean;
  final bool isDark;

  const _AppStyleInherited({required this.isClean, required this.isDark, required super.child});

  @override
  bool updateShouldNotify(_AppStyleInherited old) => old.isClean != isClean || old.isDark != isDark;
}