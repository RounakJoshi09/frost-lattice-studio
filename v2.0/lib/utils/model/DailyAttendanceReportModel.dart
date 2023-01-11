class DailyAttendanceReportModel {
  String fullName;
  String staffPhoto;
  dynamic staffId;
  dynamic user_id;
  String attendenceDate;
  String attendenceType;
  String startTime;
  String endTime;

  DailyAttendanceReportModel(
      {this.attendenceDate,
      this.attendenceType,
      this.endTime,
      this.fullName,
      this.staffId,
      this.staffPhoto,
      this.startTime,
      this.user_id});

  factory DailyAttendanceReportModel.fromJson(Map<String, dynamic> json) {
    return DailyAttendanceReportModel(
        attendenceDate: json['attendence_date'],
        attendenceType: json['attendence_type'],
        endTime: json['end_time'],
        fullName: json['full_name'],
        staffId: json['id'],
        staffPhoto: json['staff_photo'],
        startTime: json['start_time'],
        user_id: json['user_id']);
  }
}

class DailyAttendanceReportModelList {
  List<DailyAttendanceReportModel> dailyAttendanceReportList;

  DailyAttendanceReportModelList(this.dailyAttendanceReportList);

  factory DailyAttendanceReportModelList.fromJson(List<dynamic> json) {
    List<DailyAttendanceReportModel> dailyAttendanceReport = [];
    print('Here');
    dailyAttendanceReport =
        json.map((i) => DailyAttendanceReportModel.fromJson(i)).toList();
    print('Here');
    return DailyAttendanceReportModelList(dailyAttendanceReport);
  }
}
