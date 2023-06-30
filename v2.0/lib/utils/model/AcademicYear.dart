import 'dart:convert';

AcademicYear acadFromJson(String str) =>
    AcademicYear.fromJson(json.decode(str));

class AcademicYear {
  bool? success;
  Data? data;
  dynamic message;
  AcademicYear({
    this.success,
    this.data,
    this.message,
  });

  factory AcademicYear.fromJson(Map<String, dynamic> json) => AcademicYear(
        success: json["success"],
        data: Data.fromJson(json),
        message: json["message"],
      );
}

class Data {
  List<AcademicYearElement>? acad;
  Data({this.acad});
  factory Data.fromJson(Map<String, dynamic> json) => Data(
      acad: List<AcademicYearElement>.from(
          json["data"].map((x) => AcademicYearElement.fromJson(x))));
}

class AcademicYearElement {
  dynamic id;
  dynamic year;
  dynamic title;
  dynamic startingDate;
  dynamic endingDate;
  dynamic copyWithAcademicYearElement;
  dynamic active_status;
  dynamic created_at;
  dynamic updated_at;
  dynamic updated_by;
  dynamic created_by;
  dynamic school_id;

  AcademicYearElement(
      {this.id,
      this.year,
      this.title,
      this.startingDate,
      this.active_status,
      this.copyWithAcademicYearElement,
      this.created_at,
      this.created_by,
      this.endingDate,
      this.school_id,
      this.updated_at,
      this.updated_by});

  factory AcademicYearElement.fromJson(Map<String, dynamic> json) =>
      AcademicYearElement(
        id: json["id"],
        year: json["year"],
        title: json['title'],
        startingDate: json['starting_date'],
        endingDate: json['ending_date'],
        copyWithAcademicYearElement: json['copy_with_academic_year'],
        active_status: json['active_status'],
        created_by: json['created_by'],
        created_at: json['created_at'],
        updated_at: json['updated_at'],
        updated_by: json['updated_by'],
        school_id: json['school_id'],
      );
  Map<String, dynamic> toJson() => {"id": id, "year": year, "title": title};
}

class AcademicYearList {
  List<AcademicYearElement> academicYear;
  AcademicYearList(this.academicYear);
  factory AcademicYearList.fromJson(List<dynamic> json) {
    List<AcademicYearElement> academicYearList = [];
    academicYearList =
        json.map((i) => AcademicYearElement.fromJson(i)).toList();
    return AcademicYearList(academicYearList);
  }
}
