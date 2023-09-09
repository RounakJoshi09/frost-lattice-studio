class StaffProfileInfo {
  dynamic id;
  dynamic userId;
  String? photo;
  String? name;
  dynamic roleId;
  String? title;

  StaffProfileInfo({
    this.id,
    this.photo,
    this.name,
    this.userId,
    this.roleId,
    this.title,
  });

  factory StaffProfileInfo.fromJson(Map<String, dynamic> json) {
    return StaffProfileInfo(
      id: json['id'],
      photo: json['staff_photo'],
      name: json['full_name'],
      userId: json['user_id'],
      roleId: json['role_id'],
      title: json['title'],
    );
  }
}

class StaffProfileList {
  List<StaffProfileInfo> staffList;

  StaffProfileList(this.staffList);

  factory StaffProfileList.fromJson(List<dynamic> json) {
    List<StaffProfileInfo> staffList = json.map((data) => StaffProfileInfo.fromJson(data)).toList();
    return StaffProfileList(staffList);
  }
}
