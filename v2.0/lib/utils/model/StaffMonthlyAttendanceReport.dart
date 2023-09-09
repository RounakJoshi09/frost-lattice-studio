class StaffMonthlyAttendanceReport {
  String? type;
  String? date;
  String? startTime;
  String? endTime;

  StaffMonthlyAttendanceReport({this.type, this.date,this.endTime,this.startTime});

  factory StaffMonthlyAttendanceReport.fromJson(Map<String, dynamic> json) {
    return StaffMonthlyAttendanceReport(
      type: json['attendence_type'],
      date: json['attendence_date'],
      endTime: json['end_time'],
      startTime: json['start_time']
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
