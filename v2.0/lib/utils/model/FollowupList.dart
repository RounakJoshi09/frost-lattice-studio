class Followup {
  dynamic id;
  String? response;
  String? note;
  String? date;
  dynamic active_status;
  dynamic admission_query_id;
  dynamic created_by;
  dynamic school_id;
  String? created_by_name;
  Followup(
      {this.created_by,
      this.created_by_name,
      this.date,
      this.id,
      this.school_id,
      this.active_status,
      this.admission_query_id,
      this.note,
      this.response});

  factory Followup.fromJson(Map<String, dynamic> json) {
    return Followup(
        created_by: json['created_by'],
        created_by_name: json['created_by_name'],
        date: json['date'],
        admission_query_id: json['admission_query_id'],
        id: json['id'],
        note: json['note'],
        response: json['response'],
        school_id: json['school_id'],
        active_status: json['active_status']);
  }
}

class FollowupList {
  List<Followup> followup;

  FollowupList(this.followup);

  factory FollowupList.fromJson(List<dynamic> json) {
    List<Followup> followupList;

    followupList = json.map((e) => Followup.fromJson(e)).toList();

    return FollowupList(followupList);
  }
}
