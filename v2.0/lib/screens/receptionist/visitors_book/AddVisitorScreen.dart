// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_cupertino_date_picker_fork/flutter_cupertino_date_picker_fork.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:infixedu/utils/model/SubjectClasses.dart';
import 'package:infixedu/utils/model/SubjectSection.dart';
import 'package:permissions_plugin/permissions_plugin.dart';

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/exception/DioException.dart';
import 'package:infixedu/utils/model/Classes.dart';
import 'package:infixedu/utils/model/Section.dart';
import 'package:infixedu/utils/model/TeacherSubject.dart';

class AddVisitorsScreen extends StatefulWidget {
  @override
  _AddVisitorsScreenState createState() => _AddVisitorsScreenState();
}

class _AddVisitorsScreenState extends State<AddVisitorsScreen> {
  String _id;
  String _selectedaAssignDate;
  TextEditingController purposeController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController idController = TextEditingController();
  TextEditingController personsController = TextEditingController();
  DateTime date;
  TimeOfDay inTime = TimeOfDay(hour: 0, minute: 0);
  TimeOfDay outTime = TimeOfDay(hour: 0, minute: 0);
  String maxDateTime = '2031-11-25';
  String initDateTime = '2019-05-17';
  String _format = 'yyyy-MMMM-dd';
  DateTime _dateTime;
  DateTimePickerLocale _locale = DateTimePickerLocale.en_us;
  File _file;
  bool isResponse = false;
  Response response;
  Dio dio = new Dio();
  String _token;
  final _formKey = GlobalKey<FormState>();
  String _schoolId;
  @override
  void initState() {
    super.initState();
    date = DateTime.now();
    initDateTime =
        '${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}';
    _dateTime = DateTime.parse(initDateTime);
    checkPermissions(context);
    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
      });
      Utils.getStringValue('id').then((value) {
        _id = value;
        Utils.getStringValue('schoolId').then((value) {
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
      statusBarColor: Colors.indigo, //or set color with: Color(0xFF0000FF)
    ));
    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: 'Add Visitor',
        ),
        backgroundColor: Colors.white,
        body: Container(
          child: getContent(context),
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
                    style: Theme.of(context).textTheme.headline4.copyWith(
                        color: Colors.white, fontSize: ScreenUtil().setSp(14)),
                  ),
                ),
              ),
              onTap: () {
                String purpose = purposeController.text;
                String name = nameController.text;
                String phone = phoneController.text;
                String noOfPersons = personsController.text;
                String patttern = r'(^(?:[+0]9)?[0-9]{10,12}$)';
                RegExp regExp = new RegExp(patttern);
                if (phone.length == 0) {
                  Utils.showToast('Please Enter Mobile Number');
                } else if (!regExp.hasMatch(phone)) {
                  Utils.showToast('Please enter valid mobile number');
                } else if (noOfPersons.isNotEmpty &&
                    name.isNotEmpty &&
                    purpose.isNotEmpty &&
                    noOfPersons.isNotEmpty) {
                  setState(() {
                    isResponse = true;
                  });
                  addVisitor(_schoolId);
                } else {
                  Utils.showToast('Check all the field');
                }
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
          Expanded(
              child: ListView(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: TextFormField(
                  keyboardType: TextInputType.text,
                  style: Theme.of(context).textTheme.headline4,
                  controller: purposeController,
                  decoration: InputDecoration(
                      hintText: "PURPOSE",
                      labelText: "PURPOSE",
                      labelStyle: Theme.of(context).textTheme.headline4,
                      errorStyle:
                          TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      )),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: TextFormField(
                  keyboardType: TextInputType.text,
                  style: Theme.of(context).textTheme.headline4,
                  controller: nameController,
                  decoration: InputDecoration(
                      hintText: "NAME",
                      labelText: "NAME",
                      labelStyle: Theme.of(context).textTheme.headline4,
                      errorStyle:
                          TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      )),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: TextFormField(
                  keyboardType: TextInputType.text,
                  style: Theme.of(context).textTheme.headline4,
                  controller: phoneController,
                  decoration: InputDecoration(
                      hintText: "PHONE",
                      labelText: "PHONE",
                      labelStyle: Theme.of(context).textTheme.headline4,
                      errorStyle:
                          TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      )),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: TextFormField(
                  keyboardType: TextInputType.text,
                  style: Theme.of(context).textTheme.headline4,
                  controller: idController,
                  decoration: InputDecoration(
                      hintText: "ID",
                      labelText: "ID",
                      labelStyle: Theme.of(context).textTheme.headline4,
                      errorStyle:
                          TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      )),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: TextFormField(
                  keyboardType: TextInputType.text,
                  style: Theme.of(context).textTheme.headline4,
                  controller: personsController,
                  decoration: InputDecoration(
                      hintText: "NO OF PERSONS",
                      labelText: "NO OF PERSONS",
                      labelStyle: Theme.of(context).textTheme.headline4,
                      errorStyle:
                          TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      )),
                ),
              ),
              InkWell(
                onTap: () {
                  DatePicker.showDatePicker(
                    context,
                    pickerTheme: DateTimePickerTheme(
                      confirm:
                          Text('Done', style: TextStyle(color: Colors.red)),
                      cancel:
                          Text('cancel', style: TextStyle(color: Colors.cyan)),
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
                              '${_dateTime.year}-0${_dateTime.month}-${_dateTime.day}');
                          _selectedaAssignDate =
                              '${_dateTime.year}-${getAbsoluteDate(_dateTime.month)}-${getAbsoluteDate(_dateTime.day)}';
                        });
                      });
                    },
                  );
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.0),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8.0, top: 8.0),
                          child: Text(
                            _selectedaAssignDate == null
                                ? 'DATE'
                                : _selectedaAssignDate,
                            style: Theme.of(context)
                                .textTheme
                                .headline4
                                .copyWith(fontSize: ScreenUtil().setSp(15)),
                          ),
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
              InkWell(
                onTap: () {
                  _selectInTime(context);
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.0),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8.0, top: 8.0),
                          child: Text(
                            inTime.hour == 0 && inTime.minute == 0
                                ? 'IN TIME '
                                : "${inTime.hour}:${inTime.minute}",
                            style: Theme.of(context)
                                .textTheme
                                .headline4
                                .copyWith(fontSize: ScreenUtil().setSp(15)),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.share_arrival_time,
                        color: Colors.black12,
                        size: ScreenUtil().setSp(18),
                      ),
                    ],
                  ),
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
              InkWell(
                onTap: () {
                  _selectOutTime(context);
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.0),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8.0, top: 8.0),
                          child: Text(
                            outTime.hour == 0 && outTime.minute == 0
                                ? 'OUT TIME '
                                : "${outTime.hour}:${outTime.minute}",
                            style: Theme.of(context)
                                .textTheme
                                .headline4
                                .copyWith(fontSize: ScreenUtil().setSp(15)),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.share_arrival_time_sharp,
                        color: Colors.black12,
                        size: ScreenUtil().setSp(18),
                      ),
                    ],
                  ),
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
              InkWell(
                onTap: () {
                  pickDocument();
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.0),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: Text(
                            _file == null ? 'FILE' : _file.path,
                            style: Theme.of(context)
                                .textTheme
                                .headline4
                                .copyWith(fontSize: ScreenUtil().setSp(16)),
                            maxLines: 2,
                          ),
                        ),
                      ),
                      Text('Browse',
                          style: Theme.of(context)
                              .textTheme
                              .headline4
                              .copyWith(decoration: TextDecoration.underline)),
                    ],
                  ),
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
            ],
          ))
        ],
      ),
    );
  }

  _selectInTime(BuildContext context) async {
    final TimeOfDay timeOfDay = await showTimePicker(
        context: context,
        initialTime: inTime,
        initialEntryMode: TimePickerEntryMode.dial,
        confirmText: "CONFIRM",
        cancelText: "NOT NOW",
        helpText: "IN TIME");
    if (timeOfDay != null && timeOfDay != inTime) {
      setState(() {
        inTime = timeOfDay;
      });
    }
  }

  _selectOutTime(BuildContext context) async {
    final TimeOfDay timeOfDay = await showTimePicker(
        context: context,
        initialTime: inTime,
        initialEntryMode: TimePickerEntryMode.dial,
        confirmText: "CONFIRM",
        cancelText: "NOT NOW",
        helpText: "OUT TIME");
    if (timeOfDay != null && timeOfDay != inTime) {
      setState(() {
        outTime = timeOfDay;
      });
    }
  }

  void addVisitor(String schoolId) async {
    FormData formData;
    formData = _file == null
        ? FormData.fromMap({
            "name": nameController.text,
            "phone": phoneController.text,
            "purpose": purposeController.text,
            "visitor_id": idController.text,
            "no_of_person": personsController.text,
            "date": _selectedaAssignDate,
            "in_time": "${inTime.hour}:${inTime.minute}",
            "out_time": "${outTime.hour}:${outTime.minute}",
            "school_id": schoolId,
          })
        : FormData.fromMap({
            "name": nameController.text,
            "phone": phoneController.text,
            "purpose": purposeController.text,
            "visitor_id": idController.text,
            "no_of_person": personsController.text,
            "date": _selectedaAssignDate,
            "in_time": "${inTime.hour}:${inTime.minute}",
            "out_time": "${outTime.hour}:${outTime.minute}",
            "school_id": schoolId,
            "file": await MultipartFile.fromFile(_file.path),
          });
    print(InfixApi.addVisitor());
    response = await dio.post(
      InfixApi.addVisitor(),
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
      final errorMessage = DioExceptions.fromDioError(e).toString();
      print(errorMessage);
      Utils.showToast(errorMessage);
    });
    print(response.statusCode);
    if (response.statusCode == 200) {
      Utils.showToast('Upload successful');
      Navigator.pop(context);
    }
  }

  String getAbsoluteDate(int date) {
    return date < 10 ? '0$date' : '$date';
  }

  Future pickDocument() async {
    FilePickerResult result = await FilePicker.platform.pickFiles();
    if (result != null) {
      setState(() {
        _file = File(result.files.single.path);
      });
    } else {
      Utils.showToast('Cancelled');
    }
  }

  Future<void> checkPermissions(BuildContext context) async {
//
//    final PermissionState aks = await PermissionsPlugin.isIgnoreBatteryOptimization;
//
//    PermissionState resBattery;
//    if(aks != PermissionState.GRANTED)
//      resBattery = await PermissionsPlugin.requestIgnoreBatteryOptimization;

//    print(resBattery);

    Map<Permission, PermissionState> permission =
        await PermissionsPlugin.checkPermissions([
      Permission.READ_EXTERNAL_STORAGE,
    ]);

    if (permission[Permission.READ_EXTERNAL_STORAGE] !=
        PermissionState.GRANTED) {
      try {
        permission = await PermissionsPlugin.requestPermissions([
          Permission.READ_EXTERNAL_STORAGE,
        ]);
      } on Exception {
        debugPrint("Error");
      }

      if (permission[Permission.READ_EXTERNAL_STORAGE] ==
          PermissionState.GRANTED)
        print(" permission ok");
      else
        permissionsDenied(context);
    } else {
      print("permission ok");
    }
  }

  void permissionsDenied(BuildContext context) {
    showDialog(
        context: context,
        builder: (BuildContext _context) {
          return SimpleDialog(
            title: const Text("Permission denied"),
            children: <Widget>[
              Container(
                padding:
                    EdgeInsets.only(left: 30, right: 30, top: 15, bottom: 15),
                child: const Text(
                  "You must grant all permission to use this application",
                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),
              )
            ],
          );
        });
  }
}
