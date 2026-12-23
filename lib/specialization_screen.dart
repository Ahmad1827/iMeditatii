import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';

import 'app_link.dart';
import 'app_colors.dart';
import 'custom_navbar.dart' show CustomNavbar;
import 'home_ambient.dart' show HomeSky;
import 'retro_widgets.dart';
import 'sticky_footer.dart';
import 'ui_components.dart' show StyleBuilder, Pb;
import 'clean_kit.dart' show CkAvatar, CkFooter, ckSubjectColor;
import 'home_kit.dart';

class SpecializationScreen extends StatefulWidget {
  const SpecializationScreen({super.key});

  @override
  State<SpecializationScreen> createState() => _SpecializationScreenState();
}

class _SpecializationScreenState extends State<SpecializationScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _category = 'TOATE';
  String _query = '';

  // Created once, so typing in search doesn't re-subscribe to Firestore.
  late final Stream<QuerySnapshot> _teachers =
      FirebaseFirestore.instance.collection('teachers').where('active', isEqualTo: true).snapshots();

  static const _categories = {'TOATE': 'Toate', 'REAL': 'Real', 'UMAN': 'Uman'};

  final List<Map<String, dynamic>> _disciplines = [
    {"name": "Matematică", "category": "REAL", "icon": Icons.functions, "color": AppColors.sunset, "desc": "Algebră, geometrie, analiză și pregătire pentru bacalaureat.", "tag": "Bac și gimnaziu"},
    {"name": "Informatică", "category": "REAL", "icon": Icons.data_object, "color": AppColors.forest, "desc": "Algoritmi în C++, structuri de date și olimpiadă.", "tag": "C++ și algoritmi"},
    {"name": "Fizică", "category": "REAL", "icon": Icons.bolt, "color": AppColors.sunset, "desc": "Mecanică, termodinamică, electricitate și optică.", "tag": "Real și tehnic"},
    {"name": "Chimie", "category": "REAL", "icon": Icons.science, "color": AppColors.sky, "desc": "Chimie organică, anorganică și admitere la Medicină.", "tag": "Medicină și bac"},
    {"name": "Biologie", "category": "REAL", "icon": Icons.eco, "color": AppColors.forest, "desc": "Anatomie, genetică și biologie vegetală.", "tag": "Medicină și bac"},
    {"name": "Limba Română", "category": "UMAN", "icon": Icons.menu_book, "color": AppColors.sky, "desc": "Gramatică, eseuri de literatură și bacalaureat.", "tag": "Bac și evaluare"},
    {"name": "Engleză", "category": "UMAN", "icon": Icons.language, "color": AppColors.mustard, "desc": "Gramatică, conversație, Cambridge și TOEFL.", "tag": "Cambridge și IELTS"},
    {"name": "Franceză", "category": "UMAN", "icon": Icons.translate, "color": AppColors.mustard, "desc": "Grammaire, vocabulaire și DELF/DALF.", "tag": "DELF / DALF"},
    {"name": "Istorie", "category": "UMAN", "icon": Icons.account_balance, "color": AppColors.sunset, "desc": "Istoria românilor, istorie universală și bac.", "tag": "Bacalaureat"},
    {"name": "Geografie", "category": "UMAN", "icon": Icons.public, "color": AppColors.sky, "desc": "Geografia României, a Europei și a lumii.", "tag": "Bacalaureat"},
  ];

  // ---- clean state
  final ScrollController _scroll = ScrollController();
  bool _hidden = false;
  final GlobalKey _topKey = GlobalKey();
  final GlobalKey _mainKey = GlobalKey();
  final GlobalKey _footKey = GlobalKey();

  @override
  void dispose() {
    _searchController.dispose();
    _scroll.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _query.toLowerCase();
    return _disciplines.where((d) {
      final catOk = _category == 'TOATE' || d['category'] == _category;
      final queryOk = q.isEmpty ||
          (d['name'] as String).toLowerCase().contains(q) ||
          (d['desc'] as String).toLowerCase().contains(q) ||
          (d['tag'] as String).toLowerCase().contains(q);
      return catOk && queryOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return StyleBuilder(
      builder: (context, s) {
        if (s.isClean) return _buildClean(MediaQuery.of(context).size.width < 900);
        return RetroPage(
          footerSubtitle: 'Alege o materie și lucrează direct cu un mentor.',
          builder: (context, m) => [_header(m), _grid(m)],
        );
      },
    );
  }

  // ===========================================================================
  // CLEAN: the title on the sky with the teachers beside it, a card a subject
  // ===========================================================================
  List<Map<String, dynamic>> _teachersFor(List<Map<String, dynamic>> all, String subject) {
    final n = subject.toLowerCase();
    return all.where((t) => '${t['subject'] ?? ''}'.toLowerCase().contains(n)).toList();
  }

  Widget _buildClean(bool isMobile) {
    Widget box(Widget child) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1208),
            child: Padding(padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 28), child: child),
          ),
        );

    return Scaffold(
      backgroundColor: Pb.page,
      body: Column(
        children: [
          const CustomNavbar(),
          Expanded(
            child: HomeSky(
              blockers: [_topKey, _mainKey, _footKey],
              cardsHidden: _hidden,
              onToggleCards: () => setState(() => _hidden = !_hidden),
              hideLabel: 'Ascunde materiile',
              showLabel: 'Arată materiile',
              smallToggle: true,
              child: StreamBuilder<QuerySnapshot>(
                stream: _teachers,
                builder: (context, snap) {
                  final teachers = (snap.data?.docs ?? []).map((d) => d.data() as Map<String, dynamic>).toList();
                  final loading = !snap.hasData;
                  return StickyFooterScroll(
                    controller: _scroll,
                    body: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: isMobile ? 56 : 44),
                        box(KeyedSubtree(key: _topKey, child: HomeReveal(child: _cHero(teachers, loading, isMobile)))),
                        SizedBox(height: isMobile ? 20 : 28),
                        box(KeyedSubtree(key: _mainKey, child: HomeReveal(delayMs: 70, child: _cGrid(teachers, loading, isMobile)))),
                        SizedBox(height: isMobile ? 20 : 32),
                      ],
                    ),
                    footer: KeyedSubtree(key: _footKey, child: CkFooter(isMobile: isMobile)),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cHero(List<Map<String, dynamic>> teachers, bool loading, bool isMobile) => HomeTitle(
        narrow: isMobile,
        title: 'Găsește-ți profesorul',
        text: 'Alege materia, compară profesorii după preț, experiență și recenzii, apoi scrie-i direct. Meditații 1 la 1, online.',
        side: _cTeachers(teachers, loading),
        sideWidth: 330,
      );

  /// Who teaches here: the faces, and that each one was checked.
  Widget _cTeachers(List<Map<String, dynamic>> teachers, bool loading) {
    final shown = teachers.take(6).toList();
    final more = teachers.length - shown.length;
    return HomeCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loading ? 'Profesorii noștri' : (teachers.length == 1 ? 'Un profesor activ' : '${teachers.length}${teachers.length >= 20 ? ' de' : ''} profesori activi'),
            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: Pb.text),
          ),
          const SizedBox(height: 12),
          if (loading)
            const SizedBox(height: 40, child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Pb.primary))))
          else if (shown.isEmpty)
            Text('Primii profesori apar aici în curând.', style: TextStyle(fontSize: 14, color: Pb.muted))
          else
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final t in shown)
                  Tooltip(
                    message: '${t['name'] ?? 'Profesor'}, ${t['subject'] ?? ''}',
                    child: CkAvatar(name: '${t['name'] ?? ''}', image: '${t['image'] ?? ''}', size: 40, color: ckSubjectColor('${t['subject'] ?? ''}')),
                  ),
                if (more > 0)
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: Pb.gray, shape: BoxShape.circle),
                    child: Text('+$more', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Pb.muted)),
                  ),
              ],
            ),
          const SizedBox(height: 12),
          Text('Un administrator verifică fiecare profil înainte să apară aici.', style: TextStyle(fontSize: 13.5, color: Pb.muted, height: 1.45)),
        ],
      ),
    );
  }

  /// One card over the subjects: what kind, and the search.
  Widget _cToolbar(bool isMobile) {
    final kinds = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: HomeSegments(
        labels: [for (final e in _categories.entries) '${e.value}  ${_disciplines.where((d) => e.key == 'TOATE' || d['category'] == e.key).length}'],
        tips: [..._categories.values],
        selected: _categories.keys.toList().indexOf(_category),
        onPick: (i) => setState(() => _category = _categories.keys.elementAt(i)),
      ),
    );
    final search = TextField(
      controller: _searchController,
      onChanged: (v) => setState(() => _query = v.trim()),
      style: TextStyle(fontSize: 14.5, color: Pb.text),
      cursorColor: Pb.link,
      decoration: homeSearch('Caută o materie sau un examen').copyWith(
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                tooltip: 'Șterge căutarea',
                icon: Icon(Icons.close, size: 17, color: Pb.muted),
                splashRadius: 16,
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
      ),
    );
    return HomeCard(
      padding: const EdgeInsets.all(12),
      child: isMobile
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [search, const SizedBox(height: 10), Align(alignment: Alignment.centerLeft, child: kinds)])
          : Row(children: [Expanded(child: Align(alignment: Alignment.centerLeft, child: kinds)), const SizedBox(width: 16), SizedBox(width: 320, child: search)]),
    );
  }

  Widget _cGrid(List<Map<String, dynamic>> teachers, bool loading, bool isMobile) {
    final list = _filtered;
    final Widget cards;
    if (list.isEmpty) {
      cards = Container(
        padding: const EdgeInsets.all(28),
        decoration: HomeDeco(),
        child: Column(
          children: [
            Icon(Icons.search_off, size: 34, color: Pb.muted),
            const SizedBox(height: 10),
            Text('Nicio materie găsită.', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Pb.text)),
            const SizedBox(height: 4),
            Text('Încearcă alt cuvânt sau alege „Toate”.', style: TextStyle(fontSize: 13.5, color: Pb.muted)),
          ],
        ),
      );
    } else {
      cards = LayoutBuilder(builder: (context, box) {
          final cols = box.maxWidth > 900 ? 3 : (box.maxWidth > 560 ? 2 : 1);
          const gap = 16.0;
          final w = (box.maxWidth - gap * (cols - 1)) / cols;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final d in list)
                SizedBox(
                  width: w,
                  child: AppLink(to: '/materii/${Uri.encodeComponent(d['name'] as String)}', child: _SubjectCard(
                    icon: d['icon'] as IconData,
                    title: d['name'] as String,
                    tag: d['tag'] as String,
                    desc: d['desc'] as String,
                    color: ckSubjectColor(d['name'] as String),
                    teachers: _teachersFor(teachers, d['name'] as String),
                    loading: loading,
                    onTap: () => context.go('/materii/${Uri.encodeComponent(d['name'] as String)}', extra: d),
                  )),
                ),
            ],
          );
        });
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [_cToolbar(isMobile), SizedBox(height: isMobile ? 14 : 20), cards],
    );
  }

  // ===========================================================================
  // RETRO — original layout
  // ===========================================================================
  Widget _header(bool m) {
    return RetroSection(
      padding: EdgeInsets.fromLTRB(Retro.gutter(m), m ? 24 : 44, Retro.gutter(m), 0),
      child: Column(
        children: [
          RetroSectionHeader(
            title: 'Alege materia',
            subtitle: 'Găsește mentorul potrivit și programează o sesiune 1-la-1.',
            isMobile: m,
          ),
          const SizedBox(height: 24),
          _searchField(m),
          const SizedBox(height: 16),
          _filters(),
        ],
      ),
    );
  }

  Widget _searchField(bool m) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          border: Retro.border,
          boxShadow: [BoxShadow(color: AppColors.shadow, offset: const Offset(4, 4))],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            Icon(Icons.search, color: AppColors.ink, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v.trim()),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
                cursorColor: AppColors.ink,
                decoration: InputDecoration(
                  hintText: 'Caută o materie sau un cuvânt cheie',
                  hintStyle: Retro.body(m ? 14 : 15),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            if (_query.isNotEmpty)
              IconButton(
                tooltip: 'Șterge căutarea',
                icon: Icon(Icons.clear, color: AppColors.ink, size: 20),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _filters() {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: _categories.entries.map((e) {
        final selected = _category == e.key;
        return Semantics(
          button: true,
          selected: selected,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => setState(() => _category = e.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? Retro.strong : AppColors.cardBg,
                  border: Border.all(color: AppColors.border, width: 2),
                  boxShadow: [
                    BoxShadow(color: AppColors.shadow, offset: selected ? const Offset(1, 1) : const Offset(3, 3)),
                  ],
                ),
                child: Text(
                  e.value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: selected ? Retro.onStrong : AppColors.ink,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _grid(bool m) {
    final list = _filtered;

    return RetroSection(
      padding: EdgeInsets.fromLTRB(Retro.gutter(m), m ? 24 : 36, Retro.gutter(m), 0),
      child: list.isEmpty
          ? _emptyState()
          : StreamBuilder<QuerySnapshot>(
              stream: _teachers,
              builder: (context, snap) {
                final subjects = (snap.data?.docs ?? [])
                    .map((doc) => ((doc.data() as Map<String, dynamic>)['subject'] ?? '').toString().toLowerCase())
                    .toList();

                return RetroGrid(
                  minItemWidth: 300,
                  spacing: m ? 16 : 24,
                  children: list.map((d) {
                    final name = d['name'] as String;
                    final count = subjects.where((s) => s.contains(name.toLowerCase())).length;
                    return AppLink(to: '/materii/${Uri.encodeComponent(name)}', child: RetroSubjectCard(
                      icon: d['icon'] as IconData,
                      color: d['color'] as Color,
                      title: name,
                      tag: d['tag'] as String,
                      description: d['desc'] as String,
                      badge: _countBadge(count, loading: !snap.hasData),
                      cta: 'Vezi mentorii',
                      isMobile: m,
                      onTap: () => context.go('/materii/${Uri.encodeComponent(name)}', extra: d),
                    ));
                  }).toList(),
                );
              },
            ),
    );
  }

  Widget _countBadge(int count, {required bool loading}) {
    if (loading) return RetroTag('…', color: AppColors.cardBg);
    if (count == 0) return RetroTag('Niciun mentor încă', color: AppColors.cardBg, textColor: AppColors.textMuted);
    return RetroTag(count == 1 ? '1 mentor' : '$count mentori', color: AppColors.forest, dot: Retro.mint);
  }

  Widget _emptyState() {
    return Center(
      child: RetroBlock(
        bgColor: AppColors.cloud,
        padding: 28,
        shadowOffset: 4,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 44, color: AppColors.textMuted),
            const SizedBox(height: 12),
            Text('Nicio materie găsită.', style: Retro.title(17)),
            const SizedBox(height: 4),
            Text('Încearcă alt cuvânt sau alege „Toate”.', style: Retro.body(14)),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Clean helpers
// =============================================================================
class _SubjectCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String tag;
  final String desc;
  final Color color;
  final List<Map<String, dynamic>> teachers;
  final bool loading;
  final VoidCallback onTap;

  const _SubjectCard({
    required this.icon,
    required this.title,
    required this.tag,
    required this.desc,
    required this.color,
    required this.teachers,
    required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final n = teachers.length;
    final faces = teachers.take(3).toList();
    return HomeTap(
      onTap: onTap,
      press: 0.98,
      builder: (h) => Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
        decoration: HomeDeco(color: h ? Color.alphaBlend(HomeInk.hover, HomeInk.card) : null),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: color.withOpacity(0.13), borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, size: 22, color: Pb.ink(color)),
                ),
                const SizedBox(width: 13),
                Expanded(child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Pb.text, height: 1.25))),
                AnimatedSlide(
                  duration: const Duration(milliseconds: 160),
                  curve: homeEase,
                  offset: h ? const Offset(0.2, 0) : Offset.zero,
                  child: Icon(Icons.arrow_forward, size: 18, color: h ? Pb.text : Pb.muted),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(14) * 1.45 * 2, // two lines, so the cards in a row end together
              child: Text(desc, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, color: Pb.muted, height: 1.45)),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 28,
              child: Row(
                children: [
                  if (faces.isNotEmpty) ...[
                    SizedBox(
                      width: 28.0 + (faces.length - 1) * 20,
                      child: Stack(
                        children: [
                          for (final (i, t) in faces.indexed)
                            Positioned(
                              left: i * 20.0,
                              child: Container(
                                decoration: BoxDecoration(color: HomeInk.card, shape: BoxShape.circle),
                                padding: const EdgeInsets.all(1.5),
                                child: CkAvatar(name: '${t['name'] ?? ''}', image: '${t['image'] ?? ''}', size: 25, color: color),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 9),
                  ],
                  Expanded(
                    child: Text(
                      loading ? 'Se încarcă…' : (n == 0 ? 'Niciun profesor încă' : (n == 1 ? 'Un profesor' : '$n profesori')),
                      style: TextStyle(fontSize: 13.5, fontWeight: n > 0 ? FontWeight.w600 : FontWeight.w400, color: n > 0 ? Pb.text : Pb.muted),
                    ),
                  ),
                  Text(tag, style: TextStyle(fontSize: 13, color: Pb.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
