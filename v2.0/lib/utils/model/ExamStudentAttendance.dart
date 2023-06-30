class ExamStudentAttendance {
  int? id;
  String? attendanceType;
  ExamStudentAttendance({this.id, this.attendanceType});

  factory ExamStudentAttendance.fromJson(Map<String, dynamic> json) {
    return ExamStudentAttendance(
      id: json["student_id"],
      attendanceType: json["attendance_type"],
    );
  }
}

class ExamStudentAttendanceList {
  List<ExamStudentAttendance> examStudentAttendance;

  ExamStudentAttendanceList(this.examStudentAttendance);
  factory ExamStudentAttendanceList.fromJson(List<dynamic> json) {
    List<ExamStudentAttendance> examStudentAttendanceList;
    examStudentAttendanceList =
        json.map((e) => ExamStudentAttendance.fromJson(e)).toList();
    return ExamStudentAttendanceList(examStudentAttendanceList);
  }
}
