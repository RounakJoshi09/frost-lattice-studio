class MasterWorkingDay {
  int? masterId;
  dynamic totalWorkingDays;
  int? classId;
  String? className;
  int? examGroupId;
  String? examGroupName;
  int? schoolId;
  MasterWorkingDay(
      {this.classId,
      this.className,
      this.examGroupId,
      this.examGroupName,
      this.masterId,
      this.schoolId,
      this.totalWorkingDays});

  factory MasterWorkingDay.fromJson(Map<String, dynamic> json) {
    return MasterWorkingDay(
        classId: json['class_id'],
        className: json['class_name'],
        examGroupId: json['exam_group_id'],
        examGroupName: json['exam_group_name'],
        masterId: json['master_id'],
        schoolId: json['school_id'],
        totalWorkingDays: json['total_working_days']);
  }
}

class MasterWorkingDayList {
  List<MasterWorkingDay> masterWorkingDays;
  MasterWorkingDayList(this.masterWorkingDays);
  factory MasterWorkingDayList.fromJson(List<dynamic> json) {
    List<MasterWorkingDay> masterWorkingDayList;
    masterWorkingDayList =
        json.map((e) => MasterWorkingDay.fromJson(e)).toList();
    return MasterWorkingDayList(masterWorkingDayList);
  }
}
