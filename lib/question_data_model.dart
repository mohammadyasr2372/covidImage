class QuestionData {
  String questionText;
  List<String> options;
  String selectedAnswer;
  double certainty;

  QuestionData({
    required this.questionText,
    required this.options,
    this.selectedAnswer = '',
    this.certainty = 0.8,
  });
}