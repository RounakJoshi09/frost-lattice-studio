class QuestionMarking {
  final int id;
  final String type;
  final String userAnswer;
  final String? optionId;
  final String response;

  QuestionMarking({
    required this.id,
    required this.type,
    required this.userAnswer,
    this.optionId,
    required this.response,
  });

  factory QuestionMarking.fromJson(Map<String, dynamic> json) {
    return QuestionMarking(
      id: json['id'] as int,
      type: json['type'] as String,
      userAnswer: json['user_answer'] as String,
      optionId: json['option_id'] as String?,
      response: json['response'] as String,
    );
  }
}

class QuestionMarkingList {
  List<QuestionMarking> questionMarking;

  QuestionMarkingList(this.questionMarking);

  factory QuestionMarkingList.fromJson(List<dynamic> json) {
    List<QuestionMarking> questionMarkingList = [];

    questionMarkingList = json.map((i) => QuestionMarking.fromJson(i)).toList();

    return QuestionMarkingList(questionMarkingList);
  }
}
