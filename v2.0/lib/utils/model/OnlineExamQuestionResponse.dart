class QuestionResponse {
  int id;
  String type;
  String question;
  int marks;
  String correctAns;
  String response;
  List<Option>? options;

  QuestionResponse({
    required this.id,
    required this.type,
    required this.question,
    required this.marks,
    required this.correctAns,
    required this.response,
    this.options
  });

  factory QuestionResponse.fromJson(Map<String, dynamic> json) {
    return QuestionResponse(
      id: json['id'],
      type: json['type'],
      question: json['question'],
      marks: json['marks'],
      correctAns: json['correct_ans'],
      response: json['response'],
      options: json['options'] != null ? List<Option>.from(json['options'].map((option) => Option.fromJson(option))) : null,
    );
  }
}
class QuestionResponseList {
  List<QuestionResponse> questionResponses;

  QuestionResponseList(this.questionResponses);

  factory QuestionResponseList.fromJson(List<dynamic> json) {
    List<QuestionResponse> questionResponseList = [];

    questionResponseList = json.map((i) => QuestionResponse.fromJson(i)).toList();

    return QuestionResponseList(questionResponseList);
  }
}
class Option {
  int id;
  String title;
  int status;

  Option({
    required this.id,
    required this.title,
    required this.status,
  });

  factory Option.fromJson(Map<String, dynamic> json) {
    return Option(
      id: json['id'],
      title: json['title'],
      status: json['status'],
    );
  }
}
