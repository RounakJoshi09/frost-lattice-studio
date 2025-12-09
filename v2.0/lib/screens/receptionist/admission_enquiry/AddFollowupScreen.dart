// Dart imports:
import 'dart:convert';

// Flutter imports:

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:dio/dio.dart';

import 'package:flutter_cupertino_date_picker_fork/flutter_cupertino_date_picker_fork.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:infixedu/utils/model/AdmissionEnquiry.dart';
import 'package:infixedu/utils/model/AdmissionQueryStatus.dart';

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';

class AddFollowupScreen extends StatefulWidget {
  @override
  final dynamic admissionQueryId;
  AddFollowupScreen(this.admissionQueryId);
  _AddFollowupScreenState createState() => _AddFollowupScreenState();
}

class _AddFollowupScreenState extends State<AddFollowupScreen> {
  String? _id;
  String? _selectedNextFollowupDate;
  String? _selectedFollowupDate;
  late Future<AdmissionEnquiry> admissionEnquiry;
  TextEditingController responseController = TextEditingController();
  TextEditingController noteController = TextEditingController();
  late DateTime date;
  String maxDateTime = '2031-11-25';
  String initDateTime = '2019-05-17';
  String _format = 'yyyy-MMMM-dd';
  DateTime? _dateTime;
  DateTimePickerLocale _locale = DateTimePickerLocale.en_us;
  bool isResponse = false;
  late Response response;
  Dio dio = new Dio();
  String? _token;
  final _formKey = GlobalKey<FormState>();
  String? _schoolId;
  List<AdmissionQueryStatus> status = [
    new AdmissionQueryStatus(status: "ACTIVE", val: "1"),
    new AdmissionQueryStatus(status: "INACTIVE", val: "0")
  ];
  String? _selectedStatus = "ACTIVE";
  String _selectedStatusId = "1";
  bool? showLoader;
  @override
  void initState() {
    super.initState();
    date = DateTime.now();
    showLoader = true;

    initDateTime =
        '${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}';
    _dateTime = DateTime.parse(initDateTime);
    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
      });
      Utils.getStringValue('id').then((value) {
        _id = value;
        Utils.getStringValue('schoolId').then((value) {
          admissionEnquiry =
              fetchAdmissionQueryDetails(value, widget.admissionQueryId);
          admissionEnquiry.then((value) {
            setState(() {
              showLoader = false;
              _selectedFollowupDate = value.next_follow_up_date;
            });
          });
          setState(() {
            _schoolId = value;
          });
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Color.fromARGB(
          255, 255, 190, 0), //or set color with: Color(0xFF0000FF)
    ));
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      systemNavigationBarColor: Color.fromARGB(255, 255, 213, 88),
    ));
    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: 'Add Followup',
        ),
        backgroundColor: Colors.white,
        body: showLoader == false
            ? Container(
                child: getContent(context),
              )
            : Center(
                child: CupertinoActivityIndicator(),
              ),
        bottomNavigationBar: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              child: Padding(
                padding: EdgeInsets.all(10.0),
                child: Container(
                  alignment: Alignment.center,
                  width: MediaQuery.of(context).size.width,
                  height: 50.0,
                  decoration: Utils.gradientBtnDecoration,
                  child: Text(
                    "Save",
                    style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        color: Colors.white, fontSize: ScreenUtil().setSp(14)),
                  ),
                ),
              ),
              onTap: () {
                setState(() {
                  isResponse = true;
                });
                AddFollowUp(_schoolId);
              },
            ),
            isResponse == true
                ? LinearProgressIndicator(
                    backgroundColor: Colors.transparent,
                  )
                : Text(''),
          ],
        ),
      ),
    );
  }

  Widget getContent(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: <Widget>[
          InkWell(
            onTap: () {
              DatePicker.showDatePicker(
                context,
                pickerTheme: DateTimePickerTheme(
                  confirm: Text('Done', style: TextStyle(color: Colors.red)),
                  cancel: Text('cancel', style: TextStyle(color: Colors.cyan)),
                ),
                minDateTime: DateTime.parse(initDateTime),
                maxDateTime: DateTime.parse(maxDateTime),
                initialDateTime: _dateTime,
                dateFormat: _format,
                locale: _locale,
                onClose: () => print("----- onClose -----"),
                onCancel: () => print('onCancel'),
                onChange: (dateTime, List<int> index) {
                  setState(() {
                    _dateTime = dateTime;
                  });
                },
                onConfirm: (dateTime, List<int> index) {
                  setState(() {
                    setState(() {
                      _dateTime = dateTime;
                      print(
                          '${_dateTime!.year}-0${_dateTime!.month}-${_dateTime!.day}');
                      _selectedFollowupDate =
                          '${_dateTime!.year}-${getAbsoluteDate(_dateTime!.month)}-${getAbsoluteDate(_dateTime!.day)}';
                    });
                  });
                },
              );
            },
            child: Container(
              margin: EdgeInsets.symmetric(vertical: 5.0, horizontal: 10.0),
              padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 15.0),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey, width: 1),
                borderRadius: BorderRadius.circular(5.0),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      _selectedFollowupDate == null
                          ? 'Followup Date'
                          : _selectedFollowupDate!,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium!
                          .copyWith(fontSize: ScreenUtil().setSp(15)),
                    ),
                  ),
                  Icon(
                    Icons.calendar_today,
                    color: Colors.black12,
                    size: ScreenUtil().setSp(16),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 8.0,
          ),
          InkWell(
            onTap: () {
              DatePicker.showDatePicker(
                context,
                pickerTheme: DateTimePickerTheme(
                  confirm: Text('Done', style: TextStyle(color: Colors.red)),
                  cancel: Text('cancel', style: TextStyle(color: Colors.cyan)),
                ),
                minDateTime: DateTime.parse(initDateTime),
                maxDateTime: DateTime.parse(maxDateTime),
                initialDateTime: _dateTime,
                dateFormat: _format,
                locale: _locale,
                onClose: () => print("----- onClose -----"),
                onCancel: () => print('onCancel'),
                onChange: (dateTime, List<int> index) {
                  setState(() {
                    _dateTime = dateTime;
                  });
                },
                onConfirm: (dateTime, List<int> index) {
                  setState(() {
                    setState(() {
                      _dateTime = dateTime;
                      print(
                          '${_dateTime!.year}-0${_dateTime!.month}-${_dateTime!.day}');
                      _selectedNextFollowupDate =
                          '${_dateTime!.year}-${getAbsoluteDate(_dateTime!.month)}-${getAbsoluteDate(_dateTime!.day)}';
                    });
                  });
                },
              );
            },
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 10.0),
              padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 15.0),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey, width: 1),
                borderRadius: BorderRadius.circular(5.0),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      _selectedNextFollowupDate == null
                          ? 'Next Followup Date'
                          : _selectedNextFollowupDate!,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium!
                          .copyWith(fontSize: ScreenUtil().setSp(15)),
                    ),
                  ),
                  Icon(
                    Icons.calendar_today,
                    color: Colors.black12,
                    size: ScreenUtil().setSp(16),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 8.0,
          ),
          getActiveDropdown(status),
          Expanded(
              child: ListView(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: TextFormField(
                  keyboardType: TextInputType.text,
                  maxLines: 3,
                  style: Theme.of(context).textTheme.headlineMedium,
                  controller: responseController,
                  decoration: InputDecoration(
                      hintText: "RESPONSE",
                      labelText: "RESPONSE",
                      labelStyle: Theme.of(context).textTheme.headlineMedium,
                      errorStyle:
                          TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Colors.grey, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Colors.grey, width: 1),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      )),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: TextFormField(
                  maxLines: 3,
                  keyboardType: TextInputType.text,
                  style: Theme.of(context).textTheme.headlineMedium,
                  controller: noteController,
                  decoration: InputDecoration(
                      hintText: "NOTE",
                      labelText: "NOTE",
                      labelStyle: Theme.of(context).textTheme.headlineMedium,
                      errorStyle:
                          TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Colors.grey, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Colors.grey, width: 1),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      )),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(10.0),
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                  ),
                ),
              ),
              SizedBox(
                height: 5,
              ),
            ],
          ))
        ],
      ),
    );
  }

  Widget getActiveDropdown(List<AdmissionQueryStatus> status) {
    return Container(
      width: MediaQuery.of(context).size.width,
      margin: EdgeInsets.symmetric(horizontal: 10.0),
      padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 1),
        borderRadius: BorderRadius.circular(5.0),
      ),
      child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        underline: SizedBox(),
        items: status.map((item) {
          return DropdownMenuItem<String>(
            value: item.status,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(
                item.status!,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          );
        }).toList(),
        style: Theme.of(context)
            .textTheme
            .headlineMedium!
            .copyWith(fontSize: 15.0),
        onChanged: (dynamic value) {
          print(value);
          setState(() {
            _selectedStatus = value;
            _selectedStatusId = value == "ACTIVE" ? "1" : "0";
            print(_selectedStatusId);
          });
        },
        value: _selectedStatus,
      ),
    );
  }

  void AddFollowUp(String? schoolId) async {
    FormData formData;
    formData = FormData.fromMap({
      "response":
          responseController.text != null ? responseController.text : " ",
      "note": noteController.text != null ? noteController.text : " ",
      "date": initDateTime,
      "admission_query_id": widget.admissionQueryId.toString(),
      "created_by": _id,
      "updated_by": _id,
      "school_id": schoolId,
      "active": _selectedStatusId,
      "follow_up_date": _selectedFollowupDate,
      "next_follow_up_date": _selectedNextFollowupDate != null
          ? _selectedNextFollowupDate
          : _selectedFollowupDate,
    });

    print(InfixApi.addFollowup());
    print(formData.fields);
    response = await dio.post(
      InfixApi.addFollowup(),
      data: formData,
      options: Options(
        headers: {
          "Accept": "application/json",
          "Authorization": _token.toString(),
        },
      ),
      onSendProgress: (received, total) {
        if (total != -1) {
          print((received / total * 100).toStringAsFixed(0) + '%');
        }
      },
    ).catchError((e) {
      print(response.statusCode);
      // final errorMessage = DioExceptions.fromDioError(e).toString();
      // print(errorMessage);
      // Utils.showToast(errorMessage);
    });
    print(response.statusCode);
    if (response.statusCode == 200) {
      Utils.showToast('Added successful');
      Navigator.pop(context, "Load");
    }
  }

  String getAbsoluteDate(int date) {
    return date < 10 ? '0$date' : '$date';
  }

  Future<AdmissionEnquiry> fetchAdmissionQueryDetails(
      dynamic schoolId, dynamic admissionQueryId) async {
    print(InfixApi.getAdmissionQueryById(schoolId, admissionQueryId));
    final response = await http.get(
        Uri.parse(InfixApi.getAdmissionQueryById(schoolId, admissionQueryId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return AdmissionEnquiry.fromJson(jsonData['data']);
    } else {
      throw Exception('failed to load');
    }
  }
}
