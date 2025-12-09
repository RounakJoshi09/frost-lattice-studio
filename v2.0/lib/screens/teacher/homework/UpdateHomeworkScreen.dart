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

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/TeacherSubject.dart';

class UploadHomeworkScreen extends StatefulWidget {
  @override
  dynamic homeworkId;
  String? description;
  String? homeworkDate;
  String? submissionDate;
  String? marks;
  dynamic classId;
  dynamic sectionId;
  dynamic subjectId;
  String? subjectName;
  UploadHomeworkScreen({
    this.homeworkDate,
    this.classId,
    this.description,
    this.homeworkId,
    this.marks,
    this.sectionId,
    this.subjectId,
    this.submissionDate,
    this.subjectName,
  });
  _UploadHomeworkScreenState createState() => _UploadHomeworkScreenState(
        homeworkId,
        classId,
        subjectId,
        sectionId,
        description!,
        marks!,
        subjectName,
        homeworkDate,
        submissionDate,
      );
}

class _UploadHomeworkScreenState extends State<UploadHomeworkScreen> {
  String? _id;
  int? classId;
  int? subjectId;
  int? sectionId;
  int? homeworkId;
  String? _selectedClass;
  String? _selectedSection;
  String? _selectedSubject;
  String? _selectedaAssignDate;
  String? _selectedSubmissionDate;
  String? currentSubject;
  String marks = "0";
  String description = "";
  TextEditingController markController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  Future<SubjectClassList>? classes;
  Future<SubjectSectionList>? sections;
  Future<TeacherSubjectList>? subjects;
  TeacherSubjectList? subjectList;
  late DateTime date;
  String maxDateTime = '2031-11-25';
  String initDateTime = '2019-05-17';
  String _format = 'yyyy-MMMM-dd';
  DateTime? _dateTime;
  DateTimePickerLocale _locale = DateTimePickerLocale.en_us;
  File? _file;
  bool isResponse = false;
  Response? response;
  Dio dio = new Dio();
  String? _token;
  final _formKey = GlobalKey<FormState>();
  String? _schoolId;

  _UploadHomeworkScreenState(
      this.homeworkId,
      this.classId,
      this.subjectId,
      this.sectionId,
      this.description,
      this.marks,
      this.currentSubject,
      this._selectedaAssignDate,
      this._selectedSubmissionDate) {
    print(homeworkId);
    print("Class Id $classId");
    print("Section Id $sectionId");
    print("SubjectId $subjectId");
    print("Subject Name $currentSubject");
    print("Marks $marks");
    print("Description $description");

    markController.text = marks;
    descriptionController.text = description;
  }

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
            classes = getAllClass(int.parse(_id!), int.parse(_schoolId!));
            //   print("The Class ${getClassName(classes, classId)}");
            classes!.then((value) {
              _selectedClass = value.classes
                  .firstWhere((element) => element.id == classId)
                  .name;
              classId = classId;
              sections = getAllSection(
                  int.parse(_id!), classId, int.parse(_schoolId!));
              sections!.then((sectionValue) {
                sectionValue.sections = sectionValue.sections
                    .where((sec) => sec.classId == classId)
                    .toList();

                final name = Set();
                sectionValue.sections
                    .retainWhere((element) => name.add(element.sectionName));
                _selectedSection = sectionValue.sections
                    .firstWhere((element) => element.sectionId == sectionId)
                    .sectionName;
                sectionId = sectionId;
                subjects =
                    getAllSubject(int.parse(_id!), int.parse(_schoolId!));

                subjects!.then((subVal) {
                  subjectList = subVal;
                  subVal.subjects = subVal.subjects
                      .where((sub) =>
                          sub.classId == classId && sub.sectionId == sectionId)
                      .toList();

                  print("ClassID $classId");
                  print("SectionId $sectionId");
                  if (subVal.subjects.isEmpty == false) {
                    setState(() {
                      subjectId = subjectId;
                      _selectedSubject = currentSubject;
                    });
                    subVal.subjects.forEach((object) {
                      print("Subject Name: ${object.subjectName}");
                      print("Subject Id: ${object.subjectId}");
                      print("Subject Code: ${object.subjectCode}");
                      print("Subject Type: ${object.subjectType}");
                    });

                    print("SELECTED SUBJECT $_selectedSubject");
                  } else {
                    return Center(child: CupertinoActivityIndicator());
                  }
                  print("SELECTED SUBJECT $_selectedSubject");
                });
                // subjects.then((subVal) {
                //   setState(() {
                //     subjectList = subVal;
                //     subjectId = subVal.subjects[0].subjectId;
                //     _selectedSubject = subVal.subjects[0].subjectName;
                //     print("SELECTED SUBJECT $_selectedSubject");
                //   });
                // });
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
          title: 'Update Homework',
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
                String mark = markController.text;
                String description = descriptionController.text;

                if (mark.isNotEmpty && description.isNotEmpty) {
                  setState(() {
                    isResponse = true;
                  });
                  uploadHomework(_schoolId);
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
            child: FutureBuilder<SubjectClassList>(
              future: classes,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return ListView(
                    children: <Widget>[
                      getClassDropdown(
                          snapshot.data!.classes, int.parse(_schoolId!)),
                      FutureBuilder<SubjectSectionList>(
                        future: sections,
                        builder: (context, secSnap) {
                          if (secSnap.hasData) {
                            print("ClassID $classId");
                            print("SectionId $sectionId");
                            // if (secSnap.data.sections.isEmpty == false) {
                            //   sectionId = secSnap.data.sections[0].sectionId;
                            //   _selectedSection =secSnap.data.sections[0].sectionName;
                            //   print("SELECTED SUBJECT $_selectedSubject");
                            // } else {
                            //   return Center(
                            //       child: CupertinoActivityIndicator());
                            // }
                            return getSectionDropdown(secSnap.data!.sections,
                                int.parse(_schoolId!), classId);
                          } else {
                            return Center(child: CupertinoActivityIndicator());
                          }
                        },
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      FutureBuilder<TeacherSubjectList>(
                        future: subjects,
                        builder: (context, subSnap) {
                          if (subSnap.hasData) {
                            return getSubjectDropdown(subSnap.data!.subjects);
                          } else {
                            return Center(child: CupertinoActivityIndicator());
                          }
                        },
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: InkWell(
                          onTap: () {
                            DatePicker.showDatePicker(
                              context,
                              pickerTheme: DateTimePickerTheme(
                                confirm: Text('Done',
                                    style: TextStyle(color: Colors.red)),
                                cancel: Text('cancel',
                                    style: TextStyle(color: Colors.cyan)),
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
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12.0, vertical: 16.0),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade400),
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    _selectedaAssignDate == null
                                        ? 'Assign Date'
                                        : _selectedaAssignDate!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium!
                                        .copyWith(
                                            fontSize: ScreenUtil().setSp(15)),
                                  ),
                                ),
                                Icon(
                                  Icons.calendar_today,
                                  color: Colors.grey.shade600,
                                  size: ScreenUtil().setSp(20),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: InkWell(
                          onTap: () {
                            DatePicker.showDatePicker(
                              context,
                              pickerTheme: DateTimePickerTheme(
                                confirm: Text('Done',
                                    style: TextStyle(color: Colors.red)),
                                cancel: Text('cancel',
                                    style: TextStyle(color: Colors.cyan)),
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
                                    _selectedSubmissionDate =
                                        '${_dateTime!.year}-${getAbsoluteDate(_dateTime!.month)}-${getAbsoluteDate(_dateTime!.day)}';
                                  });
                                });
                              },
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12.0, vertical: 16.0),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade400),
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    _selectedSubmissionDate == null
                                        ? 'Submission Date'
                                        : _selectedSubmissionDate!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium!
                                        .copyWith(
                                            fontSize: ScreenUtil().setSp(15)),
                                  ),
                                ),
                                Icon(
                                  Icons.calendar_today,
                                  color: Colors.grey.shade600,
                                  size: ScreenUtil().setSp(20),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: InkWell(
                          onTap: () {
                            pickDocument();
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12.0, vertical: 16.0),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade400),
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    _file == null
                                        ? 'Select file'
                                        : _file!.path.split('\\').last.split('/').last,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium!
                                        .copyWith(
                                            fontSize: ScreenUtil().setSp(15)),
                                    maxLines: 2,
                                  ),
                                ),
                                Text('Browse',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium!
                                        .copyWith(
                                            decoration:
                                                TextDecoration.underline)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: TextFormField(
                          keyboardType: TextInputType.number,
                          style: Theme.of(context).textTheme.headlineMedium,
                          controller: markController,
                          decoration: InputDecoration(
                              hintText: "Mark",
                              labelText: "Mark",
                              labelStyle:
                                  Theme.of(context).textTheme.headlineMedium,
                              errorStyle: TextStyle(
                                  color: Colors.pinkAccent,
                                  fontSize: ScreenUtil().setSp(12)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade400),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade600),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade400),
                              )),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: TextFormField(
                          minLines: 4,
                          maxLines: 6,
                          keyboardType: TextInputType.multiline,
                          style: Theme.of(context).textTheme.headlineMedium,
                          controller: descriptionController,
                          decoration: InputDecoration(
                              hintText: "Description",
                              labelText: "Description",
                              labelStyle:
                                  Theme.of(context).textTheme.headlineMedium,
                              errorStyle: TextStyle(
                                  color: Colors.pinkAccent,
                                  fontSize: ScreenUtil().setSp(12)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade400),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade600),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade400),
                              )),
                        ),
                      ),
                    ],
                  );
                } else {
                  return Center(child: CupertinoActivityIndicator());
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget getClassDropdown(List<SubjectClasses> classes, int _schoolId) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(5.0),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: classes.map((item) {
          return DropdownMenuItem<String>(
            value: item.name,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 10),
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
            .copyWith(fontSize: ScreenUtil().setSp(14)),
        onChanged: (dynamic value) {
          setState(() {
            _selectedClass = value;
            classId = getClassCode(classes, value);
            sections = getAllSection(int.parse(_id!), classId, _schoolId);
            sections!.then((sectionValue) {
              sectionValue.sections = sectionValue.sections
                  .where((sec) => sec.classId == classId)
                  .toList();

              final name = Set();
              sectionValue.sections
                  .retainWhere((element) => name.add(element.sectionName));
              _selectedSection = sectionValue.sections[0].sectionName;
              sectionId = sectionValue.sections[0].sectionId;
              // sectionValue.sections.forEach((element) {
              //   if (element.classId == classId) {

              //   }
              // });
            });
            subjects = getAllSubject(int.parse(_id!), _schoolId);

            subjects!.then((subVal) {
              subjectList = subVal;
              subVal.subjects = subVal.subjects
                  .where((sub) =>
                      sub.classId == classId && sub.sectionId == sectionId)
                  .toList();

              print("ClassID $classId");
              print("SectionId $sectionId");
              if (subVal.subjects.isEmpty == false) {
                subjectId = subVal.subjects[0].subjectId;
                _selectedSubject = subVal.subjects[0].subjectName;
                subVal.subjects.forEach((object) {
                  print("Subject Name: ${object.subjectName}");
                  print("Subject Id: ${object.subjectId}");
                  print("Subject Code: ${object.subjectCode}");
                  print("Subject Type: ${object.subjectType}");
                });

                print("SELECTED SUBJECT $_selectedSubject");
              } else {
                return Center(child: CupertinoActivityIndicator());
              }
              print("SELECTED SUBJECT $_selectedSubject");
            });
            debugPrint('User select $classId');
          });
        },
        value: _selectedClass,
          ),
        ),
      ),
    );
  }

  Widget getSectionDropdown(
      List<SubjectSection> sectionlist, int _schoolId, int? classId) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(5.0),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: sectionlist.map((item) {
          return DropdownMenuItem<String>(
            value: item.sectionName,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 10),
              child: Text(item.sectionName!,
                  style: Theme.of(context).textTheme.headlineMedium),
            ),
          );
        }).toList(),
        style: Theme.of(context)
            .textTheme
            .headlineMedium!
            .copyWith(fontSize: ScreenUtil().setSp(15.0)),
        onChanged: (dynamic value) {
          setState(() {
            _selectedSection = value;

            sectionId = getCode(sectionlist, value);
            subjects = getAllSubject(int.parse(_id!), _schoolId);

            subjects!.then((subVal) {
              subjectList = subVal;
              subVal.subjects = subVal.subjects
                  .where((sub) =>
                      sub.classId == classId && sub.sectionId == sectionId)
                  .toList();

              print("ClassID $classId");
              print("SectionId $sectionId");
              if (subVal.subjects.isEmpty == false) {
                subjectId = subVal.subjects[0].subjectId;
                _selectedSubject = subVal.subjects[0].subjectName;
                subVal.subjects.forEach((object) {
                  print("Subject Name: ${object.subjectName}");
                  print("Subject Id: ${object.subjectId}");
                  print("Subject Code: ${object.subjectCode}");
                  print("Subject Type: ${object.subjectType}");
                });

                print("SELECTED SUBJECT $_selectedSubject");
              } else {
                return Center(child: CupertinoActivityIndicator());
              }
              print("SELECTED SUBJECT $_selectedSubject");
            });
            debugPrint('User select $sectionId');
          });
        },
        value: _selectedSection,
          ),
        ),
      ),
    );
  }

  Widget getSubjectDropdown(List<TeacherSubject> subjectList) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(5.0),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: subjectList.map((item) {
          return DropdownMenuItem<String>(
            value: item.subjectName,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 10),
              child: Text(
                item.subjectName!,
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
          setState(() {
            _selectedSubject = value;
            subjectId = getSubjectId(subjectList, value);
            debugPrint('User select $subjectId');
          });
        },
        value: _selectedSubject,
          ),
        ),
      ),
    );
  }

  void uploadHomework(String? schoolId) async {
    FormData formData;
    print("Class : $classId");
    print("Section : $sectionId");
    print("Subject : $subjectId");
    print("Assign Date : $_selectedaAssignDate");
    print("Submision Date :  $_selectedSubmissionDate");
    print("Description ${descriptionController.text}");
    print("created_by: $_id");
    print("marks: ${markController.text}");
    print("id: $homeworkId");

    formData = _file == null
        ? FormData.fromMap({
            "class": '$classId',
            "section": '$sectionId',
            "subject": '$subjectId',
            "assign_date": _selectedaAssignDate,
            "submission_date": _selectedSubmissionDate,
            "description": descriptionController.text,
            "user_id": _id,
            "marks": markController.text,
            "id": homeworkId,
          })
        : FormData.fromMap({
            "class": '$classId',
            "section": '$sectionId',
            "subject": '$subjectId',
            "assign_date": _selectedaAssignDate,
            "submission_date": _selectedSubmissionDate,
            "description": descriptionController.text,
            "user_by": _id,
            "marks": markController.text,
            "id": homeworkId,
            "homework_file": await MultipartFile.fromFile(_file!.path),
          });
    print(InfixApi.updateHomework(_schoolId));
    print(_token);
    response = await dio.post(
      InfixApi.updateHomework(_schoolId),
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
      print(response);
      // print(response.statusCode);
      // final errorMessage = DioExceptions.fromDioError(e).toString();
      // print(errorMessage);
      // Utils.showToast(errorMessage);
      // Navigator.of(context).pop();
      // Navigator.of(context).pop();
    });
    print(response!.statusCode);
    if (response!.statusCode == 200) {
      //print(response.data);
      Utils.showToast('Upload successful');
      sentNotificationToSection(classId, sectionId);
      Navigator.pop(context);
    }
  }

  // getClassName<T>(T t, int id) {
  //   print("ABCD");
  //   String className;
  //   for (var cls in t) {
  //     if (cls.id == id) {
  //       className = cls.name;
  //       break;
  //     }
  //   }
  //   print("THE CLASS $className");
  //   return className;
  // }

  getClassCode<T>(T t, String? title) {
    int? code;
    for (var cls in t as Iterable<SubjectClasses>) {
      if (cls.name == title) {
        code = cls.id;
        break;
      }
    }
    return code;
  }

  // getSectionName<T>(T t, int id) {
  //   String? sectionName;
  //   for (var cls in t as Iterable<_>) {
  //     if (cls.sectionId == id) {
  //       sectionName = cls.sectionName;
  //       break;
  //     }
  //   }
  //   return sectionName;
  // }

  int? getCode<T>(T t, String? title) {
    int? code;
    for (var cls in t as Iterable<SubjectSection>) {
      if (cls.sectionName == title) {
        code = cls.sectionId;
        break;
      }
    }
    return code;
  }

  Future<SubjectClassList> getAllClass(int id, int schoolId) async {
    print(InfixApi.getSubjectClassesById(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getSubjectClassesById(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return SubjectClassList.fromJson(
          jsonData['data']['teacher_subject_classes']);
    } else {
      throw Exception('Failed to load');
    }
  }

  Future<SubjectSectionList> getAllSection(
      int id, int? classId, int schoolId) async {
    print(InfixApi.getSubjectClassesById(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getSubjectClassesById(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return SubjectSectionList.fromJson(
          jsonData['data']['teacher_subject_classes']);
    } else {
      throw Exception('Failed to load');
    }
  }

  Future<TeacherSubjectList> getAllSubject(int id, int schoolId) async {
    print(InfixApi.getTeacherSubject(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getTeacherSubject(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return TeacherSubjectList.fromJson(jsonData['data']['subjectsName']);
    } else {
      throw Exception('Failed to load');
    }
  }

  int? getSubjectId<T>(T t, String? subject) {
    int? code;
    for (var s in t as Iterable<TeacherSubject>) {
      if (s.subjectName == subject) {
        code = s.subjectId;
      }
    }
    print('CODE: $code');
    return code;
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
      } else {
        Utils.showToast('Cancelled');
      }
    } catch (e) {
      print('Error picking file: $e');
      Utils.showToast('Error selecting file');
    }
  }

  void sentNotificationToSection(int? classCode, int? sectionCode) async {
    final response = await http.get(Uri.parse(
        InfixApi.sentNotificationToSection(
            'Homework',
            'New homework has been uploaded',
            '$classCode',
            '$sectionCode',
            '$_schoolId')));
    if (response.statusCode == 200) {}
  }
}
