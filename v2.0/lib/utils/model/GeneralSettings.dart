class GeneralSettings {
  dynamic id;
  String? school_name;
  String? address;
  String? email;
  String? website;
  String? logo;

  GeneralSettings(
      {this.address,
      this.email,
      this.id,
      this.logo,
      this.school_name,
      this.website});

  factory GeneralSettings.fromJson(Map<String, dynamic> json) {
    return GeneralSettings(
        address: json['address'],
        school_name: json['school_name'],
        email: json['email'],
        id: json['id'],
        logo: json['logo'],
        website: json['website_url']);
  }
}
