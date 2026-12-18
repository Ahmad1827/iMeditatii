// =============================================================================
// SUBIECTE BAC
//   Every BAC informatică paper (proba E.d), profilul matematică-informatică,
//   C/C++) with its barem, as the PDFs the ministry published: web/materiale/bac/,
//   listed in assets/data/bac_papers.json. Year by year, newest first; under a
//   paper, the problems the site made from its Subiectul III.
// =============================================================================

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_link.dart';
import 'glass.dart';
import 'ui_components.dart' show Pb, PbButton, PbVariant, PbSize;

class BacPaper {
  final int year;
  final String name; // "Sesiunea august"
  final String sursa; // "BAC 2024 · Sesiunea august": how the problems from it begin their source
  final String subject; // /materiale/bac/2024-august-subiect.pdf
  final String barem;

  const BacPaper({required this.year, required this.name, required this.sursa, required this.subject, required this.barem});

  factory BacPaper.fromJson(Map<String, dynamic> j) => BacPaper(
        year: j['an'] as int,
        name: j['nume'] as String,
        sursa: j['sursa'] as String,
        subject: j['subiect'] as String,
        barem: j['barem'] as String,
      );

  static Future<List<BacPaper>>? _all;
  static List<BacPaper>? _read; // once read: the tab opens on them at once
  static List<BacPaper>? get read => _read;
  static Future<List<BacPaper>> all() => _all ??= rootBundle
      .loadString('assets/data/bac_papers.json')
      .then((s) => _read = [for (final j in json.decode(s) as List) BacPaper.fromJson(j as Map<String, dynamic>)])
      .catchError((_) => <BacPaper>[]);

  /// A problem comes from this paper when its source starts with the paper's
  /// ("BAC 2024 · Sesiunea august · Subiectul III.2").
  bool isSourceOf(String problemSource) => problemSource.startsWith('$sursa · ');
}

/// A practice paper written for the site (only Subiectul al III-lea, harder than the exam),
/// from assets/data/bac_antrenament.json, built by tool/bac/sub3/build.py.
class BacPractice {
  final String name; // "Testul 1"
  final String about; // what its three problems are
  final String subject;
  final String barem;

  const BacPractice({required this.name, required this.about, required this.subject, required this.barem});

  static Future<List<BacPractice>>? _all;
  static List<BacPractice>? _read;
  static List<BacPractice>? get read => _read;
  static Future<List<BacPractice>> all() => _all ??= rootBundle
      .loadString('assets/data/bac_antrenament.json')
      .then((s) => _read = [
            for (final j in json.decode(s) as List)
              BacPractice(
                name: j['nume'] as String,
                about: j['descriere'] as String,
                subject: j['subiect'] as String,
                barem: j['barem'] as String,
              )
          ])
      .catchError((_) => <BacPractice>[]);
}

class BacPapersView extends StatefulWidget {
  /// Every problem of the subject (id, title, grade, sursa), to show the ones from each paper.
  final List<Map<String, dynamic>> problems;
  final void Function(Map<String, dynamic> problem) onOpenProblem;
  final bool isMobile;

  const BacPapersView({super.key, required this.problems, required this.onOpenProblem, required this.isMobile});

  @override
  State<BacPapersView> createState() => _BacPapersViewState();
}

class _BacPapersViewState extends State<BacPapersView> {
  List<BacPaper>? _papers;
  int? _year; // null: every year; 0: only the practice papers
  List<BacPractice> _practice = BacPractice.read ?? const [];

  @override
  void initState() {
    super.initState();
    _papers = BacPaper.read;
    if (_papers == null) BacPaper.all().then((p) {
      if (mounted) setState(() => _papers = p);
    });
    if (BacPractice.read == null) BacPractice.all().then((p) {
      if (mounted) setState(() => _practice = p);
    });
  }

  List<Map<String, dynamic>> _from(BacPaper p) {
    final l = widget.problems.where((e) => p.isSourceOf('${e['sursa'] ?? ''}')).toList();
    String item(Map<String, dynamic> e) => RegExp(r'Subiectul (III\.\d)').firstMatch('${e['sursa']}')?.group(1) ?? '';
    l.sort((a, b) => item(a).compareTo(item(b)));
    return l;
  }

  @override
  Widget build(BuildContext context) {
    final papers = _papers;
    if (papers == null) {
      return GlassBox(
        radius: 14,
        padding: const EdgeInsets.all(28),
        child: Row(children: [
          const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Pb.primary)),
          const SizedBox(width: 12),
          Flexible(child: Text('Se încarcă subiectele...', style: TextStyle(fontSize: 14, color: Pb.muted))),
        ]),
      );
    }
    final years = papers.map((p) => p.year).toSet().toList()..sort((a, b) => b.compareTo(a));
    final shown = [for (final y in years) if (_year == null || _year == y) y];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassBox(
          radius: 14,
          padding: EdgeInsets.all(widget.isMobile ? 14 : 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Subiectele oficiale de la bacalaureat, proba E.d) Informatică, profilul matematică-informatică, limbajul C/C++, '
                'fiecare cu baremul lui: modelele, simulările, testele de antrenament din 2020 și 2021 și toate sesiunile. '
                'Sus, la Antrenament, sunt și subiecte III scrise pentru site, mai grele. Se deschid ca PDF într-o filă nouă.',
                style: TextStyle(fontSize: 13.5, color: Pb.muted, height: 1.45),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _Chip(label: 'Toți anii', selected: _year == null, onTap: () => setState(() => _year = null)),
                  if (_practice.isNotEmpty)
                    _Chip(label: 'Antrenament', selected: _year == 0, onTap: () => setState(() => _year = 0)),
                  for (final y in years) _Chip(label: '$y', selected: _year == y, onTap: () => setState(() => _year = y)),
                ],
              ),
            ],
          ),
        ),
        if (_practice.isNotEmpty && (_year == null || _year == 0)) ...[
          const SizedBox(height: 14),
          _practiceCard(),
        ],
        for (final y in shown) ...[
          const SizedBox(height: 14),
          _yearCard(y, papers.where((p) => p.year == y).toList()),
        ],
      ],
    );
  }

  Widget _yearCard(int year, List<BacPaper> papers) => GlassBox(
        radius: 14,
        padding: EdgeInsets.fromLTRB(widget.isMobile ? 14 : 18, 14, widget.isMobile ? 14 : 18, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Text('$year', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Pb.text, letterSpacing: -0.3)),
              const SizedBox(width: 10),
              Text(papers.length == 1 ? '1 subiect' : '${papers.length} subiecte', style: TextStyle(fontSize: 13, color: Pb.muted)),
            ]),
            const SizedBox(height: 6),
            for (final (i, p) in papers.indexed) ...[
              if (i > 0) Divider(height: 1, color: Pb.border),
              _row(p),
            ],
          ],
        ),
      );

  Widget _practiceCard() => GlassBox(
        radius: 14,
        padding: EdgeInsets.fromLTRB(widget.isMobile ? 14 : 18, 14, widget.isMobile ? 14 : 18, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Antrenament · Subiectul al III-lea',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Pb.text, letterSpacing: -0.3)),
            const SizedBox(height: 4),
            Text(
              'Subiecte scrise pentru site, mai grele decât cele de la examen, dar în același tipar: subprogram, '
              'șiruri de caractere sau tablouri, algoritm eficient cu bac.txt. Fiecare are barem cu punctaj și rezolvare.',
              style: TextStyle(fontSize: 13, color: Pb.muted, height: 1.4),
            ),
            const SizedBox(height: 6),
            for (final (i, p) in _practice.indexed) ...[
              if (i > 0) Divider(height: 1, color: Pb.border),
              _pdfRow(
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Pb.text)),
                  const SizedBox(height: 2),
                  Text(p.about, style: TextStyle(fontSize: 12.5, color: Pb.muted)),
                ]),
                p.subject,
                p.barem,
              ),
            ],
          ],
        ),
      );

  Widget _pdfRow(Widget info, String subject, String barem) {
    final buttons = Row(mainAxisSize: MainAxisSize.min, children: [
      AppLink(
        to: subject,
        child: PbButton(
          text: 'Subiect',
          icon: Icons.picture_as_pdf_outlined,
          variant: PbVariant.outlinePrimary,
          size: PbSize.sm,
          onPressed: () => launchInNewTab(subject),
        ),
      ),
      const SizedBox(width: 8),
      AppLink(
        to: barem,
        child: PbButton(
          text: 'Barem',
          icon: Icons.fact_check_outlined,
          variant: PbVariant.outlineSecondary,
          size: PbSize.sm,
          onPressed: () => launchInNewTab(barem),
        ),
      ),
    ]);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: widget.isMobile
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [info, const SizedBox(height: 8), buttons])
          : Row(children: [Expanded(child: info), const SizedBox(width: 16), buttons]),
    );
  }

  Widget _row(BacPaper p) {
    final problems = _from(p);
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(p.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Pb.text)),
        if (problems.isNotEmpty) ...[
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Pe site:', style: TextStyle(fontSize: 12.5, color: Pb.muted)),
              for (final e in problems) _ProblemLink(problem: e, onTap: () => widget.onOpenProblem(e)),
            ],
          ),
        ],
      ],
    );
    return _pdfRow(info, p.subject, p.barem);
  }
}

/// A problem made from the paper: "III.2 Titlul", opening it.
class _ProblemLink extends StatefulWidget {
  final Map<String, dynamic> problem;
  final VoidCallback onTap;
  const _ProblemLink({required this.problem, required this.onTap});

  @override
  State<_ProblemLink> createState() => _ProblemLinkState();
}

class _ProblemLinkState extends State<_ProblemLink> {
  bool _h = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.problem;
    final item = RegExp(r'Subiectul (III\.\d)').firstMatch('${e['sursa']}')?.group(1);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Text(
            '${item != null ? '$item ' : ''}${e['title']}',
            style: TextStyle(
              fontSize: 12.5,
              color: Pb.link,
              decoration: _h ? TextDecoration.underline : TextDecoration.none,
              decorationColor: Pb.link,
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Chip({required this.label, required this.selected, required this.onTap});

  @override
  State<_Chip> createState() => _ChipState();
}

class _ChipState extends State<_Chip> {
  bool _h = false;

  @override
  Widget build(BuildContext context) {
    final sel = widget.selected;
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
            color: sel ? Pb.primary.withOpacity(0.10) : (_h ? Pb.hoverBg : Colors.transparent),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: sel ? Pb.primary.withOpacity(0.6) : Pb.border),
          ),
          child: Text(
            widget.label,
            style: TextStyle(fontSize: 13, fontWeight: sel ? FontWeight.w600 : FontWeight.w500, color: sel ? Pb.primary : Pb.text),
          ),
        ),
      ),
    );
  }
}
