class Question {
  const Question({
    required this.id,
    required this.subjectId,
    required this.topic,
    required this.difficulty,
    required this.type,
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String subjectId;
  final String topic;
  final String difficulty;
  final String type;
  final String text;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}
