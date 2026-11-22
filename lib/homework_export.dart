import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';

import 'clean_kit.dart';
import 'classes_models.dart';
import 'exercise_details.dart';
import 'file_save.dart';
import 'grade_label.dart';
import 'homework_composer.dart';
import 'statement_sheet.dart';
import 'statement_text.dart';
import 'ui_components.dart' show Pb, PbButton, PbVariant, PbSize;
import 'workspace_screen.dart' show wsDialogShell;

// =============================================================================
// HOMEWORK SHEET — the problems a teacher ticked in the list, set on A4 pages
// as on an exam paper: a header (title, class, a line for the name), the
// problems numbered, room to work, the answers at the end if wanted. The
// pages are drawn by the app itself (formulas typeset as on the site), then
// downloaded as a PDF or as one PNG per page, or sent to a class as homework.
// =============================================================================

/// [problems] is the teacher's pick: the sheet reorders and removes in it, so
/// the list sees what is left. True when the homework was sent to students.
Future<bool?> showHomeworkExport(
  BuildContext context, {
  required List<HwProblem> problems,
  String? chapter,
  bool canSend = false,
}) =>
    showDialog<bool>(
      context: context,
      builder: (_) => _HomeworkExport(problems: problems, chapter: chapter, canSend: canSend),
    );

// A4 at 96 px to the inch; drawn at twice that for the files.
const double _pageW = 794;
const double _pageH = 1123;
const double _padX = 60;
const double _padTop = 56;
const double _footH = 30;
const double _padBottom = 26;
const double _contentW = _pageW - 2 * _padX;
const double _contentH = _pageH - _padTop - _footH - _padBottom;
const double _pixelRatio = 2;

const Color _ink = StatementText.ink;
const Color _grey = Color(0xFF6B6B6B);
const Color _rule = Color(0xFFB8B8B8);

TextStyle _arimo(double size, {FontWeight? w, Color color = _ink, double? height}) =>
    TextStyle(fontFamily: 'Arimo', fontSize: size, fontWeight: w, color: color, height: height, letterSpacing: 0);

/// A4 pages from their pictures (RGBA, as drawn), one picture to a page.
Future<Uint8List> sheetPdf(List<(Uint8List rgba, int width, int height)> pages, {String title = ''}) async {
  final doc = PdfDocument();
  PdfInfo(doc, title: title, creator: 'iMeditatii');
  for (final (raw, w, h) in pages) {
    final rgb = Uint8List(w * h * 3);
    for (var i = 0, j = 0; i + 3 < raw.length && j + 2 < rgb.length; i += 4, j += 3) {
      rgb[j] = raw[i];
      rgb[j + 1] = raw[i + 1];
      rgb[j + 2] = raw[i + 2];
    }
    final image = PdfImage(doc, image: rgb, width: w, height: h, alpha: false);
    PdfPage(doc, pageFormat: PdfPageFormat.a4).getGraphics().drawImage(image, 0, 0, PdfPageFormat.a4.width, PdfPageFormat.a4.height);
    // a frame between pages: the spinner keeps turning
    await Future<void>.delayed(Duration.zero);
  }
  return doc.save();
}

/// One piece of a page: what can't be cut across two pages.
class _Piece {
  final String id;
  final Widget child;
  final double gap; // space above it, when it isn't first on its page
  final bool keepWithNext; // a heading stays with what follows it
  final bool newPage;
  const _Piece(this.id, this.child, {this.gap = 9, this.keepWithNext = false, this.newPage = false});
}

class _HomeworkExport extends StatefulWidget {
  final List<HwProblem> problems;
  final String? chapter;
  final bool canSend; // a teacher: the sheet can also go to a class as homework
  const _HomeworkExport({required this.problems, this.chapter, this.canSend = false});

  @override
  State<_HomeworkExport> createState() => _HomeworkExportState();
}

class _HomeworkExportState extends State<_HomeworkExport> {
  List<HwProblem> get _list => widget.problems;

  late final _title = TextEditingController(text: _defaultTitle());
  final _sub = TextEditingController();
  final _note = TextEditingController();

  bool _nameLine = true;
  bool _titles = true;
  bool _examples = true;
  int _space = 0; // lines to work on, under each problem
  bool _answers = false;

  final Map<String, Map?> _details = {}; // by progress key; null: not found
  bool _loading = true;

  final Map<String, GlobalKey> _measureKeys = {};
  final Map<String, double> _heights = {};
  List<GlobalKey> _pageKeys = [];
  String? _busy; // 'pdf', 'png', 'send'
  String? _error;

  String _defaultTitle() {
    final c = (widget.chapter ?? '').replaceFirst(RegExp(r'^\d+\.\s*'), '').trim();
    return c.isEmpty || c == 'Toate' ? 'Temă' : 'Temă: $c';
  }

  @override
  void initState() {
    super.initState();
    _load();
    for (final c in [_title, _sub, _note]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _sub.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await Future.wait([
      for (final p in _list)
        if (!_details.containsKey(p.progressKey)) _fetch(p).then((d) => _details[p.progressKey] = d),
    ]);
    if (mounted) setState(() => _loading = false);
  }

  /// The problem's whole statement: from the app's files, else one a teacher added.
  static Future<Map?> _fetch(HwProblem p) async {
    try {
      final d = (await loadGradeDetails(p.subject, p.grade))[p.id];
      if (d is Map) return d;
    } catch (_) {}
    try {
      final s = await FirebaseFirestore.instance.collection('exercises').doc(p.id).get();
      if (s.exists) return s.data();
    } catch (_) {}
    return null;
  }

  // ---------------------------------------------------------------- the pieces
  /// "d) $(1, 9)$": a multiple-choice answer with its letter.
  String? _answerOf(Map d) {
    final a = '${d['raspuns_corect'] ?? ''}'.trim();
    if (a.isEmpty) return null;
    final opts = d['variante'];
    if (d['tip_exercitiu'] == 'grila' && opts is List) {
      final i = opts.map((o) => '$o'.trim()).toList().indexOf(a);
      if (i >= 0) return '${String.fromCharCode(97 + i)}) $a';
    }
    return a;
  }

  bool get _hasAnswers => _list.any((p) {
        final d = _details[p.progressKey];
        return d != null && _answerOf(d) != null;
      });

  List<_Piece> _pieces() {
    final out = <_Piece>[_Piece('head', _header(), keepWithNext: true)];
    for (final (i, p) in _list.indexed) {
      final d = _details[p.progressKey];
      final k = p.progressKey;
      final heading = Text.rich(
        TextSpan(children: [
          TextSpan(text: 'Exercițiul ${i + 1}.', style: _arimo(15.5, w: FontWeight.w700)),
          if (_titles) TextSpan(text: '  ${d?['title'] ?? p.title}', style: _arimo(15.5, w: FontWeight.w700)),
        ]),
      );
      out.add(_Piece('$k:h', heading, gap: 24, keepWithNext: true));
      if (d == null) {
        out.add(_Piece('$k:x', Text('Enunțul nu a putut fi încărcat. Îl găsești pe site, la problema #${p.id}.', style: _arimo(14, color: _grey))));
      } else {
        for (final (j, b) in StatementSheet.blocksOf(SheetText.of(d), title: false, examples: _examples).indexed) {
          out.add(_Piece('$k:$j:$_examples', b));
        }
      }
      if (_space > 0) out.add(_Piece('$k:s$_space', _lines(_space), gap: 12));
    }
    if (_answers && _hasAnswers) {
      out.add(_Piece('ans:h', Text('Răspunsuri', style: _arimo(19, w: FontWeight.w700)), newPage: true, keepWithNext: true));
      for (final (i, p) in _list.indexed) {
        final d = _details[p.progressKey];
        final a = d == null ? null : _answerOf(d);
        out.add(_Piece(
          'ans:${p.progressKey}:$i',
          StatementText('**${i + 1}.** ${a ?? '–'}', fontSize: 14.5, height: 1.4, paper: true),
          gap: i == 0 ? 14 : 6,
        ));
      }
    }
    return out;
  }

  Widget _header() {
    final date = DateFormat('dd.MM.yyyy').format(DateTime.now());
    final title = _title.text.trim().isEmpty ? 'Temă' : _title.text.trim();
    final sub = _sub.text.trim();
    final note = _note.text.trim();
    final line = Container(height: 1, margin: const EdgeInsets.only(bottom: 3), color: _ink);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(title, style: _arimo(23, w: FontWeight.w700, height: 1.25))),
            const SizedBox(width: 16),
            Padding(padding: const EdgeInsets.only(top: 6), child: Text(date, style: _arimo(13, color: _grey))),
          ],
        ),
        if (sub.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(sub, style: _arimo(14.5, color: _grey)),
        ],
        if (_nameLine) ...[
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Nume și prenume: ', style: _arimo(13.5)),
              Expanded(child: line),
              const SizedBox(width: 24),
              Text('Clasa: ', style: _arimo(13.5)),
              SizedBox(width: 90, child: line),
            ],
          ),
        ],
        const SizedBox(height: 14),
        Container(height: 1.2, color: _ink),
        if (note.isNotEmpty) ...[
          const SizedBox(height: 12),
          StatementText(note, fontSize: 14.5, height: 1.4, paper: true),
        ],
      ],
    );
  }

  /// Ruled lines to write the solution on.
  Widget _lines(int n) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (var i = 0; i < n; i++) Container(height: 30, decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _rule, width: 0.8))))],
      );

  // ---------------------------------------------------------------- pages
  /// The pieces laid on pages, by their measured heights; a heading is never
  /// last on a page, a piece taller than a page has one to itself (shrunk).
  List<List<_Piece>> _paginate(List<_Piece> pieces) {
    double h(int i) => _heights[pieces[i].id] ?? 40;
    final pages = <List<_Piece>>[[]];
    var used = 0.0;
    for (var i = 0; i < pieces.length; i++) {
      final p = pieces[i];
      if (p.newPage && pages.last.isNotEmpty) {
        pages.add([]);
        used = 0;
      }
      var gap = pages.last.isEmpty ? 0.0 : p.gap;
      var need = gap + h(i);
      // with the pieces it must stay with
      for (var j = i; j + 1 < pieces.length && pieces[j].keepWithNext; j++) {
        need += pieces[j + 1].gap + h(j + 1);
        if (!pieces[j + 1].keepWithNext) break;
      }
      if (used + need > _contentH && pages.last.isNotEmpty) {
        pages.add([]);
        used = 0;
        gap = 0;
      }
      pages.last.add(p);
      used += gap + h(i);
    }
    return pages;
  }

  Widget _page(List<_Piece> items, int n, int total) {
    final title = _title.text.trim().isEmpty ? 'Temă' : _title.text.trim();
    return Container(
      width: _pageW,
      height: _pageH,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(_padX, _padTop, _padX, _padBottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _contentH,
            child: ClipRect(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, p) in items.indexed)
                    Padding(
                      padding: EdgeInsets.only(top: i == 0 ? 0 : p.gap),
                      child: (_heights[p.id] ?? 0) > _contentH
                          ? SizedBox(
                              height: _contentH,
                              child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.topCenter, child: SizedBox(width: _contentW, child: p.child)),
                            )
                          : p.child,
                    ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: _footH,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: _arimo(10.5, color: _grey))),
                Text('Pagina $n din $total', style: _arimo(10.5, color: _grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Every piece laid out once, unseen, at the page's width: their heights.
  Widget _measurer(List<_Piece> pieces) => Offstage(
        child: SizedBox(
          width: _contentW,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final p in pieces) KeyedSubtree(key: _measureKeys.putIfAbsent(p.id, GlobalKey.new), child: p.child)],
          ),
        ),
      );

  void _measure(List<_Piece> pieces) {
    if (!mounted) return;
    var changed = false;
    for (final p in pieces) {
      final box = _measureKeys[p.id]?.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) continue;
      final h = box.size.height;
      if ((_heights[p.id] ?? -1) != h) {
        _heights[p.id] = h;
        changed = true;
      }
    }
    final live = {for (final p in pieces) p.id};
    _measureKeys.removeWhere((k, _) => !live.contains(k));
    if (changed) setState(() {});
  }

  // ---------------------------------------------------------------- the files
  String get _fileBase {
    var s = _title.text.trim().toLowerCase();
    const from = 'ăâîșşțţ';
    const to = 'aaisstt';
    for (var i = 0; i < from.length; i++) {
      s = s.replaceAll(from[i], to[i]);
    }
    s = s.replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
    if (s.length > 50) s = s.substring(0, 50).replaceAll(RegExp(r'-+$'), '');
    return s.isEmpty ? 'tema' : s;
  }

  Future<List<ui.Image>> _rasterPages() async {
    await WidgetsBinding.instance.endOfFrame;
    final out = <ui.Image>[];
    for (final k in _pageKeys) {
      final b = k.currentContext?.findRenderObject();
      if (b is! RenderRepaintBoundary) throw StateError('page not drawn');
      out.add(await b.toImage(pixelRatio: _pixelRatio));
    }
    return out;
  }

  Future<void> _export(String kind) async {
    setState(() {
      _busy = kind;
      _error = null;
    });
    try {
      final images = await _rasterPages();
      var ok = true;
      if (kind == 'pdf') {
        final pages = <(Uint8List, int, int)>[];
        for (final img in images) {
          pages.add(((await img.toByteData(format: ui.ImageByteFormat.rawRgba))!.buffer.asUint8List(), img.width, img.height));
        }
        ok = await saveFile('$_fileBase.pdf', await sheetPdf(pages, title: _title.text.trim()), 'application/pdf');
      } else {
        for (final (i, img) in images.indexed) {
          final png = (await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
          final name = images.length == 1 ? '$_fileBase.png' : '$_fileBase-${i + 1}.png';
          ok = await saveFile(name, png, 'image/png') && ok;
          if (i + 1 < images.length) await Future<void>.delayed(const Duration(milliseconds: 350));
        }
      }
      for (final img in images) {
        img.dispose();
      }
      if (!mounted) return;
      setState(() {
        _busy = null;
        if (!ok) _error = 'Descărcarea merge din browser: deschide site-ul pe calculator sau pe telefon.';
      });
    } catch (e) {
      debugPrint('homework export: $e');
      if (mounted) {
        setState(() {
          _busy = null;
          _error = 'Nu am putut face fișierul. Încearcă din nou.';
        });
      }
    }
  }

  Future<void> _send() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    setState(() => _busy = 'send');
    List<SchoolClass> classes = const [];
    var name = 'Profesor';
    try {
      final r = await Future.wait([Classes.taughtBy(uid).first, Classes.userName(uid)]);
      classes = r[0] as List<SchoolClass>;
      name = r[1] as String;
    } catch (_) {}
    if (!mounted) return;
    setState(() => _busy = null);
    final sent = await showHomeworkComposer(
      context,
      teacherId: uid,
      teacherName: name,
      classes: classes,
      preselectClasses: {if (classes.length == 1) classes.first.id},
      preselectProblems: List.of(_list),
      initialTitle: _title.text.trim(),
      initialText: _note.text.trim(),
    );
    if (sent == true && mounted) Navigator.of(context).pop(true);
  }

  // ---------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 900;
    final pieces = _loading ? const <_Piece>[] : _pieces();
    final pages = _loading || _list.isEmpty ? const <List<_Piece>>[] : _paginate(pieces);
    if (_pageKeys.length != pages.length) _pageKeys = [for (final _ in pages) GlobalKey()];
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure(pieces));

    final preview = MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: Stack(
        children: [
          if (pieces.isNotEmpty) Positioned(left: 0, top: 0, child: _measurer(pieces)),
          _previewPages(pages),
        ],
      ),
    );

    final settings = _settings();
    final busy = _busy != null;
    final n = _list.length;
    final body = wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: 360, child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 14, 16, 18), child: settings)),
              Container(width: 1, color: Pb.border),
              Expanded(child: Container(color: Pb.hoverBg, child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: preview))),
            ],
          )
        : SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [settings, const SizedBox(height: 18), preview]),
          );

    return wsDialogShell(
      title: 'Fișa de temă',
      subtitle: n == 0
          ? 'Nu a rămas nicio problemă pe fișă.'
          : '${n == 1 ? 'O problemă' : '$n probleme'}${pages.isEmpty ? '' : ', ${pages.length == 1 ? 'o pagină' : '${pages.length} pagini'} A4'}. Se descarcă așa cum le vezi.',
      maxWidth: wide ? 1100 : 600,
      body: wide ? SizedBox(height: MediaQuery.of(context).size.height * 0.86 - 140, child: body) : body,
      actions: [
        if (_error != null)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(_error!, style: const TextStyle(fontSize: 13, color: Color(0xFFE5484D), fontWeight: FontWeight.w600)),
          ),
        if (widget.canSend)
          PbButton(
            text: 'Trimite elevilor',
            icon: Icons.send_outlined,
            variant: PbVariant.outlinePrimary,
            loading: _busy == 'send',
            onPressed: busy || n == 0 ? null : _send,
          ),
        PbButton(
          text: 'PNG',
          icon: Icons.image_outlined,
          variant: PbVariant.outlineSecondary,
          loading: _busy == 'png',
          onPressed: busy || _loading || n == 0 ? null : () => _export('png'),
        ),
        PbButton(
          text: 'Descarcă PDF',
          icon: Icons.picture_as_pdf_outlined,
          loading: _busy == 'pdf',
          onPressed: busy || _loading || n == 0 ? null : () => _export('pdf'),
        ),
      ],
    );
  }

  Widget _previewPages(List<List<_Piece>> pages) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Pb.primary))),
      );
    }
    if (pages.isEmpty) {
      return Padding(padding: const EdgeInsets.all(40), child: Center(child: Text('Adaugă probleme din listă.', style: TextStyle(color: Pb.muted))));
    }
    return LayoutBuilder(
      builder: (context, b) {
        final w = b.maxWidth.clamp(200.0, 620.0);
        return Column(
          children: [
            for (final (i, p) in pages.indexed) ...[
              if (i > 0) const SizedBox(height: 16),
              Container(
                width: w,
                height: w * _pageH / _pageW,
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.16), blurRadius: 14, offset: const Offset(0, 4))],
                ),
                child: FittedBox(
                  child: RepaintBoundary(key: _pageKeys[i], child: _page(p, i + 1, pages.length)),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------------- settings
  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t.toUpperCase(), style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Pb.muted, letterSpacing: 0.5)),
      );

  Widget _field(TextEditingController c, String hint, {int lines = 1, int max = 120}) => TextField(
        controller: c,
        minLines: lines,
        maxLines: lines == 1 ? 1 : 6,
        maxLength: max,
        style: TextStyle(fontSize: 14.5, color: Pb.text),
        cursorColor: Pb.primary,
        decoration: Pb.input(hint: hint).copyWith(counterText: '', contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12)),
      );

  Widget _toggle(String text, bool v, ValueChanged<bool> onChanged, {String? sub}) => CkHover(
        onTap: () => setState(() => onChanged(!v)),
        builder: (h) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(color: h ? Pb.hoverBg : Colors.transparent, borderRadius: BorderRadius.circular(9)),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: v ? Pb.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: v ? Pb.primary : Pb.inputBorder, width: 1.6),
                ),
                child: v ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(text, style: TextStyle(fontSize: 14, color: Pb.text)),
                    if (sub != null) Text(sub, style: TextStyle(fontSize: 12, color: Pb.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  Widget _seg(String text, bool sel, VoidCallback onTap) => CkHover(
        onTap: onTap,
        builder: (h) => AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: sel ? Pb.primary : (h ? Pb.hoverBg : Colors.transparent),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: sel ? Pb.primary : Pb.border),
          ),
          child: Text(text, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: sel ? Colors.white : Pb.text)),
        ),
      );

  Widget _settings() {
    final answersAvailable = !_loading && _hasAnswers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _label('Antet'),
        _field(_title, 'Titlu, de ex. „Temă: Ecuații de gradul II”'),
        const SizedBox(height: 8),
        _field(_sub, 'Sub titlu (opțional): clasa, profesorul, termenul'),
        const SizedBox(height: 8),
        _field(_note, 'Cerința (opțional): ce să predea, cum se notează…', lines: 2, max: 1000),
        const SizedBox(height: 16),
        _label('Pe fișă'),
        _toggle('Rând pentru nume și clasă', _nameLine, (v) => _nameLine = v),
        _toggle('Titlurile problemelor', _titles, (v) => _titles = v),
        _toggle('Exemplele', _examples, (v) => _examples = v, sub: 'datele de intrare și ieșire, cu explicația'),
        if (answersAvailable) _toggle('Răspunsurile, pe o pagină la final', _answers, (v) => _answers = v, sub: 'pentru tine: scoate pagina înainte să o dai'),
        const SizedBox(height: 12),
        _label('Loc de rezolvare sub fiecare'),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (n, t) in const [(0, 'Deloc'), (4, '4 rânduri'), (8, '8 rânduri'), (14, '14 rânduri')])
              _seg(t, _space == n, () => setState(() => _space = n)),
          ],
        ),
        const SizedBox(height: 18),
        _label('Problemele, în ordine'),
        if (_list.isEmpty) Text('Nu a rămas niciuna.', style: TextStyle(fontSize: 13.5, color: Pb.muted)),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: (a, b) => setState(() => _list.insert(b, _list.removeAt(a))),
          children: [
            for (final (i, p) in _list.indexed)
              Container(
                key: ValueKey(p.progressKey),
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.fromLTRB(4, 4, 2, 4),
                decoration: BoxDecoration(color: Pb.hoverBg, borderRadius: BorderRadius.circular(10)),
                child: Row(
                  children: [
                    ReorderableDragStartListener(
                      index: i,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.grab,
                        child: Padding(padding: const EdgeInsets.all(6), child: Icon(Icons.drag_indicator, size: 18, color: Pb.muted)),
                      ),
                    ),
                    SizedBox(width: 22, child: Text('${i + 1}.', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Pb.muted))),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Pb.text)),
                          Text('#${p.id} · ${gradeInline(p.grade)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: Pb.muted)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, size: 16, color: Pb.muted),
                      splashRadius: 15,
                      tooltip: 'Scoate de pe fișă',
                      onPressed: () => setState(() => _list.removeAt(i)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The bar at the bottom of the problem list while a teacher picks problems
/// for a sheet: how many, and what to do with them.
class HomeworkPickBar extends StatelessWidget {
  final int count;
  final VoidCallback onOpen;
  final VoidCallback onClear;
  final VoidCallback onClose;
  final bool compact;
  const HomeworkPickBar({super.key, required this.count, required this.onOpen, required this.onClear, required this.onClose, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Pb.surface,
      elevation: 12,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: Pb.border))),
          padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 24, vertical: 10),
          child: Row(
            children: [
              Icon(Icons.assignment_outlined, size: 20, color: Pb.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      count == 0 ? 'Alege problemele pentru temă' : (count == 1 ? 'O problemă aleasă' : '$count probleme alese'),
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Pb.text),
                    ),
                    if (!compact)
                      Text('Apasă pe probleme ca să le bifezi; poți schimba clasa sau capitolul între timp.',
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: Pb.muted)),
                  ],
                ),
              ),
              if (count > 0 && !compact) ...[
                PbButton(text: 'Golește', variant: PbVariant.secondary, size: PbSize.sm, onPressed: onClear),
                const SizedBox(width: 8),
              ],
              PbButton(text: 'Renunță', variant: PbVariant.outlineSecondary, size: PbSize.sm, onPressed: onClose),
              const SizedBox(width: 8),
              PbButton(text: compact ? 'Fișa' : 'Fă fișa', icon: Icons.arrow_forward, size: PbSize.sm, onPressed: count == 0 ? null : onOpen),
            ],
          ),
        ),
      ),
    );
  }
}
