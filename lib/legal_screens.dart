import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

import 'app_link.dart';
import 'custom_navbar.dart' show CustomNavbar;
import 'ui_components.dart' show StyleBuilder, Pb, PbButton, PbVariant;
import 'home_kit.dart';
import 'home_ambient.dart' show HomeSky;

// =============================================================================
// Legal pages: Termeni și condiții + Politica de confidențialitate
//
// Retro  - unchanged ("USER AGREEMENT" / "DATA DIRECTIVE" documents).
// Clean  - a reader layout on the sky, like a lesson:
//            * title, intro and the switch between the two documents on the sky
//            * table of contents that follows the scroll and jumps on click
//              (side card on desktop, chip strip on phones)
//            * "Pe scurt" card with the three things that matter most
//            * the whole text on one card, in numbered sections
//
// The legal text itself is the same in both styles and lives in one place
// (_termsDoc / _privacyDoc at the bottom of this file).
// =============================================================================

// Retro palette of this page (light only, as before). main.dart hides it.
class AppColors {
  static const Color bg = Color(0xFFF9F7F1);
  static const Color ink = Color(0xFF2C363F);
  static const Color sunset = Color(0xFFE75A41);
  static const Color forest = Color(0xFF3C7A61);
  static const Color mustard = Color(0xFFEAB334);
  static const Color cloud = Color(0xFFE2DFD2);
  static const Color sky = Color(0xFF5BA8B5);
}

// =============================================================================
// DATA
// =============================================================================
class _LegalSection {
  final String retroTitle;
  final String title;
  final IconData icon;
  final String body;

  const _LegalSection(this.retroTitle, this.title, this.icon, this.body);
}

class _LegalDoc {
  final String route;
  final String otherRoute;
  final String otherTitle;
  final String title;
  final String badge;
  final IconData badgeIcon;
  final Color accent;
  final String intro;
  final List<(IconData, String)> summary;
  final List<_LegalSection> sections;

  // Retro labels.
  final String retroBar;
  final String retroBadge;
  final Color retroBadgeBg;
  final Color retroBadgeFg;
  final String retroTitle;

  const _LegalDoc({
    required this.route,
    required this.otherRoute,
    required this.otherTitle,
    required this.title,
    required this.badge,
    required this.badgeIcon,
    required this.accent,
    required this.intro,
    required this.summary,
    required this.sections,
    required this.retroBar,
    required this.retroBadge,
    required this.retroBadgeBg,
    required this.retroBadgeFg,
    required this.retroTitle,
  });
}

const String _updatedRetro = 'LAST LOG: NOVEMBER 1, 2024';
const String _updatedClean = '1 noiembrie 2024';

const Color _lGreen = Color(0xFF10B981);
const Color _lBlue = Color(0xFF3B82F6);

// =============================================================================
// SCREENS
// =============================================================================
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) => const _LegalPage(key: ValueKey('legal-terms'), doc: _termsDoc);
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) => const _LegalPage(key: ValueKey('legal-privacy'), doc: _privacyDoc);
}

class _LegalPage extends StatefulWidget {
  final _LegalDoc doc;

  const _LegalPage({super.key, required this.doc});

  @override
  State<_LegalPage> createState() => _LegalPageState();
}

class _LegalPageState extends State<_LegalPage> {
  final ScrollController _scroll = ScrollController();
  final ScrollController _chipScroll = ScrollController();
  final GlobalKey _viewportKey = GlobalKey();
  final GlobalKey _mainKey = GlobalKey();
  late final List<GlobalKey> _keys = [for (final _ in widget.doc.sections) GlobalKey()];
  late final List<GlobalKey> _chipKeys = [for (final _ in widget.doc.sections) GlobalKey()];

  double _progress = 0;
  int _active = 0;
  bool _copied = false;

  _LegalDoc get doc => widget.doc;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _chipScroll.dispose();
    super.dispose();
  }

  // Which section is being read: the last one whose top has passed a line
  // a little below the top of the reading area.
  void _onScroll() {
    if (!_scroll.hasClients) return;
    final pos = _scroll.position;
    final progress = pos.maxScrollExtent <= 0 ? 1.0 : (pos.pixels / pos.maxScrollExtent).clamp(0.0, 1.0);

    var active = 0;
    final viewport = _viewportKey.currentContext?.findRenderObject();
    if (viewport is RenderBox && viewport.hasSize) {
      final line = viewport.localToGlobal(Offset.zero).dy + 150;
      for (var i = 0; i < _keys.length; i++) {
        final box = _keys[i].currentContext?.findRenderObject();
        if (box is RenderBox && box.hasSize && box.localToGlobal(Offset.zero).dy <= line) active = i;
      }
    }
    if (pos.pixels >= pos.maxScrollExtent - 4) active = _keys.length - 1;

    if (active != _active || (progress - _progress).abs() > 0.004) {
      final changed = active != _active;
      setState(() {
        _active = active;
        _progress = progress;
      });
      if (changed) _revealChip(active);
    }
  }

  void _revealChip(int i) {
    final ctx = _chipKeys[i].currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx, alignment: 0.5, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  void _jumpTo(int i) {
    final ctx = _keys[i].currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx, alignment: 0.04, duration: const Duration(milliseconds: 420), curve: Curves.easeInOutCubic);
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(FirebaseAuth.instance.currentUser == null ? '/inregistrare' : '/');
    }
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(ClipboardData(text: '${Uri.base.origin}${doc.route}'));
    if (!mounted) return;
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  int get _readMinutes {
    final words = doc.sections.fold<int>(0, (n, s) => n + s.body.split(RegExp(r'\s+')).length);
    return (words / 180).ceil().clamp(1, 60);
  }

  String _fix(String s) => s.replaceAll('iMeditatii', 'iMeditații');

  @override
  Widget build(BuildContext context) {
    return StyleBuilder(
      builder: (context, s) => s.isClean ? _buildClean(MediaQuery.of(context).size.width < 900) : _buildRetro(),
    );
  }

  // ===========================================================================
  // CLEAN
  // ===========================================================================
  Widget _buildClean(bool isMobile) {
    final content = SingleChildScrollView(
      key: _viewportKey,
      controller: _scroll,
      padding: EdgeInsets.fromLTRB(isMobile ? 14 : 0, isMobile ? 20 : 44, isMobile ? 14 : 28, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cHeader(isMobile),
          SizedBox(height: isMobile ? 20 : 28),
          _cSummary(isMobile),
          const SizedBox(height: 16),
          _cText(isMobile),
          SizedBox(height: isMobile ? 24 : 40),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: Pb.page,
      body: Column(
        children: [
          const CustomNavbar(),
          Expanded(
            child: HomeSky(
              armies: false,
              blockers: [_mainKey],
              child: KeyedSubtree(
                key: _mainKey,
                child: isMobile
                    ? Column(children: [_cChipStrip(), Expanded(child: content)])
                    : Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1180),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 320, child: _cSidePanel()),
                              Expanded(child: content),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ header
  /// Which document it is and how long, straight on the sky.
  Widget _cHeader(bool isMobile) => HomeTitle(
        narrow: isMobile,
        above: isMobile ? HomeBack(text: 'Înapoi', onTap: _goBack) : null,
        title: doc.title,
        text: '${doc.intro} Actualizat la $_updatedClean, cam $_readMinutes min de citit.',
        actions: [
          HomeSegments(
            labels: const ['Termeni', 'Confidențialitate'],
            selected: doc.route == _termsDoc.route ? 0 : 1,
            onSky: true,
            onPick: (i) => context.go(i == 0 ? _termsDoc.route : _privacyDoc.route),
          ),
          HomeIcon(_copied ? Icons.check : Icons.link, tip: _copied ? 'Link copiat' : 'Copiază linkul', onTap: _copyLink, onSky: true, size: 42),
        ],
      );

  // ------------------------------------------------------------------ summary
  Widget _cSummary(bool isMobile) {
    Widget point((IconData, String) p) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(top: 1), child: Icon(p.$1, size: 20, color: Pb.link)),
            const SizedBox(width: 11),
            Expanded(child: Text(p.$2, style: TextStyle(fontSize: 14.5, color: Pb.text, height: 1.5))),
          ],
        );
    return HomeCard(
      padding: EdgeInsets.fromLTRB(isMobile ? 18 : 28, 18, isMobile ? 18 : 28, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Pe scurt', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: Pb.text)),
          const SizedBox(height: 12),
          if (isMobile)
            for (final (i, p) in doc.summary.indexed) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 12), child: point(p))
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, p) in doc.summary.indexed) ...[if (i > 0) const SizedBox(width: 24), Expanded(child: point(p))],
              ],
            ),
          const SizedBox(height: 14),
          Text('Rezumat orientativ; textul complet de mai jos este cel care contează.', style: TextStyle(fontSize: 13.5, color: Pb.muted)),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ the text
  // Body text: plain paragraphs, plus "• Label: text" lines shown as a list.
  List<Widget> _cBody(String body) {
    final out = <Widget>[];
    final style = TextStyle(fontSize: 16, color: Pb.text, height: 1.68);
    for (final raw in _fix(body).split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) {
        out.add(const SizedBox(height: 10));
      } else if (line.startsWith('•')) {
        final text = line.substring(1).trim();
        final cut = text.indexOf(':');
        out.add(Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 11, right: 12, left: 4),
                child: Container(width: 6, height: 6, decoration: BoxDecoration(color: Pb.link, shape: BoxShape.circle)),
              ),
              Expanded(
                child: SelectableText.rich(
                  TextSpan(
                    style: style,
                    children: cut < 0
                        ? [TextSpan(text: text)]
                        : [
                            TextSpan(text: text.substring(0, cut + 1), style: const TextStyle(fontWeight: FontWeight.w600)),
                            TextSpan(text: text.substring(cut + 1)),
                          ],
                  ),
                ),
              ),
            ],
          ),
        ));
      } else {
        out.add(SelectableText(line, style: style));
      }
    }
    return out;
  }

  Widget _cNumber(int i, {double size = 30, bool on = false}) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: on ? HomeInk.solid : HomeInk.green.withOpacity(0.13), borderRadius: BorderRadius.circular(size * 0.32)),
        child: Text('${i + 1}', style: TextStyle(fontSize: size * 0.48, fontWeight: FontWeight.w700, color: on ? Colors.white : Pb.link)),
      );

  /// The whole document on one card, the way a lesson is.
  Widget _cText(bool isMobile) => HomeCard(
        padding: EdgeInsets.fromLTRB(isMobile ? 18 : 36, isMobile ? 20 : 32, isMobile ? 18 : 36, isMobile ? 22 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, s) in doc.sections.indexed)
              Padding(
                key: _keys[i],
                padding: const EdgeInsets.only(bottom: 34),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _cNumber(i),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              s.title,
                              style: TextStyle(fontSize: isMobile ? 20 : 23, fontWeight: FontWeight.w700, color: Pb.text, letterSpacing: -0.4, height: 1.3),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ..._cBody(s.body),
                  ],
                ),
              ),
            Container(height: 1, color: Pb.border),
            const SizedBox(height: 22),
            Text('Dacă ceva nu e clar, scrie-ne la adresa de suport afișată pe platformă.', style: TextStyle(fontSize: 15, color: Pb.muted, height: 1.5)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                PbButton(text: 'Am înțeles', onPressed: _goBack),
                AppLink(
                  to: doc.otherRoute,
                  child: PbButton(text: doc.otherTitle, variant: PbVariant.outlineSecondary, onPressed: () => context.go(doc.otherRoute)),
                ),
              ],
            ),
          ],
        ),
      );

  // ------------------------------------------------------------------ contents (desktop)
  Widget _cTocRow(int i) {
    final active = i == _active;
    return HomeTap(
      onTap: () => _jumpTo(i),
      builder: (h) => Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: active ? HomeInk.green.withOpacity(0.12) : (h ? HomeInk.hover : HomeInk.hover.withOpacity(0)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 24,
              child: Text('${i + 1}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.35, color: active ? Pb.link : Pb.muted)),
            ),
            Expanded(
              child: Text(
                doc.sections[i].title,
                style: TextStyle(fontSize: 14.5, height: 1.35, fontWeight: active ? FontWeight.w600 : FontWeight.w500, color: active || h ? Pb.text : Pb.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cSidePanel() {
    final pct = (_progress * 100).round();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 48, 20, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(alignment: Alignment.centerLeft, child: HomeBack(text: 'Înapoi', onTap: _goBack)),
          const SizedBox(height: 16),
          HomeCard(
            padding: const EdgeInsets.fromLTRB(10, 16, 10, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  child: Row(
                    children: [
                      Expanded(child: Text('Cuprins', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Pb.text))),
                      Text('$pct%', style: TextStyle(fontSize: 13.5, color: Pb.muted)),
                    ],
                  ),
                ),
                for (var i = 0; i < doc.sections.length; i++) _cTocRow(i),
                Padding(padding: const EdgeInsets.fromLTRB(10, 10, 10, 0), child: HomeProgress(_progress.clamp(0.0, 1.0), height: 6)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ contents (phone)
  Widget _cChipStrip() => SingleChildScrollView(
        controller: _chipScroll,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 4),
        child: Row(
          children: [
            for (var i = 0; i < doc.sections.length; i++)
              Padding(
                key: _chipKeys[i],
                padding: const EdgeInsets.only(right: 8),
                child: HomeChip('${i + 1}. ${doc.sections[i].title}', selected: i == _active, onSky: true, onTap: () => _jumpTo(i)),
              ),
          ],
        ),
      );

  // ===========================================================================
  // RETRO (unchanged look)
  // ===========================================================================
  Widget _retroSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.ink, letterSpacing: 1.2),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.ink, width: 3),
              boxShadow: const [BoxShadow(color: AppColors.ink, offset: Offset(4, 4))],
            ),
            child: Text(
              content,
              style: const TextStyle(fontSize: 18, color: AppColors.ink, fontWeight: FontWeight.w600, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetro() {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: AppLink(to: '/inregistrare', child: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink, size: 32),
          onPressed: () => context.go('/inregistrare'),
        )),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: AppColors.ink, height: 3),
        ),
        title: Text(
          doc.retroBar,
          style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.ink, letterSpacing: 2.0),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: _LRetroBlock(
              bgColor: AppColors.cloud,
              padding: 40,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(color: doc.retroBadgeBg, border: Border.all(color: AppColors.ink, width: 2)),
                    child: Text(
                      doc.retroBadge,
                      style: TextStyle(color: doc.retroBadgeFg, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1.5),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    doc.retroTitle,
                    style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: AppColors.ink, letterSpacing: 1.0),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    _updatedRetro,
                    style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 48),
                  for (final s in doc.sections) _retroSection(s.retroTitle, s.body),
                  const SizedBox(height: 32),
                  Container(height: 3, color: AppColors.ink),
                  const SizedBox(height: 32),
                  AppLink(to: '/inregistrare', child: _LRetroButton(
                    text: 'ACKNOWLEDGE & RETURN',
                    isFullWidth: true,
                    bgColor: AppColors.sky,
                    textColor: AppColors.ink,
                    onPressed: () => context.go('/inregistrare'),
                  )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// SMALL PIECES
// =============================================================================
class _LHover extends StatefulWidget {
  final Widget Function(bool hover) builder;
  final VoidCallback? onTap;

  const _LHover({required this.builder, this.onTap});

  @override
  State<_LHover> createState() => _LHoverState();
}

class _LHoverState extends State<_LHover> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final child = widget.builder(_hover);
    return MouseRegion(
      cursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: widget.onTap == null
          ? child
          : GestureDetector(behavior: HitTestBehavior.opaque, onTap: widget.onTap, child: child),
    );
  }
}

class _LRetroBlock extends StatelessWidget {
  final Widget child;
  final Color bgColor;
  final double padding;
  final double shadowOffset;
  final Color borderColor;

  const _LRetroBlock({
    required this.child,
    this.bgColor = Colors.white,
    this.padding = 24.0,
    this.shadowOffset = 6.0,
    this.borderColor = AppColors.ink,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: borderColor, width: 3),
        boxShadow: [
          BoxShadow(color: AppColors.ink, offset: Offset(shadowOffset, shadowOffset), blurRadius: 0),
        ],
      ),
      padding: EdgeInsets.all(padding),
      child: child,
    );
  }
}

class _LRetroButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Color bgColor;
  final Color textColor;
  final bool isFullWidth;

  const _LRetroButton({
    required this.text,
    required this.onPressed,
    this.bgColor = AppColors.sunset,
    this.textColor = Colors.white,
    this.isFullWidth = false,
  });

  @override
  State<_LRetroButton> createState() => _LRetroButtonState();
}

class _LRetroButtonState extends State<_LRetroButton> {
  bool isPressed = false;
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => isPressed = true),
        onTapUp: (_) {
          setState(() => isPressed = false);
          widget.onPressed();
        },
        onTapCancel: () => setState(() => isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: widget.isFullWidth ? double.infinity : null,
          transform: Matrix4.translationValues(
            isPressed ? 4.0 : (isHovered ? -2.0 : 0.0),
            isPressed ? 4.0 : (isHovered ? -2.0 : 0.0),
            0,
          ),
          decoration: BoxDecoration(
            color: widget.bgColor,
            border: Border.all(color: AppColors.ink, width: 3),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink,
                offset: isPressed ? const Offset(0, 0) : const Offset(6, 6),
                blurRadius: 0,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: Text(
            widget.text.toUpperCase(),
            textAlign: TextAlign.center,
            style: TextStyle(color: widget.textColor, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// THE TEXT
// =============================================================================
const _LegalDoc _termsDoc = _LegalDoc(
  route: '/termeni-si-conditii',
  otherRoute: '/politica-confidentialitate',
  otherTitle: 'Politica de confidențialitate',
  title: 'Termeni și condiții',
  badge: 'Acord de utilizare',
  badgeIcon: Icons.description_outlined,
  accent: _lGreen,
  intro: 'Regulile după care funcționează iMeditații, pentru elevi și pentru profesori. '
      'Creând un cont, confirmi că le-ai citit și că ești de acord cu ele.',
  summary: [
    (Icons.storefront_outlined, 'iMeditații este un intermediar. Profesorii sunt independenți, nu angajații platformei.'),
    (Icons.payments_outlined, 'Plățile se fac doar prin platformă, prin Stripe. Ocolirea lor duce la suspendarea contului.'),
    (Icons.receipt_long_outlined, 'Profesorii își declară singuri veniturile și își plătesc taxele.'),
  ],
  retroBar: 'TERMS OF SERVICE',
  retroBadge: 'OFFICIAL SYSTEM DOCUMENT',
  retroBadgeBg: AppColors.mustard,
  retroBadgeFg: AppColors.ink,
  retroTitle: 'USER AGREEMENT',
  sections: [
    _LegalSection(
      '1. SYSTEM ACCESS',
      'Acceptarea termenilor',
      Icons.handshake_outlined,
      "Acest document reprezintă un acord legal între dumneavoastră (în calitate de utilizator, profesor sau elev) și platforma iMeditatii. Prin crearea unui cont și utilizarea serviciilor noastre, confirmați că ați citit, ați înțeles și acceptați integral acești Termeni și Condiții. Dacă nu sunteți de acord, vă rugăm să nu utilizați platforma.",
    ),
    _LegalSection(
      '2. PLATFORM STATUS',
      'Rolul platformei',
      Icons.storefront_outlined,
      "iMeditatii funcționează exclusiv ca un furnizor de tehnologie și intermediar (marketplace). Noi punem la dispoziție o infrastructură digitală pentru ca elevii și profesorii să poată comunica, partaja resurse și desfășura apeluri video. iMeditatii nu este angajatorul profesorilor înregistrați pe platformă. Fiecare profesor activează ca un profesionist independent.",
    ),
    _LegalSection(
      '3. USER VERIFICATION',
      'Conturi și verificare',
      Icons.verified_user_outlined,
      "Utilizatorii se obligă să furnizeze informații reale, precise și complete. Conturile de profesor sunt supuse unui proces de verificare internă înainte de a deveni active pe platformă. Ne rezervăm dreptul de a respinge sau suspenda orice cont care prezintă informații false sau care încalcă standardele noastre de calitate.",
    ),
    _LegalSection(
      '4. TRANSACTIONS',
      'Plăți și comisioane',
      Icons.payments_outlined,
      "Toate tranzacțiile financiare sunt procesate în mod securizat prin partenerul nostru, Stripe. Elevii achită contravaloarea ședințelor direct prin platformă. iMeditatii va reține un comision de administrare și procesare din suma achitată, restul fiind transferat direct în contul bancar al profesorului.\n\nProfesorii sunt unici responsabili pentru declararea veniturilor obținute și plata taxelor și impozitelor aferente conform legislației fiscale din România.",
    ),
    _LegalSection(
      '5. SYSTEM RULES',
      'Reguli de conduită',
      Icons.gavel,
      "Ne dorim o comunitate sigură și respectuoasă. Este strict interzisă utilizarea unui limbaj licențios, hărțuirea, discriminarea sau partajarea de conținut inadecvat. De asemenea, încercarea de a ocoli sistemul de plăți al platformei (ex. solicitarea plății în numerar sau prin alte aplicații) va duce la suspendarea permanentă a conturilor implicate.",
    ),
    _LegalSection(
      '6. LIMITATIONS',
      'Limitarea răspunderii',
      Icons.info_outline,
      "Deși depunem eforturi constante pentru a asigura calitatea profesorilor, iMeditatii nu garantează obținerea unor anumite note sau rezultate academice. Responsabilitatea actului educațional revine profesorului, iar responsabilitatea asimilării informației revine elevului. Nu răspundem pentru eventualele întreruperi de funcționare cauzate de furnizorii de internet sau forță majoră.",
    ),
  ],
);

const _LegalDoc _privacyDoc = _LegalDoc(
  route: '/politica-confidentialitate',
  otherRoute: '/termeni-si-conditii',
  otherTitle: 'Termeni și condiții',
  title: 'Politica de confidențialitate',
  badge: 'Conform GDPR',
  badgeIcon: Icons.shield_outlined,
  accent: _lBlue,
  intro: 'Ce date colectăm, de ce le folosim, cu cine le împărțim și ce drepturi ai asupra lor.',
  summary: [
    (Icons.block, 'Nu vindem, nu închiriem și nu comercializăm datele tale personale.'),
    (Icons.credit_card_off_outlined, 'Detaliile bancare sunt colectate de Stripe și nu sunt stocate pe serverele noastre.'),
    (Icons.delete_outline, 'Poți cere oricând ștergerea permanentă a contului și a datelor asociate.'),
  ],
  retroBar: 'PRIVACY POLICY',
  retroBadge: 'GDPR COMPLIANT',
  retroBadgeBg: AppColors.forest,
  retroBadgeFg: Colors.white,
  retroTitle: 'DATA DIRECTIVE',
  sections: [
    _LegalSection(
      '1. DATA COLLECTION',
      'Ce date colectăm',
      Icons.badge_outlined,
      "Când vă creați un cont pe iMeditatii, colectăm informații cu caracter personal precum: numele complet, adresa de email, numărul de telefon și, opțional, fotografia de profil. Pentru procesarea plăților, detaliile bancare sunt colectate direct de procesatorul nostru securizat (Stripe) și nu sunt stocate pe serverele noastre.",
    ),
    _LegalSection(
      '2. DATA USAGE',
      'Cum folosim datele',
      Icons.settings_suggest_outlined,
      "Datele dumneavoastră sunt utilizate exclusiv pentru a asigura buna funcționare a platformei. Aceasta include: crearea și administrarea contului, facilitarea comunicării (chat și apeluri video) între elevi și profesori, procesarea plăților, afișarea profilului public (pentru profesori) și trimiterea de notificări legate de activitatea contului.",
    ),
    _LegalSection(
      '3. SYSTEM SECURITY',
      'Securitatea datelor',
      Icons.lock_outline,
      "Siguranța datelor dumneavoastră este o prioritate. Folosim infrastructura securizată Firebase (operată de Google) pentru stocarea bazei de date. Toate comunicațiile și datele transferate între dispozitivul dumneavoastră și serverele noastre sunt criptate (SSL/TLS).",
    ),
    _LegalSection(
      '4. THIRD-PARTY SHARING',
      'Partajarea cu terți',
      Icons.share_outlined,
      "Nu vindem, nu închiriem și nu comercializăm datele dumneavoastră personale. Informațiile sunt partajate doar cu parteneri de încredere esențiali funcționării serviciului, precum Stripe (pentru procesarea plăților) și Google Firebase (pentru găzduire cloud), ambii fiind conformi cu reglementările GDPR.",
    ),
    _LegalSection(
      '5. USER RIGHTS',
      'Drepturile tale',
      Icons.how_to_reg_outlined,
      "Conform Regulamentului General privind Protecția Datelor (GDPR), aveți următoarele drepturi:\n• Dreptul de acces: Puteți solicita un raport cu datele pe care le deținem despre dumneavoastră.\n• Dreptul la rectificare: Puteți corecta datele inexacte din secțiunea 'Editează profil'.\n• Dreptul la ștergere ('Dreptul de a fi uitat'): Puteți solicita oricând ștergerea permanentă a contului și a datelor asociate.\n\nPentru exercitarea acestor drepturi, ne puteți contacta la adresa de email de suport afișată pe platformă.",
    ),
  ],
);
