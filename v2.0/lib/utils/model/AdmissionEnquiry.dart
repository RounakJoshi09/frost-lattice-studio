class AdmissionEnquiry {
  dynamic id;
  String? name;
  String? phone;
  String? email;
  String? address;
  String? description;
  String? date;
  String? follow_up_date;
  String? next_follow_up_date;
  String? assigned;
  String? reference;
  String? source;
  dynamic no_of_child;
  dynamic created_by;
  dynamic school_id;
  String? created_by_name;
  String? class_name;
  dynamic active_status;

  AdmissionEnquiry(
      {this.address,
      this.assigned,
      this.class_name,
      this.created_by,
      this.created_by_name,
      this.date,
      this.description,
      this.email,
      this.follow_up_date,
      this.id,
      this.name,
      this.next_follow_up_date,
      this.no_of_child,
      this.phone,
      this.reference,
      this.school_id,
      this.source,
      this.active_status});

  factory AdmissionEnquiry.fromJson(Map<String, dynamic> json) {
    return AdmissionEnquiry(
        address: json['address'],
        assigned: json['assigned'],
        class_name: json['class_name'],
        created_by: json['created_by'],
        created_by_name: json['created_by_name'],
        date: json['date'],
        description: json['description'],
        email: json['email'],
        follow_up_date: json['follow_up_date'],
        id: json['id'],
        name: json['name'],
        next_follow_up_date: json['next_follow_up_date'],
        no_of_child: json['no_of_child'],
        phone: json['phone'],
        reference: json['reference'],
        school_id: json['school_id'],
        source: json['source'],
        active_status: json['active_status']);
  }
}

class AdmissionEnquiryList {
  List<AdmissionEnquiry> admissionEnquiry;

  AdmissionEnquiryList(this.admissionEnquiry);

  factory AdmissionEnquiryList.fromJson(List<dynamic> json) {
    List<AdmissionEnquiry> admissionEnquiryList;

    admissionEnquiryList =
        json.map((e) => AdmissionEnquiry.fromJson(e)).toList();

    return AdmissionEnquiryList(admissionEnquiryList);
  }
}
