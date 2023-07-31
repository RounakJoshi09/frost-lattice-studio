class Question {
  int id;
  String type;
  String question;
  int marks;
  String? trueFalse;
  String? suitableWords;
  String? numberOfOption;
  List<Option>? options;

  Question({
    required this.id,
    required this.type,
    required this.question,
    required this.marks,
    this.trueFalse,
    this.suitableWords,
    this.numberOfOption,
    this.options,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      type: json['type'],
      question: json['question'],
      marks: json['marks'],
      trueFalse: json['trueFalse'],
      suitableWords: json['suitable_words'],
      numberOfOption: json['number_of_option'],
      options: json['options'] != null ? List<Option>.from(json['options'].map((option) => Option.fromJson(option))) : null,
    );
  }
}
class QuestionList {
  List<Question> questions;

  QuestionList(this.questions);

  factory QuestionList.fromJson(List<dynamic> json) {
    List<Question> questionList = [];

    questionList = json.map((i) => Question.fromJson(i)).toList();

    return QuestionList(questionList);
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
