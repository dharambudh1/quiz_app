/// Immutable multiple-choice question with an educational explanation note.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  }) : assert(correctIndex >= 0, 'correctIndex must be non-negative.');

  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  /// Validates bounds before comparing so restored or malformed indices
  /// never cause a [RangeError].
  bool isCorrectChoice(int selectedIndex) =>
      selectedIndex >= 0 &&
      selectedIndex < options.length &&
      selectedIndex == correctIndex;
}
