class AttendanceReport {
  int? classId;
  String? className;
  String? section;
  int? present;
  int? absent;
  int? late;
  String? attendanceType;
  int? total;
  String? percent;

  AttendanceReport(
      {this.section,
      this.classId,
      this.className,
      this.present,
      this.absent,
      this.late,
      this.total,
      this.attendanceType,
      this.percent});

  AttendanceReport.fromJson(Map<String, dynamic> json) {
    section = json['section'];
    classId = json['class_id'];
    className = json['class'];
    present = json['prsent'];
    absent = json['absent'];
    late = json['late'];
    total = json['total'];
    percent = json['percent'].toString();
    attendanceType = json['attendance'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['class'] = this.className;
    data['class_id'] = this.classId;
    data['section'] = this.section;
    data['prsent'] = this.present;
    data['absent'] = this.absent;
    data['late'] = this.late;
    data['total'] = this.total;
    data['percent'] = this.percent;
    data['attendance'] = this.attendanceType;

    return data;
  }
}

class ReportsList {
  List<AttendanceReport> reports;

  ReportsList(this.reports);

  factory ReportsList.fromJson(List<dynamic> json) {
    List<AttendanceReport> reportsList = [];

    reportsList = json.map((i) => AttendanceReport.fromJson(i)).toList();

    return ReportsList(reportsList);
  }
}
