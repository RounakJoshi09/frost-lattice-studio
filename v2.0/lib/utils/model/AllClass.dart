class AllClasses {
  String? className;
  dynamic classId;

  AllClasses({
    this.className,
    this.classId,
  });

  factory AllClasses.fromJson(Map<String, dynamic> json) {
    return AllClasses(
      className: json['class_name'],
      classId: json['id'],
    );
  }
}

class AllClassesList {
  List<AllClasses> allClasses = [];

  AllClassesList(this.allClasses);

  factory AllClassesList.fromJson(List<dynamic> json) {
    List<AllClasses> allClassList;

    allClassList = json.map((i) => AllClasses.fromJson(i)).toList();

    return AllClassesList(allClassList);
  }
}
