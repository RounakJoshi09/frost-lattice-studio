class StudentGrades {
  Map<String?, String> grades;
  StudentGrades(this.grades);

  factory StudentGrades.fromJson(dynamic json) {
    return StudentGrades(
        <String?, String>{json['student_id']: json['grade_id'].toString()});
  }
}

class StudentGradesList {
  Map<String, String?> gradesList;

  StudentGradesList(this.gradesList);
  factory StudentGradesList.fromJson(List<dynamic> json) {
    Map<String, String?> gradesLists = {};
    json.forEach((e) {
      if (gradesLists.containsKey(e['student_id'].toString())) {
        gradesLists[e['student_id'].toString()] =
            gradesLists[e['grade_id'].toString()];
      } else {
        gradesLists.addAll(<String, String>{
          e['student_id'].toString(): e['grade_id'].toString()
        });
      }
    });
    print("Marks Of Student");
    print(gradesLists);
    return StudentGradesList(gradesLists);
  }
}
