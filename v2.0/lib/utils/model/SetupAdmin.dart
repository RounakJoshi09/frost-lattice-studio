class AdminSetup {
  dynamic id;
  dynamic type;
  String? name;
  String? description;
  dynamic school_id;
  AdminSetup({
    this.description,
    this.id,
    this.name,
    this.school_id,
    this.type,
  });

  factory AdminSetup.fromJson(Map<String, dynamic> json) {
    return AdminSetup(
      id: json['id'],
      type: json['type'],
      description: json['description'],
      name: json['name'],
      school_id: json['school_id'],
    );
  }
}

class AdminSetupList {
  List<AdminSetup> adminSetup;

  AdminSetupList(this.adminSetup);

  factory AdminSetupList.fromJson(List<dynamic> json) {
    List<AdminSetup> adminSetupList;

    adminSetupList = json.map((e) => AdminSetup.fromJson(e)).toList();

    return AdminSetupList(adminSetupList);
  }
}
