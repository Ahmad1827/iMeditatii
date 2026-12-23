import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

import 'app_link.dart' show rootNavigatorKey;
import 'theme_manager.dart';
import 'day_night.dart';
import 'design_system.dart' show AppStyle, AppStyleScope;
import 'app_colors.dart';

import 'home_screen.dart';
import 'login_screen.dart';
import 'signup_screen.dart';
import 'complete_profile_screen.dart';
import 'choose_role_screen.dart';
import 'legal_screens.dart' hide AppColors;
import 'specialization_screen.dart';
import 'teacher_list_screen.dart';
import 'teacher_profile_screen.dart';
import 'teacher_detail_screen.dart';

import 'user_dashboard.dart';
import 'teachers_dashboard.dart';
import 'user_profile_screen.dart';
import 'user_profile_view_screen.dart';

import 'chat_screen.dart';
import 'video_call_screen.dart';
import 'paid_message_screen.dart';
import 'review_screen.dart';
import 'all_reviews_screen.dart';

import 'exercise_list_screen.dart';
import 'acs/acs_course_screen.dart';
import 'acs/acs_problem_screen.dart';
import 'acs/teorie/teorie_screen.dart';
import 'acs_screen.dart';
import 'exercise_detail_screen.dart';
import 'ide_screen.dart';
import 'add_exercise_screen.dart';
import 'resources_screen.dart';
import 'resource_detail_screen.dart';
import 'add_article_screen.dart';
import 'workspace_screen.dart';
import 'material_screen.dart';
import 'classes_screen.dart';
import 'homework_dock.dart';
import 'offline.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // a page opened with push (a problem from the list) shows its own address, so it can be shared
  GoRouter.optionURLReflectsImperativeAPIs = true;
  usePathUrlStrategy();

  // What the first page needs, asked for together instead of one after another;
  // none of them stops the others, or the app, if it fails.
  await Future.wait([_loadEnv(), _startFirebase(), _loadTheme()]);

  ThemeManager.beforeChange = DayNight.begin;
  runApp(const IMeditatiiApp());
}

Future<void> _loadEnv() async {
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("DotEnv loading warning: $e");
  }
}

Future<void> _startFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Lessons, problems and conversations already opened stay readable offline
    // (the app itself is kept by web/sw.js).
    if (kIsWeb) FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);
  } catch (e) {
    debugPrint("Firebase init error: $e");
  }
}

Future<void> _loadTheme() async {
  try {
    await ThemeManager.loadTheme();
  } catch (e) {
    debugPrint("ThemeManager error: $e");
  }
}

final GoRouter _router = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/alege-rol',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return ChooseRoleScreen(uid: extra['uid']!, email: extra['email']!);
      },
    ),
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => const NoTransitionPage(
        child: HomeScreen(),
      ),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/inregistrare',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return SignupScreen(
          googleUser: extra?['googleUser'] ?? false,
          initialEmail: extra?['initialEmail'],
          initialName: extra?['initialName'],
        );
      },
    ),
    GoRoute(
      path: '/completare-profil',
      builder: (context, state) => const CompleteProfileScreen(),
    ),
    GoRoute(
      path: '/termeni-si-conditii',
      builder: (context, state) => const TermsScreen(),
    ),
    GoRoute(
      path: '/politica-confidentialitate',
      builder: (context, state) => const PrivacyScreen(),
    ),
    GoRoute(
      path: '/panou-elev',
      builder: (context, state) => const UserDashboard(),
    ),
    GoRoute(
      path: '/panou-profesor',
      builder: (context, state) => const TeachersDashboard(),
    ),
    GoRoute(
      path: '/ide',
      builder: (context, state) => IdeScreen(
        code: state.uri.queryParameters['cod'],
        lang: state.uri.queryParameters['limbaj'],
        input: state.uri.queryParameters['in'],
        problem: state.uri.queryParameters['problema'],
      ),
    ),
    GoRoute(
      path: '/profesor/:id',
      builder: (context, state) => TeacherProfileScreen(teacherId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/elev/:id',
      builder: (context, state) => UserProfileScreen(userId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/chat/:chatId',
      builder: (context, state) {
        final chatId = state.pathParameters['chatId']!;
        final teacherName = state.extra as String? ?? 'Mesaje';
        return ChatScreen(chatId: chatId, teacherName: teacherName);
      },
    ),
    GoRoute(
      path: '/mesaj-platit/:teacherId',
      builder: (context, state) {
        final teacherId = state.pathParameters['teacherId']!;
        final teacherName = state.extra as String? ?? 'Profesor';
        return PaidMessageScreen(teacherId: teacherId, teacherName: teacherName);
      },
    ),
    GoRoute(
      path: '/video-call/:roomId',
      builder: (context, state) => VideoCallScreen(roomId: state.pathParameters['roomId']!),
    ),
    GoRoute(
      path: '/toate-recenziile/:teacherId',
      builder: (context, state) => AllReviewsScreen(teacherId: state.pathParameters['teacherId']!),
    ),
    GoRoute(
      path: '/adauga-recenzie',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return ReviewScreen(
          teacherId: extra['teacherId'] ?? '',
          chatId: extra['chatId'] ?? '',
          teacherName: extra['teacherName'] ?? 'Profesor',
        );
      },
    ),
    GoRoute(
      path: '/materii',
      pageBuilder: (context, state) => const NoTransitionPage(
        child: SpecializationScreen(),
      ),
    ),
    GoRoute(
      path: '/materii/:numeMaterie',
      builder: (context, state) {
        final specMap = state.extra as Map<String, dynamic>? ?? {'name': state.pathParameters['numeMaterie']};
        return TeacherListScreen(specialization: specMap);
      },
    ),
    GoRoute(
      path: '/exercitii',
      redirect: (context, state) async {
        final prefs = await SharedPreferences.getInstance();
        final materie = prefs.getString(ExerciseListScreen.lastSubjectKey) ?? 'Informatică';
        return '/lista-exercitii?materie=${Uri.encodeComponent(materie)}';
      },
    ),
    GoRoute(
      path: '/acs',
      builder: (context, state) => const AcsScreen(),
    ),
    GoRoute(
      path: '/acs/:course',
      // a folder of the section (a semester) or one of its courses
      builder: (context, state) {
        final name = state.pathParameters['course']!;
        // a folder that is one course of the same name (Admitere) opens the course
        return acsGroup(name) != null && acsSubject(name) == null
            ? AcsScreen(key: ValueKey(state.uri.path), group: name)
            : AcsCourseScreen(key: ValueKey(state.uri.path), code: name);
      },
    ),
    GoRoute(
      path: '/acs/:course/teorie',
      builder: (context, state) => AcsTeorieScreen(key: ValueKey(state.uri.path), code: state.pathParameters['course']!),
    ),
    GoRoute(
      path: '/acs/:course/teorie/:lesson',
      builder: (context, state) =>
          AcsLessonScreen(key: ValueKey(state.uri.path), code: state.pathParameters['course']!, lesson: state.pathParameters['lesson']!),
    ),
    GoRoute(
      path: '/acs/:course/:id',
      builder: (context, state) =>
          AcsProblemScreen(key: ValueKey(state.uri.path), course: state.pathParameters['course']!, id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/lista-exercitii',
      builder: (context, state) {
        final q = state.uri.queryParameters;
        final materie = q['materie'] ?? 'Matematică';
        return ExerciseListScreen(key: ValueKey(state.uri.query), subject: materie, grade: q['clasa'], category: q['capitol'], view: q['vedere'], search: q['cauta']);
      },
    ),
    GoRoute(
      path: '/exercitiu/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        final materie = state.uri.queryParameters['materie'] ?? 'Matematică';
        final clasa = state.uri.queryParameters['clasa'] ?? '9';

        return ExerciseDetailScreen(
          subject: materie,
          grade: clasa,
          id: id,
        );
      },
    ),
    GoRoute(
      path: '/adauga-exercitiu',
      builder: (context, state) => const AddExerciseScreen(),
    ),
    GoRoute(
      path: '/resurse',
      pageBuilder: (context, state) => const NoTransitionPage(
        child: ResourcesScreen(),
      ),
    ),
    GoRoute(
      path: '/resurse/:articleId',
      builder: (context, state) => ResourceDetailScreen(articleId: state.pathParameters['articleId']!),
    ),
    GoRoute(
      path: '/adauga-articol',
      builder: (context, state) => const AddArticleScreen(),
    ),
    GoRoute(
      path: '/atelier',
      builder: (context, state) => WorkspaceScreen(
        openDocId: state.uri.queryParameters['doc'],
        create: state.uri.queryParameters['nou'],
      ),
    ),
    GoRoute(
      path: '/clase',
      builder: (context, state) => const ClassesScreen(),
    ),
    GoRoute(
      path: '/clasa/:code',
      builder: (context, state) => ClassScreen(
        key: ValueKey(state.pathParameters['code']),
        code: state.pathParameters['code']!,
      ),
    ),
    GoRoute(
      path: '/material/:id',
      builder: (context, state) => MaterialScreen(
        key: ValueKey(state.pathParameters['id']),
        shareId: state.pathParameters['id']!,
      ),
    ),
  ],
);

/// One page gives way to the next with a short fade and a slight rise, the same
/// in every browser. (Flutter's own choice goes by the operating system: a page
/// zooming in like an Android app, or sliding in from the side on a Mac.)
class _FadeRise extends PageTransitionsBuilder {
  const _FadeRise();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 220);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 160);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final fade = CurvedAnimation(parent: animation, curve: Curves.easeOut, reverseCurve: Curves.easeIn);
    if (MediaQuery.of(context).disableAnimations) return FadeTransition(opacity: fade, child: child);
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.012), end: Offset.zero)
            .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
        child: child,
      ),
    );
  }
}

final PageTransitionsTheme _pageTransitions = PageTransitionsTheme(
  builders: {for (final platform in TargetPlatform.values) platform: const _FadeRise()},
);

class IMeditatiiApp extends StatelessWidget {
  const IMeditatiiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([ThemeManager.themeNotifier, ThemeManager.styleNotifier, ThemeManager.motionNotifier, ThemeManager.focusNotifier, ThemeManager.deckNotifier]),
      builder: (context, _) {
        final currentMode = ThemeManager.themeNotifier.value;
        final currentStyle = ThemeManager.styleNotifier.value;
        final isDark = currentMode == ThemeMode.dark;
        final isRetro = currentStyle == AppStyleMode.retro;

        TextTheme getTextTheme(Brightness brightness) {
          final base = brightness == Brightness.dark 
              ? ThemeData.dark().textTheme 
              : ThemeData.light().textTheme;
          return isRetro ? GoogleFonts.vt323TextTheme(base) : AppStyle.cleanTextTheme(base);
        }

        return MaterialApp.router(
          title: 'iMeditatii',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,

          // TEMA LIGHT
          theme: ThemeData(
            useMaterial3: false,
            brightness: Brightness.light,
            fontFamily: isRetro ? null : AppStyle.cleanFont,
            textTheme: getTextTheme(Brightness.light),
            pageTransitionsTheme: _pageTransitions,
            scaffoldBackgroundColor: const Color(0xFFF9F7F1),
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2C363F),
              secondary: Color(0xFFE75A41),
            ),
            splashFactory: isRetro ? NoSplash.splashFactory : null,
            highlightColor: Colors.transparent,
          ),

          // TEMA DARK
          darkTheme: ThemeData(
            useMaterial3: false,
            brightness: Brightness.dark,
            fontFamily: isRetro ? null : AppStyle.cleanFont,
            textTheme: getTextTheme(Brightness.dark),
            pageTransitionsTheme: _pageTransitions,
            scaffoldBackgroundColor: const Color(0xFF141A1F),
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF5BA8B5),
              secondary: Color(0xFFE75A41),
              surface: Color(0xFF1B242B),
            ),
            splashFactory: isRetro ? NoSplash.splashFactory : null,
            highlightColor: Colors.transparent,
          ),

          routerConfig: _router,

          // DUAL FLOATING CONTROL DECK: THEME + STYLE TOGGLES
          builder: (context, child) {
            final isMobile = MediaQuery.of(context).size.width < 750;
            final motion = ThemeManager.motionNotifier.value;
            final focus = ThemeManager.focusNotifier.value;
            final deck = ThemeManager.deckNotifier.value;

            return Stack(
              children: [
                ThemeFade(aroundSky: true, child: AppStyleScope(child: child ?? const SizedBox())),
                if (!focus) HomeworkDock(router: _router),
                const OfflineBanner(),
                if (!focus)
                Positioned(
                  bottom: isMobile ? 14 : 20,
                  left: 0,
                  child: Material(
                    color: Colors.transparent,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // the tab on the left edge: shows the buttons, or tucks them away
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => ThemeManager.toggleDeck(),
                            child: Semantics(
                              button: true,
                              label: deck ? 'Ascunde butoanele de temă' : 'Arată butoanele de temă',
                              child: AnimatedContainer(
                              duration: DayNight.soft,
                                width: 22,
                                height: isMobile ? 40 : 36,
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1B242B) : Colors.white,
                                  borderRadius: isRetro ? BorderRadius.zero : const BorderRadius.horizontal(right: Radius.circular(10)),
                                  border: Border.all(
                                    color: isDark ? const Color(0xFF55EFC4) : const Color(0xFF2C363F),
                                    width: isRetro ? 2.5 : 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isDark ? Colors.black87 : const Color(0xFF2C363F).withOpacity(isRetro ? 1.0 : 0.1),
                                      offset: const Offset(2.5, 2.5),
                                      blurRadius: isRetro ? 0 : 6,
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  deck ? Icons.chevron_left : Icons.tune,
                                  size: deck ? 18 : 14,
                                  color: isDark ? const Color(0xFF55EFC4) : const Color(0xFF2C363F),
                                ),
                              ),
                            ),
                          ),
                        ),
                        ClipRect(
                          child: AnimatedSize(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.centerLeft,
                            child: !deck
                                ? const SizedBox(height: 46)
                                : Padding(
                                    // room for the buttons' shadows
                                    padding: EdgeInsets.fromLTRB(isMobile ? 8 : 10, 4, 6, 6),
                                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 1. Theme Button (Dark/Light)
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => ThemeManager.toggleTheme(),
                            child: AnimatedContainer(
                              duration: DayNight.soft,
                              width: isMobile ? 40 : null,
                              height: isMobile ? 40 : null,
                              padding: isMobile ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1B242B) : Colors.white,
                                shape: isMobile ? BoxShape.circle : BoxShape.rectangle,
                                borderRadius: isMobile ? null : (isRetro ? BorderRadius.zero : BorderRadius.circular(8)),
                                border: Border.all(
                                  color: isDark ? const Color(0xFF55EFC4) : const Color(0xFF2C363F),
                                  width: isRetro ? 2.5 : 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: isDark ? Colors.black87 : const Color(0xFF2C363F).withOpacity(isRetro ? 1.0 : 0.1),
                                    offset: Offset(isMobile ? 2.5 : 3.5, isMobile ? 2.5 : 3.5),
                                    blurRadius: isRetro ? 0 : 6,
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: isMobile
                                  ? Icon(
                                      isDark ? Icons.light_mode : Icons.dark_mode,
                                      color: isDark ? const Color(0xFFF9CA24) : const Color(0xFF2C363F),
                                      size: 18,
                                    )
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isDark ? Icons.light_mode : Icons.dark_mode,
                                          color: isDark ? const Color(0xFFF9CA24) : const Color(0xFF2C363F),
                                          size: 16,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          isDark ? "LIGHT" : "DARK",
                                          style: TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 11,
                                            color: isDark ? const Color(0xFF55EFC4) : const Color(0xFF2C363F),
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // 2. Style Button (Retro / Clean)
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => ThemeManager.toggleStyle(),
                            child: AnimatedContainer(
                              duration: DayNight.soft,
                              width: isMobile ? 40 : null,
                              height: isMobile ? 40 : null,
                              padding: isMobile ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: isRetro ? AppColors.mustard : AppColors.sky,
                                shape: isMobile ? BoxShape.circle : BoxShape.rectangle,
                                borderRadius: isMobile ? null : (isRetro ? BorderRadius.zero : BorderRadius.circular(8)),
                                border: Border.all(
                                  color: AppColors.border,
                                  width: isRetro ? 2.5 : 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.shadow.withOpacity(isRetro ? 1.0 : 0.1),
                                    offset: Offset(isMobile ? 2.5 : 3.5, isMobile ? 2.5 : 3.5),
                                    blurRadius: isRetro ? 0 : 6,
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: isMobile
                                  ? Icon(
                                      isRetro ? Icons.videogame_asset : Icons.auto_stories,
                                      color: Colors.white,
                                      size: 18,
                                    )
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isRetro ? Icons.videogame_asset : Icons.auto_stories,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          isRetro ? "STYLE: RETRO" : "STYLE: CLEAN",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 11,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // 3. Motion Button (background animations on / off). No Tooltip:
                        // this deck sits above the app's Overlay, and one would grey the screen.
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => ThemeManager.toggleMotion(),
                            child: Semantics(
                              button: true,
                              label: motion ? 'Oprește animațiile din fundal' : 'Pornește animațiile din fundal',
                              child: AnimatedContainer(
                              duration: DayNight.soft,
                                width: isMobile ? 40 : null,
                                height: isMobile ? 40 : null,
                                padding: isMobile ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1B242B) : Colors.white,
                                  shape: isMobile ? BoxShape.circle : BoxShape.rectangle,
                                  borderRadius: isMobile ? null : (isRetro ? BorderRadius.zero : BorderRadius.circular(8)),
                                  border: Border.all(
                                    color: isDark ? const Color(0xFF55EFC4) : const Color(0xFF2C363F),
                                    width: isRetro ? 2.5 : 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isDark ? Colors.black87 : const Color(0xFF2C363F).withOpacity(isRetro ? 1.0 : 0.1),
                                      offset: Offset(isMobile ? 2.5 : 3.5, isMobile ? 2.5 : 3.5),
                                      blurRadius: isRetro ? 0 : 6,
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: isMobile
                                    ? Icon(
                                        motion ? Icons.motion_photos_on : Icons.motion_photos_paused,
                                        color: isDark ? const Color(0xFF55EFC4) : const Color(0xFF2C363F),
                                        size: 18,
                                      )
                                    : Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            motion ? Icons.motion_photos_on : Icons.motion_photos_paused,
                                            color: isDark ? const Color(0xFF55EFC4) : const Color(0xFF2C363F),
                                            size: 16,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            motion ? "MOTION: ON" : "MOTION: OFF",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 11,
                                              color: isDark ? const Color(0xFF55EFC4) : const Color(0xFF2C363F),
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
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}