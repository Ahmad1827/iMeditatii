import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'day_night.dart';
import 'home_kit.dart';
import 'theme_manager.dart';

/// The buttons on the left edge: light / dark, Retro / Clean, motion on / off,
/// behind a small tab that shows them or tucks them away. No Tooltip here: the
/// deck sits above the app's Overlay, and one would grey the screen.
class ThemeDeck extends StatelessWidget {
  final bool compact; // a phone: round icons, no words
  const ThemeDeck({super.key, required this.compact});

  @override
  Widget build(BuildContext context) {
    final dark = ThemeManager.isDark;
    final retro = !ThemeManager.isClean;
    final motion = ThemeManager.motionNotifier.value;
    final open = ThemeManager.deckNotifier.value;
    final sun = dark ? const Color(0xFFF9CA24) : null;

    return Material(
      color: Colors.transparent,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Tap(
            label: open ? 'Ascunde butoanele de temă' : 'Arată butoanele de temă',
            onTap: ThemeManager.toggleDeck,
            builder: (h) => AnimatedContainer(
              duration: DayNight.soft,
              width: 22,
              height: compact ? 40 : 36,
              alignment: Alignment.center,
              decoration: retro
                  ? _retro(dark ? const Color(0xFF1B242B) : Colors.white, 2.5)
                  : BoxDecoration(
                      color: h ? Color.alphaBlend(HomeInk.inset, HomeInk.card) : HomeInk.card,
                      borderRadius: const BorderRadius.horizontal(right: Radius.circular(12)),
                      border: Border.all(color: HomeInk.line),
                    ),
              child: Icon(open ? Icons.chevron_left : Icons.tune, size: open ? 18 : 14, color: retro ? _retroInk : HomeInk.muted),
            ),
          ),
          ClipRect(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: homeEase,
              alignment: Alignment.centerLeft,
              child: !open
                  ? const SizedBox(height: 46)
                  : Padding(
                      // room for the buttons' shadows
                      padding: EdgeInsets.fromLTRB(compact ? 8 : 10, 4, 6, 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _button(
                            label: dark ? 'Temă luminoasă' : 'Temă întunecată',
                            icon: dark ? Icons.light_mode : Icons.dark_mode,
                            text: retro ? (dark ? 'LIGHT' : 'DARK') : (dark ? 'Luminos' : 'Întunecat'),
                            iconColor: sun,
                            onTap: ThemeManager.toggleTheme,
                          ),
                          const SizedBox(width: 8),
                          _button(
                            label: retro ? 'Treci la stilul Clean' : 'Treci la stilul Retro',
                            icon: retro ? Icons.videogame_asset : Icons.auto_stories,
                            text: retro ? 'STYLE: RETRO' : 'Stil: Clean',
                            fill: retro ? AppColors.mustard : null,
                            onTap: ThemeManager.toggleStyle,
                          ),
                          const SizedBox(width: 8),
                          _button(
                            label: motion ? 'Oprește animațiile din fundal' : 'Pornește animațiile din fundal',
                            icon: motion ? Icons.motion_photos_on : Icons.motion_photos_paused,
                            text: retro ? (motion ? 'MOTION: ON' : 'MOTION: OFF') : (motion ? 'Animații: da' : 'Animații: nu'),
                            onTap: ThemeManager.toggleMotion,
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  static Color get _retroInk => ThemeManager.isDark ? const Color(0xFF55EFC4) : const Color(0xFF2C363F);

  static BoxDecoration _retro(Color fill, double shadow, {bool round = false, Color? edge}) => BoxDecoration(
        color: fill,
        shape: round ? BoxShape.circle : BoxShape.rectangle,
        border: Border.all(color: edge ?? _retroInk, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: edge != null ? AppColors.shadow : (ThemeManager.isDark ? Colors.black87 : const Color(0xFF2C363F)),
            offset: Offset(shadow, shadow),
          ),
        ],
      );

  Widget _button({
    required String label,
    required IconData icon,
    required String text,
    required VoidCallback onTap,
    Color? iconColor,
    Color? fill, // Retro only: a colour of its own, with white on it
  }) {
    final retro = !ThemeManager.isClean;
    final ink = fill != null ? Colors.white : (retro ? _retroInk : HomeInk.text);
    return _Tap(
      label: label,
      onTap: onTap,
      builder: (h) => AnimatedContainer(
        key: ValueKey(compact), // the two forms change places, they don't grow into each other
        duration: DayNight.soft,
        width: compact ? 40 : null,
        height: compact ? 40 : (retro ? null : 36),
        padding: compact ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        alignment: compact ? Alignment.center : null,
        decoration: retro
            ? _retro(fill ?? (ThemeManager.isDark ? const Color(0xFF1B242B) : Colors.white), compact ? 2.5 : 3.5,
                round: compact, edge: fill == null ? null : AppColors.border)
            : BoxDecoration(
                color: h ? Color.alphaBlend(HomeInk.inset, HomeInk.card) : HomeInk.card,
                borderRadius: BorderRadius.circular(compact ? 20 : 12),
                border: Border.all(color: HomeInk.line),
              ),
        child: compact
            ? Icon(icon, color: iconColor ?? ink, size: 18)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: iconColor ?? ink, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    text,
                    style: retro
                        ? TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: ink)
                        : TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, color: ink, height: 1.2),
                  ),
                ],
              ),
      ),
    );
  }
}

/// HomeTap, with its label read once instead of the words inside.
class _Tap extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Widget Function(bool hover) builder;
  const _Tap({required this.label, required this.onTap, required this.builder});

  @override
  Widget build(BuildContext context) => HomeTap(
        label: label,
        onTap: onTap,
        press: ThemeManager.isClean ? 0.97 : 1,
        builder: (h) => ExcludeSemantics(child: builder(h)),
      );
}
