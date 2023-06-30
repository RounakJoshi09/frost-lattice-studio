class ExamStudent {
  int? id;
  String? admissionNo;
  String? rollNo;
  String? attendanceType;
  String? fullName;
  String? studentPhoto;
  ExamStudent(
      {this.id,
      this.fullName,
      this.admissionNo,
      this.attendanceType,
      this.rollNo,
      this.studentPhoto});

  factory ExamStudent.fromJson(Map<String, dynamic> json) {
    return ExamStudent(
        id: json["id"],
        admissionNo: json["admission_no"],
        attendanceType: "P",
        rollNo: json["roll_no"],
        fullName: json['full_name'],
        studentPhoto: json['student_photo']);
  }
}

class ExamStudentList {
  List<ExamStudent> examStudents;

  ExamStudentList(this.examStudents);
  factory ExamStudentList.fromJson(List<dynamic> json) {
    List<ExamStudent> examStudentList;
    examStudentList = json.map((e) => ExamStudent.fromJson(e)).toList();
    return ExamStudentList(examStudentList);
  }
}
