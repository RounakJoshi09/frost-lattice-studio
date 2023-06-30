class StudentRemarks {
  Map<String, Map<String, String?>> remarks;

  StudentRemarks(this.remarks);
  factory StudentRemarks.fromJson(List<dynamic> json) {
    Map<String, Map<String, String?>> remarksList = {};

    json.forEach((e) {
      if (remarksList.containsKey(e['student_id'].toString())) {
        remarksList[e['student_id'].toString()]!.addAll(<String, String?>{
          e['exam_setup_id'].toString(): e['teacher_remarks']
        });
      } else {
        remarksList.addAll(<String, Map<String, String?>>{
          e['student_id'].toString(): <String, String?>{
            e['subject_id'].toString(): e['teacher_remarks']
          }
        });
      }
    });

    return StudentRemarks(remarksList);
  }
}
