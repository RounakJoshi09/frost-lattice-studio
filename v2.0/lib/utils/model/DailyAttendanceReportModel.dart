class DailyAttendanceReportModel {
  String? fullName;
  String? staffPhoto;
  dynamic staffId;
  dynamic user_id;
  String? attendenceDate;
  String? attendenceType;
  String? startTime;
  String? endTime;
  String? roleId;

  DailyAttendanceReportModel(
      {this.attendenceDate,
      this.attendenceType,
      this.endTime,
      this.fullName,
      this.staffId,
      this.staffPhoto,
      this.startTime,
      this.user_id,
      this.roleId});

  factory DailyAttendanceReportModel.fromJson(Map<String, dynamic> json) {
    return DailyAttendanceReportModel(
        attendenceDate: json['attendence_date'],
        attendenceType: json['attendence_type'],
        endTime: json['end_time'],
        fullName: json['full_name'],
        staffId: json['id'],
        staffPhoto: json['staff_photo'],
        startTime: json['start_time'],
        user_id: json['user_id'],
        roleId: json['role_id'].toString());
  }
}

class DailyAttendanceReportModelList {
  List<DailyAttendanceReportModel> dailyAttendanceReportList;

  DailyAttendanceReportModelList(this.dailyAttendanceReportList);

  factory DailyAttendanceReportModelList.fromJson(List<dynamic> json) {
    List<DailyAttendanceReportModel> dailyAttendanceReport = [];
    dailyAttendanceReport =
        json.map((i) => DailyAttendanceReportModel.fromJson(i)).toList();
    return DailyAttendanceReportModelList(dailyAttendanceReport);
  }
}
