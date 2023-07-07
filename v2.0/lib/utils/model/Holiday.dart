class Holiday {
  int id;
  String holidayTitle;
  String details;
  String fromDate;
  String toDate;
  String uploadImageFile;
  int activeStatus;
  String createdAt;
  String updatedAt;
  int createdBy;
  int updatedBy;
  int schoolId;
  int academicId;

  Holiday({
   required this.id,
   required this.holidayTitle,
   required this.details,
   required this.fromDate,
   required this.toDate,
   required this.uploadImageFile,
   required this.activeStatus,
   required  this.createdAt,
   required this.updatedAt,
   required this.createdBy,
   required this.updatedBy,
   required this.schoolId,
   required this.academicId,
  });

  factory Holiday.fromJson(Map<String, dynamic> json) {
    return Holiday(
      id: json['id'],
      holidayTitle: json['holiday_title'],
      details: json['details'],
      fromDate: json['from_date'],
      toDate: json['to_date'],
      uploadImageFile: json['upload_image_file'],
      activeStatus: json['active_status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      createdBy: json['created_by'],
      updatedBy: json['updated_by'],
      schoolId: json['school_id'],
      academicId: json['academic_id'],
    );
  }
}
class HolidayList{
  List<Holiday> holidayList;

  HolidayList(this.holidayList);

  factory HolidayList.fromJson(List<dynamic> json)
  {
    List<Holiday> holidayList = json.map((holiday) => Holiday.fromJson(holiday)).toList();

    return HolidayList(holidayList);
  }

}