import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_shell.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

String _optionLetter(int index) => String.fromCharCode(65 + index);

class McqQuizScreen extends StatefulWidget {
  const McqQuizScreen({super.key, required this.universityId});
  final String universityId;

  @override
  State<McqQuizScreen> createState() => _McqQuizScreenState();
}

class _McqQuizScreenState extends State<McqQuizScreen> {
  int _index = 0;
  final Map<int, int> _answers = {};
  bool _checked = false;
  bool _finished = false;

  void _check() {
    if (_answers[_index] == null) return;
    setState(() => _checked = true);
  }

  void _nextOrFinish(int total) {
    if (_index + 1 >= total) {
      _finish(total);
    } else {
      setState(() {
        _index++;
        _checked = false;
      });
    }
  }

  void _finish(int total) {
    final app = AppScope.of(context);
    final test = Catalog.mcqFor(widget.universityId);
    var correct = 0;
    if (test != null) {
      for (var i = 0; i < total; i++) {
        if (_answers[i] == test.questions[i].answerIndex) correct++;
      }
    }
    unawaited(app.recordMcqResult(widget.universityId, correct, total));
    setState(() => _finished = true);
  }

  void _retry() {
    setState(() {
      _index = 0;
      _answers.clear();
      _checked = false;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final university = Catalog.university(widget.universityId);
    final test = Catalog.mcqFor(widget.universityId);
    if (test == null) {
      return AppScaffold(
        active: 'tests',
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(
              onPressed: () => context.go('/mcq'),
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('MCQ tests'),
            ),
            const SizedBox(height: 8),
            EmptyState(
              title: 'No MCQ test for this university',
              text:
                  'There is no practice MCQ set stored for ${university.shortName} yet.',
              icon: Icons.quiz_outlined,
              action: FilledButton(
                onPressed: () => context.go('/universities'),
                child: const Text('Browse universities'),
              ),
            ),
          ],
        ),
      );
    }

    if (_finished) {
      return AppScaffold(
        active: 'tests',
        body: _ResultBody(
          university: university,
          test: test,
          answers: _answers,
          bestScore: AppScope.of(context).bestMcqScore(university.id),
          onRetry: _retry,
        ),
      );
    }

    final question = test.questions[_index];
    final selected = _answers[_index];
    final isCorrect = selected == question.answerIndex;
    final total = test.questions.length;
    final progress = ((_index + (_checked ? 1 : 0)) / total).clamp(0.0, 1.0);

    return AppScaffold(
      active: 'tests',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(
                onPressed: () => context.go('/mcq'),
                child: const Text('MCQ tests'),
              ),
              Icon(Icons.chevron_right_rounded, size: 15, color: context.muted),
              Text(
                university.shortName,
                style: TextStyle(fontSize: 11.8, color: context.muted),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(university.color1), Color(university.color2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: EdgeInsets.all(context.compact ? 18 : 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    test.title,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: context.compact ? 19 : 23,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                      letterSpacing: -0.5,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    university.name,
                    style: TextStyle(
                      fontSize: 11.8,
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _HeroChip(Icons.quiz_outlined, '$total questions'),
                      _HeroChip(Icons.timer_outlined, '${test.minutes} min'),
                      _HeroChip(
                        Icons.assignment_outlined,
                        Catalog.test(test.entryTestId).short,
                      ),
                      if (AppScope.of(context).bestMcqScore(university.id) !=
                          null)
                        _HeroChip(
                          Icons.emoji_events_outlined,
                          'Best ${AppScope.of(context).bestMcqScore(university.id)}%',
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Question ${_index + 1} of $total',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.titleMedium?.copyWith(fontSize: 13.2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(progress * 100).round()}% complete',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: context.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: context.softSurface,
              color: context.scheme.primary,
            ),
          ),
          const SizedBox(height: 15),
          AppCard(
            padding: EdgeInsets.all(context.compact ? 16 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Pill('Q${_index + 1}', color: Brand.royal),
                    const SizedBox(width: 6),
                    Flexible(child: Pill(question.topic, color: Brand.teal)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  question.prompt,
                  style: context.texts.titleLarge?.copyWith(
                    fontSize: context.compact ? 15.5 : 17,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                ...List.generate(question.options.length, (i) {
                  final isSelected = selected == i;
                  final showCorrect = _checked && i == question.answerIndex;
                  final showWrong =
                      _checked && isSelected && i != question.answerIndex;
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: i == question.options.length - 1 ? 0 : 9,
                    ),
                    child: _OptionTile(
                      optionKey: ValueKey('mcq-option-$i'),
                      letter: _optionLetter(i),
                      text: question.options[i],
                      selected: isSelected,
                      correct: showCorrect,
                      wrong: showWrong,
                      locked: _checked,
                      onTap: () => setState(() => _answers[_index] = i),
                    ),
                  );
                }),
              ],
            ),
          ),
          if (_checked) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: (isCorrect ? Brand.green : Brand.red).withValues(
                  alpha: context.isDark ? 0.16 : 0.08,
                ),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: (isCorrect ? Brand.green : Brand.red).withValues(
                    alpha: 0.35,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isCorrect
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        size: 18,
                        color: isCorrect ? Brand.green : Brand.red,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          isCorrect
                              ? 'Correct!'
                              : 'Not quite — the correct answer is ${_optionLetter(question.answerIndex)}. ${question.options[question.answerIndex]}',
                          style: TextStyle(
                            fontSize: 12.6,
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                            color: isCorrect ? Brand.green : Brand.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    question.explanation,
                    style: context.texts.bodySmall?.copyWith(
                      fontSize: 12,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 15),
          LayoutBuilder(
            builder: (context, constraints) {
              final exitButton = TextButton(
                onPressed: () => context.go('/university/${university.id}'),
                child: const Text('Exit test'),
              );
              final primaryButton = FilledButton.icon(
                key: const ValueKey('mcq-primary-action'),
                onPressed: !_checked && selected == null
                    ? null
                    : () => _checked ? _nextOrFinish(total) : _check(),
                icon: Icon(
                  _checked
                      ? (_index + 1 >= total
                            ? Icons.flag_rounded
                            : Icons.arrow_forward_rounded)
                      : Icons.check_rounded,
                  size: 17,
                ),
                label: Text(
                  _checked
                      ? (_index + 1 >= total ? 'Finish test' : 'Next question')
                      : 'Check answer',
                ),
              );
              if (constraints.maxWidth < 420) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    primaryButton,
                    const SizedBox(height: 6),
                    exitButton,
                  ],
                );
              }
              return Row(children: [exitButton, const Spacer(), primaryButton]);
            },
          ),
          const SizedBox(height: 16),
          const DemoNote(
            'These are original illustrative practice questions for the demo, not official past papers. Confirm the current syllabus and test pattern on the official conducting body website.',
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: Colors.white.withValues(alpha: 0.85)),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.94),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.optionKey,
    required this.letter,
    required this.text,
    required this.selected,
    required this.correct,
    required this.wrong,
    required this.locked,
    required this.onTap,
  });

  final Key optionKey;
  final String letter;
  final String text;
  final bool selected;
  final bool correct;
  final bool wrong;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color tone;
    if (correct) {
      tone = Brand.green;
    } else if (wrong) {
      tone = Brand.red;
    } else if (selected) {
      tone = context.scheme.primary;
    } else {
      tone = context.muted;
    }
    final highlighted = correct || wrong || selected;
    final background = highlighted
        ? tone.withValues(alpha: context.isDark ? 0.16 : 0.08)
        : context.scheme.surface;
    final border = highlighted ? tone : context.line;

    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: border, width: highlighted ? 1.5 : 1),
      ),
      child: InkWell(
        key: optionKey,
        onTap: locked ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: highlighted ? tone : context.softSurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  letter,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: highlighted ? Colors.white : context.muted,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 12.8,
                    height: 1.4,
                    fontWeight: highlighted ? FontWeight.w600 : FontWeight.w500,
                    color: context.scheme.onSurface,
                  ),
                ),
              ),
              if (correct) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.check_circle_rounded,
                  size: 19,
                  color: Brand.green,
                ),
              ] else if (wrong) ...[
                const SizedBox(width: 8),
                const Icon(Icons.cancel_rounded, size: 19, color: Brand.red),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultBody extends StatelessWidget {
  const _ResultBody({
    required this.university,
    required this.test,
    required this.answers,
    required this.bestScore,
    required this.onRetry,
  });

  final University university;
  final McqTest test;
  final Map<int, int> answers;
  final int? bestScore;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final total = test.questions.length;
    var correctCount = 0;
    for (var i = 0; i < total; i++) {
      if (answers[i] == test.questions[i].answerIndex) correctCount++;
    }
    final wrongCount = total - correctCount;
    final percent = total == 0 ? 0 : ((correctCount / total) * 100).round();
    final headline = percent >= 80
        ? 'Excellent work!'
        : percent >= 60
        ? 'Good effort!'
        : 'Keep practising!';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton(
              onPressed: () => context.go('/mcq'),
              child: const Text('MCQ tests'),
            ),
            Icon(Icons.chevron_right_rounded, size: 15, color: context.muted),
            Text(
              university.shortName,
              style: TextStyle(fontSize: 11.8, color: context.muted),
            ),
          ],
        ),
        const SizedBox(height: 6),
        AppCard(
          padding: EdgeInsets.all(context.compact ? 18 : 24),
          child: Wrap(
            spacing: 24,
            runSpacing: 18,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                width: 126,
                height: 126,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Color(university.color1),
                      Color(university.color2),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(university.color1).withValues(alpha: 0.3),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$percent%',
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$correctCount / $total correct',
                      style: TextStyle(
                        fontSize: 10.6,
                        color: Colors.white.withValues(alpha: 0.82),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 420,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headline,
                      style: context.texts.headlineSmall?.copyWith(
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'You completed the ${test.title} for ${university.shortName}. Review the explanations below, then retry whenever you are ready.',
                      style: context.texts.bodySmall?.copyWith(
                        fontSize: 12.2,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 11),
                    Wrap(
                      spacing: 7,
                      runSpacing: 6,
                      children: [
                        Pill('$correctCount correct', color: Brand.green),
                        Pill('$wrongCount incorrect', color: Brand.red),
                        if (bestScore != null)
                          Pill('Best score $bestScore%', color: Brand.royal),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 9,
          children: [
            FilledButton.icon(
              key: const ValueKey('mcq-retry'),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Retry test'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.go('/university/${university.id}'),
              icon: const Icon(Icons.account_balance_outlined, size: 16),
              label: const Text('Back to university'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.go('/mcq'),
              icon: const Icon(Icons.quiz_outlined, size: 16),
              label: const Text('All MCQ tests'),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          'Review answers',
          style: context.texts.headlineSmall?.copyWith(fontSize: 17),
        ),
        const SizedBox(height: 4),
        Text(
          'Every question with your choice, the correct option and a short explanation.',
          style: context.texts.bodySmall?.copyWith(fontSize: 11.5),
        ),
        const SizedBox(height: 11),
        ...List.generate(total, (i) {
          final q = test.questions[i];
          final chosen = answers[i];
          final isCorrect = chosen == q.answerIndex;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: context.softSurface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: context.scheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              q.prompt,
                              style: context.texts.titleSmall?.copyWith(
                                fontSize: 12.8,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              q.topic,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: context.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        isCorrect
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        size: 19,
                        color: isCorrect ? Brand.green : Brand.red,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    chosen == null
                        ? 'Your answer: Not answered'
                        : 'Your answer: ${_optionLetter(chosen)}. ${q.options[chosen]}',
                    style: TextStyle(
                      fontSize: 11.8,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: isCorrect ? Brand.green : Brand.red,
                    ),
                  ),
                  if (!isCorrect) ...[
                    const SizedBox(height: 3),
                    Text(
                      'Correct answer: ${_optionLetter(q.answerIndex)}. ${q.options[q.answerIndex]}',
                      style: const TextStyle(
                        fontSize: 11.8,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: Brand.green,
                      ),
                    ),
                  ],
                  const SizedBox(height: 7),
                  Text(
                    q.explanation,
                    style: context.texts.bodySmall?.copyWith(
                      fontSize: 11.6,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
