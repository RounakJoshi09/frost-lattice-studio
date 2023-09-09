class SubjectSection {
  String? sectionName;
  String? className;
  dynamic sectionId;
  dynamic classId;
  int? subjectId;
  String? subjectName;

  SubjectSection(
      {this.subjectName, this.subjectId, this.sectionName, this.classId, this.className, this.sectionId});

  factory SubjectSection.fromJson(Map<String, dynamic> json) {
    return SubjectSection(
        className: json['class_name'],
        classId: json['class_id'],
        sectionName: json['section_name'],
        sectionId: json['section_id'],
        subjectId: json['subject_id'],
        subjectName: json['subject_name']
        );
  }
}

class SubjectSectionList {
  List<SubjectSection> sections = [];

  SubjectSectionList(this.sections);

  factory SubjectSectionList.fromJson(List<dynamic> json) {
    List<SubjectSection> sectionList;

    sectionList = json.map((i) => SubjectSection.fromJson(i)).toList();
    // sectionList.forEach((element) {
    //   print("Section Name ${element.sectionName}");
    //   print("Section Id ${element.sectionId}");
    //   print("Class Id ${element.className}");
    //   print("Class Id ${element.classId}");
    // });

    return SubjectSectionList(sectionList);
  }
}
