// =============================================================================
// GRILE
//   A zone of its own for multiple-choice questions, by chapter: a set (today
//   Divide et Impera, Informatică X) has sections; the student takes a quick
//   test, a whole section, every question in turn, or only the ones answered
//   wrong, sees the explanation after each answer and a summary at the end.
//   The questions are in assets/data/grile.json (tool/grile/build.py, which
//   runs the code of every "what does it print" question); the last answer
//   to each question is kept on the device.
// =============================================================================

import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'glass.dart';
import 'grade_label.dart';
import 'ui_components.dart' show Pb, PbButton, PbVariant, PbSize, PbLink, PbCodeBox;

class Grila {
  final String id;
  final String question;
  final String? code;
  final List<String> options;
  final int answer; // index in [options]
  final String explanation;
  final String level; // ușoară, medie, grea; or dificil, foarte dificil, extrem de dificil
  final String section;

  const Grila({
    required this.id,
    required this.question,
    this.code,
    required this.options,
    required this.answer,
    required this.explanation,
    required this.level,
    required this.section,
  });

  /// From the file's {id, q, cod?, o, a, e, nivel}; null when it isn't usable.
  static Grila? fromJson(Object? j, String section) {
    if (j is! Map) return null;
    final o = j['o'] is List ? [for (final x in j['o'] as List) '$x'] : const <String>[];
    final a = j['a'] is int ? j['a'] as int : -1;
    final id = '${j['id'] ?? ''}', q = '${j['q'] ?? ''}'.trim();
    if (id.isEmpty || q.isEmpty || o.length < 2 || a < 0 || a >= o.length) return null;
    final cod = '${j['cod'] ?? ''}';
    return Grila(
      id: id,
      question: q,
      code: cod.trim().isEmpty ? null : cod,
      options: o,
      answer: a,
      explanation: '${j['e'] ?? ''}',
      level: '${j['nivel'] ?? 'medie'}',
      section: section,
    );
  }
}

class GrileSection {
  final String title;
  final String description;
  final List<Grila> questions;
  const GrileSection(this.title, this.description, this.questions);
}

class GrileSet {
  final String id;
  final String subject;
  final String grade;
  final String chapter; // as in exercises.json
  final String title;
  final String description;
  final List<GrileSection> sections;

  const GrileSet({
    required this.id,
    required this.subject,
    required this.grade,
    required this.chapter,
    required this.title,
    required this.description,
    required this.sections,
  });

  List<Grila> get all => [for (final s in sections) ...s.questions];

  static GrileSet fromJson(Map<String, dynamic> j) => GrileSet(
        id: '${j['id']}',
        subject: '${j['materie']}',
        grade: '${j['clasa']}',
        chapter: '${j['capitol']}',
        title: '${j['titlu']}',
        description: '${j['descriere'] ?? ''}',
        sections: [
          for (final s in (j['sectiuni'] as List? ?? const []))
            GrileSection(
              '${s['titlu']}',
              '${s['descriere'] ?? ''}',
              [for (final q in (s['intrebari'] as List? ?? const [])) Grila.fromJson(q, '${s['titlu']}')].whereType<Grila>().toList(),
            ),
        ],
      );

  static List<GrileSet> parse(String source) =>
      [for (final j in (json.decode(source) as Map<String, dynamic>)['seturi'] as List) GrileSet.fromJson(j as Map<String, dynamic>)];

  static Future<List<GrileSet>>? _all;
  static List<GrileSet>? _read; // once read, the zone opens on them at once
  static List<GrileSet>? get read => _read;
  static Future<List<GrileSet>> load() => _all ??=
      rootBundle.loadString('assets/data/grile.json').then((s) => _read = parse(s)).catchError((_) => _read = <GrileSet>[]);

  static List<GrileSet> forSubject(List<GrileSet> sets, String subject) => sets.where((s) => s.subject == subject).toList();
}

/// The last answer to each question, right or wrong, kept on the device.
class GrileProgress {
  static const key = 'grile_raspunsuri';

  static Future<Map<String, bool>> load() async {
    final p = await SharedPreferences.getInstance();
    try {
      final m = json.decode(p.getString(key) ?? '{}') as Map<String, dynamic>;
      return {for (final e in m.entries) e.key: e.value == true};
    } catch (_) {
      return {};
    }
  }

  static Future<void> save(Map<String, bool> answers) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(key, json.encode(answers));
  }
}

// the usual three, and the three steps above grea that the BAC set uses
const _levels = ['ușoară', 'medie', 'grea', 'dificil', 'foarte dificil', 'extrem de dificil'];
const _levelNames = {
  'ușoară': 'Ușoare',
  'medie': 'Medii',
  'grea': 'Grele',
  'dificil': 'Dificile',
  'foarte dificil': 'Foarte dificile',
  'extrem de dificil': 'Extrem de dificile',
};

Color _levelColor(String l) => switch (l) {
      'ușoară' => const Color(0xFF16A34A),
      'grea' || 'foarte dificil' => const Color(0xFFDC2626),
      'dificil' => const Color(0xFFEA580C),
      'extrem de dificil' => const Color(0xFF9333EA),
      _ => const Color(0xFFD97706),
    };

/// The zone: every set of [subject], and the test being taken.
class GrileView extends StatefulWidget {
  final String subject;
  final bool isMobile;
  final String? openSet; // a set to show first (from a chapter's link)
  final Random? random; // tests fix the order
  const GrileView({super.key, required this.subject, required this.isMobile, this.openSet, this.random});

  @override
  State<GrileView> createState() => _GrileViewState();
}

class _Run {
  final String label;
  final GrileSet set;
  final List<Grila> questions;
  final List<List<int>> order; // the options of each question, shuffled
  final List<int?> picked; // index into the shown order
  int i = 0;
  _Run(this.label, this.set, this.questions, Random r)
      : order = [for (final q in questions) List.generate(q.options.length, (k) => k)..shuffle(r)],
        picked = List.filled(questions.length, null);

  Grila get q => questions[i];
  bool rightAt(int k) => picked[k] != null && order[k][picked[k]!] == questions[k].answer;
  int get right => [for (var k = 0; k < questions.length; k++) if (rightAt(k)) k].length;
  bool get done => i >= questions.length;
}

class _GrileViewState extends State<GrileView> {
  List<GrileSet>? _sets;
  Map<String, bool> _answers = {};
  final Map<String, String?> _level = {}; // by set: the level its tests draw from (null: every level)
  _Run? _run;
  late final Random _r = widget.random ?? Random();
  final FocusNode _focus = FocusNode();
  final ScrollController _codeScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _sets = GrileSet.read == null ? null : GrileSet.forSubject(GrileSet.read!, widget.subject);
    if (_sets == null) {
      GrileSet.load().then((s) {
        if (mounted) setState(() => _sets = GrileSet.forSubject(s, widget.subject));
      });
    }
    GrileProgress.load().then((a) {
      if (mounted) setState(() => _answers = a);
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    _codeScroll.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- the runs
  List<Grila> _pool(GrileSet s) {
    final l = _level[s.id];
    return l == null ? s.all : s.all.where((q) => q.level == l).toList();
  }

  void _start(String label, GrileSet set, List<Grila> qs, {bool shuffle = true, int? take}) {
    if (qs.isEmpty) return;
    final list = [...qs];
    if (shuffle) list.shuffle(_r);
    setState(() => _run = _Run(label, set, take == null ? list : list.take(take).toList(), _r));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  void _pick(int shown) {
    final run = _run;
    if (run == null || run.done || run.picked[run.i] != null || shown >= run.q.options.length) return;
    setState(() {
      run.picked[run.i] = shown;
      _answers[run.q.id] = run.rightAt(run.i);
    });
    GrileProgress.save(_answers);
  }

  void _next() {
    final run = _run;
    if (run == null || run.done || run.picked[run.i] == null) return;
    setState(() => run.i++);
  }

  void _leave() => setState(() => _run = null);

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent || _run == null) return KeyEventResult.ignored;
    final k = e.logicalKey;
    const letters = [LogicalKeyboardKey.keyA, LogicalKeyboardKey.keyB, LogicalKeyboardKey.keyC, LogicalKeyboardKey.keyD];
    const digits = [LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3, LogicalKeyboardKey.digit4];
    final n = letters.contains(k) ? letters.indexOf(k) : digits.indexOf(k);
    if (n >= 0) {
      _pick(n);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter || k == LogicalKeyboardKey.arrowRight) {
      _next();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.escape) {
      _leave();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  // ---------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) {
    final sets = _sets;
    if (sets == null) {
      return GlassBox(
        radius: 14,
        padding: const EdgeInsets.all(28),
        child: Row(children: [
          const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Pb.primary)),
          const SizedBox(width: 12),
          Flexible(child: Text('Se încarcă grilele...', style: TextStyle(fontSize: 14, color: Pb.muted))),
        ]),
      );
    }
    final run = _run;
    if (run != null) {
      return Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _onKey,
        child: run.done ? _summary(run) : _question(run),
      );
    }
    if (sets.isEmpty) {
      return GlassBox(
        radius: 14,
        padding: const EdgeInsets.all(24),
        child: Text('Nu sunt încă grile pentru ${widget.subject}.', style: TextStyle(fontSize: 14.5, color: Pb.muted)),
      );
    }
    final first = sets.where((s) => s.id == widget.openSet).toList();
    final ordered = [...first, ...sets.where((s) => s.id != widget.openSet)];
    final pad = widget.isMobile ? 14.0 : 18.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassBox(
          radius: 14,
          padding: EdgeInsets.all(pad),
          child: Text(
            'Grile pe capitole: întrebări cu patru variante, dintre care una singură e corectă. Alegi un test, '
            'răspunzi și vezi pe loc de ce e așa. La final primești scorul și poți relua greșelile. '
            'Ce ai răspuns rămâne pe acest dispozitiv. Pe calculator merge și din tastatură: A–D sau 1–4, apoi Enter.',
            style: TextStyle(fontSize: 13.5, color: Pb.muted, height: 1.45),
          ),
        ),
        for (final s in ordered) ...[const SizedBox(height: 14), _setCard(s)],
      ],
    );
  }

  // ---------------------------------------------------------------- overview
  Widget _setCard(GrileSet s) {
    final all = s.all;
    final right = all.where((q) => _answers[q.id] == true).length;
    final wrong = all.where((q) => _answers[q.id] == false).toList();
    final unseen = all.where((q) => !_answers.containsKey(q.id)).toList();
    final pool = _pool(s);
    final level = _level[s.id];
    final pad = widget.isMobile ? 14.0 : 20.0;
    final where = isSchoolGrade(s.grade) ? 'Clasa ${gradeShort(s.grade)} · ${s.chapter}' : s.chapter;

    return GlassBox(
      radius: 14,
      padding: EdgeInsets.fromLTRB(pad, pad, pad, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 4,
            children: [
              Text(s.title, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Pb.text, letterSpacing: -0.3)),
              Text('$where · ${all.length} grile', style: TextStyle(fontSize: 13, color: Pb.muted)),
            ],
          ),
          if (s.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(s.description, style: TextStyle(fontSize: 14, color: Pb.muted, height: 1.45)),
          ],
          const SizedBox(height: 14),
          _bar(all.isEmpty ? 0 : right / all.length, wrong.isEmpty ? 0 : wrong.length / all.length),
          const SizedBox(height: 6),
          Text(
            _answers.isEmpty || unseen.length == all.length
                ? 'Încă n-ai răspuns la nicio grilă de aici.'
                : 'Corecte: $right · greșite: ${wrong.length} · neîncercate: ${unseen.length} (după ultimul răspuns la fiecare)',
            style: TextStyle(fontSize: 12.5, color: Pb.muted),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Nivel:', style: TextStyle(fontSize: 13, color: Pb.muted)),
              _Chip(label: 'Toate (${all.length})', selected: level == null, onTap: () => setState(() => _level[s.id] = null)),
              for (final l in _levels)
                if (all.any((q) => q.level == l))
                  _Chip(
                    label: '${_levelNames[l]} (${all.where((q) => q.level == l).length})',
                    color: _levelColor(l),
                    selected: level == l,
                    onTap: () => setState(() => _level[s.id] = l),
                  ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PbButton(
                text: 'Test rapid · ${min(10, pool.length)}',
                icon: Icons.bolt,
                size: PbSize.sm,
                onPressed: pool.isEmpty ? null : () => _start('Test rapid', s, pool, take: 10),
              ),
              if (pool.length > 10)
                PbButton(
                  text: 'Test · ${min(25, pool.length)}',
                  icon: Icons.quiz_outlined,
                  variant: PbVariant.outlinePrimary,
                  size: PbSize.sm,
                  onPressed: () => _start('Test', s, pool, take: 25),
                ),
              PbButton(
                text: 'Toate, pe rând · ${pool.length}',
                icon: Icons.format_list_numbered,
                variant: PbVariant.outlinePrimary,
                size: PbSize.sm,
                onPressed: pool.isEmpty ? null : () => _start('Toate grilele', s, pool, shuffle: false),
              ),
              PbButton(
                text: 'Greșelile mele · ${wrong.length}',
                icon: Icons.replay,
                variant: PbVariant.outlineSecondary,
                size: PbSize.sm,
                onPressed: wrong.isEmpty ? null : () => _start('Greșelile mele', s, wrong),
              ),
              if (unseen.isNotEmpty && unseen.length < all.length)
                PbButton(
                  text: 'Neîncercate · ${unseen.length}',
                  icon: Icons.fiber_new_outlined,
                  variant: PbVariant.outlineSecondary,
                  size: PbSize.sm,
                  onPressed: () => _start('Grile neîncercate', s, unseen),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Pe secțiuni', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Pb.muted, letterSpacing: 0.2)),
          const SizedBox(height: 4),
          for (final (k, sec) in s.sections.indexed) ...[
            if (k > 0) Divider(height: 1, color: Pb.border),
            _sectionRow(s, sec),
          ],
        ],
      ),
    );
  }

  Widget _bar(double right, double wrong) => ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: SizedBox(
          height: 8,
          child: Row(children: [
            if (right > 0) Expanded(flex: (right * 1000).round(), child: Container(color: Pb.success)),
            if (wrong > 0) Expanded(flex: (wrong * 1000).round(), child: Container(color: Pb.danger.withValues(alpha: 0.75))),
            if (right + wrong < 1) Expanded(flex: ((1 - right - wrong) * 1000).round().clamp(1, 1000), child: Container(color: Pb.gray)),
          ]),
        ),
      );

  Widget _sectionRow(GrileSet s, GrileSection sec) {
    final qs = sec.questions;
    final right = qs.where((q) => _answers[q.id] == true).length;
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(sec.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Pb.text)),
        if (sec.description.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(sec.description, style: TextStyle(fontSize: 12.5, color: Pb.muted, height: 1.4)),
        ],
      ],
    );
    final side = Row(mainAxisSize: MainAxisSize.min, children: [
      Text('$right / ${qs.length}', style: TextStyle(fontSize: 13, color: right == qs.length ? Pb.success : Pb.muted, fontWeight: FontWeight.w600)),
      const SizedBox(width: 10),
      PbButton(
        text: 'Exersează',
        variant: PbVariant.outlinePrimary,
        size: PbSize.sm,
        onPressed: () => _start(sec.title, s, qs, shuffle: false),
      ),
    ]);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: widget.isMobile
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [info, const SizedBox(height: 8), side])
          : Row(children: [Expanded(child: info), const SizedBox(width: 16), side]),
    );
  }

  // ---------------------------------------------------------------- a question
  Widget _question(_Run run) {
    final q = run.q;
    final n = run.questions.length;
    final picked = run.picked[run.i];
    final answered = picked != null;
    final pad = widget.isMobile ? 14.0 : 22.0;

    final top = Row(children: [
      PbLink(text: '← Grile', fontSize: 13.5, onTap: _leave),
      const SizedBox(width: 10),
      Expanded(
        child: Text('${run.set.title} · ${run.label}',
            maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: Pb.muted)),
      ),
      Text('${run.i + 1} / $n', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Pb.text)),
    ]);
    final progress = ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 6,
        child: Row(children: [
          for (var k = 0; k < n; k++)
            Expanded(
              child: Container(
                margin: EdgeInsets.only(right: k == n - 1 || n > 40 ? 0 : 2),
                color: k < run.i || (k == run.i && answered)
                    ? (run.rightAt(k) ? Pb.success : Pb.danger.withValues(alpha: 0.8))
                    : (k == run.i ? Pb.primary.withValues(alpha: 0.35) : Pb.gray),
              ),
            ),
        ]),
      ),
    );

    Widget option(int shown) {
      final real = run.order[run.i][shown];
      final isAnswer = real == q.answer;
      final isPicked = shown == picked;
      var border = Pb.border;
      Color? fill;
      IconData? mark;
      Color? markColor;
      if (answered && isAnswer) {
        border = Pb.success;
        fill = Pb.success.withValues(alpha: 0.10);
        mark = Icons.check_circle;
        markColor = Pb.success;
      } else if (isPicked) {
        border = Pb.danger;
        fill = Pb.danger.withValues(alpha: 0.10);
        mark = Icons.cancel;
        markColor = Pb.danger;
      }
      final dim = answered && !isAnswer && !isPicked;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: fill ?? Pb.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: border, width: answered && (isAnswer || isPicked) ? 1.6 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('grila-opt-$shown'),
            onTap: answered ? null : () => _pick(shown),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: Pb.hoverBg, borderRadius: BorderRadius.circular(6)),
                    child: Text(String.fromCharCode(65 + shown),
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: dim ? Pb.muted : Pb.text)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(q.options[real], style: TextStyle(fontSize: 15, height: 1.4, color: dim ? Pb.muted : Pb.text)),
                    ),
                  ),
                  if (mark != null) ...[const SizedBox(width: 8), Icon(mark, size: 20, color: markColor)],
                ],
              ),
            ),
          ),
        ),
      );
    }

    final right = answered && run.rightAt(run.i);
    final verdict = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: (right ? Pb.success : Pb.danger).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: (right ? Pb.success : Pb.danger).withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            right ? 'Corect!' : 'Greșit. Răspunsul corect: ${String.fromCharCode(65 + run.order[run.i].indexOf(q.answer))}.',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: right ? Pb.success : Pb.danger),
          ),
          if (q.explanation.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(q.explanation, style: TextStyle(fontSize: 14, height: 1.5, color: Pb.text)),
          ],
        ],
      ),
    );

    final last = run.i == n - 1;
    return GlassBox(
      radius: 14,
      padding: EdgeInsets.all(pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          top,
          const SizedBox(height: 10),
          progress,
          const SizedBox(height: 18),
          Row(children: [
            Flexible(child: Text(q.section, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: Pb.muted))),
            const SizedBox(width: 8),
            _LevelBadge(q.level),
          ]),
          const SizedBox(height: 8),
          Text(q.question, style: TextStyle(fontSize: widget.isMobile ? 17 : 18.5, height: 1.4, fontWeight: FontWeight.w600, color: Pb.text)),
          if (q.code != null) ...[
            const SizedBox(height: 12),
            Scrollbar(
              controller: _codeScroll,
              child: SingleChildScrollView(
                controller: _codeScroll,
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 280),
                  child: IntrinsicWidth(child: PbCodeBox(q.code!, lang: 'cpp', fontSize: widget.isMobile ? 13 : 14)),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          for (var k = 0; k < q.options.length; k++) option(k),
          if (answered) ...[const SizedBox(height: 4), verdict],
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: Text('Scor: ${run.right} din ${run.picked.where((p) => p != null).length}',
                  style: TextStyle(fontSize: 13, color: Pb.muted)),
            ),
            Opacity(
              opacity: answered ? 1 : 0.45,
              child: PbButton(
                text: last ? 'Vezi rezultatul' : 'Următoarea',
                icon: last ? Icons.flag_outlined : Icons.arrow_forward,
                size: PbSize.sm,
                onPressed: answered ? _next : null,
              ),
            ),
          ]),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- the end
  Widget _summary(_Run run) {
    final n = run.questions.length;
    final right = run.right;
    final pct = n == 0 ? 0 : (100 * right / n).round();
    final wrongIdx = [for (var k = 0; k < n; k++) if (!run.rightAt(k)) k];
    final msg = pct == 100
        ? 'Perfect! Le-ai știut pe toate.'
        : pct >= 80
            ? 'Foarte bine! Mai uită-te o dată la cele greșite.'
            : pct >= 50
                ? 'Bine, dar mai e de lucru: citește explicațiile de mai jos și reia greșelile.'
                : 'Reia teoria capitolului, apoi încearcă din nou greșelile.';
    final pad = widget.isMobile ? 14.0 : 22.0;
    final color = pct >= 80 ? Pb.success : (pct >= 50 ? const Color(0xFFD97706) : Pb.danger);

    return GlassBox(
      radius: 14,
      padding: EdgeInsets.all(pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            PbLink(text: '← Grile', fontSize: 13.5, onTap: _leave),
            const SizedBox(width: 10),
            Expanded(child: Text('${run.set.title} · ${run.label}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: Pb.muted))),
          ]),
          const SizedBox(height: 18),
          Row(children: [
            SizedBox(
              width: 76,
              height: 76,
              child: Stack(alignment: Alignment.center, children: [
                SizedBox.expand(child: CircularProgressIndicator(value: n == 0 ? 0 : right / n, strokeWidth: 7, color: color, backgroundColor: Pb.gray)),
                Text('$pct%', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Pb.text)),
              ]),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('$right din $n corecte', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Pb.text)),
                const SizedBox(height: 4),
                Text(msg, style: TextStyle(fontSize: 14, color: Pb.muted, height: 1.4)),
              ]),
            ),
          ]),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (wrongIdx.isNotEmpty)
              PbButton(
                text: 'Reia greșelile · ${wrongIdx.length}',
                icon: Icons.replay,
                size: PbSize.sm,
                onPressed: () => _start('Greșelile din test', run.set, [for (final k in wrongIdx) run.questions[k]]),
              ),
            PbButton(
              text: 'Încă o dată',
              icon: Icons.refresh,
              variant: PbVariant.outlinePrimary,
              size: PbSize.sm,
              onPressed: () => _start(run.label, run.set, run.questions),
            ),
            PbButton(text: 'Înapoi la grile', variant: PbVariant.outlineSecondary, size: PbSize.sm, onPressed: _leave),
          ]),
          if (wrongIdx.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('Ce ai greșit', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Pb.text)),
            const SizedBox(height: 4),
            for (final k in wrongIdx) _wrongRow(run, k),
          ],
        ],
      ),
    );
  }

  Widget _wrongRow(_Run run, int k) {
    final q = run.questions[k];
    final mine = run.picked[k] == null ? null : q.options[run.order[k][run.picked[k]!]];
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Pb.border), color: Pb.surface),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${k + 1}. ${q.question}', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: Pb.text, height: 1.4)),
          const SizedBox(height: 6),
          if (mine != null) Text('Ai ales: $mine', style: TextStyle(fontSize: 13.5, color: Pb.danger, height: 1.4)),
          Text('Corect: ${q.options[q.answer]}', style: TextStyle(fontSize: 13.5, color: Pb.success, fontWeight: FontWeight.w600, height: 1.4)),
          if (q.explanation.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(q.explanation, style: TextStyle(fontSize: 13.5, color: Pb.muted, height: 1.45)),
          ],
        ],
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  final String level;
  const _LevelBadge(this.level);

  @override
  Widget build(BuildContext context) {
    final c = _levelColor(level);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(99)),
      child: Text(level, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c)),
    );
  }
}

class _Chip extends StatefulWidget {
  final String label;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;
  const _Chip({required this.label, required this.selected, required this.onTap, this.color});

  @override
  State<_Chip> createState() => _ChipState();
}

class _ChipState extends State<_Chip> {
  bool _h = false;

  @override
  Widget build(BuildContext context) {
    final sel = widget.selected;
    final c = widget.color ?? Pb.primary;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            color: sel ? c.withValues(alpha: 0.12) : (_h ? Pb.hoverBg : Colors.transparent),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: sel ? c.withValues(alpha: 0.6) : Pb.border),
          ),
          child: Text(widget.label,
              style: TextStyle(fontSize: 13, fontWeight: sel ? FontWeight.w600 : FontWeight.w500, color: sel ? c : Pb.text)),
        ),
      ),
    );
  }
}
