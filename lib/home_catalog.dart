import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_colors.dart';
import 'app_link.dart';
import 'design_system.dart' show AppStyle;
import 'exercise_facets.dart' show hardStepColor;
import 'grade_label.dart';
import 'home_kit.dart';
import 'math_sheet.dart' show isMathSubject;
import 'resources_data.dart';
import 'ui_components.dart' show PbLineTab;

enum _Tab { exercises, lessons, leaders }

/// Problems, lessons and the leaderboard, on one card. What is typed or chosen
/// here stays here: a letter in the search builds this card again, not the page.
class HomeCatalog extends StatefulWidget {
  final List<Map<String, dynamic>>? exercises; // null while loading
  final Set<String> solved;
  final List<Map<String, dynamic>>? leaders; // null while loading
  final bool leadersError;

  const HomeCatalog({
    super.key,
    required this.exercises,
    required this.solved,
    required this.leaders,
    required this.leadersError,
  });

  @override
  State<HomeCatalog> createState() => _HomeCatalogState();
}

class _HomeCatalogState extends State<HomeCatalog> {
  static const int _rows = 7;

  final TextEditingController _search = TextEditingController();
  _Tab _tab = _Tab.exercises;
  String? _grade; // null: all
  String? _subject; // null: all

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _go(_Tab tab) => setState(() {
        if (tab == _tab) return;
        _tab = tab;
        _grade = null;
        _subject = null;
      });

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) => _card(box.maxWidth));

  Widget _card(double width) {
    final narrow = width < 600;
    final lessons = ResourcesData.allArticles;
    final exercises = widget.exercises;
    final leaders = _tab == _Tab.leaders;

    final tabs = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _tabButton(_Tab.exercises, 'Exerciții', exercises == null ? null : '${exercises.length}', narrow),
        _tabButton(_Tab.lessons, 'Lecții', '${lessons.length}', narrow),
        _tabButton(_Tab.leaders, 'Clasament', null, narrow),
      ],
    );

    final search = TextField(
      controller: _search,
      onChanged: (_) => setState(() {}),
      style: TextStyle(fontSize: 14.5, color: HomeInk.text),
      cursorColor: HomeInk.green,
      decoration: homeSearch(_tab == _Tab.lessons ? 'Caută o lecție' : 'Caută o problemă'),
    );

    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: HomeInk.line))),
            child: Padding(
              padding: EdgeInsets.fromLTRB(narrow ? 6 : 10, 8, 16, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      heightFactor: 1,
                      child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: tabs),
                    ),
                  ),
                  if (!narrow && !leaders)
                    Padding(padding: const EdgeInsets.only(bottom: 8), child: SizedBox(width: 220, child: search)),
                ],
              ),
            ),
          ),
          if (leaders) _leaderboard() else ..._list(narrow, search),
        ],
      ),
    );
  }

  Widget _tabButton(_Tab tab, String label, String? count, bool narrow) => Padding(
        padding: EdgeInsets.only(top: narrow ? 4 : 8, bottom: 0),
        child: PbLineTab(
          label: label,
          count: narrow ? null : count,
          selected: _tab == tab,
          color: HomeInk.green,
          labelStyle: TextStyle(fontSize: narrow ? 15 : 16, height: 1.7),
          onTap: () => _go(tab),
        ),
      );

  // ---------------------------------------------------------------- lists
  List<Widget> _list(bool narrow, Widget search) {
    final lessons = _tab == _Tab.lessons;
    final List<Map<String, dynamic>>? source = lessons ? ResourcesData.allArticles : widget.exercises;
    String subjectOf(Map<String, dynamic> e) => lessons ? AppStyle.sentence('${e['subject']}') : '${e['subject']}';

    final all = source ?? const <Map<String, dynamic>>[];
    final subjects = {for (final e in all) subjectOf(e)}.toList()..sort();
    final grades = source == null
        ? const ['9', '10', '11', '12', ...gradeSections]
        : ({for (final e in all) '${e['grade']}'}.toList()..sort(compareGrades));

    final q = _search.text.trim().toLowerCase();
    final found = <Map<String, dynamic>>[];
    var total = 0;
    for (final e in all) {
      if (_grade != null && '${e['grade']}' != _grade) continue;
      if (_subject != null && subjectOf(e) != _subject) continue;
      if (q.isNotEmpty && !'${e['title']} ${lessons ? e['desc'] : ''}'.toLowerCase().contains(q)) continue;
      total++;
      if (found.length < _rows) found.add(e);
    }

    final filters = Wrap(
      spacing: 14,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _Segments(
          labels: ['Toate', for (final g in grades) gradeRoman[g] ?? g],
          tips: ['Toate clasele', for (final g in grades) gradeTitle(g)],
          selected: _grade == null ? 0 : grades.indexOf(_grade!) + 1,
          onPick: (i) => setState(() => _grade = i == 0 ? null : grades[i - 1]),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final s in subjects)
              _SubjectChip(s, selected: _subject == s, onTap: () => setState(() => _subject = _subject == s ? null : s)),
          ],
        ),
      ],
    );

    final allPath = lessons ? '/resurse' : '/exercitii';
    return [
      Padding(
        padding: EdgeInsets.fromLTRB(narrow ? 14 : 20, 14, narrow ? 14 : 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [if (narrow) ...[search, const SizedBox(height: 12)], filters],
        ),
      ),
      if (source == null)
        for (var i = 0; i < _rows; i++) _RowGhost(i)
      else if (total == 0)
        const Padding(padding: EdgeInsets.fromLTRB(22, 22, 22, 30), child: HomeNote('Nimic nu se potrivește filtrelor.'))
      else
        for (var i = 0; i < found.length; i++) ...[
          if (i > 0) Container(height: 1, margin: EdgeInsets.only(left: narrow ? 50 : 58, right: narrow ? 14 : 22), color: HomeInk.line),
          lessons ? _lessonRow(found[i], i + 1, narrow) : _exerciseRow(found[i], narrow),
        ],
      const SizedBox(height: 6),
      Container(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: HomeInk.line))),
        padding: EdgeInsets.fromLTRB(narrow ? 18 : 22, 8, 10, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                source == null ? '' : '${found.length} din $total ${lessons ? 'lecții' : 'probleme'}',
                style: TextStyle(fontSize: 13.5, color: HomeInk.muted, fontFeatures: homeDigits),
              ),
            ),
            AppLink(to: allPath, child: HomeMore(text: lessons ? 'Toate lecțiile' : 'Toate problemele', onTap: () => context.go(allPath))),
          ],
        ),
      ),
    ];
  }

  Widget _exerciseRow(Map<String, dynamic> e, bool narrow) {
    final subject = '${e['subject']}';
    final grade = '${e['grade']}';
    final solved = widget.solved.contains('${subject}_${grade}_${e['id']}');
    final difficulty = '${e['difficulty'] ?? ''}';
    final kind = e['kind'] == 'cod' ? 'Cod' : (isMathSubject(subject) ? 'Pe foaie' : (e['kind'] == 'grila' ? 'Grilă' : 'Răspuns'));
    final to = '/exercitiu/${e['id']}?materie=${Uri.encodeComponent(subject)}&clasa=${Uri.encodeComponent(grade)}';

    return _row(
      to: to,
      narrow: narrow,
      lead: (h) => Icon(
        solved ? Icons.check_circle : (h ? Icons.play_circle_outline : Icons.radio_button_unchecked),
        size: 21,
        color: solved ? HomeInk.green : (h ? HomeInk.green : HomeInk.muted.withOpacity(0.42)),
      ),
      title: '${e['title']}',
      subject: subject,
      detail: [gradeTitle(grade), if (!narrow) kind],
      tail: difficulty.isEmpty ? null : _Difficulty(difficulty),
    );
  }

  Widget _lessonRow(Map<String, dynamic> a, int number, bool narrow) => _row(
        to: '/resurse/${a['id']}',
        narrow: narrow,
        lead: (h) => Text(
          '$number',
          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: h ? HomeInk.green : HomeInk.muted, fontFeatures: homeDigits),
        ),
        title: '${a['title']}',
        subject: AppStyle.sentence('${a['subject']}'),
        detail: [gradeTitle('${a['grade']}')],
        tail: Text('${a['readTime'] ?? ''}'.toLowerCase(), style: TextStyle(fontSize: 13.5, color: HomeInk.muted)),
      );

  Widget _row({
    required String to,
    required bool narrow,
    required Widget Function(bool hover) lead,
    required String title,
    required String subject,
    required List<String> detail,
    Widget? tail,
  }) =>
      AppLink(
        to: to,
        child: HomeTap(
          onTap: () => context.go(to),
          builder: (h) => Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: EdgeInsets.fromLTRB(narrow ? 8 : 14, 11, narrow ? 8 : 14, 11),
            decoration: BoxDecoration(color: h ? HomeInk.hover : null, borderRadius: BorderRadius.circular(13)),
            child: Row(
              children: [
                SizedBox(width: narrow ? 34 : 36, child: Align(alignment: Alignment.centerLeft, child: lead(h))),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: narrow ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: HomeInk.text, height: 1.35),
                      ),
                      const SizedBox(height: 3),
                      Text.rich(
                        TextSpan(children: [
                          TextSpan(text: subject, style: TextStyle(color: HomeInk.subject(subject), fontWeight: FontWeight.w500)),
                          for (final d in detail) TextSpan(text: '   $d'),
                        ]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13.5, color: HomeInk.muted),
                      ),
                    ],
                  ),
                ),
                if (tail != null) ...[const SizedBox(width: 12), tail],
              ],
            ),
          ),
        ),
      );

  // ---------------------------------------------------------------- leaderboard
  Widget _leaderboard() {
    final leaders = widget.leaders;
    final me = FirebaseAuth.instance.currentUser?.uid;

    final Widget body;
    if (me == null) {
      body = Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 6),
        child: Wrap(
          spacing: 16,
          runSpacing: 14,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const HomeNote('Intră în cont ca să vezi clasamentul.'),
            AppLink(to: '/login', child: HomeButton(text: 'Intră în cont', onTap: () => context.go('/login'))),
          ],
        ),
      );
    } else if (leaders == null) {
      body = Column(children: [for (var i = 0; i < 5; i++) _RowGhost(i)]);
    } else if (leaders.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 6),
        child: HomeNote(widget.leadersError
            ? 'Clasamentul nu poate fi încărcat acum.'
            : 'Încă nu e nimeni în clasament. Rezolvă o problemă și fii primul.'),
      );
    } else {
      body = Column(children: [
        const SizedBox(height: 8),
        for (var i = 0; i < leaders.length; i++) _LeaderRow(i, leaders[i], isMe: leaders[i]['uid'] == me),
      ]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        body,
        const Padding(
          padding: EdgeInsets.fromLTRB(22, 12, 22, 20),
          child: HomeNote('Fiecare problemă rezolvată cât ești autentificat te urcă în clasament.'),
        ),
      ],
    );
  }
}

// ----------------------------------------------------------------- PARTS
/// One choice out of a few, side by side; the chosen one is raised.
class _Segments extends StatelessWidget {
  final List<String> labels;
  final List<String> tips;
  final int selected;
  final ValueChanged<int> onPick;

  const _Segments({required this.labels, required this.tips, required this.selected, required this.onPick});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: HomeInk.inset, borderRadius: BorderRadius.circular(12)),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < labels.length; i++)
                HomeTap(
                  label: tips[i],
                  onTap: () => onPick(i),
                  builder: (h) {
                    final sel = i == selected;
                    return Container(
                      constraints: const BoxConstraints(minWidth: 38),
                      alignment: Alignment.center,
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 11),
                      decoration: BoxDecoration(
                        color: sel ? HomeInk.thumb : null,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: sel ? HomeInk.line : Colors.transparent),
                      ),
                      child: Text(
                        labels[i],
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: sel ? FontWeight.w600 : FontWeight.w500,
                          color: sel || h ? HomeInk.text : HomeInk.muted,
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      );
}

/// A subject, on or off.
class _SubjectChip extends StatelessWidget {
  final String subject;
  final bool selected;
  final VoidCallback onTap;

  const _SubjectChip(this.subject, {required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = HomeInk.subject(subject);
    return HomeTap(
      onTap: onTap,
      press: 0.97,
      builder: (h) => Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          color: selected ? c.withOpacity(0.13) : (h ? HomeInk.hover : null),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? c.withOpacity(0.55) : HomeInk.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              subject,
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: selected ? c : (h ? HomeInk.text : HomeInk.muted)),
            ),
            if (selected) ...[const SizedBox(width: 6), Icon(Icons.close, size: 14, color: c)],
          ],
        ),
      ),
    );
  }
}

class _Difficulty extends StatelessWidget {
  final String name;
  const _Difficulty(this.name);

  static Color colorOf(String d) {
    final dark = AppColors.isDark;
    final step = hardStepColor(d);
    if (step != null) return step;
    final l = d.toLowerCase();
    if (l.startsWith('u') || l.startsWith('e')) return HomeInk.green;
    if (l.startsWith('m')) return dark ? const Color(0xFFF6C15C) : const Color(0xFF955400);
    if (l.startsWith('g') || l.startsWith('h') || l.startsWith('d')) return dark ? const Color(0xFFFB8A8D) : const Color(0xFFC9363B);
    return HomeInk.muted;
  }

  @override
  Widget build(BuildContext context) {
    final c = colorOf(name);
    final label = name.isEmpty ? name : name[0].toUpperCase() + name.substring(1).toLowerCase();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: c.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c)),
    );
  }
}

class _RowGhost extends StatelessWidget {
  final int i;
  const _RowGhost(this.i);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 15, 22, 15),
        child: Row(
          children: [
            const HomeBar(20, height: 20),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [HomeBar(150 + (i * 47) % 90, height: 13), const SizedBox(height: 10), const HomeBar(120, height: 10)],
            ),
          ],
        ),
      );
}

class _LeaderRow extends StatelessWidget {
  final int i;
  final Map<String, dynamic> user;
  final bool isMe;

  const _LeaderRow(this.i, this.user, {required this.isMe});

  static const List<Color> _medals = [Color(0xFFE3AC1B), Color(0xFF9AA5B1), Color(0xFFC57B3B)];

  @override
  Widget build(BuildContext context) {
    final top = i < _medals.length;
    final name = '${user['name']}'.trim();
    final photo = '${user['photo']}';
    final initials =
        name.isEmpty ? '?' : name.split(RegExp(r'\s+')).take(2).map((w) => w[0].toUpperCase()).join();
    final profile = '${user['teacher'] == true ? '/profesor' : '/elev'}/${user['uid']}';

    return AppLink(
      to: profile,
      child: HomeTap(
        onTap: () => context.go(profile),
        builder: (h) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: isMe ? HomeInk.green.withOpacity(h ? 0.16 : 0.10) : (h ? HomeInk.hover : null),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: top ? _medals[i] : null, shape: BoxShape.circle),
                child: Text(
                  '${i + 1}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: top ? const Color(0xFF1B1405) : HomeInk.muted,
                    fontFeatures: homeDigits,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              CircleAvatar(
                radius: 17,
                backgroundColor: HomeInk.green.withOpacity(0.14),
                backgroundImage: photo.isNotEmpty ? NetworkImage(photo) : null,
                onBackgroundImageError: photo.isNotEmpty ? (_, __) {} : null,
                child: photo.isEmpty
                    ? Text(initials, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: HomeInk.green))
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isMe ? '$name (tu)' : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15, fontWeight: isMe ? FontWeight.w600 : FontWeight.w500, color: HomeInk.text),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${user['count']}',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: HomeInk.text, fontFeatures: homeDigits),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
