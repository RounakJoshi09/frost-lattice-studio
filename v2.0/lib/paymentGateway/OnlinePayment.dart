// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:math';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;
import 'package:infixedu/paymentGateway/SubPaisa/SabPaisaMain.dart';

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/ChildInfo.dart';
import 'package:infixedu/utils/model/Fee.dart';
import 'package:infixedu/utils/model/PaymentMethod.dart';
import 'package:infixedu/utils/server/ProfileService.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';
import 'package:infixedu/utils/widget/fees_payment_row_widget.dart';

// ignore: must_be_immutable
class OnlinePayment extends StatefulWidget {
  FeeElement fee;
  String id;

  OnlinePayment(this.fee, this.id);

  @override
  _OnlinePaymentState createState() => _OnlinePaymentState(id);
}

class _OnlinePaymentState extends State<OnlinePayment> {
  String id;
  String? _token;
  dynamic _selectedMethod;
  PaymentMethod? selectedPaymentMethod;
  String? gaurdianEmail;
  String? guardianMobile;
  String? studentEmail;
  String? studentMobile;
  String? studentFirstName;
  String? studentLastName;
  String? payersFirstName;
  String? payersLastName;
  String? payersEmail;
  String? payersMobile;
  Random random = new Random();
  late Future<ChildInfoList> childInfoList;
  var txnId;
  Future<PaymentMethodList>? paymentMethods;
  ProfileService? profileService;
  _OnlinePaymentState(this.id);
  late PaymentMethodList paymentMethodList;

  @override
  void initState() {
    // TODO: implement initState
    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
      });
      Utils.getStringValue('schoolId').then((value) {
        childInfoList = getChild(id, value.toString());
        childInfoList.then((child) {
          child.childs.forEach((child) {
            print("Child First Name ${child.first_name}");
            print("Child Last Name ${child.last_name}");
            print("Gaurdian Email ${child.gaurdianEmail}");
            print("Gaurdian Mobile ${child.gaurdianMobile}");
            print("Student Email ${child.studentEmail}");
            print("Student Mobile ${child.studentMobile}");
          });

          setState(() {
            txnId = random.nextInt(1000000000);
            payersFirstName = child.childs[0].first_name;
            payersLastName = child.childs[0].last_name;
            gaurdianEmail = child.childs[0].gaurdianEmail;
            guardianMobile = child.childs[0].gaurdianMobile;
            studentEmail = child.childs[0].studentEmail;
            studentMobile = child.childs[0].studentMobile;
            payersEmail = gaurdianEmail == null ? studentEmail : gaurdianEmail;
            payersMobile = studentMobile;

            paymentMethods = getAllPaymentMethod(int.parse(id));
            paymentMethods!.then((value) {
              _selectedMethod = value.paymentMethod[0].gateway_name;
              paymentMethodList = value;
            });
          });
        });
        print("GET CHILD $childInfoList");
      });
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.indigo, //or set color with: Color(0xFF0000FF)
    ));

    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: 'Online Payment',
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              child: FeePaymentRow(widget.fee),
            ),
            // Container(
            //   child: Image(image: AssetImage("assets/images/about.png")),
            // ),
            // Container(
            //   child: Padding(
            //     padding: const EdgeInsets.all(8.0),
            //     child: Text(
            //       "Check your amount of fee  \nwhen you make payment",
            //       style: Theme.of(context).textTheme.headline4,
            //     ),
            //   ),
            // ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Container(
                    child: Text(
                      "Select Payment Method",
                      style: Theme.of(context).textTheme.headlineSmall,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 50,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: FutureBuilder<PaymentMethodList>(
                      future: paymentMethods,
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          print("XYZ");
                          return ListView(
                            children: [
                              getPaymentMethodDropdown(
                                  snapshot.data!.paymentMethod),
                            ],
                          );
                        } else {
                          return Center(child: CupertinoActivityIndicator());
                        }
                      }),
                ),
              ),
            ),
            // Padding(
            //     padding: const EdgeInsets.all(20),
            //     child: Container(
            //       height: 40,
            //       width: ScreenUtil().screenWidth,
            //       child: ElevatedButton(
            //           onPressed: () => {
            //                 selectedPaymentMethod = getObj(
            //                     paymentMethodList.paymentMethod,
            //                     _selectedMethod),
            //                 print(selectedPaymentMethod!.gateway_name),
            //                 if (selectedPaymentMethod!.gateway_name ==
            //                     "Sabpaisa")
            //                   Navigator.push(
            //                       context,
            //                       ScaleRoute(
            //                           page: SabPaisa(
            //                         gateway_client_id:
            //                             selectedPaymentMethod!.gateway_client_id,
            //                         payersEmail: payersEmail,
            //                         payersMobile: payersMobile,
            //                         gateway_password:
            //                             selectedPaymentMethod!.gateway_password,
            //                         fee: widget.fee,
            //                         payersFirstName: payersFirstName,
            //                         gateway_username:
            //                             selectedPaymentMethod!.gateway_username,
            //                         txnId: txnId,
            //                         payersLastName: payersLastName,
            //                       )))
            //               },
            //           child: Text("Make Payment",
            //               style: TextStyle(
            //                 fontSize: 20,
            //               ))),
            //     ))
          ],
        ),
      ),
    );
  }

  // getObj<T>(T t, String? name) {
  //   PaymentMethod? paymentMethod;
  //   for (var pm in t as Iterable<_>) {
  //     if (pm.gateway_name == name) {
  //       paymentMethod = pm;
  //       break;
  //     }
  //   }
  //   return paymentMethod;
  // }

  Widget getPaymentMethodDropdown(List<PaymentMethod> paymentMethods) {
    print("Payment Method Dropdown");
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0),
      child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: paymentMethods.map((item) {
          return DropdownMenuItem<String>(
            value: item.gateway_name,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(
                item.gateway_name!,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          );
        }).toList(),
        style: Theme.of(context)
            .textTheme
            .headlineMedium!
            .copyWith(fontSize: ScreenUtil().setSp(15)),
        onChanged: (dynamic value) {
          setState(() {
            _selectedMethod = value;
          });

          debugPrint('User select class $_selectedMethod');
        },
        value: _selectedMethod,
      ),
    );
  }

  Future<ChildInfoList> getChild(String id, String schoolId) async {
    print(InfixApi.getStudent(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getChildren(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(" Response Code ${response.statusCode}");
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return ChildInfoList.fromJson(jsonData['data']['userDetails']);
    } else {
      throw Exception('Failed to load');
    }
  }

  Future<PaymentMethodList> getAllPaymentMethod(int id) async {
    print(InfixApi.getAllPaymentMethod(id));
    final response = await http.get(Uri.parse(InfixApi.getAllPaymentMethod(id)),
        headers: Utils.setHeader(_token.toString()));
    print(" Response Code ${response.statusCode}");
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return PaymentMethodList.fromJson(
          jsonData['data']['payment_getway_settings']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
