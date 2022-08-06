import 'package:flutter/material.dart';
import 'dart:math';

import 'package:infixedu/paymentGateway/SubPaisa/check.dart';
import 'package:infixedu/utils/model/Fee.dart';
import 'package:infixedu/utils/server/ProfileService.dart';

// void main() {
//   runApp(const MyApp());
// }

class SabPaisa extends StatefulWidget {
  final dynamic id;
  final txnId;
  final FeeElement fee;
  final String gateway_name;
  final String gateway_username;
  final String gateway_password;
  final String gateway_signature;
  final String gateway_client_id;
  final String gateway_mode;
  final String gateway_secret_key;
  final String gateway_secret_word;
  final String gateway_publisher_key;
  final String gateway_private_key;
  final String bank_details;
  final String cheque_details;
  final dynamic school_id;
  final String domain;
  final String auth_key;
  final String auth_iv;
  final dynamic class_id;
  final dynamic bank_id;
  final dynamic payment_gateway_id;
  final dynamic academic_id;
  final String payersFirstName;
  final String payersLastName;
  final String payersEmail;
  final String payersMobile;
  SabPaisa(
      {this.txnId,
      this.academic_id,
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
      this.school_id,
      this.payersEmail,
      this.payersFirstName,
      this.payersLastName,
      this.payersMobile,
      this.fee});

  @override
  State<SabPaisa> createState() => _SabPaisaState();
}

class _SabPaisaState extends State<SabPaisa> {
  // This widget is the root of your application.

  static const success = "https://blog.cashfree.com/payment-success-page/";
  static const failure = "https://dribbble.com/tags/error_page";
  // var username = "sdfggdsg_1210";
  // var password = "ABN_SP1210";
  var programID = "54568";
  // var clientCode = "ABN01";
  // var authKey = "wRAKcWb8WjGSU8Z2";
  // var authIV = "9oaIkb7SCYunVDYg";

  // var tnxAmt = 10;
  var URLsuccess = success.trim();
  var URLfailure = failure.trim();

  // var channelId = "m";

  // var payerFirstName = "Mukesh";

  // var payerLastName = "Kumar";

  // var payerContact = "8796541230";

  // var payerAddress = "xyz abc";

  // var payerEmail = "test@gmail.com";
  @override
  void initState() {
    // TODO: implement initState

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return PaymentProcess(
        rechargevalues: RechargeValues(
      clientName: widget.gateway_client_id,
      Email: widget.payersEmail,
      contactNo: widget.payersMobile.toString(),
      channelId: "m",
      pass: widget.gateway_password,
      amt: widget.fee.amount.toString(),
      firstName: widget.payersFirstName,
      Add: "XYZ",
      programId: programID,
      failureURL: URLfailure,
      ru: URLsuccess,
      usern: widget.gateway_username,
      txnId: widget.txnId.toString(),
      lstName: widget.payersLastName,
    ));
  }
}
