import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_shell.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class McqTestsScreen extends StatelessWidget {
  const McqTestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final totalQuestions = Catalog.mcqTests.fold<int>(
      0,
      (sum, test) => sum + test.questions.length,
    );

    return AppScaffold(
      active: 'tests',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            title: 'MCQ practice tests',
            subtitle: 'Short, original practice quizzes for every university in the guide. Answer one question at a time, check the explanation, and review your score at the end.',
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pill(
                '${Catalog.mcqTests.length} university tests',
                color: Brand.royal,
              ),
              Pill('$totalQuestions practice questions', color: Brand.teal),
              Pill('Best scores saved locally', color: Brand.green),
            ],
          ),
          const SizedBox(height: 14),
          const DemoNote(
            'These MCQs are original illustrative practice questions written for this demo. They are not official past papers or leaked test content. Always follow the current syllabus and pattern published by the official testing body.',
          ),
          const SizedBox(height: 16),
          GridWrap(
            minWidth: 300,
            maxColumns: 3,
            children: Catalog.mcqTests.map((test) {
              final university = Catalog.university(test.universityId);
              return _McqTestCard(
                university: university,
                test: test,
                bestScore: app.bestMcqScore(university.id),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _McqTestCard extends StatelessWidget {
  const _McqTestCard({
    required this.university,
    required this.test,
    required this.bestScore,
  });

  final University university;
  final McqTest test;
  final int? bestScore;

  @override
  Widget build(BuildContext context) {
    final topics = test.questions.map((q) => q.topic).toSet().toList();
    return AppCard(
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Monogram(university, size: 44),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      university.shortName,
                      style: context.texts.titleLarge?.copyWith(fontSize: 14.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      university.city,
                      style: context.texts.bodySmall?.copyWith(fontSize: 10.8),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Pill('${test.questions.length} MCQs', color: Brand.royal),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            test.title,
            style: context.texts.titleMedium?.copyWith(
              fontSize: 13.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            test.description,
            style: context.texts.bodySmall?.copyWith(
              fontSize: 11.3,
              height: 1.5,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 11),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              MiniMeta(
                Icons.timer_outlined,
                '${test.minutes} min suggested',
                size: 10.4,
              ),
              MiniMeta(
                Icons.assignment_outlined,
                Catalog.test(test.entryTestId).short,
                size: 10.4,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: topics
                .take(3)
                .map((topic) => Pill(topic, color: context.muted))
                .toList(),
          ),
          const SizedBox(height: 12),
          Divider(color: context.line),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: bestScore == null
                    ? Text(
                        'Not attempted yet',
                        style: TextStyle(fontSize: 10.8, color: context.muted),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.emoji_events_outlined,
                            size: 15,
                            color: Brand.green,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              'Best score: $bestScore%',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Brand.green,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                key: ValueKey('mcq-start-${university.id}'),
                onPressed: () => context.go('/mcq/${university.id}'),
                icon: Icon(
                  bestScore == null
                      ? Icons.play_arrow_rounded
                      : Icons.refresh_rounded,
                  size: 16,
                ),
                label: Text(bestScore == null ? 'Start test' : 'Retake'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  textStyle: const TextStyle(
                    fontSize: 11.8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
