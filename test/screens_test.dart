import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uniguide/main.dart';
import 'package:uniguide/screens/calculator_screen.dart';
import 'package:uniguide/screens/compare_screen.dart';
import 'package:uniguide/screens/find_screen.dart';
import 'package:uniguide/screens/home_screen.dart';
import 'package:uniguide/screens/merit_lists_screen.dart';
import 'package:uniguide/screens/mcq_quiz_screen.dart';
import 'package:uniguide/screens/mcq_tests_screen.dart';
import 'package:uniguide/screens/profile_screen.dart';
import 'package:uniguide/screens/program_detail_screen.dart';
import 'package:uniguide/screens/programs_screen.dart';
import 'package:uniguide/screens/tests_screen.dart';
import 'package:uniguide/screens/universities_screen.dart';
import 'package:uniguide/screens/university_detail_screen.dart';
import 'package:uniguide/screens/updates_screen.dart';
import 'package:uniguide/state/app_state.dart';
import 'package:uniguide/theme/app_theme.dart';

Future<AppState> freshState() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.load();
}

Future<void> pumpScreen(WidgetTester tester, AppState state, Widget screen) async {
  await tester.pumpWidget(
    AppScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: screen,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 800));
}

void main() {
  testWidgets('full app boots to the home dashboard', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    final state = await freshState();
    await tester.pumpWidget(AppScope(state: state, child: const UniGuideApp()));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('Featured universities'), findsOneWidget);
    expect(find.text('Popular programmes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every screen renders without layout or null errors', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    final state = await freshState();
    final screens = <String, Widget>{
      'universities': const UniversitiesScreen(),
      'programs': const ProgramsScreen(),
      'university detail': const UniversityDetailScreen(universityId: 'nust'),
      'program detail': const ProgramDetailScreen(programId: 'nust-cs'),
      'calculator': const CalculatorScreen(),
      'find': const FindScreen(),
      'compare': const CompareScreen(),
      'merit lists': const MeritListsScreen(),
      'tests': const TestsScreen(),
      'test detail': const TestDetailScreen(testId: 'net'),
      'mcq tests': const McqTestsScreen(),
      'mcq quiz': const McqQuizScreen(universityId: 'nust'),
      'updates': const UpdatesScreen(),
      'profile': const ProfileScreen(),
    };
    for (final entry in screens.entries) {
      await pumpScreen(tester, state, entry.value);
      expect(tester.takeException(), isNull, reason: '${entry.key} threw during build');
      expect(find.byType(Scaffold), findsWidgets, reason: '${entry.key} rendered no scaffold');
    }
  });

  testWidgets('mobile layout renders core screens', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    final state = await freshState();
    final screens = <String, Widget>{
      'home': const HomeScreen(),
      'universities': const UniversitiesScreen(),
      'programs': const ProgramsScreen(),
      'university detail': const UniversityDetailScreen(universityId: 'nust'),
      'program detail': const ProgramDetailScreen(programId: 'nust-cs'),
      'calculator': const CalculatorScreen(),
      'find': const FindScreen(),
      'compare': const CompareScreen(),
      'merit lists': const MeritListsScreen(),
      'tests': const TestsScreen(),
      'test detail': const TestDetailScreen(testId: 'net'),
      'mcq tests': const McqTestsScreen(),
      'mcq quiz': const McqQuizScreen(universityId: 'nust'),
      'updates': const UpdatesScreen(),
      'profile': const ProfileScreen(),
    };
    for (final entry in screens.entries) {
      await pumpScreen(tester, state, entry.value);
      expect(tester.takeException(), isNull, reason: '${entry.key} overflowed on mobile');
    }
  });

  testWidgets('profile can be edited and saved to storage', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    final state = await freshState();
    await pumpScreen(tester, state, const ProfileScreen());
    final field = find.byType(TextField).first;
    await tester.enterText(field, 'Bilal Ahmed');
    await tester.tap(find.widgetWithText(FilledButton, 'Save profile'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(state.profile.fullName, 'Bilal Ahmed');
  });
}
