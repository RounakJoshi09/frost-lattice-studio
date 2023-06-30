class Notifications {
  String? message;
  String? date;
  String? url;
  dynamic id;
  int? isRead;

  Notifications({this.message, this.date, this.url, this.id, this.isRead});

  factory Notifications.fromJson(Map<String, dynamic> json) {
    return Notifications(
      message: json['message'],
      date: json['date'],
      url: json['url'],
      id: json['id'],
      isRead: 0,
    );
  }
}

class NotificationsList {
  List<Notifications> notifications;

  NotificationsList(this.notifications);

  factory NotificationsList.fromJson(List<dynamic> json) {
    List<Notifications> notices = [];

    notices = json.map((i) => Notifications.fromJson(i)).toList();

    return NotificationsList(notices);
  }
}
