class ResponseObject {
  String statusCode;
  String message;
  bool success;

  ResponseObject(
      {required this.message, required this.statusCode, required this.success});

  factory ResponseObject.fromJson(Map<String, dynamic> json) => ResponseObject(
      message: json['message'],
      statusCode: json['status_code'],
      success: json['success']);
}
