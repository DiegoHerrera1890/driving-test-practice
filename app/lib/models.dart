import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

class Question {
  final int id;
  final String text;
  final bool answer;
  final List<String> images;
  final String? explanationImage;

  const Question({
    required this.id,
    required this.text,
    required this.answer,
    required this.images,
    this.explanationImage,
  });

  factory Question.fromJson(Map<String, dynamic> json) => Question(
        id: json['id'] as int,
        text: json['text'] as String,
        answer: json['answer'] as bool,
        images: (json['images'] as List<dynamic>?)?.cast<String>() ?? const [],
        explanationImage: json['explanationImage'] as String?,
      );
}

class Test {
  final int id;
  final String name;
  final List<Question> questions;

  const Test({required this.id, required this.name, required this.questions});

  factory Test.fromJson(Map<String, dynamic> json) => Test(
        id: json['id'] as int,
        name: json['name'] as String,
        questions: (json['questions'] as List<dynamic>)
            .map((e) => Question.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

Future<List<Test>> loadTests() async {
  final raw = await rootBundle.loadString('assets/test_data.json');
  final decoded = jsonDecode(raw) as Map<String, dynamic>;
  final tests = decoded.values
      .map((e) => Test.fromJson(e as Map<String, dynamic>))
      .toList();
  tests.sort((a, b) => a.id.compareTo(b.id));
  return tests;
}
