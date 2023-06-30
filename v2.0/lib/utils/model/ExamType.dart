class ExamType {
  int? exam_type_id;
  String? exam_title;
  String? exam_group;
  ExamType({this.exam_type_id, this.exam_title, this.exam_group});

  factory ExamType.fromJson(Map<String, dynamic> json) {
    return ExamType(
      exam_title: json['exam_title'],
      exam_type_id: json['exam_type_id'],
      exam_group: json['exam_group'],
    );
  }
}

class ExamTypeList {
  List<ExamType> examTypes = [];
  ExamTypeList(this.examTypes);

  factory ExamTypeList.fromJson(List<dynamic> json) {
    List<ExamType> examTypeList;
    examTypeList = json.map((i) => ExamType.fromJson(i)).toList();
    final uniqueExams = Set();
    examTypeList
        .retainWhere((element) => uniqueExams.add(element.exam_type_id));

    return ExamTypeList(examTypeList);
  }
}
