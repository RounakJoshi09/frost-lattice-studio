class Classes {
  String className;
  dynamic classId;
  String sectionName;
  dynamic sectionId;

  Classes({this.className, this.classId, this.sectionName, this.sectionId});

  factory Classes.fromJson(Map<String, dynamic> json) {
    return Classes(
      className: json['class_name'],
      classId: json['class_id'],
      sectionName: json['section_name'],
      sectionId: json['section_id'],
    );
  }
}

class ClassList {
  List<Classes> classes = [];

  ClassList(this.classes);

  factory ClassList.fromJson(List<dynamic> json) {
    List<Classes> classList;

    classList = json.map((i) => Classes.fromJson(i)).toList();

    return ClassList(classList);
  }
}
