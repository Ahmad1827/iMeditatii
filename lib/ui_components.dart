import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'design_system.dart';
import 'home_kit.dart';
import 'theme_manager.dart';

export 'design_system.dart';

// =============================================================================
// STYLE BUILDER — rebuilds on Light/Dark AND Retro/Clean.
// =============================================================================
class StyleBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, AppStyle s) builder;
  const StyleBuilder({super.key, required this.builder});

  static final Listenable _changes =
      Listenable.merge([ThemeManager.themeNotifier, ThemeManager.styleNotifier]);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _changes,
      builder: (context, _) => builder(context, AppStyle.of(context)),
    );
  }
}

// =============================================================================
// RETRO BLOCK / RETRO BUTTON
// Retro: original neu-brutalist look. Clean: Bootstrap card / button.
// Screens you haven't converted yet still get the Clean look through these.
// =============================================================================
class RetroBlock extends StatelessWidget {
  final Widget child;
  final Color? bgColor;
  final double padding;
  final double shadowOffset;
  final Color? borderColor;

  const RetroBlock({
    super.key,
    required this.child,
    this.bgColor,
    this.padding = 24.0,
    this.shadowOffset = 6.0,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return StyleBuilder(
      builder: (context, s) {
        final requested = bgColor ?? AppColors.cardBg;
        if (s.isClean) {
          final neutral = requested == AppColors.cardBg ||
              requested == AppColors.cloud ||
              requested == AppColors.mustard ||
              requested == AppColors.bg ||
              requested == AppColors.headerBg;
          return Container(
            padding: EdgeInsets.all(padding),
            decoration: BoxDecoration(
              color: neutral ? Pb.surface : requested,
              borderRadius: Pb.radius,
              border: Border.all(color: Pb.border),
            ),
            child: child,
          );
        }
        return Container(
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: requested,
            border: Border.all(color: borderColor ?? AppColors.border, width: 3),
            boxShadow: AppStyle.hardShadow(shadowOffset),
          ),
          child: child,
        );
      },
    );
  }
}

class RetroButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? bgColor;
  final Color? textColor;
  final bool isFullWidth;
  final bool isLoading;
  final IconData? icon;
  final double fontSize;
  final EdgeInsets padding;

  const RetroButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.bgColor,
    this.textColor,
    this.isFullWidth = false,
    this.isLoading = false,
    this.icon,
    this.fontSize = 15,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
  });

  @override
  State<RetroButton> createState() => _RetroButtonState();
}

class _RetroButtonState extends State<RetroButton> {
  bool isPressed = false;
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return StyleBuilder(
      builder: (context, s) {
        if (s.isClean) {
          return PbButton(
            text: AppStyle.sentence(widget.text),
            onPressed: widget.onPressed,
            variant: pbVariantFromRetro(widget.bgColor),
            icon: widget.icon,
            fullWidth: widget.isFullWidth,
            loading: widget.isLoading,
            size: widget.fontSize <= 14 ? PbSize.sm : PbSize.md,
          );
        }

        final effectiveBg = widget.bgColor ?? AppColors.sunset;
        final effectiveTextColor = widget.textColor ?? Colors.white;
        final offset = isPressed ? 3.0 : (isHovered ? -1.5 : 0.0);

        return MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => isHovered = true),
          onExit: (_) => setState(() => isHovered = false),
          child: GestureDetector(
            onTapDown: widget.isLoading ? null : (_) => setState(() => isPressed = true),
            onTapUp: widget.isLoading
                ? null
                : (_) {
                    setState(() => isPressed = false);
                    widget.onPressed();
                  },
            onTapCancel: () => setState(() => isPressed = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              width: widget.isFullWidth ? double.infinity : null,
              transform: Matrix4.translationValues(offset, offset, 0),
              decoration: BoxDecoration(
                color: widget.isLoading ? Colors.grey : effectiveBg,
                border: Border.all(color: AppColors.border, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    offset: isPressed ? Offset.zero : const Offset(4, 4),
                    blurRadius: 0,
                  ),
                ],
              ),
              padding: widget.padding,
              child: widget.isLoading
                  ? const Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(widget.icon, color: effectiveTextColor, size: widget.fontSize + 2),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          widget.text.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: effectiveTextColor,
                            fontSize: widget.fontSize,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

// =============================================================================
// ============================  CLEAN (Pb) KIT  ===============================
// =============================================================================

/// Centered page container (Bootstrap .container).
class PbContainer extends StatelessWidget {
  final Widget child;
  const PbContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.of(context).size.width < 600 ? 12.0 : 24.0;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Pb.containerMax),
        child: Padding(padding: EdgeInsets.symmetric(horizontal: pad), child: child),
      ),
    );
  }
}

// ----------------------------------------------------------------- BUTTON
enum PbVariant {
  primary,
  secondary,
  success,
  danger,
  dark,
  light,
  outlinePrimary,
  outlineSecondary,
  outlineDanger,
  outlineLight,
  link,
}

enum PbSize { sm, md, lg }

/// Maps the retro accent colors used across old screens to Bootstrap variants.
PbVariant pbVariantFromRetro(Color? c) {
  if (c == null) return PbVariant.primary;
  if (c == AppColors.forest) return PbVariant.success;
  if (c == AppColors.ink) return PbVariant.dark;
  if (c == AppColors.mustard || c == AppColors.cardBg || c == AppColors.cloud || c == AppColors.bg) {
    return PbVariant.outlineSecondary;
  }
  return PbVariant.primary;
}

class _BtnColors {
  final Color bg;
  final Color fg;
  final Color border;
  const _BtnColors(this.bg, this.fg, this.border);
}

_BtnColors _btnColors(PbVariant v, bool hover, bool down) {
  final dark = AppColors.isDark;
  Color shade(Color base, Color h, Color d) => down ? d : (hover ? h : base);
  final active = hover || down;
  // Quiet buttons are a small card: solid, so they read on the sky too.
  Color quiet(Color tint) => active ? Color.alphaBlend(tint, Pb.surface) : Pb.surface;

  switch (v) {
    case PbVariant.primary:
    case PbVariant.success:
      return _BtnColors(shade(Pb.primary, const Color(0xFF126B33), const Color(0xFF0F5C2B)), Colors.white, const Color(0x33052E16));
    case PbVariant.secondary:
      return _BtnColors(active ? Color.alphaBlend(Pb.text.withOpacity(0.06), Pb.gray) : Pb.gray, Pb.text, Pb.border);
    case PbVariant.danger:
      return _BtnColors(shade(Pb.danger, const Color(0xFFBB2D3B), const Color(0xFFA32632)), Colors.white, const Color(0x334A0A10));
    case PbVariant.dark:
      final c = dark
          ? shade(const Color(0xFFECEDF6), const Color(0xFFD6D8E8), const Color(0xFFC8CADD))
          : shade(const Color(0xFF17231D), const Color(0xFF2B3A32), const Color(0xFF22302A));
      return _BtnColors(c, dark ? const Color(0xFF17182A) : Colors.white, c);
    case PbVariant.light:
      final c = shade(Colors.white, const Color(0xFFECF1EE), const Color(0xFFE0E8E3));
      return _BtnColors(c, const Color(0xFF17231D), c);
    case PbVariant.outlinePrimary:
      return _BtnColors(quiet(Pb.link.withOpacity(0.10)), Pb.link, Pb.link.withOpacity(active ? 0.55 : 0.35));
    case PbVariant.outlineSecondary:
      return _BtnColors(quiet(Pb.text.withOpacity(0.06)), Pb.text, Pb.inputBorder);
    case PbVariant.outlineDanger:
      final c = dark ? const Color(0xFFFFA6AB) : const Color(0xFFC22F3A);
      return _BtnColors(quiet(c.withOpacity(0.10)), c, c.withOpacity(active ? 0.55 : 0.35));
    case PbVariant.outlineLight:
      return _BtnColors(Colors.white.withOpacity(active ? 0.22 : 0.10), Colors.white, Colors.white.withOpacity(0.7));
    case PbVariant.link:
      return _BtnColors(active ? Pb.link.withOpacity(0.10) : Colors.transparent, Pb.link, Colors.transparent);
  }
}

class PbButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final PbVariant variant;
  final PbSize size;
  final IconData? icon;
  final bool fullWidth;
  final bool loading;

  const PbButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = PbVariant.primary,
    this.size = PbSize.md,
    this.icon,
    this.fullWidth = false,
    this.loading = false,
  });

  @override
  State<PbButton> createState() => _PbButtonState();
}

class _PbButtonState extends State<PbButton> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    AppStyle.of(context);
    final disabled = widget.onPressed == null || widget.loading;
    final c = _btnColors(widget.variant, _hover && !disabled, _down && !disabled);

    final (double fs, EdgeInsets pad, double r) = switch (widget.size) {
      PbSize.sm => (14, const EdgeInsets.symmetric(horizontal: 12, vertical: 6.5), 10),
      PbSize.md => (15.5, const EdgeInsets.symmetric(horizontal: 16, vertical: 9.5), 12),
      PbSize.lg => (16.5, const EdgeInsets.symmetric(horizontal: 20, vertical: 12.5), 13),
    };

    // in a tight place the words give way, not the button's edge
    final label = Flexible(
      child: Text(
        widget.text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: fs, fontWeight: FontWeight.w600, color: c.fg, height: 1.25),
      ),
    );

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.loading) ...[
          SizedBox(width: fs - 2, height: fs - 2, child: CircularProgressIndicator(strokeWidth: 2, color: c.fg)),
          const SizedBox(width: 8),
        ] else if (widget.icon != null) ...[
          Icon(widget.icon, size: fs + 2.5, color: c.fg),
          SizedBox(width: widget.size == PbSize.sm ? 6 : 8),
        ],
        label,
      ],
    );

    return MouseRegion(
      cursor: disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTapDown: disabled ? null : (_) => setState(() => _down = true),
        onTapUp: disabled
            ? null
            : (_) {
                setState(() => _down = false);
                widget.onPressed!();
              },
        onTapCancel: () => setState(() => _down = false),
        child: AnimatedScale(
          scale: _down && !disabled ? 0.97 : 1,
          duration: const Duration(milliseconds: 130),
          curve: homeEase,
          child: Opacity(
            opacity: widget.onPressed == null ? 0.55 : 1,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: widget.fullWidth ? double.infinity : null,
              alignment: widget.fullWidth ? Alignment.center : null,
              padding: pad,
              decoration: BoxDecoration(
                color: c.bg,
                borderRadius: BorderRadius.circular(r),
                border: Border.all(color: c.border),
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------- LINK
class PbLink extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  final double fontSize;
  final bool underline;
  final FontWeight? weight;

  const PbLink({
    super.key,
    required this.text,
    required this.onTap,
    this.fontSize = 16,
    this.underline = false,
    this.weight,
  });

  @override
  State<PbLink> createState() => _PbLinkState();
}

class _PbLinkState extends State<PbLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Text(
          widget.text,
          style: TextStyle(
            fontSize: widget.fontSize,
            color: Pb.link,
            fontWeight: widget.weight,
            decoration: (widget.underline || _hover) ? TextDecoration.underline : null,
            decorationColor: Pb.link,
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------- CARD
class PbCard extends StatelessWidget {
  final String? title;
  final Widget? header;
  final Widget child;
  final Widget? footer;
  final EdgeInsetsGeometry padding;

  const PbCard({
    super.key,
    this.title,
    this.header,
    required this.child,
    this.footer,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    AppStyle.of(context);
    final head = header ??
        (title != null ? Text(title!, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Pb.text, height: 1.3)) : null);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: HomeDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (head != null) ...[
            Container(
              color: Pb.cardHeader,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
              child: head,
            ),
            Container(height: 1, color: Pb.border),
          ],
          Padding(padding: padding, child: child),
          if (footer != null) ...[
            Container(height: 1, color: Pb.border),
            Container(
              color: Pb.cardHeader,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: footer,
            ),
          ],
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- BADGE
class PbBadge extends StatelessWidget {
  final String text;
  final Color? color;
  final Color textColor;
  final double fontSize;

  const PbBadge({
    super.key,
    required this.text,
    this.color,
    this.textColor = Colors.white,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: fontSize * 0.6, vertical: fontSize * 0.32),
      decoration: BoxDecoration(color: color ?? Pb.secondary, borderRadius: BorderRadius.circular(999)),
      child: Text(
        text,
        style: TextStyle(color: textColor, fontSize: fontSize, fontWeight: FontWeight.w700, height: 1.15),
      ),
    );
  }
}

// ----------------------------------------------------------------- ALERT
enum PbAlertType { info, secondary, success, danger, warning }

class PbAlert extends StatelessWidget {
  final PbAlertType type;
  final String? text;
  final Widget? child;
  final IconData? icon;

  const PbAlert({super.key, this.type = PbAlertType.secondary, this.text, this.child, this.icon});

  @override
  Widget build(BuildContext context) {
    AppStyle.of(context);
    late Color bg, fg, bd;
    switch (type) {
      case PbAlertType.info:
        bg = Pb.infoBg; fg = Pb.infoText; bd = Pb.infoBorder;
        break;
      case PbAlertType.secondary:
        bg = Pb.secondaryBg; fg = Pb.secondaryText; bd = Pb.secondaryBorder;
        break;
      case PbAlertType.success:
        bg = Pb.successBg; fg = Pb.successText; bd = Pb.successBorder;
        break;
      case PbAlertType.danger:
        bg = Pb.dangerBg; fg = Pb.dangerText; bd = Pb.dangerBorder;
        break;
      case PbAlertType.warning:
        bg = Pb.warningBg; fg = Pb.warningText; bd = Pb.warningBorder;
        break;
    }

    final content = DefaultTextStyle.merge(
      style: TextStyle(color: fg, fontSize: 15, height: 1.5),
      child: child ?? Text(text ?? ''),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: bd)),
      child: icon == null
          ? content
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 20, color: fg)),
                const SizedBox(width: 10),
                Expanded(child: content),
              ],
            ),
    );
  }
}

// ----------------------------------------------------------------- NAV TABS
class PbNavTabs extends StatelessWidget {
  final List<String> labels;
  final List<String?>? badges;
  final int selected;
  final ValueChanged<int> onSelect;

  const PbNavTabs({super.key, required this.labels, required this.selected, required this.onSelect, this.badges});

  @override
  Widget build(BuildContext context) {
    AppStyle.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < labels.length; i++)
          _PbTab(
            label: labels[i],
            badge: badges != null && i < badges!.length ? badges![i] : null,
            active: i == selected,
            onTap: () => onSelect(i),
          ),
        Expanded(child: Container(height: 1, color: Pb.border)),
      ],
    );
  }
}

class _PbTab extends StatefulWidget {
  final String label;
  final String? badge;
  final bool active;
  final VoidCallback onTap;

  const _PbTab({required this.label, required this.badge, required this.active, required this.onTap});

  @override
  State<_PbTab> createState() => _PbTabState();
}

class _PbTabState extends State<_PbTab> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final side = BorderSide(color: Pb.border);
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontSize: 16,
            color: widget.active ? Pb.text : Pb.muted,
            fontWeight: widget.active ? FontWeight.w600 : FontWeight.w400,
            decoration: !widget.active && _hover ? TextDecoration.underline : null,
            decorationColor: Pb.link,
          ),
        ),
        if (widget.badge != null) ...[
          const SizedBox(width: 6),
          PbBadge(text: widget.badge!, fontSize: 11.5),
        ],
      ],
    );

    return MouseRegion(
      cursor: widget.active ? SystemMouseCursors.basic : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            border: Border(bottom: widget.active ? BorderSide(color: Pb.link, width: 2) : side),
          ),
          child: row,
        ),
      ),
    );
  }
}

/// One tab of a row of plain tabs: no box around it, the chosen one in bold and
/// underlined in [color]. The row is meant to sit on a 1 px line ([PbLineTabs]).
class PbLineTab extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final String? count;
  final Color? color;
  final TextStyle? labelStyle; // a face of its own (ACS in Iosevka)
  final Widget? trailing;
  final bool showLabel; // false: the icon alone (a narrow screen), the label in a tooltip

  const PbLineTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.count,
    this.color,
    this.labelStyle,
    this.trailing,
    this.showLabel = true,
  });

  @override
  State<PbLineTab> createState() => _PbLineTabState();
}

class _PbLineTabState extends State<PbLineTab> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final sel = widget.selected;
    final c = Pb.ink(widget.color ?? Pb.primary);
    final fg = sel || _hover ? Pb.text : Pb.muted;
    final tab = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 7),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: sel ? c : (_hover ? Pb.inputBorder : Colors.transparent), width: 2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 16, color: sel ? c : fg),
                if (widget.showLabel) const SizedBox(width: 6),
              ],
              if (widget.showLabel)
                Text(widget.label, style: (widget.labelStyle ?? const TextStyle(fontSize: 14)).copyWith(fontWeight: sel ? FontWeight.w600 : FontWeight.w500, color: fg)),
              if (widget.count != null) ...[
                const SizedBox(width: 6),
                Text(widget.count!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? c : Pb.muted)),
              ],
              if (widget.trailing != null) ...[const SizedBox(width: 4), widget.trailing!],
            ],
          ),
        ),
      ),
    );
    return widget.showLabel ? tab : Tooltip(message: widget.label, child: tab);
  }
}

/// A row of [PbLineTab]s on a 1 px line.
class PbLineTabs extends StatelessWidget {
  final List<Widget> children;
  const PbLineTabs({super.key, required this.children});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Pb.border))),
        child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: children),
      );
}

/// Body under [PbNavTabs] (no top border, joins the active tab).
class PbTabPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const PbTabPanel({super.key, required this.child, this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 20)});

  @override
  Widget build(BuildContext context) {
    final side = BorderSide(color: Pb.border);
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Pb.surface,
        border: Border(left: side, right: side, bottom: side),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
      ),
      child: child,
    );
  }
}

// ----------------------------------------------------------------- BREADCRUMB
class PbCrumb {
  final String label;
  final VoidCallback? onTap;
  const PbCrumb(this.label, [this.onTap]);
}

class PbBreadcrumb extends StatelessWidget {
  final List<PbCrumb> items;
  const PbBreadcrumb({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 4,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text('/', style: TextStyle(color: Pb.muted, fontSize: 16)),
            ),
          if (items[i].onTap != null && i < items.length - 1)
            PbLink(text: items[i].label, onTap: items[i].onTap!, fontSize: 14)
          else
            Text(items[i].label, style: TextStyle(color: Pb.muted, fontSize: 16)),
        ],
      ],
    );
  }
}

// ----------------------------------------------------------------- TABLE
class PbTable extends StatelessWidget {
  final List<String>? headers;
  final List<List<Widget>> rows;
  final List<Color?>? rowColors;
  final Map<int, TableColumnWidth>? columnWidths;
  final bool striped;
  final bool firstColumnBold;

  const PbTable({
    super.key,
    this.headers,
    required this.rows,
    this.rowColors,
    this.columnWidths,
    this.striped = false,
    this.firstColumnBold = false,
  });

  @override
  Widget build(BuildContext context) {
    AppStyle.of(context);

    Widget cell(Widget w, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: DefaultTextStyle.merge(
            style: TextStyle(
              color: Pb.text,
              fontSize: 15.5,
              height: 1.4,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            ),
            child: w,
          ),
        );

    return Table(
      border: TableBorder.all(color: Pb.border),
      columnWidths: columnWidths,
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        if (headers != null)
          TableRow(
            decoration: BoxDecoration(color: Pb.surface),
            children: [for (final h in headers!) cell(Text(h), bold: true)],
          ),
        for (var r = 0; r < rows.length; r++)
          TableRow(
            decoration: BoxDecoration(
              color: rowColors?[r] ?? (striped && r.isOdd ? Pb.tableStripe : Pb.surface),
            ),
            children: [
              for (var c = 0; c < rows[r].length; c++) cell(rows[r][c], bold: firstColumnBold && c == 0),
            ],
          ),
      ],
    );
  }
}

// ----------------------------------------------------------------- TEXT
/// Orange statement heading (pbinfo "Cerința", "Exemplu").
class PbHeading extends StatelessWidget {
  final String text;
  final double size;
  final EdgeInsets padding;

  const PbHeading(this.text, {super.key, this.size = 17, this.padding = const EdgeInsets.only(top: 20, bottom: 6)});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Text(text, style: TextStyle(fontSize: size, color: Pb.heading, fontWeight: FontWeight.w700, height: 1.2)),
    );
  }
}

/// Body text; `backticks` become pink inline code.
class PbRichText extends StatelessWidget {
  final String text;
  final double fontSize;
  final double height;
  final Color? color;

  const PbRichText(this.text, {super.key, this.fontSize = 16.5, this.height = 1.65, this.color});

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(fontSize: fontSize, height: height, color: color ?? Pb.text);
    final parts = text.split('`');
    return SelectableText.rich(
      TextSpan(
        style: base,
        children: [
          for (var i = 0; i < parts.length; i++)
            if (parts[i].isNotEmpty)
              TextSpan(
                text: parts[i],
                style: i.isOdd ? Pb.mono(fontSize * 0.88, color: Pb.inlineCode, height: height).copyWith(backgroundColor: Pb.codeChip) : null,
              ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- CODE
class PbCodeBox extends StatelessWidget {
  final String code;
  final String? lang; // null = plain text (test data)
  final double fontSize;

  const PbCodeBox(this.code, {super.key, this.lang, this.fontSize = 15});

  @override
  Widget build(BuildContext context) {
    AppStyle.of(context);
    final style = Pb.mono(fontSize);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Pb.codeBg, borderRadius: Pb.radius, border: Border.all(color: Pb.border)),
      child: SelectableText.rich(
        lang == null
            ? TextSpan(text: code.isEmpty ? ' ' : code, style: style)
            : CodeHighlighter.span(code, style, lang: lang!),
      ),
    );
  }
}

class PbCodeBlock extends StatelessWidget {
  final String code;
  final String lang;
  final VoidCallback onCopy;

  const PbCodeBlock({super.key, required this.code, required this.lang, required this.onCopy});

  static const Map<String, String> _labels = {'cpp': 'C++', 'python': 'Python'};

  @override
  Widget build(BuildContext context) {
    AppStyle.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: Pb.radius, border: Border.all(color: Pb.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: Pb.cardHeader,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                Text(_labels[lang] ?? lang, style: TextStyle(fontSize: 14, color: Pb.muted, fontWeight: FontWeight.w700)),
                const Spacer(),
                PbButton(
                  text: 'Copiază',
                  icon: Icons.content_copy,
                  variant: PbVariant.outlineSecondary,
                  size: PbSize.sm,
                  onPressed: onCopy,
                ),
              ],
            ),
          ),
          Container(height: 1, color: Pb.border),
          Container(
            color: Pb.codeBg,
            padding: const EdgeInsets.all(14),
            child: SelectableText.rich(CodeHighlighter.span(code, Pb.mono(14.5), lang: lang)),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- LIST GROUP
class PbListItem {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final String? trailing;
  const PbListItem(this.label, {this.onTap, this.icon, this.trailing});
}

class PbListGroup extends StatelessWidget {
  final List<PbListItem> items;
  final bool flush; // inside a card: no outer border

  const PbListGroup({super.key, required this.items, this.flush = false});

  @override
  Widget build(BuildContext context) {
    AppStyle.of(context);
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) Container(height: 1, color: Pb.border),
          _PbListTile(item: items[i]),
        ],
      ],
    );
    if (flush) return list;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: Pb.surface, borderRadius: Pb.radius, border: Border.all(color: Pb.border)),
      child: list,
    );
  }
}

class _PbListTile extends StatefulWidget {
  final PbListItem item;
  const _PbListTile({required this.item});

  @override
  State<_PbListTile> createState() => _PbListTileState();
}

class _PbListTileState extends State<_PbListTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final tappable = item.onTap != null;
    return MouseRegion(
      cursor: tappable ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: item.onTap,
        child: Container(
          color: tappable && _hover ? Pb.hoverBg : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(
            children: [
              if (item.icon != null) ...[
                Icon(item.icon, size: 18, color: Pb.muted),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  item.label,
                  style: TextStyle(fontSize: 16, color: tappable ? Pb.link : Pb.text, height: 1.35),
                ),
              ),
              if (item.trailing != null) PbBadge(text: item.trailing!, color: Pb.primary, fontSize: 11.5),
              if (tappable) ...[
                const SizedBox(width: 6),
                Icon(Icons.chevron_right, size: 18, color: Pb.muted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------- PROGRESS
class PbProgress extends StatelessWidget {
  final double value;
  final String? label;

  const PbProgress({super.key, required this.value, this.label});

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0).toDouble();
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: Container(
        height: 18,
        color: Pb.gray,
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: v,
            heightFactor: 1,
            child: Container(
              color: Pb.primary,
              alignment: Alignment.center,
              child: (label != null && v >= 0.2)
                  ? Text(label!, style: const TextStyle(color: Colors.white, fontSize: 12, height: 1))
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------- MODAL
Future<T?> showPbModal<T>(
  BuildContext context, {
  required String title,
  required Widget body,
  required List<Widget> Function(BuildContext dialogContext) actions,
}) {
  return showDialog<T>(
    context: context,
    barrierColor: AppColors.isDark ? const Color(0xA6070812) : const Color(0x730F2A20),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: HomeDeco(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 14, 12, 4),
                child: Row(
                  children: [
                    Expanded(child: Text(title, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Pb.text, height: 1.3))),
                    IconButton(tooltip: 'Închide', icon: Icon(Icons.close, size: 20, color: Pb.muted), onPressed: () => Navigator.of(ctx).pop()),
                  ],
                ),
              ),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 6, 22, 20),
                  child: DefaultTextStyle.merge(style: TextStyle(color: Pb.text, fontSize: 15.5, height: 1.5), child: body),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
                child: Wrap(alignment: WrapAlignment.end, spacing: 10, runSpacing: 10, children: actions(ctx)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// =============================================================================
// CODE HIGHLIGHTER — shared by the editor and lecture snippets.
// Palette follows the style: Retro neon / Clean light (GitHub) / Clean dark.
// =============================================================================
class _CodePalette {
  final Color text, comment, string, preproc, type, keyword, number, bracket, op, func;
  final bool bold;
  const _CodePalette({
    required this.text,
    required this.comment,
    required this.string,
    required this.preproc,
    required this.type,
    required this.keyword,
    required this.number,
    required this.bracket,
    required this.op,
    required this.func,
    this.bold = false,
  });
}

class CodeHighlighter {
  // The library's functions get a colour of their own, so a student sees the
  // name is right: only when called (a variable named max stays plain) and
  // only names that exist (strlenn( stays plain too).
  static const List<String> cppFunctions = [
    // cstring
    'strlen', 'strcpy', 'strncpy', 'strcat', 'strncat', 'strcmp', 'strncmp', 'strchr', 'strrchr', 'strstr', 'strtok',
    'strspn', 'strcspn', 'strpbrk', 'strdup', 'memset', 'memcpy', 'memmove', 'memcmp',
    // cctype
    'isdigit', 'isalpha', 'isalnum', 'isupper', 'islower', 'isspace', 'ispunct', 'isxdigit', 'toupper', 'tolower',
    // cmath
    'sqrt', 'pow', 'abs', 'fabs', 'labs', 'llabs', 'floor', 'ceil', 'round', 'trunc', 'log', 'log2', 'log10', 'exp',
    'sin', 'cos', 'tan', 'asin', 'acos', 'atan', 'atan2', 'hypot', 'cbrt', 'fmod',
    // cstdlib, cstdio
    'atoi', 'atol', 'atoll', 'atof', 'rand', 'srand', 'exit', 'qsort', 'printf', 'scanf', 'puts', 'getchar', 'putchar',
    'fgets', 'fprintf', 'fscanf', 'fopen', 'fclose', 'sprintf', 'sscanf', 'freopen',
    // algorithm, numeric, utility
    'sort', 'stable_sort', 'reverse', 'max', 'min', 'swap', 'max_element', 'min_element', 'find', 'find_if', 'count',
    'count_if', 'fill', 'binary_search', 'lower_bound', 'upper_bound', 'unique', 'next_permutation', 'prev_permutation',
    'accumulate', 'iota', 'gcd', 'lcm', '__gcd', 'all_of', 'any_of', 'none_of', 'copy', 'replace', 'rotate',
    'nth_element', 'partial_sort', 'merge', 'make_pair',
    // string, iomanip, ctime
    'getline', 'to_string', 'stoi', 'stol', 'stoll', 'stod', 'setw', 'setprecision', 'setfill', 'time', 'clock',
  ];

  /// What is called after a dot: v.push_back(x), s.size(), fin.close().
  static const List<String> cppMembers = [
    'size', 'length', 'push_back', 'pop_back', 'emplace_back', 'push', 'pop', 'top', 'front', 'back', 'empty', 'clear',
    'insert', 'erase', 'begin', 'end', 'rbegin', 'rend', 'find', 'rfind', 'substr', 'append', 'resize', 'assign', 'count',
    'at', 'c_str', 'emplace', 'get', 'open', 'close', 'is_open', 'eof', 'ignore', 'peek', 'replace', 'compare', 'reserve',
    'lower_bound', 'upper_bound', 'swap',
  ];

  static const List<String> pyFunctions = [
    'abs', 'min', 'max', 'sum', 'sorted', 'reversed', 'round', 'pow', 'divmod', 'enumerate', 'zip', 'map', 'filter',
    'open', 'ord', 'chr', 'any', 'all', 'isinstance', 'type', 'format', 'hex', 'bin', 'oct', 'iter', 'next',
  ];

  static const List<String> pyMembers = [
    'append', 'extend', 'insert', 'pop', 'remove', 'index', 'count', 'sort', 'reverse', 'copy', 'clear', 'split', 'join',
    'strip', 'lstrip', 'rstrip', 'replace', 'find', 'upper', 'lower', 'startswith', 'endswith', 'isdigit', 'isalpha',
    'keys', 'values', 'items', 'get', 'add', 'update', 'read', 'readline', 'readlines', 'write', 'close', 'format',
    'sqrt', 'floor', 'ceil', 'gcd', 'log', 'log2', 'log10', 'sin', 'cos', 'factorial', 'isqrt',
  ];

  static String _called(List<String> free, List<String> members) =>
      r'(?<fn>(?:\b(?:' + free.join('|') + r')|(?<=\.\s*)(?:' + members.join('|') + r'))\b(?=\s*\())';

  static final RegExp _cpp = RegExp(
    r'(?<cm>//[^\n]*)'
    r'|(?<str>"(?:\\"|[^"])*")'
    r'|(?<pre>#[a-zA-Z]+)(?<hdr>[ \t]*<[\w./+]+>)?' // #include and its header, <cstring>
    r'|(?<ty>\b(?:int|long|float|double|char|bool|void|string|vector|set|map|pair|stack|queue|struct|class|auto|const|unsigned)\b)'
    r'|(?<kw>\b(?:cin|cout|endl|return|if|else|while|for|do|break|continue|switch|case|default|using|namespace|std|main|true|false)\b)'
    '|${_called(cppFunctions, cppMembers)}'
    r'|(?<num>\b\d+\b)'
    r'|(?<br>[{}()\[\]])'
    r'|(?<op>[+\-*/%=<>!&|]+)',
  );

  static final RegExp _py = RegExp(
    r'(?<cm>#[^\n]*)'
    r"""|(?<str>"[^"\n]*"|'[^'\n]*')"""
    r'|(?<ty>\b(?:int|float|str|bool|list|dict|set|tuple)\b)'
    r'|(?<kw>\b(?:def|return|if|elif|else|while|for|in|break|continue|import|from|as|and|or|not|print|input|range|len|True|False|None|lambda|pass|class)\b)'
    '|${_called(pyFunctions, pyMembers)}'
    r'|(?<num>\b\d+(?:\.\d+)?\b)'
    r'|(?<br>[{}()\[\]])'
    r'|(?<op>[+\-*/%=<>!&|]+)',
  );

  static _CodePalette _palette() {
    final s = AppStyle.current;
    if (s.isRetro) {
      return const _CodePalette(
        text: Color(0xFFECEFF4),
        comment: Color(0xFF7F8C8D),
        string: Color(0xFFF9CA24),
        preproc: Color(0xFFFF7675),
        type: Color(0xFF55EFC4),
        keyword: Color(0xFF74B9FF),
        number: Color(0xFFFAB1A0),
        bracket: Color(0xFFFDCB6E),
        op: Color(0xFFFF7675),
        func: Color(0xFFA29BFE),
        bold: true,
      );
    }
    if (s.isDark) {
      return const _CodePalette(
        text: Color(0xFFD4D4D4),
        comment: Color(0xFF6A9955),
        string: Color(0xFFCE9178),
        preproc: Color(0xFFC586C0),
        type: Color(0xFF4EC9B0),
        keyword: Color(0xFF569CD6),
        number: Color(0xFFB5CEA8),
        bracket: Color(0xFFD4D4D4),
        op: Color(0xFFD4D4D4),
        func: Color(0xFFDCDCAA),
      );
    }
    return const _CodePalette(
      text: Color(0xFF24292F),
      comment: Color(0xFF6A737D),
      string: Color(0xFF0A3069),
      preproc: Color(0xFFCF222E),
      type: Color(0xFF8250DF),
      keyword: Color(0xFFCF222E),
      number: Color(0xFF0550AE),
      bracket: Color(0xFF24292F),
      op: Color(0xFF24292F),
      func: Color(0xFF953800),
    );
  }

  // The last one made: an editor asks again for the same code whenever the
  // caret moves or its parent redraws, and the same span back lets the field
  // skip laying the text out again.
  static String? _lastCode, _lastLang;
  static TextStyle? _lastBase;
  static _CodePalette? _lastPalette;
  static TextSpan? _lastSpan;

  static TextSpan span(String code, TextStyle base, {String lang = 'cpp'}) {
    final p = _palette();
    if (_lastSpan != null && _lastCode == code && _lastLang == lang && _lastBase == base && identical(_lastPalette, p)) return _lastSpan!;
    final made = _span(code, base, lang, p);
    _lastCode = code;
    _lastLang = lang;
    _lastBase = base;
    _lastPalette = p;
    return _lastSpan = made;
  }

  static TextSpan _span(String code, TextStyle base, String lang, _CodePalette p) {
    final b = base.copyWith(color: p.text);
    final isPy = lang == 'python';
    final children = <TextSpan>[];
    var last = 0;

    // one style per kind of token, not one per token
    final styles = <(Color, bool, bool), TextStyle>{};
    TextStyle st(Color c, {bool strong = false, bool italic = false}) => styles[(c, strong, italic)] ??= b.copyWith(
          color: c,
          fontWeight: strong && p.bold ? FontWeight.bold : null,
          fontStyle: italic ? FontStyle.italic : null,
        );

    for (final m in (isPy ? _py : _cpp).allMatches(code)) {
      if (m.start > last) children.add(TextSpan(text: code.substring(last, m.start), style: b));
      last = m.end;
      final TextStyle style;
      if (m.namedGroup('cm') != null) {
        style = st(p.comment, italic: true);
      } else if (m.namedGroup('str') != null) {
        style = st(p.string);
      } else if (!isPy && m.namedGroup('pre') != null) {
        children.add(TextSpan(text: m.namedGroup('pre'), style: st(p.preproc, strong: true)));
        final hdr = m.namedGroup('hdr');
        if (hdr != null) children.add(TextSpan(text: hdr, style: st(p.string)));
        continue;
      } else if (m.namedGroup('ty') != null) {
        style = st(p.type, strong: true);
      } else if (m.namedGroup('kw') != null) {
        style = st(p.keyword, strong: true);
      } else if (m.namedGroup('fn') != null) {
        style = st(p.func);
      } else if (m.namedGroup('num') != null) {
        style = st(p.number);
      } else if (m.namedGroup('br') != null) {
        style = st(p.bracket, strong: !isPy);
      } else if (m.namedGroup('op') != null) {
        style = st(p.op);
      } else {
        style = b;
      }
      children.add(TextSpan(text: m.group(0), style: style));
    }
    if (last < code.length) children.add(TextSpan(text: code.substring(last), style: b));
    return TextSpan(style: b, children: children);
  }
}