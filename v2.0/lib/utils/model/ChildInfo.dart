class ChildInfo {
  dynamic id;
  String? admissionNumber;
  String? fatherName;
  String? motherName;
  String? rollNo;
  String? caste;
  String? photo;
  String? full_name;
  String? first_name;
  String? last_name;
  String? className;
  String? sectionName;
  dynamic schoolId;
  String? gaurdianMobile;
  String? studentMobile;
  String? gaurdianEmail;
  String? studentEmail;
  String? gaurdianName;

  ChildInfo(
      {this.id,
      this.photo,
      this.full_name,
      this.first_name,
      this.gaurdianName,
      this.gaurdianEmail,
      this.gaurdianMobile,
      this.className,
      this.sectionName,
      this.last_name,
      this.schoolId,
      this.studentEmail,
      this.studentMobile,
      this.admissionNumber,
      this.caste,
      this.fatherName,
      this.motherName,
      this.rollNo});

  factory ChildInfo.fromJson(Map<String, dynamic> json) {
    return ChildInfo(
        id: json['id'],
        full_name: json['full_name'],
        first_name: json['first_name'],
        last_name: json['last_name'],
        studentEmail: json['email'],
        studentMobile: json['mobile'],
        gaurdianEmail: json['guardians_email'],
        gaurdianMobile: json['guardians_mobile'],
        gaurdianName: json['guardians_name'],
        schoolId: json['school_id'],
        photo: json['student_photo'],
        className: json['class_name'],
        sectionName: json['section_name'],
        admissionNumber: json['admission_no'],
        caste: json['caste'],
        fatherName: json['fathers_name'],
        motherName: json['mothers_name'],
        rollNo: json['roll_no']);
  }
}

class ChildInfoList {
  List<ChildInfo> childs;

  ChildInfoList(this.childs);

  factory ChildInfoList.fromJson(dynamic json) {
    List<ChildInfo> childlist = [];
    ChildInfo child = new ChildInfo();
    child.id = json['id'];
    child.full_name = json['full_name'];
    child.first_name = json['first_name'];
    child.last_name = json['last_name'];
    child.studentEmail = json['email'];
    child.studentMobile = json['mobile'];
    child.gaurdianEmail = json['guardians_email'];
    child.gaurdianMobile = json['guardians_mobile'];
    child.gaurdianName = json['guardians_name'];
    child.schoolId = json['school_id'];
    child.photo = json['student_photo'];
    child.className = json['class_name'];
    child.sectionName = json['section_name'];
    child.admissionNumber = json['admission_no'];
    child.caste = json['caste'];
    child.fatherName = json['fathers_name'];
    child.motherName = json['mothers_name'];
    child.rollNo = json['roll_no'];
    childlist.add(child);
    print("Children --------->  $child");
    return ChildInfoList(childlist);
  }
}
