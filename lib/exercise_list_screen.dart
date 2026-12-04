import 'glass.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';

import 'app_link.dart';
import 'app_colors.dart';
import 'classes_models.dart' show Classes, HwProblem, Solution;
import 'custom_navbar.dart' show CustomNavbar;
import 'progress.dart';
import 'home_ambient.dart' show HomeSky, HomeScene;
import 'sticky_footer.dart';
import 'ui_components.dart' show StyleBuilder, AppStyle, Pb, PbButton, PbVariant, PbSize, PbLink, PbContainer, PbLineTab, PbLineTabs;
import 'grade_label.dart';
import 'problem_thumb.dart';
import 'problem_author.dart';
import 'row_glow.dart';
import 'theme_manager.dart';
import 'exercise_facets.dart';
import 'homework_export.dart';
import 'bac_papers.dart';
import 'grile.dart';

part 'exercise_list_views.dart';

class ExerciseListScreen extends StatefulWidget {
  final String subject;
  final String? grade;
  final String? category; // a chapter to open on, as in exercises.json
  final String? view; // ?vedere=lista|carduri|compact|tabla|ani: the view to open in
  final String? search; // ?cauta=...: a search to open with

  const ExerciseListScreen({super.key, required this.subject, this.grade, this.category, this.view, this.search});

  /// A line about every problem (the start of its statement, the first example),
  /// from tool/summaries.py: read once, shared by every visit to the list.
  static Future<Map<String, dynamic>>? _summaries;
  static Future<Map<String, dynamic>> summaries() => _summaries ??= rootBundle
      .loadString('assets/data/summaries.json')
      .then((s) => json.decode(s) as Map<String, dynamic>)
      .catchError((_) => <String, dynamic>{});

  /// Last subject opened, so /exercitii lands back on it.
  static const String lastSubjectKey = 'exercises_last_subject';

  static const List<(IconData, String, String)> subjects = [
    (Icons.data_object, 'Informatică', 'Algoritmi și C++'),
    (Icons.functions, 'Matematică', 'Algebră, analiză, geometrie'),
  ];

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> allExercises = [];
  List<Map<String, dynamic>> displayedExercises = [];

  String selectedGrade = "9";
  bool _bac = false; // the BAC papers (PDFs) shown instead of the problems, Informatică only
  bool _grile = false; // the multiple-choice zone (lib/grile.dart) instead of the problems
  String? _grileSet; // the set to show first there, when opened from its chapter
  List<GrileSet> _grileSets = const []; // the subject's sets: a tab when there are any
  String selectedCategory = "Toate";
  String searchQuery = "";

  List<String> availableGrades = [];
  List<String> availableCategories = [];

  bool isLoading = true;
  int completedCount = 0;

  // ---- clean state
  final ScrollController _cScroll = ScrollController();
  final TextEditingController _cSearch = TextEditingController();
  Set<String> _solved = {};
  Set<String> _tried = {}; // progress keys tried and not solved (yet)

  // one clock for every solved / tried row's glow
  late final AnimationController _glow = AnimationController(vsync: this, duration: const Duration(milliseconds: 5200));
  bool get _glowMoves => ThemeManager.motionNotifier.value && !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);
  bool _isTried(Map<String, dynamic> e) => _tried.contains("${widget.subject}_${selectedGrade}_${e['id']}") || (_review(e)?.rejected ?? false);

  /// Runs the clock only while motion is on and some problem shown glows:
  /// a list with nothing solved or tried draws no frames for it.
  void _syncGlow() {
    if (!mounted) return;
    final run = _glowMoves && displayedExercises.any((e) => _isSolved(e) || _isTried(e));
    if (run == _glow.isAnimating) return;
    run ? _glow.repeat() : _glow.stop();
    setState(() {});
  }
  Map<String, Solution> _sent = {}; // maths sent to be checked, by progress key: waiting or turned down
  StreamSubscription? _sentSub;
  String _cDiff = 'toate';
  String _cStatus = 'toate'; // toate, nerezolvate, incercate, rezolvate
  int? _fYear; // the subcategories at the top: a year, a kind of paper, the classes
  String? _fType;
  String? _fClasses;
  String _sort = 'implicit'; // implicit, nou, vechi, usor, greu, titlu
  ExView _view = ExView.lista;
  bool? _fOpen; // the subcategories shown in full (on a phone they fold, unless opened)
  ExSearch _search = ExSearch('');
  final Map<Object?, int> _scores = {}; // by id: how well each problem answers the search
  int _otherChapters = 0; // problems found by the search in the grade's other chapters
  Map<String, int> _otherGrades = {}; // and in the other grades, when none here
  static const String _viewKey = 'exercises_view';
  // a teacher picking problems for a homework sheet: a tap ticks, it doesn't open
  bool _isTeacher = false;
  bool _hwMode = false;
  final Map<String, HwProblem> _hwPicked = {}; // by progress key, in the order ticked
  void _set(VoidCallback f) => setState(f);
  bool _cHidden = false;
  int _cLimit = 25;
  final GlobalKey _cTopKey = GlobalKey();
  final GlobalKey _cMainKey = GlobalKey();
  final GlobalKey _cFootKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    selectedGrade = widget.grade ?? "9";
    if (selectedGrade == 'BAC') {
      _bac = widget.subject == 'Informatică';
      selectedGrade = '12';
    }
    if (selectedGrade == 'Grile') {
      _grile = true;
      selectedGrade = '9';
    }
    GrileSet.load().then((s) {
      if (mounted) setState(() => _grileSets = GrileSet.forSubject(s, widget.subject));
    });
    selectedCategory = widget.category ?? "Toate";
    if ((widget.search ?? '').trim().isNotEmpty) {
      searchQuery = widget.search!;
      _cSearch.text = searchQuery;
    }
    _loadAllExercises();
    final asked = ExView.values.where((x) => x.name == widget.view);
    if (asked.isNotEmpty) _view = asked.first;
    if (asked.isEmpty) SharedPreferences.getInstance().then((p) {
      final v = p.getString(_viewKey);
      final view = ExView.values.where((x) => x.name == v);
      if (mounted && view.isNotEmpty) setState(() => _view = view.first);
    });
    solvedChanged.addListener(_updateCategoriesAndFilter);
    ThemeManager.motionNotifier.addListener(_syncGlow);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      Classes.roleOf(uid).then((r) {
        if (mounted && r == 'teacher') setState(() => _isTeacher = true);
      });
      _sentSub = Classes.mySolutions(uid).listen((m) {
        if (mounted) setState(() => _sent = {for (final e in m.entries) if (e.value.isSheet) e.key: e.value});
      }, onError: (_) {});
    }
    if (ExerciseListScreen.subjects.any((m) => m.$2 == widget.subject)) {
      SharedPreferences.getInstance().then((p) => p.setString(ExerciseListScreen.lastSubjectKey, widget.subject));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncGlow());
  }

  void _switchSubject(String materie) {
    if (materie == widget.subject) return;
    context.go('/lista-exercitii?materie=${Uri.encodeComponent(materie)}');
  }

  @override
  void dispose() {
    solvedChanged.removeListener(_updateCategoriesAndFilter);
    ThemeManager.motionNotifier.removeListener(_syncGlow);
    _glow.dispose();
    _sentSub?.cancel();
    _scrollController.dispose();
    _cScroll.dispose();
    _cSearch.dispose();
    super.dispose();
  }

  Future<void> _loadAllExercises() async {
    setState(() => isLoading = true);

    List<Map<String, dynamic>> fetched = [];
    Set<String> tempGrades = {};

    try {
      final String response = await rootBundle.loadString('assets/data/exercises.json');
      final data = json.decode(response);
      final about = (await ExerciseListScreen.summaries())[widget.subject] as Map<String, dynamic>? ?? const {};

      final subjectData = data[widget.subject];
      if (subjectData != null) {
        (subjectData as Map<String, dynamic>).forEach((gradeKey, categoriesMap) {
          tempGrades.add(gradeKey);
          (categoriesMap as Map<String, dynamic>).forEach((categoryName, exercisesList) {
            for (var ex in (exercisesList as List<dynamic>)) {
              fetched.add({
                'id': ex['id'],
                'grade': gradeKey,
                'category': categoryName,
                'title': ex['title'] ?? "Fără titlu",
                'difficulty': ex['difficulty'] ?? "ușoară",
                'sursa': ex['sursa'] ?? '',
                ..._facetsOf('${ex['sursa'] ?? ''}', categoryName),
                'source': 'json',
                'about': (about[gradeKey] as Map<String, dynamic>?)?['${ex['id']}'],
              });
            }
          });
        });
      }
    } catch (e) {
      debugPrint("Eroare JSON: $e");
    }

    void show() {
      if (!mounted) return;
      setState(() {
        allExercises = List.of(fetched);
        availableGrades = tempGrades.toList()..sort(compareGrades);

        if (!availableGrades.contains(selectedGrade) && availableGrades.isNotEmpty) {
          selectedGrade = availableGrades.first;
        }
        isLoading = false;
      });

      _updateCategoriesAndFilter();
    }

    // The app's own problems are on the page at once; those added by teachers
    // join them when the network answers (it used to hold back the whole list).
    final fromApp = fetched.length;
    if (fromApp > 0) show();

    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('exercises')
          .where('subject', isEqualTo: widget.subject)
          .where('approved', isEqualTo: true)
          .get();

      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        final gradeStr = data['grade']?.toString() ?? "N/A";

        fetched.add({
          'id': doc.id,
          'grade': gradeStr,
          'category': data['category'] ?? "General",
          'title': data['title'] ?? "Fără titlu",
          'difficulty': data['difficulty'] ?? "ușoară",
          'sursa': data['sursa'] ?? '',
          ..._facetsOf('${data['sursa'] ?? ''}', '${data['category'] ?? 'General'}'),
          'source': 'firebase',
          'autor': data['autor'],
        });
        tempGrades.add(gradeStr);
      }
    } catch (e) {
      debugPrint("Eroare Firestore: $e");
    }

    if (fetched.length != fromApp || fromApp == 0) show();
  }

  void _updateCategoriesAndFilter() async {
    Set<String> tempCategories = {};
    List<Map<String, dynamic>> gradeFiltered = [];

    for (var ex in allExercises) {
      if (ex['grade'] == selectedGrade) {
        tempCategories.add(ex['category']);
        gradeFiltered.add(ex);
      }
    }

    int done = 0;
    final prefs = await SharedPreferences.getInstance();
    final solved = prefs.getKeys().where((k) => prefs.get(k) == true).toSet();
    for (var ex in gradeFiltered) {
      final key = "${widget.subject}_${selectedGrade}_${ex['id']}";
      if (solved.contains(key)) done++;
    }

    if (!mounted) return;
    final tried = {
      for (final k in prefs.getKeys())
        if (k.startsWith(triedPrefix)) k.substring(triedPrefix.length),
    };
    setState(() {
      _solved = solved;
      _tried = tried;
      completedCount = done;
      // by the chapter's number ("2." before "10."), then by name
      int no(String c) => int.tryParse(RegExp(r'^\d+').stringMatch(c) ?? '') ?? 9999;
      availableCategories = tempCategories.toList()..sort((a, b) => no(a) != no(b) ? no(a).compareTo(no(b)) : a.compareTo(b));

      if (selectedCategory != "Toate" && !availableCategories.contains(selectedCategory)) {
        selectedCategory = "Toate";
      }

      var filtered = gradeFiltered;
      if (selectedCategory != "Toate") {
        filtered = filtered.where((ex) => ex['category'] == selectedCategory).toList();
      }

      _search = ExSearch(searchQuery);
      _scores.clear();
      _otherChapters = 0;
      _otherGrades = {};
      if (!_search.isEmpty) {
        // every word typed, anywhere in the title, chapter, source or statement,
        // a letter wrong forgiven: "2024 iunie", "simulare", "matrce", "#61"
        for (final ex in gradeFiltered) {
          final sc = _scoreOf(ex);
          if (sc > 0) _scores[ex['id']] = sc;
        }
        filtered = filtered.where((ex) => _scores.containsKey(ex['id'])).toList();
        if (selectedCategory != 'Toate') _otherChapters = _scores.length - filtered.length;
        if (_scores.isEmpty) {
          final other = <String, int>{};
          for (final ex in allExercises) {
            if (ex['grade'] != selectedGrade && _scoreOf(ex) > 0) other['${ex['grade']}'] = (other['${ex['grade']}'] ?? 0) + 1;
          }
          _otherGrades = other;
        }
      }

      displayedExercises = filtered;
    });
    _syncGlow();
  }

  static Map<String, dynamic> _facetsOf(String sursa, String category) => {
        'year': ExFacets.year(sursa),
        'type': ExFacets.type(sursa, category),
        'classes': ExFacets.classes(sursa),
      };

  int _scoreOf(Map<String, dynamic> ex) => _search.score(
        id: '${ex['id']}',
        title: '${ex['title']}',
        category: '${ex['category']}',
        sursa: '${ex['sursa'] ?? ''}',
        statement: '${(ex['about'] as Map?)?['s'] ?? ''}',
        difficulty: '${ex['difficulty'] ?? ''}',
      );

  Future<bool> _isExerciseDone(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final key = "${widget.subject}_${selectedGrade}_$id";
    return prefs.get(key) == true;
  }

  HwProblem _hwOf(Map<String, dynamic> ex) =>
      HwProblem(id: '${ex['id']}', title: '${ex['title']}', subject: widget.subject, grade: '${ex['grade'] ?? selectedGrade}');

  bool _isPicked(Map<String, dynamic> ex) => _hwPicked.containsKey(_hwOf(ex).progressKey);

  void _togglePick(Map<String, dynamic> ex) {
    final p = _hwOf(ex);
    setState(() => _hwPicked.containsKey(p.progressKey) ? _hwPicked.remove(p.progressKey) : _hwPicked[p.progressKey] = p);
  }

  /// The ticked problems shown now, all of them or none.
  void _pickAll(List<Map<String, dynamic>> rows) {
    final all = rows.every(_isPicked);
    setState(() {
      for (final e in rows) {
        final p = _hwOf(e);
        all ? _hwPicked.remove(p.progressKey) : _hwPicked.putIfAbsent(p.progressKey, () => p);
      }
    });
  }

  Future<void> _openSheet() async {
    final list = _hwPicked.values.toList();
    final sent = await showHomeworkExport(context, problems: list, chapter: selectedCategory, canSend: _isTeacher);
    if (!mounted) return;
    setState(() {
      // the sheet reorders and removes: the list keeps what it kept
      _hwPicked
        ..clear()
        ..addEntries(list.map((p) => MapEntry(p.progressKey, p)));
      if (sent == true) {
        _hwPicked.clear();
        _hwMode = false;
      }
    });
    if (sent == true) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content: Text('Tema a fost trimisă elevilor.')));
    }
  }

  /// A tick box in place of the solved mark, while picking.
  Widget _pickBox(Map<String, dynamic> e, double size) {
    final sel = _isPicked(e);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: size - 2,
      height: size - 2,
      decoration: BoxDecoration(
        color: sel ? Pb.primary : Pb.surface,
        borderRadius: BorderRadius.circular(size * 0.26),
        border: Border.all(color: sel ? Pb.primary : Pb.inputBorder, width: 1.7),
      ),
      child: sel ? Icon(Icons.check, size: size * 0.66, color: Colors.white) : null,
    );
  }

  Future<void> _openExercise(Map<String, dynamic> ex) async {
    if (_hwMode) return _togglePick(ex);
    final encodedMaterie = Uri.encodeComponent(widget.subject);
    final encodedClasa = Uri.encodeComponent(selectedGrade);
    await context.push('/exercitiu/${ex["id"]}?materie=$encodedMaterie&clasa=$encodedClasa');
    if (mounted) _updateCategoriesAndFilter();
  }

  /// The Grile tab, with [set] first (from its chapter's link).
  void _openGrile(String? set) => setState(() {
        _grile = true;
        _bac = false;
        _grileSet = set;
      });

  /// The grile set made for the chapter on screen, if there is one.
  GrileSet? get _chapterGrile {
    for (final s in _grileSets) {
      if (s.grade == selectedGrade && s.chapter == selectedCategory) return s;
    }
    return null;
  }

  /// A problem from the BAC papers' tab, opened in its own grade.
  Future<void> _openFromPaper(Map<String, dynamic> ex) async {
    final m = Uri.encodeComponent(widget.subject);
    final c = Uri.encodeComponent('${ex['grade'] ?? '12'}');
    await context.push('/exercitiu/${ex["id"]}?materie=$m&clasa=$c');
    if (mounted) _updateCategoriesAndFilter();
  }

  void _selectGrade(String g) {
    setState(() {
      _bac = false;
      _grile = false;
      selectedGrade = g;
      _cLimit = 25;
      _fYear = null;
      _fType = null;
      _fClasses = null;
    });
    _updateCategoriesAndFilter();
  }

  @override
  Widget build(BuildContext context) {
    return StyleBuilder(
      builder: (context, s) => s.isClean
          ? _buildClean(MediaQuery.of(context).size.width < 900)
          : _buildRetro(MediaQuery.of(context).size.width < 800),
    );
  }

  // ===========================================================================
  // CLEAN — subject header with progress ring, categories, problem table
  // ===========================================================================
  static const Color _cGreen = Color(0xFF10B981);
  static const Color _cAmber = Color(0xFFF59E0B);
  static const Color _cRose = Color(0xFFE5484D);
  static const Color _cBlue = Color(0xFF3B82F6);
  static const List<Color> _catColors = [Pb.primary, _cBlue, _cAmber, _cRose, Color(0xFF8B5CF6), Color(0xFF14B8A6)];

  Color get _subjectColor => _colorOf(widget.subject);

  Color _colorOf(String subject) {
    final l = subject.toLowerCase();
    if (l.startsWith('mat')) return _cRose;
    if (l.contains('info')) return Pb.primary;
    if (l.contains('engl')) return _cAmber;
    if (l.contains('rom')) return _cBlue;
    if (l.contains('fiz')) return const Color(0xFF8B5CF6);
    if (l.contains('chim')) return const Color(0xFF14B8A6);
    return Pb.primary;
  }

  String _gradeLabel(String g) => gradeShort(g);

  Color _catColor(String cat) {
    final i = availableCategories.indexOf(cat);
    return _catColors[(i < 0 ? 0 : i) % _catColors.length];
  }

  Color _diffColor(String d) {
    final step = hardStepColor(d);
    if (step != null) return step;
    final l = d.toLowerCase();
    if (l.startsWith('u') || l.startsWith('e')) return _cGreen;
    if (l.startsWith('m')) return _cAmber;
    if (l.startsWith('g') || l.startsWith('h') || l.startsWith('d')) return _cRose;
    return Pb.muted;
  }

  String _diffKey(String d) {
    if (hardStep(d) != null) return 'grea';
    final l = d.toLowerCase();
    if (l.startsWith('u') || l.startsWith('e')) return 'usoara';
    if (l.startsWith('m')) return 'medie';
    if (l.startsWith('g') || l.startsWith('h') || l.startsWith('d')) return 'grea';
    return 'alta';
  }

  bool _isSolved(Map<String, dynamic> ex) {
    final key = "${widget.subject}_${selectedGrade}_${ex['id']}";
    return _sent[key]?.approved ?? _solved.contains(key);
  }

  /// A maths solution sent and not accepted (yet): waiting, or turned down.
  Solution? _review(Map<String, dynamic> ex) {
    final s = _sent["${widget.subject}_${selectedGrade}_${ex['id']}"];
    return s != null && (s.pending || s.rejected) ? s : null;
  }

  Widget _buildClean(bool isMobile) {
    final inGrade = allExercises.where((e) => e['grade'] == selectedGrade).toList();
    final rows = _sorted(displayedExercises.where((e) => _passes(e)).toList());

    Widget box(double max, Widget child) => Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: max),
            child: Padding(padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 24), child: child),
          ),
        );

    Widget slide(double dx, Widget child) => AnimatedSlide(
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeInOutCubic,
          offset: _cHidden ? Offset(dx, 0) : Offset.zero,
          child: IgnorePointer(ignoring: _cHidden, child: child),
        );

    final Widget body;
    if (_grile) {
      body = slide(1.6, GrileView(key: ValueKey('grile-$_grileSet'), subject: widget.subject, isMobile: isMobile, openSet: _grileSet));
    } else if (_bac && !isLoading) {
      body = slide(1.6, BacPapersView(problems: allExercises, onOpenProblem: _openFromPaper, isMobile: isMobile));
    } else if (isLoading) {
      body = GlassBox(
        radius: 14,
        padding: const EdgeInsets.all(28),
        child: Row(
          children: [
            const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Pb.primary)),
            const SizedBox(width: 12),
            Text('Se încarcă problemele...', style: TextStyle(fontSize: 14, color: Pb.muted)),
          ],
        ),
      );
    } else if (isMobile) {
      body = slide(
        -1.4,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [_cCategoryChips(inGrade), const SizedBox(height: 12), _cResults(rows, isMobile)],
        ),
      );
    } else {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 260, child: slide(-3.2, _cCategories(_search.isEmpty ? inGrade : inGrade.where((e) => _scores.containsKey(e['id'])).toList()))),
          const SizedBox(width: 20),
          Expanded(child: slide(1.6, _cResults(rows, isMobile))),
        ],
      );
    }

    return Scaffold(
      backgroundColor: Pb.page,
      bottomNavigationBar: _hwMode
          ? HomeworkPickBar(
              count: _hwPicked.length,
              compact: isMobile,
              onOpen: _openSheet,
              onClear: () => setState(_hwPicked.clear),
              onClose: () => setState(() => _hwMode = false),
            )
          : null,
      body: Column(
        children: [
          const CustomNavbar(),
          Expanded(
            child: HomeSky(
              scene: HomeScene.fantasy,
              blockers: [_cTopKey, if (!_cHidden) _cMainKey, _cFootKey],
              cardsHidden: _cHidden,
              onToggleCards: () => setState(() => _cHidden = !_cHidden),
              hideLabel: 'Ascunde problemele',
              showLabel: 'Arată problemele',
              child: StickyFooterScroll(
                controller: _cScroll,
                body: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: isMobile ? 20 : 36),
                      box(1180, KeyedSubtree(key: _cTopKey, child: _LReveal(child: _cHeader(inGrade, isMobile)))),
                      SizedBox(height: isMobile ? 14 : 20),
                      box(
                          1180,
                          KeyedSubtree(
                            key: _cMainKey,
                            child: _LReveal(
                              delayMs: 140,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (!isLoading && !_bac && !_grile) ...[slide(isMobile ? -1.4 : 1.6, _cFacetBar(isMobile)), SizedBox(height: isMobile ? 12 : 16)],
                                  body,
                                ],
                              ),
                            ),
                          )),
                    ],
                  ),
                footer: KeyedSubtree(key: _cFootKey, child: _cFooter(isMobile)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- header
  Widget _cHeader(List<Map<String, dynamic>> inGrade, bool isMobile) {
    final c = _subjectColor;
    final total = inGrade.length;
    final ratio = total == 0 ? 0.0 : completedCount / total;

    final ring = SizedBox(
      width: isMobile ? 84 : 96,
      height: isMobile ? 84 : 96,
      child: Stack(
        fit: StackFit.expand,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: ratio),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => CircularProgressIndicator(
              value: v,
              strokeWidth: 8,
              strokeCap: StrokeCap.round,
              backgroundColor: Pb.gray,
              color: c,
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$completedCount', style: TextStyle(fontSize: isMobile ? 24 : 28, fontWeight: FontWeight.w700, color: Pb.text, height: 1)),
                Text('din $total', style: TextStyle(fontSize: 12, color: Pb.muted)),
              ],
            ),
          ),
        ],
      ),
    );

    final toggle = PbLineTabs(children: [
      for (final g in availableGrades)
        PbLineTab(
          label: _gradeLabel(g),
          count: '${allExercises.where((e) => e['grade'] == g).length}',
          selected: selectedGrade == g && !_bac && !_grile,
          color: c,
          onTap: () => _selectGrade(g),
        ),
      // the papers themselves, as PDFs: Informatică's BAC
      if (widget.subject == 'Informatică')
        PbLineTab(
          label: 'Subiecte BAC',
          icon: Icons.picture_as_pdf_outlined,
          selected: _bac,
          color: c,
          onTap: () => setState(() {
            _bac = true;
            _grile = false;
          }),
        ),
      // the multiple-choice zone, when the subject has grile
      if (_grileSets.isNotEmpty)
        PbLineTab(
          label: 'Grile',
          icon: Icons.checklist_rtl,
          count: '${_grileSets.fold<int>(0, (n, s) => n + s.all.length)}',
          selected: _grile,
          color: c,
          onTap: () => _openGrile(null),
        ),
      // the university section: a page of its own, with its own look
      Container(width: 1, height: 18, margin: const EdgeInsets.fromLTRB(4, 0, 4, 9), color: Pb.border),
      AppLink(
        to: '/acs',
        child: PbLineTab(
          label: 'ACS',
          labelStyle: const TextStyle(fontFamily: 'Iosevka', fontSize: 14.5),
          trailing: Icon(Icons.arrow_outward, size: 13, color: Pb.muted),
          selected: false,
          onTap: () => context.go('/acs'),
        ),
      ),
    ]);

    Widget subjectTile(IconData icon, String name, String tagline) {
      final sel = widget.subject == name;
      final sc = _colorOf(name);
      return _LHover(
        onTap: () => _switchSubject(name),
        builder: (h) {
          final badge = AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: isMobile ? 34 : 42,
            height: isMobile ? 34 : 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: sel ? sc : sc.withOpacity(h ? 0.18 : 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: isMobile ? 18 : 21, color: sel ? Colors.white : sc),
          );
          final title = Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: isMobile ? 14.5 : 16.5, fontWeight: FontWeight.w700, color: sel || h ? Pb.text : Pb.muted, letterSpacing: -0.2),
          );
          return AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(0, h && !sel ? -2 : 0, 0),
            padding: EdgeInsets.all(isMobile ? 10 : 12),
            decoration: BoxDecoration(
              color: sel ? sc.withOpacity(0.08) : (h ? Pb.hoverBg : Colors.transparent),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: sel ? sc.withOpacity(0.65) : Pb.border, width: 1.5),
              boxShadow: sel ? [BoxShadow(color: sc.withOpacity(0.18), blurRadius: 18, offset: const Offset(0, 6))] : null,
            ),
            child: Row(
              children: [
                badge,
                SizedBox(width: isMobile ? 9 : 12),
                Expanded(
                  child: isMobile
                      ? title
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            title,
                            const SizedBox(height: 1),
                            Text(tagline, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: Pb.muted)),
                          ],
                        ),
                ),
                if (!isMobile)
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: sel ? 1 : 0,
                    child: Icon(Icons.check_circle, size: 18, color: sc),
                  ),
              ],
            ),
          );
        },
      );
    }

    final search = TextField(
      controller: _cSearch,
      onChanged: (v) {
        searchQuery = v;
        _cLimit = 25;
        _updateCategoriesAndFilter();
      },
      style: TextStyle(fontSize: 14.5, color: Pb.text),
      cursorColor: Pb.primary,
      decoration: Pb.input(hint: isMobile ? 'Caută: titlu, enunț, sursă, #id' : 'Caută în titlu, enunț, capitol sau sursă (ex. 2024 iunie, matrice, #61)').copyWith(
        prefixIcon: Icon(Icons.search, size: 18, color: Pb.muted),
        prefixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 38),
        suffixIcon: searchQuery.isEmpty
            ? null
            : IconButton(
                icon: Icon(Icons.close, size: 17, color: Pb.muted),
                splashRadius: 16,
                onPressed: () {
                  _cSearch.clear();
                  searchQuery = '';
                  _updateCategoriesAndFilter();
                },
              ),
        contentPadding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
      ),
    );

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Probleme cu evaluare automată', style: TextStyle(fontSize: 13, color: Pb.muted)),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Row(
            children: [
              for (final (i, m) in ExerciseListScreen.subjects.indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: subjectTile(m.$1, m.$2, m.$3)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _grile
              ? 'Grile pe capitole, cu explicații: teste rapide, secțiuni întregi și greșelile tale, reluate până le știi.'
              : _bac
              ? 'Subiectele de bacalaureat la informatică, cu baremele lor, din 2019 până azi.'
              : total == 0
              ? 'Nu sunt încă probleme pentru ${isSchoolGrade(selectedGrade) ? 'clasa ${_gradeLabel(selectedGrade)}' : selectedGrade}.'
              : '${isSchoolGrade(selectedGrade) ? 'Clasa ${_gradeLabel(selectedGrade)}' : selectedGrade}: $total probleme în ${availableCategories.length} capitole. '
                  '${completedCount == total && total > 0 ? 'Le-ai rezolvat pe toate!' : 'Mai ai ${total - completedCount} de rezolvat.'}',
          style: TextStyle(fontSize: 14.5, color: Pb.muted, height: 1.5),
        ),
      ],
    );

    return GlassBox(
      radius: 18,
      padding: EdgeInsets.all(isMobile ? 18 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          isMobile
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [info, if (!_bac && !_grile) ...[const SizedBox(height: 14), ring]])
              : Row(children: [Expanded(child: info), if (!_bac && !_grile) ...[const SizedBox(width: 24), ring]]),
          const SizedBox(height: 18),
          if (isMobile) ...[
            if (availableGrades.isNotEmpty)
              Align(alignment: Alignment.centerLeft, child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: toggle)),
            const SizedBox(height: 10),
            search,
          ] else
            Row(
              children: [
                if (availableGrades.isNotEmpty) toggle,
                const SizedBox(width: 16),
                Expanded(child: search),
              ],
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- categories
  Widget _cCategories(List<Map<String, dynamic>> inGrade) {
    Widget row(String cat, int count, int done, Color? c) {
      final sel = selectedCategory == cat;
      final accent = c ?? Pb.primary;
      return _LHover(
        onTap: () {
          setState(() {
            selectedCategory = cat;
            _cLimit = 25;
          });
          _updateCategoriesAndFilter();
        },
        builder: (h) => AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: sel ? accent.withOpacity(0.08) : (h ? Pb.hoverBg : Colors.transparent),
            border: Border(
              top: BorderSide(color: Pb.border),
              left: BorderSide(color: sel ? accent : Colors.transparent, width: 3),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(13, 10, 14, 10),
          child: Row(
            children: [
              if (c != null)
                Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle))
              else
                Icon(Icons.apps, size: 14, color: sel ? accent : Pb.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  AppStyle.sentence(cat),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13.5, fontWeight: sel ? FontWeight.w600 : FontWeight.w400, color: sel || h ? Pb.text : Pb.muted),
                ),
              ),
              const SizedBox(width: 8),
              Text(done > 0 ? '$done/$count' : '$count', style: TextStyle(fontSize: 12.5, color: done == count && count > 0 ? _cGreen : Pb.muted)),
            ],
          ),
        ),
      );
    }

    int doneIn(Iterable<Map<String, dynamic>> l) => l.where(_isSolved).length;

    return GlassBox(
      radius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Icon(Icons.folder_open_outlined, size: 18, color: Pb.muted),
                const SizedBox(width: 8),
                Text('Capitole', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: Pb.text)),
              ],
            ),
          ),
          row('Toate', inGrade.length, doneIn(inGrade), null),
          for (final cat in availableCategories)
            row(cat, inGrade.where((e) => e['category'] == cat).length, doneIn(inGrade.where((e) => e['category'] == cat)), _catColor(cat)),
        ],
      ),
    );
  }

  Widget _cChip(String label, bool sel, VoidCallback onTap, {Color? color, IconData? icon}) {
    final accent = color ?? Pb.link;
    return _LHover(
      onTap: onTap,
      builder: (h) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: sel ? accent.withOpacity(0.10) : (h ? Pb.hoverBg : Colors.transparent),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: sel ? accent.withOpacity(0.6) : Pb.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (color != null) ...[
              Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 6),
            ],
            if (icon != null) ...[Icon(icon, size: 14, color: sel ? accent : Pb.muted), const SizedBox(width: 5)],
            Text(label, style: TextStyle(fontSize: 13, fontWeight: sel ? FontWeight.w600 : FontWeight.w500, color: sel ? accent : Pb.text)),
          ],
        ),
      ),
    );
  }

  Widget _cCategoryChips(List<Map<String, dynamic>> inGrade) {
    void pick(String c) {
      setState(() => selectedCategory = c);
      _updateCategoriesAndFilter();
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Padding(padding: const EdgeInsets.only(right: 6), child: _cChip('Toate capitolele', selectedCategory == 'Toate', () => pick('Toate'))),
          for (final cat in availableCategories)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: _cChip(AppStyle.sentence(cat), selectedCategory == cat, () => pick(cat), color: _catColor(cat)),
            ),
        ],
      ),
    );
  }

  /// Below this width a row has no room for the example column.
  static const double _cExampleMin = 720;
  static const double _cExampleWidth = 190;

  /// Informatică shows each problem's example; in maths the example is the answer.
  bool get _hasExamples => !widget.subject.toLowerCase().startsWith('mat');

  /// Where a chapter starts in the list: its picture, once and big, with how
  /// far the student got in it. The rows under it carry no picture of their own.
  Widget _cChapterHead(String cat, bool isMobile, {bool first = false}) {
    final cc = _catColor(cat);
    final inChapter = allExercises.where((e) => e['grade'] == selectedGrade && e['category'] == cat).toList();
    final done = inChapter.where(_isSolved).length;
    final total = inChapter.length;
    return Container(
      padding: EdgeInsets.fromLTRB(isMobile ? 14 : 20, isMobile ? 14 : 18, 20, isMobile ? 14 : 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [cc.withOpacity(AppColors.isDark ? 0.13 : 0.08), cc.withOpacity(0)], stops: const [0, 0.7]),
        border: Border(top: BorderSide(color: Pb.border, width: first ? 1 : 1.5)),
      ),
      child: Row(
        children: [
          ProblemThumb(chapter: cat, color: cc, width: isMobile ? 56 : 76, height: isMobile ? 56 : 76, dark: AppColors.isDark),
          SizedBox(width: isMobile ? 14 : 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStyle.sentence(cat),
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: isMobile ? 16 : 18, fontWeight: FontWeight.w700, color: Pb.text, height: 1.25)),
                const SizedBox(height: 3),
                Text('$total probleme · $done rezolvate', style: TextStyle(fontSize: 13, color: Pb.muted)),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : done / total,
                      minHeight: 6,
                      backgroundColor: Pb.border,
                      color: cc,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The example as it is written: its lines stacked, the output set apart.
  Widget _cExample(List example, Color cc, {bool compact = false}) {
    const mono = TextStyle(fontFamily: 'Iosevka', fontFamilyFallback: ['monospace'], fontSize: 13.5, height: 1.35);
    Widget box(String text, bool output) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(
            color: output ? cc.withOpacity(AppColors.isDark ? 0.14 : 0.09) : Pb.hoverBg,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: output ? cc.withOpacity(0.4) : Pb.border),
          ),
          child: Text(text,
              maxLines: 4,
              overflow: TextOverflow.clip,
              softWrap: false,
              style: mono.copyWith(color: output ? cc : Pb.muted, fontWeight: output ? FontWeight.w700 : FontWeight.w500)),
        );
    final input = Flexible(child: box('${example[0]}', false));
    final output = Flexible(child: box('${example[1]}', true));
    return Row(
      mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        input,
        Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text('→', style: TextStyle(color: Pb.muted, fontSize: 14))),
        output,
      ],
    );
  }

  Widget _cRow(Map<String, dynamic> e, bool isMobile, {int index = 0}) {
    final solved = _isSolved(e);
    final review = solved ? null : _review(e);
    // tried: a wrong answer or a failed submission here, or maths turned down
    final tried = !solved && _isTried(e);
    final glow = solved ? RowGlow.solved : (tried ? RowGlow.tried : null);
    final diff = '${e['difficulty'] ?? ''}';
    final dc = _diffColor(diff);
    final cat = '${e['category'] ?? ''}';
    final cc = _catColor(cat);
    final sursa = '${e['sursa'] ?? ''}';
    final about = e['about'] as Map<String, dynamic>?;
    final statement = '${about?['s'] ?? ''}';
    final example = about?['e'] as List?;

    final status = _hwMode
        ? _pickBox(e, 22)
        : review != null
        ? Tooltip(
            message: review.rejected ? 'Respinsă: corectează și trimite din nou' : 'La verificare',
            child: Icon(
              review.rejected ? Icons.cancel : Icons.hourglass_top_rounded,
              size: 22,
              color: review.rejected ? Pb.danger : const Color(0xFFB45309),
            ),
          )
        : tried
            ? Tooltip(message: 'Încercată, nerezolvată încă', child: Icon(Icons.adjust, size: 22, color: _cAmber))
            : Icon(
                solved ? Icons.check_circle : Icons.radio_button_unchecked,
                size: 22,
                color: solved ? _cGreen : Pb.inputBorder,
              );

    final diffPill = diff.isEmpty
        ? Text('–', style: TextStyle(fontSize: 13.5, color: Pb.muted))
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: dc.withOpacity(0.15), borderRadius: BorderRadius.circular(999)),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(hardStep(diff) == 3 ? 'Extrem' : AppStyle.sentence(diff), maxLines: 1, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: dc)),
            ),
          );

    // who made it: the name, and "Creată de Ahmad" in full on hover
    final credit = problemCredit(e, fromSiteFiles: e['source'] == 'json', grade: selectedGrade);
    final by = credit == null
        ? null
        : Tooltip(
            message: '${credit.$1} ${credit.$2}',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.person_outline, size: 14, color: Pb.muted),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(credit.$2,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: Pb.muted, fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          );

    // "BAC 2024 iunie · " before the statement, when the problem has a source
    final second = [if (sursa.isNotEmpty) sursa, if (statement.isNotEmpty) statement].join(' · ');

    return AppLink(to: '/exercitiu/${e['id']}?materie=${Uri.encodeComponent(widget.subject)}&clasa=${Uri.encodeComponent(selectedGrade)}', child: _LHover(
      onTap: () => _openExercise(e),
      builder: (h) => CustomPaint(
        painter: glow == null
            ? null
            : RowGlowPainter(
                kind: glow,
                color: glow == RowGlow.solved ? _cGreen : _cAmber,
                clock: _glow.isAnimating ? _glow : null,
                phase: (index * 0.137) % 1.0,
                dark: AppColors.isDark,
              ),
        child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          color: _hwMode && _isPicked(e) ? Pb.primary.withOpacity(0.07) : (h ? cc.withOpacity(0.06) : Colors.transparent),
          border: Border(
            top: BorderSide(color: Pb.border),
            left: BorderSide(color: h || (_hwMode && _isPicked(e)) ? (_hwMode ? Pb.primary : cc) : Colors.transparent, width: 3),
          ),
        ),
        padding: EdgeInsets.fromLTRB(isMobile ? 11 : 17, isMobile ? 14 : 18, isMobile ? 14 : 20, isMobile ? 14 : 18),
        child: LayoutBuilder(
          builder: (context, b) {
            final showExample = !isMobile && example != null && b.maxWidth >= _cExampleMin;
            final title = Text.rich(
              TextSpan(children: [
                TextSpan(
                    text: '${e['id']}  ',
                    style: TextStyle(fontSize: 13.5, color: Pb.muted, fontFamily: 'Iosevka', fontFamilyFallback: const ['monospace'], fontWeight: FontWeight.w400)),
                ..._hlSpans('${e['title']}'),
              ]),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: isMobile ? 15.5 : 16, fontWeight: FontWeight.w600, color: h ? cc : Pb.text, height: 1.3),
            );
            final line = second.isEmpty
                ? null
                : Text.rich(TextSpan(children: _hlSpans(second)), maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, color: Pb.muted, height: 1.45));
            final text = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [title, if (line != null) ...[const SizedBox(height: 4), line]],
            );

            if (isMobile) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(padding: const EdgeInsets.only(top: 1), child: status),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        text,
                        const SizedBox(height: 10),
                        Row(children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [diffPill, if (by != null) ...[const SizedBox(height: 6), by]],
                          ),
                          if (example != null) ...[const SizedBox(width: 12), Flexible(child: _cExample(example, cc, compact: true))],
                        ]),
                      ],
                    ),
                  ),
                ],
              );
            }
            return Row(
              children: [
                SizedBox(width: 40, child: Align(alignment: Alignment.centerLeft, child: status)),
                Expanded(child: text),
                if (showExample) ...[
                  const SizedBox(width: 20),
                  SizedBox(width: _cExampleWidth, child: _cExample(example, cc)),
                ] else if (b.maxWidth >= _cExampleMin && _hasExamples)
                  const SizedBox(width: _cExampleWidth + 20),
                const SizedBox(width: 16),
                SizedBox(
                  width: 80,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [diffPill, if (by != null) ...[const SizedBox(height: 6), by]],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      ),
    ));
  }

  Widget _cFooter(bool isMobile) {
    final links = [
      AppLink(to: '/termeni-si-conditii', child: PbLink(text: 'Termeni și condiții', fontSize: 14, onTap: () => context.go('/termeni-si-conditii'))),
      AppLink(to: '/politica-confidentialitate', child: PbLink(text: 'Politica de confidențialitate', fontSize: 14, onTap: () => context.go('/politica-confidentialitate'))),
    ];
    final copy = Text('© 2026 iMeditații', style: TextStyle(color: Pb.muted, fontSize: 14));

    return Container(
      decoration: BoxDecoration(color: Pb.surface, border: Border(top: BorderSide(color: Pb.border))),
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: PbContainer(
        child: isMobile
            ? Column(children: [
                copy,
                const SizedBox(height: 10),
                Wrap(spacing: 18, runSpacing: 8, alignment: WrapAlignment.center, children: links),
              ])
            : Row(children: [copy, const Spacer(), ...links.expand((l) => [const SizedBox(width: 22), l])]),
      ),
    );
  }

  // ===========================================================================
  // RETRO — original layout
  // ===========================================================================
  Widget _retroSubjectToggle(bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        border: Border.all(color: AppColors.border, width: isMobile ? 2 : 2.5),
        boxShadow: [BoxShadow(color: AppColors.shadow, offset: Offset(isMobile ? 2 : 3, isMobile ? 2 : 3))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: ExerciseListScreen.subjects.map((m) {
          final isSel = m.$2 == widget.subject;
          final fg = isSel ? const Color(0xFF10161A) : AppColors.ink;
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => _switchSubject(m.$2),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16, vertical: isMobile ? 8 : 10),
                color: isSel ? const Color(0xFFEAB334) : Colors.transparent,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(m.$1, size: isMobile ? 16 : 18, color: fg),
                    const SizedBox(width: 8),
                    Text(
                      m.$2.toUpperCase(),
                      style: TextStyle(color: fg, fontWeight: FontWeight.w900, fontSize: isMobile ? 13 : 16, letterSpacing: 0.8),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 32, vertical: isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: AppColors.headerBg,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 3)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: AppLink(to: '/', child: GestureDetector(
                            onTap: () => context.go('/'),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.cardBg,
                                border: Border.all(color: AppColors.border, width: 2),
                                boxShadow: [BoxShadow(color: AppColors.shadow, offset: const Offset(2, 2))],
                              ),
                              child: Icon(Icons.arrow_back, color: AppColors.ink, size: 18),
                            ),
                          )),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(fit: BoxFit.scaleDown, child: _retroSubjectToggle(isMobile)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.cardBg,
                          border: Border.all(color: AppColors.border, width: 2),
                        ),
                        child: Row(
                          children: availableGrades.map((g) {
                            final isSel = g == selectedGrade;
                            return GestureDetector(
                              onTap: () => _selectGrade(g),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                color: isSel
                                    ? (AppColors.isDark ? const Color(0xFF55EFC4) : const Color(0xFF2C363F))
                                    : Colors.transparent,
                                child: Text(
                                  "CLASA $g",
                                  style: TextStyle(
                                    color: isSel
                                        ? (AppColors.isDark ? const Color(0xFF10161A) : Colors.white)
                                        : AppColors.ink,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: AppLink(to: '/', child: GestureDetector(
                        onTap: () => context.go('/'),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.cardBg,
                            border: Border.all(color: AppColors.border, width: 2.5),
                            boxShadow: [BoxShadow(color: AppColors.shadow, offset: const Offset(3, 3))],
                          ),
                          child: Icon(Icons.arrow_back, color: AppColors.ink, size: 20),
                        ),
                      )),
                    ),
                    const SizedBox(width: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _retroSubjectToggle(isMobile),
                        const SizedBox(height: 8),
                        Text(
                          "RESOLVE PROBLEMS • EARN XP",
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        border: Border.all(color: AppColors.border, width: 2.5),
                        boxShadow: [BoxShadow(color: AppColors.shadow, offset: const Offset(3, 3))],
                      ),
                      child: Row(
                        children: availableGrades.map((g) {
                          final isSel = g == selectedGrade;
                          return GestureDetector(
                            onTap: () => _selectGrade(g),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              decoration: BoxDecoration(
                                color: isSel
                                    ? (AppColors.isDark ? const Color(0xFF55EFC4) : const Color(0xFF2C363F))
                                    : Colors.transparent,
                              ),
                              child: Text(
                                "CLASA $g",
                                style: TextStyle(
                                  color: isSel
                                      ? (AppColors.isDark ? const Color(0xFF10161A) : Colors.white)
                                      : AppColors.ink,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildSidebar(bool isMobile) {
    final totalInGrade = allExercises.where((e) => e['grade'] == selectedGrade).length;
    final progressPercent = totalInGrade > 0 ? (completedCount / totalInGrade) : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.sidebarBg,
        border: Border.all(color: AppColors.border, width: 2.5),
        boxShadow: [BoxShadow(color: AppColors.shadow, offset: Offset(isMobile ? 3 : 4, isMobile ? 3 : 4))],
      ),
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "QUEST PROGRESS",
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: isMobile ? 12 : 13, color: AppColors.ink, letterSpacing: 0.5),
                    ),
                    Text(
                      "$completedCount / $totalInGrade",
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: isMobile ? 12 : 14, color: AppColors.forest),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.zero,
                  child: LinearProgressIndicator(
                    value: progressPercent,
                    backgroundColor: AppColors.bg,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.forest),
                    minHeight: isMobile ? 10 : 12,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isMobile ? 14 : 22),
          Text(
            "SEARCH QUEST",
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.ink, letterSpacing: 1.0),
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: AppColors.inputBg,
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: TextField(
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
              cursorColor: AppColors.isDark ? const Color(0xFF55EFC4) : AppColors.ink,
              decoration: InputDecoration(
                hintText: "Caută exercițiu...",
                hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 12),
                prefixIcon: Icon(Icons.search, size: 16, color: AppColors.ink),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              ),
              onChanged: (val) {
                searchQuery = val;
                _updateCategoriesAndFilter();
              },
            ),
          ),
          SizedBox(height: isMobile ? 14 : 22),
          Text(
            "CATEGORIES",
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.ink, letterSpacing: 1.0),
          ),
          const SizedBox(height: 8),
          if (isMobile)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ["Toate", ...availableCategories].map((cat) {
                  final isSelected = cat == selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () {
                        setState(() => selectedCategory = cat);
                        _updateCategoriesAndFilter();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (AppColors.isDark ? const Color(0xFF55EFC4) : const Color(0xFF2C363F))
                              : AppColors.cardBg,
                          border: Border.all(color: AppColors.border, width: 2),
                        ),
                        child: Text(
                          cat.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: isSelected
                                ? (AppColors.isDark ? const Color(0xFF10161A) : Colors.white)
                                : AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            )
          else
            ...["Toate", ...availableCategories].map((cat) {
              final isSelected = cat == selectedCategory;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () {
                    setState(() => selectedCategory = cat);
                    _updateCategoriesAndFilter();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (AppColors.isDark ? const Color(0xFF55EFC4) : const Color(0xFF2C363F))
                          : AppColors.cardBg,
                      border: Border.all(color: AppColors.border, width: 2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            cat.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: isSelected
                                  ? (AppColors.isDark ? const Color(0xFF10161A) : Colors.white)
                                  : AppColors.ink,
                              letterSpacing: 0.4,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.arrow_right,
                              color: AppColors.isDark ? const Color(0xFF10161A) : Colors.white, size: 18),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildRetro(bool isMobile) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(
          'QUEST LOG',
          style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900, letterSpacing: 2.0, fontSize: isMobile ? 15 : 16),
        ),
        backgroundColor: AppColors.bg,
        iconTheme: IconThemeData(color: AppColors.ink),
        elevation: 0,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: Container(color: AppColors.border, height: 2),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(isMobile),
            Expanded(
              child: isLoading
                  ? Center(child: CircularProgressIndicator(color: AppColors.sunset))
                  : Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1100),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 24, vertical: isMobile ? 16 : 22),
                          child: isMobile
                              ? ListView(
                                  children: [
                                    _buildSidebar(isMobile),
                                    const SizedBox(height: 18),
                                    _buildSingleColumnList(isMobile),
                                  ],
                                )
                              : Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(width: 330, child: _buildSidebar(isMobile)),
                                    const SizedBox(width: 28),
                                    Expanded(child: _buildSingleColumnList(isMobile)),
                                  ],
                                ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSingleColumnList(bool isMobile) {
    final listWidget = displayedExercises.isEmpty
        ? Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: Column(
              children: [
                Icon(Icons.search_off, size: 36, color: AppColors.ink),
                const SizedBox(height: 10),
                Text("NICIUN EXERCIȚIU GĂSIT",
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.ink)),
              ],
            ),
          )
        : ListView.builder(
            controller: _scrollController,
            shrinkWrap: isMobile,
            physics: isMobile ? const NeverScrollableScrollPhysics() : const ClampingScrollPhysics(),
            padding: EdgeInsets.only(right: isMobile ? 0 : 14, bottom: 24),
            itemCount: displayedExercises.length,
            itemBuilder: (context, index) {
              final ex = displayedExercises[index];
              return FutureBuilder<bool>(
                future: _isExerciseDone(ex["id"]),
                builder: (context, snapshot) {
                  final isDone = snapshot.data ?? false;
                  return AppLink(to: '/exercitiu/${ex['id']}?materie=${Uri.encodeComponent(widget.subject)}&clasa=${Uri.encodeComponent(selectedGrade)}', child: SingleColumnQuestCard(
                    index: index,
                    exercise: ex,
                    isDone: isDone,
                    isMobile: isMobile,
                    onTap: () => _openExercise(ex),
                  ));
                },
              );
            },
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "AVAILABLE QUESTS (${displayedExercises.length})",
              style: TextStyle(fontSize: isMobile ? 15 : 17, fontWeight: FontWeight.w900, color: AppColors.ink, letterSpacing: 0.6),
            ),
            Text(
              "FILTRU: ${selectedCategory.toUpperCase()}",
              style: TextStyle(fontSize: isMobile ? 10 : 11, fontWeight: FontWeight.w800, color: AppColors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (isMobile)
          listWidget
        else
          Expanded(
            child: RawScrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              trackVisibility: true,
              thickness: 8,
              radius: Radius.zero,
              thumbColor: AppColors.isDark ? const Color(0xFF55EFC4) : const Color(0xFF2C363F),
              trackColor: AppColors.sidebarBg,
              trackBorderColor: AppColors.border,
              padding: const EdgeInsets.only(left: 6),
              child: listWidget,
            ),
          ),
      ],
    );
  }
}

class SingleColumnQuestCard extends StatefulWidget {
  final int index;
  final Map<String, dynamic> exercise;
  final bool isDone;
  final bool isMobile;
  final VoidCallback onTap;

  const SingleColumnQuestCard({
    super.key,
    required this.index,
    required this.exercise,
    required this.isDone,
    required this.isMobile,
    required this.onTap,
  });

  @override
  State<SingleColumnQuestCard> createState() => _SingleColumnQuestCardState();
}

class _SingleColumnQuestCardState extends State<SingleColumnQuestCard> {
  bool _isHover = false;
  bool _isPressed = false;

  List<Color> get _badgeColors => [
        AppColors.sky,
        AppColors.orange,
        AppColors.purple,
        AppColors.mustard,
        AppColors.sunset,
        AppColors.forest,
      ];

  Color _getBadgeColor() {
    if (widget.isDone) return AppColors.forest;
    return _badgeColors[widget.index % _badgeColors.length];
  }

  Color _difficultyColor(String diff) {
    final step = hardStepColor(diff);
    if (step != null) return step;
    switch (diff.toLowerCase()) {
      case "ușoară":
        return AppColors.forest;
      case "medie":
        return AppColors.mustard;
      case "grea":
        return AppColors.sunset;
      default:
        return AppColors.sky;
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.exercise["title"] ?? "UNKNOWN";
    final category = widget.exercise["category"] ?? "";
    final diff = widget.exercise["difficulty"] ?? "ușoară";
    final id = widget.exercise["id"] ?? "";
    final String sursa = widget.exercise["sursa"] ?? "";

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHover = true),
      onExit: (_) => setState(() => _isHover = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          margin: const EdgeInsets.only(bottom: 12),
          transform: Matrix4.translationValues(
            _isPressed ? 2.5 : (_isHover ? -2.0 : 0.0),
            _isPressed ? 2.5 : (_isHover ? -2.0 : 0.0),
            0,
          ),
          decoration: BoxDecoration(
            color: widget.isDone
                ? (AppColors.isDark ? const Color(0xFF141C22) : const Color(0xFFF0EFE9))
                : AppColors.cardBg,
            border: Border.all(color: AppColors.border, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                offset: _isPressed ? const Offset(0, 0) : Offset(widget.isMobile ? 3 : 4, widget.isMobile ? 3 : 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: widget.isMobile ? 54 : 68,
                  decoration: BoxDecoration(
                    color: _getBadgeColor(),
                    border: Border(right: BorderSide(color: AppColors.border, width: 2.5)),
                  ),
                  child: Center(
                    child: Text(
                      widget.isDone ? "✓" : "#$id",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        fontSize: widget.isMobile ? 14 : 16,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: widget.isMobile ? 12 : 18, vertical: widget.isMobile ? 12 : 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title.toUpperCase(),
                          style: TextStyle(
                            fontSize: widget.isMobile ? 13.5 : 15,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                            letterSpacing: 0.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          (sursa.isNotEmpty ? sursa : category).toUpperCase(),
                          style: TextStyle(
                            fontSize: widget.isMobile ? 11 : 12,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: widget.isMobile ? 10 : 16),
                  decoration: BoxDecoration(
                    border: Border(left: BorderSide(color: AppColors.border, width: 2.5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: widget.isMobile ? 7 : 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _difficultyColor(diff).withOpacity(AppColors.isDark ? 0.25 : 0.15),
                          border: Border.all(color: _difficultyColor(diff), width: 1.5),
                        ),
                        child: Text(
                          diff.toUpperCase(),
                          style: TextStyle(
                            fontSize: widget.isMobile ? 9.5 : 11,
                            fontWeight: FontWeight.w900,
                            color: _difficultyColor(diff),
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward_ios, size: widget.isMobile ? 13 : 16, color: AppColors.ink),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// small helpers (Clean)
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
    return MouseRegion(
      cursor: widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: widget.builder(_hover),
      ),
    );
  }
}

class _LReveal extends StatefulWidget {
  final Widget child;
  final int delayMs;

  const _LReveal({required this.child, this.delayMs = 0});

  @override
  State<_LReveal> createState() => _LRevealState();
}

class _LRevealState extends State<_LReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final Animation<double> _a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return widget.child;
    return FadeTransition(
      opacity: _a,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(_a),
        child: widget.child,
      ),
    );
  }
}