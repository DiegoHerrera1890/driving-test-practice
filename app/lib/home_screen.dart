import 'package:flutter/material.dart';

import 'models.dart';
import 'quiz_screen.dart';
import 'results_screen.dart';
import 'storage.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<List<Test>> _testsFuture;
  List<Attempt> _attempts = [];

  @override
  void initState() {
    super.initState();
    _testsFuture = loadTests();
    _reload();
  }

  Future<void> _reload() async {
    final attempts = await ProgressStore.load();
    if (!mounted) return;
    setState(() => _attempts = attempts);
  }

  Future<void> _openTest(Test test) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => QuizScreen(test: test)),
    );
    _reload();
  }

  Future<void> _reviewTest(Test test) async {
    final attempt = ProgressStore.lastAttempt(_attempts, test.id);
    if (attempt == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          test: test,
          score: attempt.score,
          correct: attempt.correct,
          wrong: attempt.wrong,
          unanswered: attempt.unanswered,
          passed: attempt.passed,
          answers: attempt.answers,
        ),
      ),
    );
    _reload();
  }

  Future<void> _retakeAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Retake all tests?'),
        content: const Text(
            'This clears your saved scores and starts a fresh round. '
            'This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Retake all'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ProgressStore.reset();
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driving Test Practice'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Test>>(
        future: _testsFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final tests = snapshot.data!;
          final completed = ProgressStore.completedTestIds(_attempts);
          final allDone = tests.every((t) => completed.contains(t.id));

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final test in tests)
                _TestCard(
                  test: test,
                  attempts: _attempts,
                  onStart: () => _openTest(test),
                  onReview: () => _reviewTest(test),
                ),
              const SizedBox(height: 8),
              if (allDone)
                FilledButton.icon(
                  onPressed: _retakeAll,
                  icon: const Icon(Icons.replay),
                  label: const Text('Retake all tests'),
                )
              else
                Text(
                  'Complete all ${tests.length} tests to unlock '
                  '"Retake all tests".',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }
}

class _TestCard extends StatelessWidget {
  final Test test;
  final List<Attempt> attempts;
  final VoidCallback onStart;
  final VoidCallback onReview;

  const _TestCard({
    required this.test,
    required this.attempts,
    required this.onStart,
    required this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final best = ProgressStore.bestScore(attempts, test.id);
    final count = ProgressStore.attemptCount(attempts, test.id);
    final passed = best != null && best >= 90;
    final hasAttempts = count > 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onStart,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(test.name,
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text('${test.questions.length} questions',
                              style: TextStyle(color: scheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    if (best != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$best/100',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: passed
                                      ? Colors.green.shade700
                                      : Colors.red.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            '$count attempt${count == 1 ? '' : 's'}',
                            style: TextStyle(
                                color: scheme.onSurfaceVariant, fontSize: 12),
                          ),
                        ],
                      )
                    else
                      Text(
                        'NEW',
                        style: TextStyle(
                            color: scheme.primary, fontWeight: FontWeight.bold),
                      ),
                    const SizedBox(width: 8),
                    Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                  ],
                ),
              ),
            ),
          ),
          if (hasAttempts)
            TextButton(onPressed: onReview, child: const Text('Review')),
        ],
      ),
    );
  }
}
