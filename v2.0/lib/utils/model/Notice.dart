class Notice {
  String id;
  String noticeTitle;
  String noticeMessage;
  String noticeDate;
  String publishDate;
  String createdBy;
  String createdAt;
  Notice(
      {this.createdBy,
      this.id,
      this.noticeDate,
      this.noticeMessage,
      this.noticeTitle,
      this.publishDate,
      this.createdAt});

  factory Notice.fromJson(Map<String, dynamic> json) {
    return Notice(
        createdBy: json['created_by'].toString(),
        id: json['id'].toString(),
        noticeDate: json['notice_date'],
        noticeMessage: json['notice_message'],
        noticeTitle: json['notice_title'],
        publishDate: json['publish_on'],
        createdAt: json['created_at']);
  }
}

class NoticeList {
  List<Notice> notices;

  NoticeList(this.notices);

  factory NoticeList.fromJson(List<dynamic> json) {
    List<Notice> notices = [];

    notices = json.map((i) => Notice.fromJson(i)).toList();

    return NoticeList(notices);
  }
}
