class TeacherSubject {
  String? subjectName;
  String? subjectCode;
  String? subjectType;
  int? subjectId;
  int? classId;
  int? sectionId;
  String? className;
  String? sectionName;

  TeacherSubject(
      {this.subjectName,
      this.subjectCode,
      this.subjectType,
      this.subjectId,
      this.classId,
      this.sectionId,
      this.className,
      this.sectionName});

  factory TeacherSubject.fromJson(Map<String, dynamic> json) {
    return TeacherSubject(
      subjectName: json['subject_name'],
      subjectCode: json['subject_code'],
      subjectType: json['subject_type'],
      subjectId: json['subject_id'],
      classId: json['class_id'],
      sectionId: json['section_id'],
      className: json['class_name'],
      sectionName: json['section_name'],
    );
  }
}

class TeacherSubjectList {
  List<TeacherSubject> subjects;

  TeacherSubjectList(this.subjects);

  factory TeacherSubjectList.fromJson(List<dynamic> json) {
    List<TeacherSubject> subjects = [];

    subjects = json.map((i) => TeacherSubject.fromJson(i)).toList();

    return TeacherSubjectList(subjects);
  }
}
