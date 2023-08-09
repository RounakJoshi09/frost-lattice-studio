class OnlineExamResultNew {
  final int id;
  final int status;
  final int studentDone;
  final int totalMarks;
  final int activeStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int studentId;
  final int onlineExamId;
  final int createdBy;
  final int updatedBy;
  final int schoolId;
  final int academicId;
  final int totalExamMarks;
  final String className;
  final String subjectName;
  final String examName;
  final DateTime examEndTime;
  final int minMarks;

  OnlineExamResultNew({
    required this.id,
    required this.status,
    required this.studentDone,
    required this.totalMarks,
    required this.activeStatus,
    required this.createdAt,
    required this.updatedAt,
    required this.studentId,
    required this.onlineExamId,
    required this.createdBy,
    required this.updatedBy,
    required this.schoolId,
    required this.academicId,
    required this.totalExamMarks,
    required this.className,
    required this.examEndTime,
    required this.examName,
    required this.subjectName,
    required this.minMarks,
  });

  factory OnlineExamResultNew.fromJson(Map<String, dynamic> json) {
    return OnlineExamResultNew(
      id: json['id'],
      status: json['status'],
      studentDone: json['student_done'],
      totalMarks: json['total_marks'],
      activeStatus: json['active_status'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      studentId: json['student_id'],
      onlineExamId: json['online_exam_id'],
      createdBy: json['created_by'],
      updatedBy: json['updated_by'],
      schoolId: json['school_id'],
      academicId: json['academic_id'],
      totalExamMarks: json['total_exam_marks'],
      className: json['class_name'],
      examEndTime: DateTime.parse(json['exam_end_time']),
      examName: json['exam_name'],
      subjectName: json['subject_name'],
      minMarks: json['min_marks']
    );
  }
}

class OnlineExamResultNewList{
  List<OnlineExamResultNew> results = [];

  OnlineExamResultNewList(this.results);

  factory OnlineExamResultNewList.fromJson(List<dynamic> json) {
    List<OnlineExamResultNew> resultList;

    resultList = json.map((i) => OnlineExamResultNew.fromJson(i)).toList();
    print(resultList);
    return OnlineExamResultNewList(resultList);
  }
}
