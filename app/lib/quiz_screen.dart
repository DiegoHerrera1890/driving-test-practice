import 'package:flutter/material.dart';

import 'models.dart';
import 'results_screen.dart';
import 'storage.dart';

class QuizScreen extends StatefulWidget {
  final Test test;
  const QuizScreen({super.key, required this.test});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Map<int, bool> _answers = {};
  final PageController _controller = PageController();
  late final List<Question> _questions;
  int _page = 0;

  bool get _allAnswered => _answers.length == _questions.length;

  @override
  void initState() {
    super.initState();
    _questions = List.of(widget.test.questions)..shuffle();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_allAnswered) {
      final unanswered = _questions.length - _answers.length;
      final proceed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Submit test?'),
          content: Text(
              'You answered ${_answers.length}/${_questions.length} '
              'questions. $unanswered unanswered count as wrong.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep going'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Submit'),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }

    int correct = 0, wrong = 0, unanswered = 0;
    for (final q in _questions) {
      final ua = _answers[q.id];
      if (ua == null) {
        unanswered++;
      } else if (ua == q.answer) {
        correct++;
      } else {
        wrong++;
      }
    }

    final score = correct * 2;
    final passed = score >= 90;
    await ProgressStore.add(Attempt(
      testId: widget.test.id,
      score: score,
      correct: correct,
      wrong: wrong,
      unanswered: unanswered,
      passed: passed,
      date: DateTime.now(),
      answers: Map.of(_answers),
    ));

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          test: widget.test,
          score: score,
          correct: correct,
          wrong: wrong,
          unanswered: unanswered,
          passed: passed,
          answers: _answers,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final questions = _questions;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Test ${widget.test.id}'),
        backgroundColor: scheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: questions.isEmpty
                        ? 0
                        : _answers.length / questions.length,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Text('${_answers.length}/${questions.length}',
                    style: TextStyle(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: questions.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) => _QuestionView(
                question: questions[i],
                index: i,
                total: questions.length,
                selected: _answers[questions[i].id],
                onSelect: (v) => setState(() => _answers[questions[i].id] = v),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: _page == 0
                        ? null
                        : () => _controller.previousPage(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOut,
                            ),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Submit Test'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: _page == questions.length - 1
                        ? null
                        : () => _controller.nextPage(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOut,
                            ),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  final Question question;
  final int index;
  final int total;
  final bool? selected;
  final ValueChanged<bool> onSelect;

  const _QuestionView({
    required this.question,
    required this.index,
    required this.total,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Question ${question.id} / $total',
                style: TextStyle(
                    color: scheme.primary, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                question.text,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(height: 1.5, fontWeight: FontWeight.w500),
              ),
              if (question.images.isNotEmpty) ...[
                const SizedBox(height: 16),
                for (final img in question.images)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        img,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Container(
                          padding: const EdgeInsets.all(12),
                          color: scheme.surfaceContainerHighest,
                          child: Text('Image not found: $img'),
                        ),
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _AnswerButton(
                      label: 'True',
                      icon: Icons.check_circle_outline,
                      isSelected: selected == true,
                      onTap: () => onSelect(true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _AnswerButton(
                      label: 'False',
                      icon: Icons.cancel_outlined,
                      isSelected: selected == false,
                      onTap: () => onSelect(false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnswerButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _AnswerButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bool trueSelected = label == 'True' && isSelected;
    final bool falseSelected = label == 'False' && isSelected;
    final Color borderColor = trueSelected
        ? Colors.green
        : falseSelected
            ? Colors.red
            : scheme.outline;
    final Color bg = trueSelected
        ? Colors.green.shade50
        : falseSelected
            ? Colors.red.shade50
            : Colors.transparent;
    final Color fg = trueSelected
        ? Colors.green.shade700
        : falseSelected
            ? Colors.red.shade700
            : scheme.onSurface;

    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: fg),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: fg,
        backgroundColor: bg,
        side: BorderSide(color: borderColor, width: 2),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }
}
