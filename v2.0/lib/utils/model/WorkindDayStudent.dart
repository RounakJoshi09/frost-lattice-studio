class WorkingDayStudent {
  dynamic student_id;
  String? name;
  String? photo;
  String? sectionName;
  dynamic workingDays;
  String? class_name;
  String? admissionNo;
  String? rollNo;

  WorkingDayStudent(
      {this.name,
      this.photo,
      this.sectionName,
      this.student_id,
      this.workingDays,
      this.class_name,
      this.admissionNo,
      this.rollNo});

  factory WorkingDayStudent.fromJson(Map<String, dynamic> json) {
    return WorkingDayStudent(
        name: json['name'],
        student_id: json['student_id'],
        photo: json['photo'],
        sectionName: json['section_name'],
        workingDays: json['working_days'],
        class_name: json['class_name'],
        admissionNo: json['admission_no'],
        rollNo: json['roll_no']);
  }
}

class WorkingDayStudentList {
  List<WorkingDayStudent> workingDayStudents;
  WorkingDayStudentList(this.workingDayStudents);
  factory WorkingDayStudentList.fromJson(List<dynamic> json) {
    List<WorkingDayStudent> workingDayStudentList;
    workingDayStudentList =
        json.map((e) => WorkingDayStudent.fromJson(e)).toList();
    return WorkingDayStudentList(workingDayStudentList);
  }
}
