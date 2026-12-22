import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uniguide/data/catalog.dart';
import 'package:uniguide/screens/mcq_quiz_screen.dart';
import 'package:uniguide/screens/mcq_tests_screen.dart';
import 'package:uniguide/state/app_state.dart';
import 'package:uniguide/theme/app_theme.dart';

Future<AppState> freshState() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.load();
}

Future<void> pumpScreen(
  WidgetTester tester,
  AppState state,
  Widget screen,
) async {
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
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  test('every university has an MCQ test with well-formed questions', () {
    expect(Catalog.mcqTests.length, Catalog.universities.length);
    for (final university in Catalog.universities) {
      final test = Catalog.mcqFor(university.id);
      expect(test, isNotNull, reason: 'missing MCQ test for ${university.id}');
      expect(
        test!.questions.length,
        greaterThanOrEqualTo(5),
        reason: '${university.id} has too few questions',
      );
      expect(test.title.trim(), isNotEmpty);
      expect(test.minutes, greaterThan(0));
      expect(
        Catalog.maybeTest(test.entryTestId),
        isNotNull,
        reason: '${university.id} links to unknown entry test',
      );
      final ids = <String>{};
      for (final question in test.questions) {
        expect(question.id.trim(), isNotEmpty);
        expect(
          ids.add(question.id),
          isTrue,
          reason: 'duplicate question id ${question.id}',
        );
        expect(question.prompt.trim(), isNotEmpty);
        expect(
          question.options.length,
          4,
          reason: '${question.id} should have four options',
        );
        expect(
          question.options.toSet().length,
          4,
          reason: '${question.id} has duplicate options',
        );
        expect(
          question.answerIndex,
          inInclusiveRange(0, 3),
          reason: '${question.id} answer out of range',
        );
        expect(
          question.explanation.trim(),
          isNotEmpty,
          reason: '${question.id} needs an explanation',
        );
        expect(
          question.topic.trim(),
          isNotEmpty,
          reason: '${question.id} needs a topic',
        );
      }
    }
  });

  test('recording an MCQ result keeps only the best percentage', () async {
    final state = await freshState();
    expect(state.bestMcqScore('nust'), isNull);
    await state.recordMcqResult('nust', 7, 10);
    expect(state.bestMcqScore('nust'), 70);
    await state.recordMcqResult('nust', 5, 10);
    expect(state.bestMcqScore('nust'), 70);
    await state.recordMcqResult('nust', 9, 10);
    expect(state.bestMcqScore('nust'), 90);
    expect(state.exportJson(), contains('mcqBestScores'));
    await state.clearLocalData();
    expect(state.bestMcqScore('nust'), isNull);
  });

  testWidgets('MCQ overview lists a test for every university', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    final state = await freshState();
    await pumpScreen(tester, state, const McqTestsScreen());
    expect(tester.takeException(), isNull);
    for (final university in Catalog.universities) {
      expect(
        find.byKey(ValueKey('mcq-start-${university.id}')),
        findsOneWidget,
      );
    }
  });

  testWidgets('MCQ quiz can be completed and records the best score', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    final state = await freshState();
    await pumpScreen(tester, state, const McqQuizScreen(universityId: 'nust'));
    final test = Catalog.mcqFor('nust')!;

    for (var i = 0; i < test.questions.length; i++) {
      final answer = test.questions[i].answerIndex;
      final option = find.byKey(ValueKey('mcq-option-$answer'));
      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pump();
      final action = find.byKey(const ValueKey('mcq-primary-action'));
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pump(const Duration(milliseconds: 250));
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pump(const Duration(milliseconds: 250));
    }

    expect(tester.takeException(), isNull);
    expect(find.text('Excellent work!'), findsOneWidget);
    expect(state.bestMcqScore('nust'), 100);
    expect(find.text('Review answers'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('mcq-retry')));
    await tester.tap(find.byKey(const ValueKey('mcq-retry')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Question 1 of ${test.questions.length}'), findsOneWidget);
  });

  testWidgets('MCQ quiz gives feedback for a wrong answer', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    final state = await freshState();
    await pumpScreen(tester, state, const McqQuizScreen(universityId: 'fast'));
    final question = Catalog.mcqFor('fast')!.questions.first;
    final wrong = (question.answerIndex + 1) % question.options.length;
    final option = find.byKey(ValueKey('mcq-option-$wrong'));
    await tester.ensureVisible(option);
    await tester.tap(option);
    await tester.pump();
    final action = find.byKey(const ValueKey('mcq-primary-action'));
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Not quite'), findsOneWidget);
    expect(find.textContaining('Correct answer'), findsNothing);
    expect(find.text(question.explanation), findsOneWidget);
  });
}
