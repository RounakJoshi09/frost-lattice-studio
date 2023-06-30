class StaffMonthlyAttendanceReport {
  String? type;
  String? date;

  StaffMonthlyAttendanceReport({this.type, this.date});

  factory StaffMonthlyAttendanceReport.fromJson(Map<String, dynamic> json) {
    return StaffMonthlyAttendanceReport(
      type: json['attendence_type'],
      date: json['attendence_date'],
    );
  }
}

class StaffMonthlyAttendanceReportList {
  List<StaffMonthlyAttendanceReport> attendances;

  StaffMonthlyAttendanceReportList(this.attendances);

  factory StaffMonthlyAttendanceReportList.fromJson(List<dynamic> json) {
    List<StaffMonthlyAttendanceReport> studentAttendanceList = [];

    studentAttendanceList =
        json.map((i) => StaffMonthlyAttendanceReport.fromJson(i)).toList();

    return StaffMonthlyAttendanceReportList(studentAttendanceList);
  }
}
