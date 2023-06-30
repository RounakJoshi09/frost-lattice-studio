class Attendance {
  dynamic sId;
  String? photo;
  String? name;
  dynamic roll;
  String? className;
  String? sectionName;
  String? attendanceType;

  Attendance(
      {this.sId,
      this.photo,
      this.name,
      this.roll,
      this.className,
      this.sectionName,
      this.attendanceType});

  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      sId: json['student_id'],
      photo: json['student_photo'],
      name: json['full_name'],
      roll: json['roll_no'],
      className: json['class_name'],
      sectionName: json['section_name'],
      attendanceType: json['attendance'],
    );
  }
}

class AttendanceList {
  List<Attendance> attendances;

  AttendanceList(this.attendances);

  factory AttendanceList.fromJson(List<dynamic> json) {
    List<Attendance> attendanceList = [];

    attendanceList = json.map((i) => Attendance.fromJson(i)).toList();

    return AttendanceList(attendanceList);
  }
}
