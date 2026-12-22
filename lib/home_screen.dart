import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'app_link.dart';
import 'app_colors.dart';
import 'custom_navbar.dart';
import 'home_ambient.dart';
import 'home_catalog.dart';
import 'home_hero.dart';
import 'home_kit.dart';
import 'home_side.dart';
import 'math_sheet.dart' show isMathSubject;
import 'progress.dart';
import 'resources_data.dart';
import 'ui_components.dart';
import 'brand_mark.dart';
import 'sticky_footer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  int _completedQuests = 0;
  bool _isLoadingStats = true;
  bool _showNotice = true;
  String _grade = '9';

  @override
  void initState() {
    super.initState();
    _loadPlayerStats();
    solvedChanged.addListener(_loadPlayerStats);
  }

  @override
  void dispose() {
    _hAuthSub?.cancel();
    solvedChanged.removeListener(_loadPlayerStats);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPlayerStats() async {
    try {
      final completed = (await solvedKeys()).length;
      if (!mounted) return;
      setState(() {
        _completedQuests = completed;
        _isLoadingStats = false;
      });
    } catch (e) {
      debugPrint("Error loading stats: $e");
      if (mounted) setState(() => _isLoadingStats = false);
    }
  }

  String get _dailyQuestPath => '/exercitiu/1?materie=${Uri.encodeComponent('Informatică')}&clasa=9';

  void _startDailyQuest() => context.go(_dailyQuestPath);

  void _openSubject(String route) {
    context.go('/lista-exercitii?materie=${Uri.encodeComponent(route)}');
  }

  double get _progressValue => (_completedQuests % 5) / 5.0;

  @override
  Widget build(BuildContext context) {
    return StyleBuilder(
      builder: (context, s) {
        return s.isClean
            ? _buildClean(MediaQuery.of(context).size.width < 900)
            : _buildRetro(MediaQuery.of(context).size.width < 880);
      },
    );
  }

  // ===========================================================================
  // CLEAN — home: greeting and progress on the sky, catalog, posts, a fact.
  // The parts are in home_hero, home_catalog and home_side; this one loads what
  // they show. Each keeps its own state, so the page is built again only when
  // something arrives.
  // ===========================================================================
  bool _hStarted = false;
  final GlobalKey _hTopKey = GlobalKey();
  final GlobalKey _hMainKey = GlobalKey();
  final GlobalKey _hFootKey = GlobalKey();
  List<Map<String, dynamic>>? _hExercises;
  Set<String> _hSolved = {};
  List<Map<String, dynamic>>? _hPosts;
  List<Map<String, dynamic>>? _hLeaders;
  bool _hLeadersError = false;
  StreamSubscription<User?>? _hAuthSub;
  bool _hAuthSeen = false;
  String? _hAuthUid;
  int _hLeadersRequest = 0;
  bool _hCardsHidden = false;

  Widget _buildClean(bool isMobile) {
    if (!_hStarted) {
      _hStarted = true;
      Future.microtask(_hLoadAll);
      _hAuthSub = FirebaseAuth.instance.authStateChanges().listen(_hOnAuth);
    }

    final user = FirebaseAuth.instance.currentUser;
    final hero = HomeHero(
      name: user == null ? null : (user.displayName ?? '').trim().split(' ').first,
      solved: _completedQuests,
      loading: _isLoadingStats,
      dailyPath: _dailyQuestPath,
      narrow: isMobile,
    );
    final catalog = HomeCatalog(exercises: _hExercises, solved: _hSolved, leaders: _hLeaders, leadersError: _hLeadersError);
    final side = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [HomePosts(posts: _hPosts), const SizedBox(height: 20), const HomeFact()],
    );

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
              blockers: [_hTopKey, if (!_hCardsHidden) _hMainKey, _hFootKey],
              cardsHidden: _hCardsHidden,
              smallToggle: true,
              onToggleCards: () => setState(() => _hCardsHidden = !_hCardsHidden),
              child: LayoutBuilder(
                builder: (context, view) => StickyFooterScroll(
                  controller: _scrollController,
                  // the hills show once more before the footer
                  gap: isMobile ? 56 : 104,
                  footer: KeyedSubtree(key: _hFootKey, child: _hFooter(isMobile)),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // the greeting takes about half of the first screen; the
                      // sky stays open around it
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: isMobile ? 0 : (view.maxHeight * 0.52).clamp(360.0, 560.0).toDouble(),
                        ),
                        child: Padding(
                          padding: EdgeInsets.only(top: isMobile ? 64 : 56, bottom: isMobile ? 20 : 44),
                          child: Center(child: box(KeyedSubtree(key: _hTopKey, child: HomeReveal(child: hero)))),
                        ),
                      ),
                      box(
                        KeyedSubtree(
                          key: _hMainKey,
                          child: HomeReveal(
                            delayMs: 70,
                            child: isMobile
                                ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [catalog, const SizedBox(height: 20), side],
                                  )
                                : Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(flex: 13, child: catalog),
                                      const SizedBox(width: 20),
                                      Expanded(flex: 7, child: side),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- data
  Future<void> _hLoadAll() async {
    await Future.wait([_hLoadExercises(), _hLoadPosts()]);
  }

  Future<void> _hLoadExercises() async {
    final out = <Map<String, dynamic>>[];
    final seen = <String>{};

    void add(String subject, String grade, String id, Map ex) {
      final key = '${subject}_${grade}_$id';
      if (!seen.add(key)) return;
      out.add({
        'subject': subject,
        'grade': grade,
        'id': id,
        'title': '${ex['title'] ?? 'Problema $id'}',
        'kind': ex['tip_exercitiu']?.toString() ?? (ex['raspuns_corect'] != null ? 'text' : 'cod'),
        'difficulty': (ex['dificultate'] ?? ex['difficulty'])?.toString(),
      });
    }

    // The list of problems (subject → grade → chapter → problems), not their
    // details: those are megabytes, and a list shows a name and a difficulty.
    try {
      final list = json.decode(await rootBundle.loadString('assets/data/exercises.json')) as Map<String, dynamic>;
      list.forEach((subject, grades) {
        if (grades is! Map) return;
        final kind = isMathSubject(subject) ? 'text' : 'cod';
        grades.forEach((grade, chapters) {
          if (chapters is! Map) return;
          final items = <Map>[for (final c in chapters.values) if (c is List) ...c.whereType<Map>()];
          int number(Map e) => int.tryParse('${e['id']}') ?? 1 << 30;
          items.sort((x, y) => number(x).compareTo(number(y)));
          for (final ex in items) {
            add(subject, '$grade', '${ex['id']}', {...ex, 'tip_exercitiu': kind});
          }
        });
      });
    } catch (e) {
      debugPrint('Exercises (json): $e');
    }

    // the app's own problems are shown at once; those added by teachers join
    // them when the network answers
    final prefs = await SharedPreferences.getInstance();
    final solved = prefs.getKeys().where((k) => prefs.get(k) == true).toSet();
    if (!mounted) return;
    setState(() {
      _hExercises = List.of(out);
      _hSolved = solved;
    });

    try {
      final snap = await FirebaseFirestore.instance.collection('exercises').limit(200).get();
      final before = out.length;
      for (final d in snap.docs) {
        final m = d.data();
        if (m['title'] == null) continue;
        add('${m['materie'] ?? m['subject'] ?? 'Informatică'}', '${m['clasa'] ?? m['grade'] ?? '9'}', d.id, m);
      }
      if (mounted && out.length != before) setState(() => _hExercises = out);
    } catch (e) {
      debugPrint('Exercises (firestore): $e');
    }
  }

  Future<void> _hLoadPosts() async {
    var posts = <Map<String, dynamic>>[];
    try {
      final snap = await FirebaseFirestore.instance
          .collection('posts')
          .orderBy('createdAt', descending: true)
          .limit(5)
          .get();
      posts = snap.docs
          .map((d) {
            final m = d.data();
            final ts = m['createdAt'];
            final dt = ts is Timestamp ? ts.toDate() : null;
            return <String, dynamic>{
              'title': '${m['title'] ?? ''}',
              'body': '${m['body'] ?? ''}',
              'author': '${m['author'] ?? 'Echipa iMeditații'}',
              'date': dt == null
                  ? ''
                  : '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}',
              'link': m['link']?.toString(),
            };
          })
          .where((p) => (p['title'] as String).isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('Posts: $e');
    }

    if (posts.isEmpty) {
      posts = [
        {
          'title': 'Lecții noi pentru clasele IX–XII',
          'body': 'Am adăugat lecții de Python, C++ și matematică, organizate pe clase și module după programa de liceu. '
              'Fiecare lecție are exemple de cod și greșelile care apar cel mai des la Bacalaureat.',
          'author': ResourcesData.defaultAuthor,
          'date': ResourcesData.defaultDate,
          'link': '/resurse',
        },
        {
          'title': 'Probleme cu evaluare automată',
          'body': 'Scrii soluția direct în browser, iar codul e rulat pe teste. '
              'Vezi imediat ce teste au trecut și ce rezultat era așteptat.',
          'author': ResourcesData.defaultAuthor,
          'date': ResourcesData.defaultDate,
          'link': '/exercitii',
        },
        {
          'title': 'Clasamentul elevilor',
          'body': 'Fiecare problemă rezolvată cât ești autentificat intră în clasament. Profilul tău apare acolo cu numărul de probleme rezolvate.',
          'author': ResourcesData.defaultAuthor,
          'date': ResourcesData.defaultDate,
          'link': null,
        },
      ];
    }
    if (mounted) setState(() => _hPosts = posts);
  }

  /// The rules let only signed-in users read `users`, and a home page stays open
  /// through a login or logout, so the leaderboard follows the account.
  Future<void> _hOnAuth(User? user) async {
    if (_hAuthSeen && user?.uid == _hAuthUid) return;
    _hAuthSeen = true;
    _hAuthUid = user?.uid;
    final request = ++_hLeadersRequest;
    if (!mounted) return;
    setState(() {
      _hLeaders = user == null ? const [] : null;
      _hLeadersError = false;
    });
    if (user == null) return;
    try {
      await syncSolvedToAccount().timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('Solved sync: $e');
    }
    if (mounted && request == _hLeadersRequest) _hLoadLeaders();
  }

  Future<void> _hLoadLeaders() async {
    final request = _hLeadersRequest;
    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .orderBy('solvedCount', descending: true)
          .limit(25)
          .get();
      final list = <Map<String, dynamic>>[];
      for (final d in snap.docs) {
        final m = d.data();
        final count = (m['solvedCount'] as num?)?.toInt() ?? 0;
        if (count <= 0) continue;
        list.add({
          'uid': d.id,
          'name': (m['name'] ?? m['fullName'] ?? m['displayName'] ?? m['nume'] ?? 'Elev').toString(),
          'photo': (m['image'] ?? m['photoUrl'] ?? m['avatarUrl'] ?? m['photo'] ?? '').toString(),
          'count': count,
          'teacher': m['role'] == 'teacher',
        });
        if (list.length == 10) break;
      }
      if (mounted && request == _hLeadersRequest) setState(() => _hLeaders = list);
    } catch (e) {
      debugPrint('Leaderboard: $e');
      if (mounted && request == _hLeadersRequest) {
        setState(() {
          _hLeaders = [];
          _hLeadersError = true;
        });
      }
    }
  }

  Widget _hFooter(bool isMobile) {
    final links = [
      AppLink(to: '/termeni-si-conditii', child: PbLink(text: 'Termeni și condiții', fontSize: 14, onTap: () => context.go('/termeni-si-conditii'))),
      AppLink(to: '/politica-confidentialitate', child: PbLink(text: 'Politica de confidențialitate', fontSize: 14, onTap: () => context.go('/politica-confidentialitate'))),
    ];
    final copy = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandMark(size: 24),
        const SizedBox(width: 10),
        Text('© 2026 iMeditații', style: TextStyle(color: HomeInk.muted, fontSize: 14)),
      ],
    );

    return Container(
      decoration: BoxDecoration(color: HomeInk.card, border: Border(top: BorderSide(color: HomeInk.line))),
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
  Widget _buildRetro(bool isMobile) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          const CustomNavbar(),
          Expanded(
            child: StickyFooterScroll(
              controller: _scrollController,
              gap: isMobile ? 14 : 28,
              body: Column(
                children: [
                  _retroHero(isMobile),
                  _retroPaths(isMobile),
                  _retroMasters(isMobile),
                ],
              ),
              footer: _retroFooter(isMobile),
            ),
          ),
        ],
      ),
    );
  }

  Widget _retroSection({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      child: Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1120), child: child),
      ),
    );
  }

  Widget _retroHero(bool isMobile) {
    final heroInk = AppColors.isDark ? const Color(0xFF10161A) : AppColors.ink;

    final leftContent = RetroBlock(
      bgColor: AppColors.mustard,
      padding: isMobile ? 18 : 36,
      shadowOffset: isMobile ? 3.5 : 6.0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.cardBg, border: Border.all(color: AppColors.border, width: 2)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                        const SizedBox(width: 8),
                        Text('SYSTEM OPERATIONAL',
                            style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900, fontSize: isMobile ? 11 : 12, letterSpacing: 1.2)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    color: AppColors.sunset,
                    child: const Text("SEASON 1",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1.0)),
                  ),
                ],
              ),
              SizedBox(height: isMobile ? 14 : 20),
              Text(
                "LEVEL UP YOUR\nKNOWLEDGE.",
                style: TextStyle(fontSize: isMobile ? 26 : 48, fontWeight: FontWeight.w900, color: heroInk, height: 1.1, letterSpacing: 1.0),
              ),
              SizedBox(height: isMobile ? 10 : 16),
              Text(
                "Alege o materie. Găsește un mentor verificat și rezolvă quest-uri interactive pentru a avansa în nivel.",
                style: TextStyle(fontSize: isMobile ? 14 : 17, color: heroInk, fontWeight: FontWeight.bold, height: 1.45),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 20 : 28),
          if (isMobile)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppLink(to: '/materii', child: RetroButton(
                  text: "FIND A MASTER",
                  icon: Icons.search,
                  fontSize: 14,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  bgColor: AppColors.forest,
                  isFullWidth: true,
                  onPressed: () => context.go('/materii'),
                )),
                const SizedBox(height: 10),
                AppLink(to: '/exercitii', child: RetroButton(
                  text: "DAILY QUESTS",
                  icon: Icons.track_changes,
                  fontSize: 14,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  bgColor: AppColors.cardBg,
                  textColor: AppColors.ink,
                  isFullWidth: true,
                  onPressed: () => context.go('/exercitii'),
                )),
              ],
            )
          else
            Row(
              children: [
                AppLink(to: '/materii', child: RetroButton(text: "FIND A MASTER", icon: Icons.search, bgColor: AppColors.forest, onPressed: () => context.go('/materii'))),
                const SizedBox(width: 16),
                AppLink(to: '/exercitii', child: RetroButton(
                  text: "DAILY QUESTS",
                  icon: Icons.track_changes,
                  bgColor: AppColors.cardBg,
                  textColor: AppColors.ink,
                  onPressed: () => context.go('/exercitii'),
                )),
              ],
            ),
        ],
      ),
    );

    final rightContent = RetroBlock(
      bgColor: AppColors.cardBg,
      padding: isMobile ? 18 : 32,
      shadowOffset: isMobile ? 3.5 : 6.0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("YOUR PROGRESS",
                      style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900, fontSize: isMobile ? 14 : 16, letterSpacing: 1.2)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.sky, border: Border.all(color: AppColors.border, width: 2)),
                    child: Text(
                      _completedQuests > 10 ? "GOLD GUILD" : (_completedQuests > 3 ? "SILVER RANK" : "NOVICE"),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.cloud, border: Border.all(color: AppColors.border, width: 2)),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("QUESTS CLEARED", style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.bold, fontSize: 12)),
                        _isLoadingStats
                            ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2))
                            : Text("$_completedQuests SOLVED",
                                style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: _progressValue,
                      backgroundColor: AppColors.border.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.forest),
                      minHeight: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("DAILY BOUNTY",
                      style: TextStyle(color: AppColors.sunset, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1.0)),
                  Icon(Icons.star, color: AppColors.mustard, size: 18),
                ],
              ),
              const SizedBox(height: 6),
              Text("INFORMATICĂ // CLASA A 9-A",
                  style: TextStyle(fontSize: isMobile ? 14 : 15, fontWeight: FontWeight.w900, color: AppColors.ink)),
              const SizedBox(height: 3),
              Text("RECOMPENSĂ: +50 EXP // AUTO-CHECK",
                  style: TextStyle(color: AppColors.forest, fontWeight: FontWeight.bold, fontSize: 11)),
            ],
          ),
          SizedBox(height: isMobile ? 16 : 24),
          AppLink(to: _dailyQuestPath, child: RetroButton(
            text: "ACCEPT BOUNTY",
            icon: Icons.play_arrow,
            bgColor: AppColors.sunset,
            isFullWidth: true,
            fontSize: 14,
            padding: const EdgeInsets.symmetric(vertical: 10),
            onPressed: _startDailyQuest,
          )),
        ],
      ),
    );

    return _retroSection(
      padding: EdgeInsets.fromLTRB(isMobile ? 14 : 24, isMobile ? 16 : 36, isMobile ? 14 : 24, isMobile ? 16 : 28),
      child: isMobile
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [leftContent, const SizedBox(height: 14), rightContent])
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 3, child: leftContent),
                  const SizedBox(width: 24),
                  Expanded(flex: 2, child: rightContent),
                ],
              ),
            ),
    );
  }

  Widget _retroPaths(bool isMobile) {
    final List<Map<String, dynamic>> paths = [
      {"icon": Icons.functions, "title": "MATEMATICĂ", "color": AppColors.sunset, "desc": "ALGEBRĂ & GEOMETRIE", "route": "Matematică"},
      {"icon": Icons.data_object, "title": "INFORMATICĂ", "color": AppColors.forest, "desc": "ALGORITMI & C++", "route": "Informatică"},
      {"icon": Icons.language, "title": "LIMBI STRĂINE", "color": AppColors.sky, "desc": "ENGLEZĂ & ROMÂNĂ", "route": "Engleză"},
    ];

    final List<Widget> pathCards = paths.map((path) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: isMobile && path != paths.last ? 12 : 0,
          right: !isMobile && path != paths.last ? 20 : 0,
        ),
        child: AppLink(to: '/lista-exercitii?materie=${Uri.encodeComponent(path["route"] as String)}', child: GestureDetector(
          onTap: () => _openSubject(path["route"] as String),
          child: RetroBlock(
            bgColor: AppColors.cardBg,
            padding: isMobile ? 16 : 24,
            shadowOffset: isMobile ? 3.5 : 6.0,
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(isMobile ? 12 : 18),
                  decoration: BoxDecoration(
                    color: path["color"],
                    border: Border.all(color: AppColors.border, width: 2.5),
                    boxShadow: AppStyle.hardShadow(3),
                  ),
                  child: Icon(path["icon"], size: isMobile ? 26 : 36, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(path["title"], textAlign: TextAlign.center,
                    style: TextStyle(fontSize: isMobile ? 16 : 20, fontWeight: FontWeight.w900, color: AppColors.ink, letterSpacing: 1.0)),
                const SizedBox(height: 4),
                Text(path["desc"], textAlign: TextAlign.center,
                    style: TextStyle(fontSize: isMobile ? 11 : 12, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
              ],
            ),
          ),
        )),
      );
    }).toList();

    return _retroSection(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 14 : 28, horizontal: isMobile ? 14 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text("CHOOSE YOUR PATH", textAlign: TextAlign.center,
              style: TextStyle(fontSize: isMobile ? 22 : 34, fontWeight: FontWeight.w900, color: AppColors.ink, letterSpacing: 1.5)),
          const SizedBox(height: 6),
          Text("SELECTEAZĂ O DISCIPLINĂ PENTRU ANTRENAMENT.", textAlign: TextAlign.center,
              style: TextStyle(fontSize: isMobile ? 11 : 15, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
          SizedBox(height: isMobile ? 18 : 24),
          isMobile
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: pathCards)
              : Row(children: pathCards.map((card) => Expanded(child: card)).toList()),
        ],
      ),
    );
  }

  Widget _retroMasters(bool isMobile) {
    final leftContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          color: AppColors.isDark ? AppColors.sunset : AppColors.ink,
          child: const Text("GUILD ROSTER",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 10)),
        ),
        const SizedBox(height: 12),
        Text(isMobile ? "MEET THE MASTERS." : "MEET THE\nMASTERS.",
            style: TextStyle(fontSize: isMobile ? 24 : 40, fontWeight: FontWeight.w900, color: AppColors.ink, height: 1.1, letterSpacing: 1.0)),
        const SizedBox(height: 10),
        Text("Mentori verificați gata să te ghideze 1-la-1 cu tablă interactivă live și conexiune securizată.",
            style: TextStyle(fontSize: isMobile ? 13 : 16, color: AppColors.ink, fontWeight: FontWeight.bold, height: 1.45)),
        SizedBox(height: isMobile ? 16 : 22),
        AppLink(to: '/materii', child: RetroButton(
          text: "EXPLOREAZĂ PROFESORII",
          icon: Icons.groups,
          bgColor: AppColors.sunset,
          isFullWidth: isMobile,
          fontSize: 14,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          onPressed: () => context.go('/materii'),
        )),
      ],
    );

    Widget avatar(IconData icon, String label, Color color) => Container(
          decoration: BoxDecoration(color: color, border: Border.all(color: AppColors.border, width: 2.5), boxShadow: AppStyle.hardShadow(3)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 30, color: AppColors.isDark && color == AppColors.mustard ? const Color(0xFF10161A) : Colors.white),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: AppColors.ink,
                child: Text(label,
                    style: TextStyle(
                        color: AppColors.isDark ? const Color(0xFF10161A) : Colors.white,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0)),
              ),
            ],
          ),
        );

    final rightContent = GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: isMobile ? 1.25 : 1.1,
      children: [
        avatar(Icons.calculate, "MATH", AppColors.sky),
        avatar(Icons.terminal, "CODE", AppColors.mustard),
        avatar(Icons.bolt, "PHYSICS", AppColors.forest),
        avatar(Icons.science, "CHEM", AppColors.sunset),
      ],
    );

    return _retroSection(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 14 : 36, horizontal: isMobile ? 14 : 24),
      child: RetroBlock(
        bgColor: AppColors.cloud,
        padding: isMobile ? 16 : 36,
        shadowOffset: isMobile ? 3.5 : 6.0,
        child: isMobile
            ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [leftContent, const SizedBox(height: 20), rightContent])
            : Row(children: [Expanded(child: leftContent), const SizedBox(width: 36), Expanded(child: rightContent)]),
      ),
    );
  }

  Widget _retroFooter(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: isMobile ? 26 : 44),
      decoration: BoxDecoration(
        color: AppColors.isDark ? const Color(0xFF161E24) : AppColors.ink,
        border: Border(top: BorderSide(color: AppColors.border, width: 3)),
      ),
      child: Center(
        child: Column(
          children: [
            Text('IMEDITATII // GUILD',
                style: TextStyle(fontSize: isMobile ? 22 : 32, color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 2.0)),
            const SizedBox(height: 6),
            Text('SYSTEM LOG: LEVEL UP YOUR LEARNING IN 2026.', textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: isMobile ? 11 : 14, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
