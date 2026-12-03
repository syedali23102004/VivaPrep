import '../models/question.dart';

enum FlashcardStatus { known, stillLearning }

class FlashcardProgress {
  const FlashcardProgress._();

  static String preferenceKey({
    required String userId,
    required String subjectId,
    required String questionId,
  }) =>
      'flashcard_${Uri.encodeComponent(userId)}_'
      '${Uri.encodeComponent(subjectId)}_${Uri.encodeComponent(questionId)}';

  static List<Question> orderQuestions(
    List<Question> questions,
    Map<String, FlashcardStatus> statuses,
  ) {
    final indexed = questions.indexed.toList();
    indexed.sort((first, second) {
      final priority = _priority(
        statuses[first.$2.id],
      ).compareTo(_priority(statuses[second.$2.id]));
      return priority == 0 ? first.$1.compareTo(second.$1) : priority;
    });
    return List<Question>.unmodifiable(indexed.map((entry) => entry.$2));
  }

  static int _priority(FlashcardStatus? status) => switch (status) {
    FlashcardStatus.stillLearning => 0,
    null => 1,
    FlashcardStatus.known => 2,
  };
}
