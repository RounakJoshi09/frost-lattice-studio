class SubjectClasses {
  String? name;
  dynamic id;

  SubjectClasses({this.name, this.id});

  factory SubjectClasses.fromJson(Map<String, dynamic> json) {
    return SubjectClasses(name: json['class_name'], id: json['class_id']);
  }
}

class SubjectClassList {
  List<SubjectClasses> classes = [];

  SubjectClassList(this.classes);

  factory SubjectClassList.fromJson(List<dynamic> json) {
    List<SubjectClasses> classList;

    classList = json.map((i) => SubjectClasses.fromJson(i)).toList();
    final ids = Set();
    // print("CLASS LIST");
    classList.retainWhere((x) => ids.add(x.name));
    // classList.forEach((classobj) {
    //   print(classobj.name);
    //   print(classobj.id);
    // });

    return SubjectClassList(classList);
  }
}
