class ClassRoutine {
  final String? day;
  final String? subject;
  final String? teacher;
  final String? startTime;
  final String? endTime;
  final String? room;
  final String? period;
  final String? isBreak;

  ClassRoutine(
      {this.day,
      this.teacher,
      this.startTime,
      this.endTime,
      this.subject,
      this.room,
      this.period,
      this.isBreak});

  factory ClassRoutine.fromJson(Map<String, dynamic> json) {
    return ClassRoutine(
        day: json["day"],
        startTime: json['start_time'],
        endTime: json['end_time'],
        subject: json['subject'],
        room: json['room'],
        teacher: json["teacher"],
        period: json['period'],
        isBreak: json["break"]);
  }
}
