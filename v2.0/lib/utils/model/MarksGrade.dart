class MarksGrade {
  dynamic id;
  String? gradeName;
  String? gpa;
  dynamic from;
  dynamic up;
  dynamic percentFrom;
  dynamic percentUpto;
  String? description;

  MarksGrade(
      {this.description,
      this.from,
      this.gpa,
      this.gradeName,
      this.id,
      this.percentFrom,
      this.percentUpto,
      this.up});

  factory MarksGrade.fromJson(Map<String, dynamic> json) {
    return MarksGrade(
        description: json['description'],
        from: json['from'],
        gpa: json['gpa'],
        gradeName: json['grade_name'],
        id: json['id'],
        percentFrom: json['percent_from'],
        percentUpto: json['percent_upto'],
        up: json['up']);
  }
}

class MarksGradeList {
  List<MarksGrade> marksGrades;
  MarksGradeList(this.marksGrades);
  factory MarksGradeList.fromJson(List<dynamic> json) {
    List<MarksGrade> marksGradeList;
    marksGradeList = json.map((e) => MarksGrade.fromJson(e)).toList();
    return MarksGradeList(marksGradeList);
  }
}
