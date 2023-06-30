class StudentMarks {
  Map<String?, Map<String?, dynamic>> marks;
  StudentMarks(this.marks);

  factory StudentMarks.fromJson(dynamic json) {
    return StudentMarks(<String?, Map<String?, dynamic>>{
      json['student_id']: <String?, dynamic>{
        json['exam_setup_id']: json['total_marks']
      }
    });
  }
}

class StudentMarksList {
  Map<String, Map<String, dynamic>> marksList;

  StudentMarksList(this.marksList);
  factory StudentMarksList.fromJson(List<dynamic> json) {
    Map<String, Map<String, dynamic>> marksLists = {};
    json.forEach((e) {
      if (marksLists.containsKey(e['student_id'].toString())) {
        marksLists[e['student_id'].toString()]!.addAll(
            <String, dynamic>{e['exam_setup_id'].toString(): e['total_marks']});
      } else {
        marksLists.addAll(<String, Map<String, dynamic>>{
          e['student_id'].toString(): <String, dynamic>{
            e['exam_setup_id'].toString(): e['total_marks']
          }
        });
      }
    });
    print("Marks Of Student");
    print(marksLists);
    return StudentMarksList(marksLists);
  }
}
