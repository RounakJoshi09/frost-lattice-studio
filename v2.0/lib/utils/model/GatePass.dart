class GatePass {
  dynamic id;
  String? date_time;
  String? student_id;
  String? guardian_name;
  String? guardian_contact_no;
  String? guardian_relation;
  String? leave_type;
  String? leave_reason;
  String? guardian_photo;
  String? gp_name;
  String? gp_type;
  dynamic school_id;
  String? student_name;
  String? class_name;
  String? section_name;
  GatePass(
      {this.date_time,
      this.gp_name,
      this.gp_type,
      this.guardian_contact_no,
      this.guardian_name,
      this.guardian_photo,
      this.guardian_relation,
      this.id,
      this.leave_reason,
      this.leave_type,
      this.school_id,
      this.student_id,this.student_name,this.class_name,this.section_name});

  factory GatePass.fromJson(Map<String, dynamic> json) {
    return GatePass(
        date_time: json['date_time'],
        gp_name: json['gp_name'],
        gp_type: json['gp_type'],
        guardian_contact_no: json['guardian_contact_no'],
        guardian_name: json['guardian_name'],
        guardian_photo: json['guardian_photo'],
        guardian_relation: json['guardian_relation'],
        id: json['id'],
        leave_reason: json['leave_reason'],
        leave_type: json['leave_type'],
        school_id: json['school_id'],
        student_id: json['student_id'],
        class_name: json['class_name'],
        section_name: json['section_name'],
        student_name: json['student_name']);
  }
}

class GatePassList {
  List<GatePass> gatePass;

  GatePassList(this.gatePass);

  factory GatePassList.fromJson(List<dynamic> json) {
    List<GatePass> gatePassList;

    gatePassList = json.map((e) => GatePass.fromJson(e)).toList();

    return GatePassList(gatePassList);
  }
}
