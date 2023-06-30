class ViewNotice {
  String? id;
  String? noticeTitle;
  String? noticeMessage;
  String? noticeDate;
  String? publishDate;
  String? createdBy;
  String? createdAt;
  String? fullName;
  ViewNotice(
      {this.createdBy,
      this.id,
      this.noticeDate,
      this.noticeMessage,
      this.noticeTitle,
      this.publishDate,
      this.createdAt,
      this.fullName});

  factory ViewNotice.fromJson(Map<String, dynamic> json) {
    return ViewNotice(
        createdBy: json['created_by'].toString(),
        id: json['id'].toString(),
        noticeDate: json['notice_date'],
        noticeMessage: json['notice_message'],
        noticeTitle: json['notice_title'],
        publishDate: json['publish_on'],
        createdAt: json['created_at'],
        fullName: json['full_name']);
  }
}

class ViewNoticeList {
  List<ViewNotice> notices;

  ViewNoticeList(this.notices);

  factory ViewNoticeList.fromJson(List<dynamic> json) {
    List<ViewNotice> notices = [];

    notices = json.map((i) => ViewNotice.fromJson(i)).toList();

    return ViewNoticeList(notices);
  }
}
