class ExamSubject {
  int? examTypeId;
  String? examTitle;
  int? subjectId;
  String? subjectName;
  String? fullName;
  String? subjectType;
  ExamSubject(
      {this.examTitle,
      this.fullName,
      this.examTypeId,
      this.subjectId,
      this.subjectName,
      this.subjectType});

  factory ExamSubject.fromJson(Map<String, dynamic> json) {
    return ExamSubject(
      examTitle: json['exam_title'],
      examTypeId: json['exam_type_id'],
      subjectId: json['subject_id'],
      subjectName: json['subject_name'],
      fullName: json['full_name'],
      subjectType: json['subject_type'],
    );
  }
}

class ExamSubjectList {
  List<ExamSubject>? examSubjects = [];
  ExamSubjectList({this.examSubjects});

  factory ExamSubjectList.fromJson(List<dynamic> json) {
    List<ExamSubject> examSubjectList = [];
    examSubjectList = json.map((e) => ExamSubject.fromJson(e)).toList();

    return ExamSubjectList(examSubjects: examSubjectList);
  }
}
