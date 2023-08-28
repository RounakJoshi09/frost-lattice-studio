class StaffInfo {
  String? staffId;
  String? fullName;
  dynamic userId;
  String? email;
  String? mobile;
  dynamic roleId;
  String? roleName;
  String? className;
  String? sectionName;

  StaffInfo(
      {this.className,
      this.email,
      this.fullName,
      this.mobile,
      this.roleId,
      this.roleName,
      this.sectionName,
      this.userId,
      this.staffId});

  factory StaffInfo.fromJson(Map<String, dynamic> json) {
    return StaffInfo(
        className: json['class_name'],
        email: json['email'],
        fullName: json['full_name'],
        mobile: json['mobile'],
        roleId: json['role_id'],
        roleName: json['name'],
        sectionName: json['section_name'],
        userId: json['user_id'],
        staffId: json['id'].toString()
        );
  }
}
