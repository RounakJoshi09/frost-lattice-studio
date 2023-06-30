class Visitor {
  dynamic id;
  String? name;
  String? phone;
  String? visitor_id;
  dynamic no_of_persons;
  String? purpose;
  String? date;
  String? inTime;
  String? outTime;
  String? fileName;

  Visitor(
      {this.id,
      this.name,
      this.phone,
      this.date,
      this.fileName,
      this.inTime,
      this.no_of_persons,
      this.outTime,
      this.purpose,
      this.visitor_id});

  factory Visitor.fromJson(Map<String, dynamic> json) {
    return Visitor(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      visitor_id: json['visitor_id'] ?? '',
      purpose: json['purpose'] ?? '',
      no_of_persons: json['no_of_person'] ?? 0,
      date: json['date'] ?? '',
      inTime: json['in_time'] ?? '',
      outTime: json['out_time'] ?? '',
      fileName: json['file'] ?? '',
    );
  }
}

class VisitorList {
  List<Visitor> visitorList;

  VisitorList(this.visitorList);

  factory VisitorList.fromJson(List<dynamic> json) {
    List<Visitor> visitorList = [];

    visitorList = json.map((i) => Visitor.fromJson(i)).toList();

    return VisitorList(visitorList);
  }
}
