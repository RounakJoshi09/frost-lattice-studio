class ActiveOnlineExam {
  int id;
  String title;
  DateTime date;
  DateTime startTime;
  DateTime endTime;
  DateTime endDateTime;
  int percentage;
  String instruction;
  int status;
  int isTaken;
  int isClosed;
  int isWaiting;
  int isRunning;
  int autoMark;
  int activeStatus;
  DateTime createdAt;
  DateTime updatedAt;
  int classId;
  int? sectionId;
  int subjectId;
  int createdBy;
  int updatedBy;
  int schoolId;
  int academicId;
  int questionGroupId;
  String subjectName;
  String totalMarks;

  ActiveOnlineExam({
    required this.id,
    required this.title,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.endDateTime,
    required this.percentage,
    required this.instruction,
    required this.status,
    required this.isTaken,
    required this.isClosed,
    required this.isWaiting,
    required this.isRunning,
    required this.autoMark,
    required this.activeStatus,
    required this.createdAt,
    required this.updatedAt,
    required this.classId,
    this.sectionId,
    required this.subjectId,
    required this.createdBy,
    required this.updatedBy,
    required this.schoolId,
    required this.academicId,
    required this.questionGroupId,
    required this.subjectName,
    required this.totalMarks,
  });

  factory ActiveOnlineExam.fromJson(Map<String, dynamic> json) {
    return ActiveOnlineExam(
      id: json['id'],
      title: json['title'],
      date: DateTime.parse(json['date']),
      startTime: DateTime.parse(json['date'] + ' ' + json['start_time']),
      endTime: DateTime.parse(json['date'] + ' ' + json['end_time']),
      endDateTime: DateTime.parse(json['end_date_time']),
      percentage: json['percentage'],
      instruction: json['instruction'],
      status: json['status'],
      isTaken: json['is_taken'],
      isClosed: json['is_closed'],
      isWaiting: json['is_waiting'],
      isRunning: json['is_running'],
      autoMark: json['auto_mark'],
      activeStatus: json['active_status'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      classId: json['class_id'],
      sectionId: json['section_id'],
      subjectId: json['subject_id'],
      createdBy: json['created_by'],
      updatedBy: json['updated_by'],
      schoolId: json['school_id'],
      academicId: json['academic_id'],
      questionGroupId: json['question_group_id'],
      subjectName: json['subject_name'],
      totalMarks: json['total_marks'].toString(),
    );
  }
}

class ActiveExamList {
  List<ActiveOnlineExam> activeExams;

  ActiveExamList(this.activeExams);

  factory ActiveExamList.fromJson(List<dynamic> jsonArr) {
    List<ActiveOnlineExam> examlist = [];

    examlist = jsonArr.map((i) => ActiveOnlineExam.fromJson(i)).toList();

    return ActiveExamList(examlist);
  }
}
