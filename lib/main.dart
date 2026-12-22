import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'data/catalog.dart';
import 'screens/calculator_screen.dart';
import 'screens/compare_screen.dart';
import 'screens/find_screen.dart';
import 'screens/home_screen.dart';
import 'screens/merit_lists_screen.dart';
import 'screens/mcq_quiz_screen.dart';
import 'screens/mcq_tests_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/program_detail_screen.dart';
import 'screens/programs_screen.dart';
import 'screens/tests_screen.dart';
import 'screens/universities_screen.dart';
import 'screens/university_detail_screen.dart';
import 'screens/updates_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Bootstrap());
}

class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late final Future<AppState> _loading = AppState.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppState>(
      future: _loading,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return AppScope(state: snapshot.data!, child: const UniGuideApp());
        }
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: const _SplashScreen(),
        );
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF07172E), Color(0xFF0B2347), Color(0xFF123A69)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Brand.teal, Brand.royal]),
                  borderRadius: BorderRadius.circular(19),
                  boxShadow: [BoxShadow(color: Brand.teal.withValues(alpha: 0.4), blurRadius: 30, offset: const Offset(0, 12))],
                ),
                child: const Icon(Icons.school_rounded, color: Colors.white, size: 34),
              ),
              const SizedBox(height: 18),
              const Text(
                'UniGuide Pakistan',
                style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: Colors.white),
              ),
              const SizedBox(height: 5),
              const Text(
                'YOUR FUTURE. YOUR DECISION.',
                style: TextStyle(fontSize: 9, letterSpacing: 1.8, fontWeight: FontWeight.w600, color: Color(0xFF8FA7C4)),
              ),
              const SizedBox(height: 26),
              const SizedBox(
                width: 130,
                child: LinearProgressIndicator(
                  minHeight: 3,
                  backgroundColor: Color(0x22FFFFFF),
                  color: Brand.tealDark,
                ),
              ),
              const SizedBox(height: 14),
              const Text('Preparing your admission workspace…', style: TextStyle(fontSize: 10.5, color: Color(0xFF8FA7C4))),
            ],
          ),
        ),
      ),
    );
  }
}

class UniGuideApp extends StatefulWidget {
  const UniGuideApp({super.key});

  @override
  State<UniGuideApp> createState() => _UniGuideAppState();
}

class _UniGuideAppState extends State<UniGuideApp> {
  late final GoRouter _router = _buildRouter();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return MaterialApp.router(
      title: 'UniGuide Pakistan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: app.dark ? ThemeMode.dark : ThemeMode.light,
      routerConfig: _router,
      builder: (context, child) => ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false, overscroll: false),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }

  GoRouter _buildRouter() {
    return GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(path: '/', redirect: (context, state) => '/home'),
        GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
        GoRoute(
          path: '/universities',
          builder: (context, state) => UniversitiesScreen(initialQuery: state.uri.queryParameters['q'] ?? ''),
        ),
        GoRoute(
          path: '/university/:id',
          builder: (context, state) => UniversityDetailScreen(universityId: state.pathParameters['id'] ?? 'nust'),
        ),
        GoRoute(
          path: '/programs',
          builder: (context, state) => ProgramsScreen(initialQuery: state.uri.queryParameters['q'] ?? ''),
        ),
        GoRoute(
          path: '/program/:id',
          builder: (context, state) => ProgramDetailScreen(programId: state.pathParameters['id'] ?? 'nust-cs'),
        ),
        GoRoute(
          path: '/calculator',
          builder: (context, state) => CalculatorScreen(initialProgramId: state.uri.queryParameters['program']),
        ),
        GoRoute(path: '/find', builder: (context, state) => const FindScreen()),
        GoRoute(path: '/compare', builder: (context, state) => const CompareScreen()),
        GoRoute(path: '/merit-lists', builder: (context, state) => const MeritListsScreen()),
        GoRoute(path: '/tests', builder: (context, state) => const TestsScreen()),
        GoRoute(
          path: '/test/:id',
          builder: (context, state) => TestDetailScreen(testId: state.pathParameters['id'] ?? 'net'),
        ),
        GoRoute(path: '/mcq', builder: (context, state) => const McqTestsScreen()),
        GoRoute(
          path: '/mcq/:id',
          builder: (context, state) => McqQuizScreen(universityId: state.pathParameters['id'] ?? 'nust'),
        ),
        GoRoute(path: '/updates', builder: (context, state) => const UpdatesScreen()),
        GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
      ],
      errorBuilder: (context, state) => _NotFound(location: state.uri.toString()),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound({required this.location});
  final String location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandMark(size: 48),
              const SizedBox(height: 16),
              Text('Page not found', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(
                'No screen is registered for $location.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: context.muted),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/home'),
                child: const Text('Back to home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Keeps the catalogue's "data updated" label available to screens that want it.
String get dataUpdatedLabel => Catalog.dataUpdated;
