import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_link.dart';
import 'brand_mark.dart' show BrandLogo, BrandMark;
import 'code_workbench.dart';
import 'ide_statement.dart';
import 'pane_split.dart';
import 'theme_manager.dart';
import 'ui_components.dart' show Pb, PbButton, PbVariant, PbSize, showPbModal;
import 'home_kit.dart';
import 'home_ambient.dart' show HomeSky;

// =============================================================================
// IDE — the editor alone, on the whole screen, at /ide. A link can carry a
// program (/ide?limbaj=cpp&cod=…&in=…): "Distribuie" copies one with the code
// as it is, so a teacher sends a program and the student opens it ready to run.
// Without a link, the last program written here comes back. On the right, the
// statement of the problem being solved (ide_statement.dart); the link carries it too.
// =============================================================================
class IdeScreen extends StatefulWidget {
  final String? code; // from the link, base64url
  final String? lang;
  final String? input; // base64url
  final String? problem; // ProblemRef.key

  const IdeScreen({super.key, this.code, this.lang, this.input, this.problem});

  /// The link that opens [code] here.
  static String linkFor(String code, String lang, String input, {String? problem}) {
    final q = {'limbaj': lang, 'cod': _enc(code), if (input.trim().isNotEmpty) 'in': _enc(input), if (problem != null) 'problema': problem};
    return '${Uri.base.origin}${Uri(path: '/ide', queryParameters: q)}';
  }

  static String _enc(String s) => base64Url.encode(utf8.encode(s)).replaceAll('=', '');

  static String? _dec(String? s) {
    if (s == null || s.isEmpty) return null;
    try {
      return utf8.decode(base64Url.decode(base64Url.normalize(s)), allowMalformed: true);
    } catch (_) {
      return null;
    }
  }

  @override
  State<IdeScreen> createState() => _IdeScreenState();
}

class _IdeScreenState extends State<IdeScreen> {
  static const _kCode = 'ide_code';
  static const _kLang = 'ide_lang';
  static const _kInput = 'ide_input';
  static const _kProblem = 'ide_problem';
  static const _kPanel = 'ide_panel_open';
  static const _kSplit = 'ide_panel_split';
  static const _splitDefault = 0.68;
  static const _panelBeside = 1000.0; // narrower than this, the statement opens over the code

  static const Map<String, String> _starters = {
    'cpp': '#include <iostream>\nusing namespace std;\n\nint main() {\n    int n;\n    cin >> n;\n    cout << n * 2 << "\\n";\n    return 0;\n}\n',
    'python': 'n = int(input())\nprint(n * 2)\n',
  };

  String? _code;
  String _lang = 'cpp';
  String _input = '5';
  bool _fromLink = false;
  final GlobalKey _content = GlobalKey();
  GlobalKey _workbench = GlobalKey(); // a new one for a new program; it keeps the workbench when the panel opens or closes
  final ValueNotifier<ProblemRef?> _problem = ValueNotifier(null);
  bool _panelOpen = true;
  double _split = _splitDefault;

  @override
  void initState() {
    super.initState();
    // the theme deck and the homework dock stay away from a full-screen editor
    Future.microtask(() => ThemeManager.focusNotifier.value = true);
    _load();
    _loadPanel();
  }

  @override
  void dispose() {
    Future.microtask(() => ThemeManager.focusNotifier.value = false);
    _problem.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final linked = IdeScreen._dec(widget.code);
    final lang = widget.lang == 'python' ? 'python' : 'cpp';
    if (linked != null) {
      setState(() {
        _fromLink = true;
        _lang = widget.lang == null ? 'cpp' : lang;
        _code = linked;
        _input = IdeScreen._dec(widget.input) ?? '';
      });
      return;
    }
    String? code;
    String savedLang = 'cpp';
    String? input;
    try {
      final p = await SharedPreferences.getInstance();
      savedLang = p.getString(_kLang) == 'python' ? 'python' : 'cpp';
      code = p.getString(_kCode);
      input = p.getString(_kInput);
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _lang = savedLang;
      _code = code ?? _starters[savedLang]!;
      _input = input ?? '5';
    });
  }

  /// The panel as it was left, and the problem from the link or the one read last.
  Future<void> _loadPanel() async {
    String? key = widget.problem;
    try {
      final p = await SharedPreferences.getInstance();
      key ??= p.getString(_kProblem);
      if (!mounted) return;
      setState(() {
        _panelOpen = p.getBool(_kPanel) ?? true;
        _split = p.getDouble(_kSplit) ?? _splitDefault;
      });
    } catch (_) {}
    if (key == null) return;
    final all = await ProblemIndex.load();
    if (!mounted) return;
    for (final p in all) {
      if (p.key == key) _problem.value = p;
    }
  }

  void _pick(ProblemRef p) {
    _problem.value = p;
    _save(_kProblem, p.key);
  }

  void _setPanel(bool open) {
    setState(() => _panelOpen = open);
    SharedPreferences.getInstance().then((p) => p.setBool(_kPanel, open)).catchError((_) => false);
  }

  void _togglePanel() {
    if (MediaQuery.of(context).size.width >= _panelBeside) {
      _setPanel(!_panelOpen);
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => FractionallySizedBox(
        heightFactor: 0.9,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(HomeCard.radius)),
          child: Material(
            color: HomeInk.card,
            child: IdeStatementPanel(picked: _problem, onPick: _pick, onClose: () => Navigator.of(ctx).pop()),
          ),
        ),
      ),
    );
  }

  void _save(String key, String value) {
    SharedPreferences.getInstance().then((p) => p.setString(key, value)).catchError((_) => false);
  }

  void _onCode(String c) {
    _code = c;
    _save(_kCode, c);
  }

  void _onLang(String l) {
    final untouched = (_code ?? '').trim().isEmpty || _code!.trim() == _starters[_lang]!.trim();
    _lang = l;
    _save(_kLang, l);
    // the example program of the other language, while nothing is written yet
    if (untouched) {
      setState(() {
        _code = _starters[l]!;
        _workbench = GlobalKey();
      });
      _save(_kCode, _code!);
    }
  }

  void _onInput(String s) {
    _input = s;
    _save(_kInput, s);
  }

  void _toast(String msg) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 3), behavior: SnackBarBehavior.floating));
  }

  void _share() {
    final link = IdeScreen.linkFor(_code ?? '', _lang, _input, problem: _problem.value?.key);
    Clipboard.setData(ClipboardData(text: link));
    _toast(link.length > 6000
        ? 'Linkul a fost copiat (e lung, pentru că are tot programul în el).'
        : 'Linkul a fost copiat: cine îl deschide vede programul acesta, gata de rulat.');
  }

  Future<void> _newProgram() async {
    final lang = await showPbModal<String>(
      context,
      title: 'Program nou',
      body: Text('Programul de acum se înlocuiește. Dacă vrei să-l păstrezi, copiază-l sau ia-i linkul întâi.',
          style: TextStyle(fontSize: 14, color: Pb.muted, height: 1.4)),
      actions: (ctx) => [
        PbButton(text: 'Renunță', variant: PbVariant.outlineSecondary, size: PbSize.sm, onPressed: () => Navigator.of(ctx).pop()),
        PbButton(text: 'Python 3', variant: PbVariant.outlineSecondary, size: PbSize.sm, onPressed: () => Navigator.of(ctx).pop('python')),
        PbButton(text: 'C++', size: PbSize.sm, onPressed: () => Navigator.of(ctx).pop('cpp')),
      ],
    );
    if (lang == null || !mounted) return;
    setState(() {
      _lang = lang;
      _code = _starters[lang]!;
      _input = '5';
      _fromLink = false;
      _workbench = GlobalKey();
    });
    _save(_kLang, lang);
    _save(_kCode, _code!);
    _save(_kInput, _input);
    if (GoRouterState.of(context).uri.queryParameters.isNotEmpty) context.go('/ide');
  }

  void _keys() {
    const rows = [
      ('Ctrl+Enter', 'rulează programul'),
      ('Tab', 'acceptă sugestia gri'),
      ('Esc', 'renunță la sugestie'),
      ('Ctrl+Space', 'cere o sugestie acum'),
      ('Shift+Alt+F', 'aliniază tot codul'),
      ('Ctrl+/', 'comentează liniile'),
      ('Tab / Shift+Tab', 'indentează / scoate indentarea'),
      ('Alt+↑ / Alt+↓', 'mută linia'),
      ('Shift+Alt+↑ / ↓', 'copiază linia'),
      ('Ctrl+Shift+K', 'șterge linia'),
      ('Ctrl+Z / Ctrl+Y', 'anulează / refă'),
    ];
    showPbModal<void>(
      context,
      title: 'Scurtături',
      actions: (ctx) => [PbButton(text: 'Am înțeles', size: PbSize.sm, onPressed: () => Navigator.of(ctx).pop())],
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  SizedBox(
                    width: 150,
                    child: Text(r.$1, style: Pb.mono(13, color: Pb.text)),
                  ),
                  Expanded(child: Text(r.$2, style: TextStyle(fontSize: 14, color: Pb.muted))),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text('Parantezele și ghilimelele se închid singure. Tab-ul Stil arată, pe cod, ce e de aranjat.',
              style: TextStyle(fontSize: 13.5, color: Pb.muted, height: 1.4)),
        ],
      ),
    );
  }

  /// The bar, straight on the sky.
  Widget _bar(bool narrow) {
    final gap = SizedBox(width: narrow ? 6 : 8);
    Widget icon(IconData i, String tip, VoidCallback f) => HomeIcon(i, tip: tip, onTap: f, onSky: true, size: narrow ? 38 : 40);
    return SizedBox(
      height: narrow ? 60 : 68,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: narrow ? 12 : 20),
        child: Row(
          children: [
            Tooltip(
              message: 'Pagina principală',
              child: AppLink(
                to: '/',
                child: HomeTap(
                  label: 'Pagina principală',
                  onTap: () => context.go('/'),
                  builder: (_) => narrow ? const BrandMark(size: 28) : BrandLogo(color: HomeInk.text, accent: Pb.link, markSize: 28, fontSize: 17),
                ),
              ),
            ),
            SizedBox(width: narrow ? 10 : 16),
            Text('IDE', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: HomeInk.text, letterSpacing: -0.3)),
            if (_fromLink && !narrow) ...[
              const SizedBox(width: 12),
              HomeTag('Deschis dintr-un link', HomeInk.green, onSky: true),
            ],
            const Spacer(),
            icon(Icons.description_outlined, 'Cerința unei probleme', _togglePanel),
            gap,
            icon(Icons.note_add_outlined, 'Program nou', _newProgram),
            gap,
            icon(Icons.keyboard_outlined, 'Scurtături', _keys),
            gap,
            ValueListenableBuilder<ThemeMode>(
              valueListenable: ThemeManager.themeNotifier,
              builder: (_, m, __) => icon(
                m == ThemeMode.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                m == ThemeMode.dark ? 'Temă luminoasă' : 'Temă întunecată',
                ThemeManager.toggleTheme,
              ),
            ),
            gap,
            narrow
                ? icon(Icons.link, 'Distribuie (copiază linkul)', _share)
                : PbButton(text: 'Distribuie', icon: Icons.link, onPressed: _share),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final narrow = width < 700;
    final Widget workbench = _code == null
        ? Center(child: CircularProgressIndicator(color: Pb.link))
        : CodeWorkbench(
            key: _workbench,
            initialCode: _code!,
            initialLang: _lang,
            initialStdin: _input,
            compact: narrow,
            styleCheck: true,
            sideConsole: true,
            autocomplete: !narrow, // accepted with Tab, which a phone does not have
            onCodeChanged: _onCode,
            onLangChanged: _onLang,
            onStdinChanged: _onInput,
          );
    // on a phone the card is as wide as the screen, only its top corners are round
    final round = narrow ? const BorderRadius.vertical(top: Radius.circular(HomeCard.radius)) : BorderRadius.circular(HomeCard.radius);
    Widget card(Widget child) => DecoratedBox(
      decoration: narrow ? BoxDecoration(color: HomeInk.card, borderRadius: round) : HomeDeco(),
      child: ClipRRect(borderRadius: round, child: child),
    );
    return Scaffold(
      backgroundColor: Pb.page,
      body: HomeSky(
        armies: false,
        blockers: [_content],
        child: SafeArea(
          key: _content,
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _bar(narrow),
              Expanded(
                child: Padding(
                  padding: narrow ? EdgeInsets.zero : const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: _panelOpen && width >= _panelBeside
                      ? PaneSplit(
                          axis: Axis.horizontal,
                          ratio: _split,
                          defaultRatio: _splitDefault,
                          minFirst: 480,
                          minSecond: 300,
                          gap: 16,
                          onChanged: (r) => setState(() => _split = r),
                          onChangeEnd: () => SharedPreferences.getInstance().then((p) => p.setDouble(_kSplit, _split)).catchError((_) => false),
                          first: card(workbench),
                          second: card(IdeStatementPanel(picked: _problem, onPick: _pick, onClose: () => _setPanel(false))),
                        )
                      : card(workbench),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
