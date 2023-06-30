class AllClassAttendance {
  String? className;
  dynamic Id;

  AllClassAttendance({
    this.className,
    this.Id,
  });

  factory AllClassAttendance.fromJson(Map<String, dynamic> json) {
    return AllClassAttendance(
      className: json['class_name'],
      Id: json['id'],
    );
  }
}

class AtClassList {
  List<AllClassAttendance> classat = [];

  AtClassList(this.classat);

  factory AtClassList.fromJson(List<dynamic> json) {
    List<AllClassAttendance> classList;

    classList = (json).map((i) => AllClassAttendance.fromJson(i)).toList();

    return AtClassList(classList);
  }
}
