import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class Attempt {
  final int testId;
  final int score;
  final int correct;
  final int wrong;
  final int unanswered;
  final bool passed;
  final DateTime date;
  final Map<int, bool> answers; // questionId -> user's answer (true/false)

  const Attempt({
    required this.testId,
    required this.score,
    required this.correct,
    required this.wrong,
    required this.unanswered,
    required this.passed,
    required this.date,
    required this.answers,
  });

  Map<String, dynamic> toJson() => {
        'testId': testId,
        'score': score,
        'correct': correct,
        'wrong': wrong,
        'unanswered': unanswered,
        'passed': passed,
        'date': date.toIso8601String(),
        'answers': answers.map((k, v) => MapEntry('$k', v)),
      };

  factory Attempt.fromJson(Map<String, dynamic> json) {
    final answers = <int, bool>{};
    final rawAnswers = json['answers'] as Map<String, dynamic>?;
    if (rawAnswers != null) {
      rawAnswers.forEach((k, v) => answers[int.parse(k)] = v as bool);
    }
    return Attempt(
      testId: json['testId'] as int,
      score: json['score'] as int,
      correct: json['correct'] as int,
      wrong: json['wrong'] as int,
      unanswered: json['unanswered'] as int,
      passed: json['passed'] as bool,
      date: DateTime.parse(json['date'] as String),
      answers: answers,
    );
  }
}

class ProgressStore {
  static const String _key = 'driving_test_progress';

  static Future<List<Attempt>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Attempt.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> add(Attempt attempt) async {
    final prefs = await SharedPreferences.getInstance();
    final all = await load();
    all.add(attempt);
    await prefs.setString(
        _key, jsonEncode(all.map((e) => e.toJson()).toList()));
  }

  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static int? bestScore(List<Attempt> attempts, int testId) {
    final scores =
        attempts.where((a) => a.testId == testId).map((a) => a.score).toList();
    if (scores.isEmpty) return null;
    return scores.reduce((a, b) => a > b ? a : b);
  }

  static int attemptCount(List<Attempt> attempts, int testId) =>
      attempts.where((a) => a.testId == testId).length;

  static Attempt? lastAttempt(List<Attempt> attempts, int testId) {
    final list = attempts.where((a) => a.testId == testId).toList();
    if (list.isEmpty) return null;
    return list.last;
  }

  static Set<int> completedTestIds(List<Attempt> attempts) =>
      attempts.map((a) => a.testId).toSet();
}
