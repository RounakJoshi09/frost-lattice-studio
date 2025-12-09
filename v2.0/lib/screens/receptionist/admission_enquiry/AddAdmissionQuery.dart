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
import 'package:infixedu/utils/model/AllClass.dart';
import 'package:infixedu/utils/model/SetupAdmin.dart';

class AddAdmissionQueryScreen extends StatefulWidget {
  @override
  AddAdmissionQueryScreen();
  _AddAdmissionQueryScreenState createState() =>
      _AddAdmissionQueryScreenState();
}

class _AddAdmissionQueryScreenState extends State<AddAdmissionQueryScreen> {
  String? _id;
  String? _selectedDate;
  String? _selectedFollowupDate;
  Future<AdmissionEnquiry>? admissionEnquiry;
  Future<AdminSetupList>? sourceList;
  Future<AdminSetupList>? referenceList;
  Future<AllClassesList>? allClassList;

  TextEditingController responseController = TextEditingController();
  TextEditingController noteController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController assignedController = TextEditingController();
  TextEditingController noOfChildController = TextEditingController();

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
  String? _selectedSource;
  dynamic _selectedSourceId;
  String? _selectedReference;
  dynamic _selectedReferenceId;
  String? _selectedClass;
  dynamic _selectedClassId;

  bool? showLoaderSource;
  bool? showLoaderReference;
  bool? showLoaderClass;
  @override
  void initState() {
    super.initState();
    date = DateTime.now();
    showLoaderSource = true;
    showLoaderReference = true;
    showLoaderClass = true;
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
            allClassList = fetchClassList(_schoolId);
            sourceList = fetchSourceList(_schoolId);
            referenceList = fetchReferenceList(_schoolId);
            sourceList!.then((value) {
              setState(() {
                print("Source");
                // value.adminSetup.forEach((element) {
                //   print(element.name);
                // });
                _selectedSource = value.adminSetup[0].name;
                _selectedSourceId = value.adminSetup[0].id;
                showLoaderSource = false;
              });
            });

            referenceList!.then((value) {
              setState(() {
                print("Refernece");
                // value.adminSetup.forEach((element) {
                //   print(element.name);
                // });
                _selectedReference = value.adminSetup[0].name;
                _selectedReferenceId = value.adminSetup[0].id;

                showLoaderReference = false;
              });
            });

            allClassList!.then((value) {
              setState(() {
                _selectedClass = value.allClasses[0].className;
                _selectedClassId = value.allClasses[0].classId;
                showLoaderClass = false;
              });
            });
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
          title: 'Add Admission Query',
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
                setState(() {
                  isResponse = true;
                });
                AddAdmissionQuery(_schoolId);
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
      child: ListView(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "SOURCE",
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall!
                  .copyWith(fontSize: ScreenUtil().setSp(16)),
            ),
          ),
          FutureBuilder<AdminSetupList>(
              future: sourceList,
              builder: (context, snapshot) {
                if (snapshot.hasData && showLoaderSource == false) {
                  return getSourceDropdown(snapshot.data!.adminSetup);
                } else {
                  return Center(child: CupertinoActivityIndicator());
                }
              }),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "REFERENCE",
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall!
                  .copyWith(fontSize: ScreenUtil().setSp(16)),
            ),
          ),
          FutureBuilder<AdminSetupList>(
              future: referenceList,
              builder: (context, snapshot) {
                if (snapshot.hasData && showLoaderReference == false) {
                  return getReferenceDropdown(snapshot.data!.adminSetup);
                } else {
                  return Center(child: CupertinoActivityIndicator());
                }
              }),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "CLASS",
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall!
                  .copyWith(fontSize: ScreenUtil().setSp(16)),
            ),
          ),
          FutureBuilder<AllClassesList>(
              future: allClassList,
              builder: (context, snapshot) {
                if (snapshot.hasData && showLoaderClass == false) {
                  return getClassDropdown(snapshot.data!.allClasses);
                } else {
                  return Center(child: CupertinoActivityIndicator());
                }
              }),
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
                      _selectedDate =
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
                      _selectedDate == null ? 'Date' : _selectedDate!,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium!
                          .copyWith(fontSize: ScreenUtil().setSp(16)),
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
                      _selectedFollowupDate =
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
                      _selectedFollowupDate == null
                          ? 'NEXT FOLLOWUP DATE'
                          : _selectedFollowupDate!,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium!
                          .copyWith(fontSize: ScreenUtil().setSp(16)),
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
              maxLines: 1,
              keyboardType: TextInputType.phone,
              style: Theme.of(context).textTheme.headlineMedium,
              controller: phoneController,
              decoration: InputDecoration(
                  hintText: "PHONE",
                  labelText: "PHONE",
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
              maxLines: 1,
              keyboardType: TextInputType.emailAddress,
              style: Theme.of(context).textTheme.headlineMedium,
              controller: emailController,
              decoration: InputDecoration(
                  hintText: "EMAIL",
                  labelText: "EMAIL",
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
              maxLines: 1,
              keyboardType: TextInputType.streetAddress,
              style: Theme.of(context).textTheme.headlineMedium,
              controller: addressController,
              decoration: InputDecoration(
                  hintText: "ADDRESS",
                  labelText: "ADDRESS",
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
              maxLines: 1,
              keyboardType: TextInputType.text,
              style: Theme.of(context).textTheme.headlineMedium,
              controller: descriptionController,
              decoration: InputDecoration(
                  hintText: "DESCRIPTION",
                  labelText: "DESCRIPTION",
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
              maxLines: 1,
              keyboardType: TextInputType.text,
              style: Theme.of(context).textTheme.headlineMedium,
              controller: assignedController,
              decoration: InputDecoration(
                  hintText: "ASSIGNED",
                  labelText: "ASSIGNED",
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
              maxLines: 1,
              keyboardType: TextInputType.number,
              style: Theme.of(context).textTheme.headlineMedium,
              controller: noOfChildController,
              decoration: InputDecoration(
                  hintText: "NO OF CHILD",
                  labelText: "NO OF CHILD",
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
      ),
    );
  }

  Widget getSourceDropdown(List<AdminSetup> source) {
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
        items: source.asMap().entries.map((entry) {
          int idx = entry.key;
          AdminSetup item = entry.value;
          return DropdownMenuItem<int>(
            value: idx,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(
                item.name!,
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
            _selectedSource = source[value].name;
            _selectedSourceId = source[value].id;
            print(_selectedSource);
          });
        },
        value: source.indexWhere((element) => element.name == _selectedSource),
      ),
    );
  }

  Widget getReferenceDropdown(List<AdminSetup> reference) {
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
        items: reference.asMap().entries.map((entry) {
          int idx = entry.key;
          AdminSetup item = entry.value;
          return DropdownMenuItem<int>(
            value: idx,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(
                item.name!,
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
            _selectedReference = reference[value].name;
            _selectedReferenceId = reference[value].id;
            print(_selectedReference);
          });
        },
        value: reference.indexWhere((element) => element.name == _selectedReference),
      ),
    );
  }

  Widget getClassDropdown(List<AllClasses> classes) {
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
        items: classes.asMap().entries.map((entry) {
          int idx = entry.key;
          AllClasses item = entry.value;
          return DropdownMenuItem<int>(
            value: idx,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(
                item.className!,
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
            _selectedClass = classes[value].className;
            _selectedClassId = classes[value].classId;
            print(_selectedClass);
          });
        },
        value: classes.indexWhere((element) => element.className == _selectedClass),
      ),
    );
  }

  int? getSourceId<T>(String? source, T t) {
    int? id;
    for (var src in t as Iterable<AdminSetup>) {
      if (src.name == source) {
        id = src.id;
      }
    }

    return id;
  }

  int? getReferenceId<T>(String? ref, T t) {
    int? id;
    for (var reference in t as Iterable<AdminSetup>) {
      if (reference.name == ref) {
        id = reference.id;
      }
    }

    return id;
  }

  int? getClassId<T>(String? className, T t) {
    int? id;
    for (var classes in t as Iterable<AllClasses>) {
      if (classes.className == className) {
        id = classes.classId;
      }
    }

    return id;
  }

  void AddAdmissionQuery(String? schoolId) async {
    FormData formData;
    formData = FormData.fromMap({
      "name": nameController.text != null ? nameController.text : " ",
      "email": emailController.text != null ? emailController.text : " ",
      "phone": phoneController.text != null ? phoneController.text : " ",
      "address": addressController.text != null ? addressController.text : " ",
      "description":
          descriptionController.text != null ? descriptionController.text : " ",
      "date": _selectedDate != null ? _selectedDate : initDateTime,
      "next_follow_up_date":
          _selectedFollowupDate != null ? _selectedFollowupDate : initDateTime,
      "assigned":
          assignedController.text != null ? assignedController.text : " ",
      "reference_id": _selectedReferenceId,
      "source_id": _selectedSourceId,
      "no_of_child":
          noOfChildController.text != null ? noOfChildController.text : "0",
      "class": _selectedClassId,
      "school_id": _schoolId,
      "created_by": _id,
      "updated_by": _id,
    });

    print(InfixApi.postAdmissionQuery());
    print(formData.fields);
    response = await dio.post(
      InfixApi.postAdmissionQuery(),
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

  Future<AdminSetupList> fetchSourceList(dynamic schoolId) async {
    print(InfixApi.getAdminSetup(schoolId));
    final response = await http.get(Uri.parse(InfixApi.getAdminSetup(schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return AdminSetupList.fromJson(jsonData['data']['admin_setups']['3']);
    } else {
      throw Exception('failed to load');
    }
  }

  Future<AllClassesList> fetchClassList(dynamic schoolId) async {
    print(InfixApi.getAllClasses(schoolId));
    final response = await http.get(Uri.parse(InfixApi.getAllClasses(schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return AllClassesList.fromJson(jsonData['data']['classes']);
    } else {
      throw Exception('failed to load');
    }
  }

  Future<AdminSetupList> fetchReferenceList(dynamic schoolId) async {
    print(InfixApi.getAdminSetup(schoolId));
    final response = await http.get(Uri.parse(InfixApi.getAdminSetup(schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return AdminSetupList.fromJson(jsonData['data']['admin_setups']['4']);
    } else {
      throw Exception('failed to load');
    }
  }
}
