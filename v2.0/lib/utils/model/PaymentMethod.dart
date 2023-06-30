class PaymentMethod {
  dynamic id;
  String? gateway_name;
  String? gateway_username;
  String? gateway_password;
  String? gateway_signature;
  String? gateway_client_id;
  String? gateway_mode;
  String? gateway_secret_key;
  String? gateway_secret_word;
  String? gateway_publisher_key;
  String? gateway_private_key;
  String? bank_details;
  String? cheque_details;
  dynamic school_id;
  String? domain;
  String? auth_key;
  String? auth_iv;
  dynamic class_id;
  dynamic bank_id;
  dynamic payment_gateway_id;
  dynamic academic_id;
  PaymentMethod(
      {this.academic_id,
      this.auth_iv,
      this.auth_key,
      this.bank_details,
      this.bank_id,
      this.cheque_details,
      this.class_id,
      this.domain,
      this.gateway_client_id,
      this.gateway_mode,
      this.gateway_name,
      this.gateway_password,
      this.gateway_private_key,
      this.gateway_publisher_key,
      this.gateway_secret_key,
      this.gateway_secret_word,
      this.gateway_signature,
      this.gateway_username,
      this.id,
      this.payment_gateway_id,
      this.school_id});

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      academic_id: json['academic_id'],
      auth_iv: json['auth_iv'],
      auth_key: json['auth_key'],
      bank_details: json['bank_details'],
      bank_id: json['bank_id'],
      cheque_details: json['cheque_details'],
      class_id: json['class_id'],
      domain: json['domain'],
      gateway_client_id: json['gateway_client_id'],
      gateway_mode: json['gateway_mode'],
      gateway_name: json['gateway_name'],
      gateway_password: json['gateway_password'],
      gateway_private_key: json['gateway_private_key'],
      gateway_publisher_key: json['gateway_publisher_key'],
      gateway_secret_key: json['gateway_secret_key'],
      gateway_secret_word: json['gateway_secret_word'],
      gateway_signature: json['gateway_signature'],
      gateway_username: json['gateway_username'],
      id: json['id'],
      payment_gateway_id: json['payment_gateway_id'],
      school_id: json['school_id'],
    );
  }
}

class PaymentMethodList {
  List<PaymentMethod> paymentMethod;

  PaymentMethodList(this.paymentMethod);
  factory PaymentMethodList.fromJson(List<dynamic> json) {
    List<PaymentMethod> paymentMethods = [];

    paymentMethods = json.map((e) => PaymentMethod.fromJson(e)).toList();

    return PaymentMethodList(paymentMethods);
  }
}
