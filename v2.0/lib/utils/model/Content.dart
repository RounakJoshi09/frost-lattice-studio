class Content {
  dynamic id;
  String? title;
  String? type;
  String? availableForAdmin;
  String? availableForAllClasses;
  String? uploadDate;
  String? description;
  String? uploadFile;
  String? createdBy;
  String? updated_by;
  String? sourceUrl;
  String? schoolId;
  String? academicId;
  String? subjectName;
  String? subjectId;
  String? createdAt;
  String? contentType;

  Content(
      {this.id,
      this.title,
      this.type,
      this.availableForAdmin,
      this.availableForAllClasses,
      this.uploadDate,
      this.description,
      this.uploadFile,
      this.updated_by,
      this.createdBy,
      this.schoolId,
      this.subjectId,
      this.subjectName,
      this.sourceUrl,
      this.createdAt,
      this.academicId,
      this.contentType});

  factory Content.fromJson(Map<String, dynamic> json) => Content(
        id: json["id"].toString(),
        title: json["title"],
        type: json["type"],
        // availableForAdmin: json["available_for_admin"].toString(),
        availableForAllClasses: json["available_for"].toString(),
        uploadDate: json["upload_date"],
        description: json["description"],
        uploadFile: json["upload_file"],
        //   updated_by: json["updated_by"].toString(),
        createdBy: json["created_by"].toString(),
        sourceUrl: json["source_url"],
        subjectId: json['subject_id'].toString(),
        subjectName: json['subject_name']!=null ? json['subject_name'].toString() : 'N/A',
        createdAt:json['created_at'].toString(),
        contentType: json['content_type'].toString(),
        //     schoolId: json["school_id"].toString(),
        //     academicId: json["academic_id"].toString(),
      );
}

class ContentList {
  List<Content> contentLists;

  ContentList(this.contentLists);

  factory ContentList.fromJson(List<dynamic> json) {
    List<Content> contentList = [];

    contentList = json.map((i) => Content.fromJson(i)).toList();

    return ContentList(contentList);
  }
}
