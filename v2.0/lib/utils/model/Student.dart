class Student {
  dynamic id;
  dynamic uid;
  String? photo;
  String? name;
  String? roll;
  String? className;
  String? sectionName;
  dynamic schoolId;

  Student(
      {this.id,
      this.photo,
      this.name,
      this.roll,
      this.className,
      this.sectionName,
      this.uid,
      this.schoolId});

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
        id: json['id'],
        photo: json['student_photo'],
        name: json['full_name'],
        roll: json['roll_no'],
        className: json['class_name'],
        sectionName: json['section_name'],
        uid: json['user_id'],
        schoolId: json['school_id']);
  }
}

class StudentList {
  List<Student> students;

  StudentList(this.students);

  factory StudentList.fromJson(List<dynamic> json) {
    List<Student> studentlist = [];

    studentlist = json.map((i) => Student.fromJson(i)).toList();

    return StudentList(studentlist);
  }
  factory StudentList.fromJson2(dynamic json) {
    List<Student> studentlist = [];
    Student student = new Student();
    student.id = json['id'];
    student.className = json['class_name'];
    student.name = json['full_name'];
    student.photo = json['student_photo'];
    student.roll = json['roll_no'];
    student.sectionName = json['section_name'];
    student.uid = json['user_id'];
    student.schoolId = json['school_id'];
    studentlist.add(student);

    return StudentList(studentlist);
  }
}
