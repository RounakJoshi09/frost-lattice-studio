// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_cupertino_date_picker_fork/flutter_cupertino_date_picker_fork.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:permission_handler/permission_handler.dart';

class AddVisitorsScreen extends StatefulWidget {
  @override
  _AddVisitorsScreenState createState() => _AddVisitorsScreenState();
}

class _AddVisitorsScreenState extends State<AddVisitorsScreen> {
  String? _id;
  String? _selectedaAssignDate;
  TextEditingController purposeController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController idController = TextEditingController();
  TextEditingController personsController = TextEditingController();
  late DateTime date;
  TimeOfDay? inTime = TimeOfDay(hour: 0, minute: 0);
  TimeOfDay? outTime = TimeOfDay(hour: 0, minute: 0);
  String maxDateTime = '2031-11-25';
  String initDateTime = '2019-05-17';
  String _format = 'yyyy-MMMM-dd';
  DateTime? _dateTime;
  DateTimePickerLocale _locale = DateTimePickerLocale.en_us;
  File? _file;
  bool isResponse = false;
  late Response response;
  Dio dio = new Dio();
  String? _token;
  final _formKey = GlobalKey<FormState>();
  String? _schoolId;
  @override
  void initState() {
    super.initState();
    date = DateTime.now();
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
                    style: Theme.of(context).textTheme.headlineMedium!.copyWith(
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
                  maxLines: 1,
                  style: Theme.of(context).textTheme.headlineMedium,
                  controller: purposeController,
                  decoration: InputDecoration(
                      hintText: "PURPOSE",
                      labelText: "PURPOSE",
                      labelStyle: Theme.of(context).textTheme.headlineMedium,
                      errorStyle:
                          TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Color.fromARGB(255, 71, 62, 151), width: 2.0),
                      )),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: TextFormField(
                  keyboardType: TextInputType.text,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.headlineMedium,
                  controller: nameController,
                  decoration: InputDecoration(
                      hintText: "NAME",
                      labelText: "NAME",
                      labelStyle: Theme.of(context).textTheme.headlineMedium,
                      errorStyle:
                          TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Color.fromARGB(255, 71, 62, 151), width: 2.0),
                      )),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: TextFormField(
                  keyboardType: TextInputType.phone,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.headlineMedium,
                  controller: phoneController,
                  decoration: InputDecoration(
                      hintText: "PHONE",
                      labelText: "PHONE",
                      labelStyle: Theme.of(context).textTheme.headlineMedium,
                      errorStyle:
                          TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Color.fromARGB(255, 71, 62, 151), width: 2.0),
                      )),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: TextFormField(
                  keyboardType: TextInputType.text,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.headlineMedium,
                  controller: idController,
                  decoration: InputDecoration(
                      hintText: "ID",
                      labelText: "ID",
                      labelStyle: Theme.of(context).textTheme.headlineMedium,
                      errorStyle:
                          TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Color.fromARGB(255, 71, 62, 151), width: 2.0),
                      )),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: TextFormField(
                  keyboardType: TextInputType.number,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.headlineMedium,
                  controller: personsController,
                  decoration: InputDecoration(
                      hintText: "NO OF PERSONS",
                      labelText: "NO OF PERSONS",
                      labelStyle: Theme.of(context).textTheme.headlineMedium,
                      errorStyle:
                          TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Color.fromARGB(255, 71, 62, 151), width: 2.0),
                      )),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: InkWell(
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
                                '${_dateTime!.year}-0${_dateTime!.month}-${_dateTime!.day}');
                            _selectedaAssignDate =
                                '${_dateTime!.year}-${getAbsoluteDate(_dateTime!.month)}-${getAbsoluteDate(_dateTime!.day)}';
                          });
                        });
                      },
                    );
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'DATE',
                      labelStyle: Theme.of(context).textTheme.headlineMedium,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Color.fromARGB(255, 71, 62, 151), width: 2.0),
                      ),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          _selectedaAssignDate == null
                              ? 'Select Date'
                              : _selectedaAssignDate!,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(fontSize: ScreenUtil().setSp(15)),
                        ),
                        Icon(
                          Icons.calendar_today,
                          color: Colors.grey,
                          size: ScreenUtil().setSp(20),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: InkWell(
                  onTap: () {
                    _selectInTime(context);
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'IN TIME',
                      labelStyle: Theme.of(context).textTheme.headlineMedium,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Color.fromARGB(255, 71, 62, 151), width: 2.0),
                      ),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          inTime!.hour == 0 && inTime!.minute == 0
                              ? 'Select In Time'
                              : "${inTime!.hour}:${inTime!.minute}",
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(fontSize: ScreenUtil().setSp(15)),
                        ),
                        Icon(
                          Icons.access_time,
                          color: Colors.grey,
                          size: ScreenUtil().setSp(20),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: InkWell(
                  onTap: () {
                    _selectOutTime(context);
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'OUT TIME',
                      labelStyle: Theme.of(context).textTheme.headlineMedium,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Color.fromARGB(255, 71, 62, 151), width: 2.0),
                      ),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          outTime!.hour == 0 && outTime!.minute == 0
                              ? 'Select Out Time'
                              : "${outTime!.hour}:${outTime!.minute}",
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(fontSize: ScreenUtil().setSp(15)),
                        ),
                        Icon(
                          Icons.access_time,
                          color: Colors.grey,
                          size: ScreenUtil().setSp(20),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: InkWell(
                  onTap: () {
                    pickDocument();
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'FILE',
                      labelStyle: Theme.of(context).textTheme.headlineMedium,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Color.fromARGB(255, 71, 62, 151), width: 2.0),
                      ),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            _file == null
                                ? 'Select File'
                                : _file!.path.split('/').last,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium!
                                .copyWith(fontSize: ScreenUtil().setSp(15)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          Icons.attach_file,
                          color: Colors.grey,
                          size: ScreenUtil().setSp(20),
                        ),
                      ],
                    ),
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
    final TimeOfDay? timeOfDay = await showTimePicker(
        context: context,
        initialTime: inTime!,
        initialEntryMode: TimePickerEntryMode.dial,
        confirmText: "CONFIRM",
        cancelText: "NOT NOW",
        helpText: "IN TIME");
    if (timeOfDay != inTime) {
      setState(() {
        inTime = timeOfDay;
      });
    }
  }

  _selectOutTime(BuildContext context) async {
    final TimeOfDay? timeOfDay = await showTimePicker(
        context: context,
        initialTime: inTime!,
        initialEntryMode: TimePickerEntryMode.dial,
        confirmText: "CONFIRM",
        cancelText: "NOT NOW",
        helpText: "OUT TIME");
    if (timeOfDay != inTime) {
      setState(() {
        outTime = timeOfDay;
      });
    }
  }

  void addVisitor(String? schoolId) async {
    FormData formData;
    formData = _file == null
        ? FormData.fromMap({
            "name": nameController.text,
            "phone": phoneController.text,
            "purpose": purposeController.text,
            "visitor_id": idController.text,
            "no_of_person": personsController.text,
            "date": _selectedaAssignDate,
            "in_time": "${inTime!.hour}:${inTime!.minute}",
            "out_time": "${outTime!.hour}:${outTime!.minute}",
            "school_id": schoolId,
          })
        : FormData.fromMap({
            "name": nameController.text,
            "phone": phoneController.text,
            "purpose": purposeController.text,
            "visitor_id": idController.text,
            "no_of_person": personsController.text,
            "date": _selectedaAssignDate,
            "in_time": "${inTime!.hour}:${inTime!.minute}",
            "out_time": "${outTime!.hour}:${outTime!.minute}",
            "school_id": schoolId,
            "file": await MultipartFile.fromFile(_file!.path),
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
      // final errorMessage = DioExceptions.fromDioError(e).toString();
      // print(errorMessage);
      // Utils.showToast(errorMessage);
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
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles();
      if (result != null) {
        setState(() {
          _file = File(result.files.single.path!);
        });
      }
    } catch (e) {
      print('Error picking file: $e');
      Utils.showToast('Failed to select file');
    }
  }

}
