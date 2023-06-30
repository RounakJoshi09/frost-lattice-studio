class SubjectSection {
  String? sectionName;
  String? className;
  dynamic sectionId;
  dynamic classId;

  SubjectSection(
      {this.sectionName, this.classId, this.className, this.sectionId});

  factory SubjectSection.fromJson(Map<String, dynamic> json) {
    return SubjectSection(
        className: json['class_name'],
        classId: json['class_id'],
        sectionName: json['section_name'],
        sectionId: json['section_id']);
  }
}

class SubjectSectionList {
  List<SubjectSection> sections = [];

  SubjectSectionList(this.sections);

  factory SubjectSectionList.fromJson(List<dynamic> json) {
    List<SubjectSection> sectionList;

    sectionList = json.map((i) => SubjectSection.fromJson(i)).toList();
    sectionList.forEach((element) {
      print("Section Name ${element.sectionName}");
      print("Section Id ${element.sectionId}");
      print("Class Id ${element.className}");
      print("Class Id ${element.classId}");
    });

    return SubjectSectionList(sectionList);
  }
}
