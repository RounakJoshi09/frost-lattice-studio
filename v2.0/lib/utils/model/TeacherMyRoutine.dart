class TeacherMyRoutine {
  final String? day;
  final String? startTime;
  final String? endTime;
  final String? subject;
  final String? room;
  final String? mClass;
  final String? mSection;
//  final String period;

  TeacherMyRoutine({
    this.day,
    this.startTime,
    this.endTime,
    this.subject,
    this.room,
    this.mClass,
    this.mSection,
  });

  factory TeacherMyRoutine.fromJson(Map<String, dynamic> json) {
    return TeacherMyRoutine(
      day: json['day'],
      startTime: json['start_time'],
      endTime: json['end_time'],
      subject: json['subject'],
      room: json['room'],
      mClass: json['class'],
      mSection: json['section'],
    );
  }
}

class TeacherMyRoutineList {
  final List<TeacherMyRoutine> schedules;

  TeacherMyRoutineList(this.schedules);

  factory TeacherMyRoutineList.fromJson(List<dynamic> parsedJson) {
    List<TeacherMyRoutine> routines = [];

    routines = parsedJson.map((i) => TeacherMyRoutine.fromJson(i)).toList();

    return TeacherMyRoutineList(routines);
  }
}
