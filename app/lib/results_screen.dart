import 'package:flutter/material.dart';

import 'models.dart';
import 'quiz_screen.dart';

class ResultsScreen extends StatelessWidget {
  final Test test;
  final int score;
  final int correct;
  final int wrong;
  final int unanswered;
  final bool passed;
  final Map<int, bool> answers;

  const ResultsScreen({
    super.key,
    required this.test,
    required this.score,
    required this.correct,
    required this.wrong,
    required this.unanswered,
    required this.passed,
    required this.answers,
  });

  @override
  Widget build(BuildContext context) {
    final wrongQuestions =
        test.questions.where((q) => answers[q.id] != q.answer).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Test ${test.id} — Results'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ResultBanner(
            score: score,
            passed: passed,
            correct: correct,
            wrong: wrong,
            unanswered: unanswered,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('Home'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => QuizScreen(test: test)),
                  ),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retake'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (wrongQuestions.isNotEmpty) ...[
            Text(
              'Questions you got wrong (${wrongQuestions.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            for (final q in wrongQuestions)
              _WrongCard(question: q, userAnswer: answers[q.id]),
          ] else
            Text(
              'Perfect! No wrong answers.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
        ],
      ),
    );
  }
}

class _ResultBanner extends StatelessWidget {
  final int score;
  final bool passed;
  final int correct;
  final int wrong;
  final int unanswered;

  const _ResultBanner({
    required this.score,
    required this.passed,
    required this.correct,
    required this.wrong,
    required this.unanswered,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg = passed ? Colors.green.shade50 : Colors.red.shade50;
    final Color border = passed ? Colors.green.shade300 : Colors.red.shade300;
    final Color fg = passed ? Colors.green.shade800 : Colors.red.shade800;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 2),
      ),
      child: Column(
        children: [
          Text(
            '$score/100',
            style: TextStyle(
                fontSize: 48, fontWeight: FontWeight.w800, color: fg),
          ),
          Text(
            passed ? 'PASSED!' : 'NOT PASSED',
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.w700, color: fg),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Stat(label: 'Correct', value: correct, color: Colors.green),
              const SizedBox(width: 24),
              _Stat(label: 'Wrong', value: wrong, color: Colors.red),
              const SizedBox(width: 24),
              _Stat(label: 'Blank', value: unanswered, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Pass mark: 90/100 (45 correct)',
            style: TextStyle(color: fg.withValues(alpha: 0.8), fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _Stat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$value',
          style: TextStyle(
              fontSize: 22, fontWeight: FontWeight.bold, color: color),
        ),
        Text(label, style: TextStyle(color: color.withValues(alpha: 0.8))),
      ],
    );
  }
}

class _WrongCard extends StatelessWidget {
  final Question question;
  final bool? userAnswer;

  const _WrongCard({required this.question, required this.userAnswer});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final String yourAnswer =
        userAnswer == null ? 'Not answered' : (userAnswer! ? 'True' : 'False');
    final String correctAnswer = question.answer ? 'True' : 'False';
    final Color correctColor =
        question.answer ? Colors.green.shade700 : Colors.red.shade700;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Question ${question.id}',
              style: TextStyle(
                  color: Colors.red.shade700, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(question.text, style: const TextStyle(height: 1.4)),
            if (question.images.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final img in question.images)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(img, fit: BoxFit.contain),
                  ),
                ),
            ],
            const SizedBox(height: 12),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your answer: $yourAnswer'),
                  Text(
                    'Correct answer: $correctAnswer',
                    style: TextStyle(
                        color: correctColor, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            if (question.explanationImage != null) ...[
              const SizedBox(height: 12),
              Text(
                'Explanation (book page)',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.orange.shade800),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  question.explanationImage!,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Container(
                    padding: const EdgeInsets.all(12),
                    color: scheme.surfaceContainerHighest,
                    child: const Text('Explanation image not found'),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
