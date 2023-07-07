class EventDay{
 final int id;
  final String eventTitle;
  final String forWhom;
  final String eventLocation;
  final String eventDes;
  final String fromDate;
  final String toDate;
  final String uploadImageFile;
  final int activeStatus;
  final String createdAt;
  final String updatedAt;
  final int createdBy;
  final int updatedBy;
  final int schoolId;
  final int academicId;

  EventDay({
    required this.id,
    required this.eventTitle,
    required this.forWhom,
    required this.eventLocation,
    required this.eventDes,
    required this.fromDate,
    required this.toDate,
    required this.uploadImageFile,
    required this.activeStatus,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    required this.updatedBy,
    required this.schoolId,
    required this.academicId,
  });

  factory EventDay.fromJson(Map<String, dynamic> json) {
    return EventDay(
      id: json['id'],
      eventTitle: json['event_title'],
      forWhom: json['for_whom'],
      eventLocation: json['event_location'],
      eventDes: json['event_des'],
      fromDate: json['from_date'],
      toDate: json['to_date'],
      uploadImageFile: json['uplad_image_file'],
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
class EventDayList{

  List<EventDay> eventList;

  EventDayList(this.eventList);

  factory EventDayList.fromJson(List<dynamic> json)
  {
    List<EventDay> eventList = json.map((event) => EventDay.fromJson(event) ).toList();

    return EventDayList(eventList);
   }


}