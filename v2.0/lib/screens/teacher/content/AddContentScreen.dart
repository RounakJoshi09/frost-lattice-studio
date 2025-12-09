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
import 'package:permission_handler/permission_handler.dart';

class AddContentScreeen extends StatefulWidget {
  @override
  _AddContentScreeenState createState() => _AddContentScreeenState();
}

class _AddContentScreeenState extends State<AddContentScreeen> {
  String? _id;
  int? classId;
  int? sectionId;
  String? _selectedClass;
  String? _selectedSection;
  String? _selectedContentType;
  String? _selectedaAssignDate;
  String? selectedSubject;
  int? selectedSubjectId;
  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  Future<SubjectClassList>? classes;
  Future<SubjectSectionList>? sections;
  // Future<TeacherSubjectList>? subjects;
  // TeacherSubjectList? subjectList;
  List<SubjectSection>? subjectList;
  List<SubjectSection>? initialSubjectList;
  late DateTime date;
  String maxDateTime = '2031-11-25';
  String initDateTime = '2019-05-17';
  String? _format;
  DateTime? _dateTime;
  DateTimePickerLocale _locale = DateTimePickerLocale.en_us;
  File? _file;
  bool isResponse = false;
  late Response response;
  bool showSectionDropdown = false;
  bool showSubjectDropdown = false;
  Dio dio = new Dio();
  var contentType = [
    'Homework',
    'Study material',
    'Syllabus',
    'Class Notes' //cn code
  ];
  String? radioStr = 'admin';
  int? allClasses = 0;

  String? _token;
  String? _schoolId;
  @override
  void initState() {
    super.initState();
    date = DateTime.now();
    initDateTime =
        '${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}';
    _dateTime = DateTime.parse(initDateTime);
    _selectedContentType = contentType[0];
    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
      });
    }).then((value) {
      Utils.getStringValue('id').then((value) {
        _id = value;
        Utils.getStringValue('schoolId').then((value) {
          setState(() {
            _schoolId = value;
            classes = getAllClass(int.parse(_id!), int.parse(_schoolId!));
            classes!.then((value) {
              _selectedClass = value.classes[0].name;
              classId = value.classes[0].id;
              sections = getAllSection(
                  int.parse(_id!), classId, int.parse(_schoolId!));
              sections!.then((sectionValue) {
                initialSubjectList = sectionValue.sections;
                sectionValue.sections = sectionValue.sections
                    .where((sec) => sec.classId == classId)
                    .toList();

                final name = Set();

                sectionValue.sections
                    .retainWhere((element) => name.add(element.sectionName));
                _selectedSection = sectionValue.sections[0].sectionName;
                sectionId = sectionValue.sections[0].sectionId;
                showSectionDropdown = true;
                final subjectName = Set();
                List<SubjectSection> tmpSubject = [];
                tmpSubject = initialSubjectList!
                    .where((element) =>
                        element.classId == classId &&
                        element.sectionId == sectionId)
                    .toList();

                tmpSubject.retainWhere(
                    (element) => subjectName.add(element.subjectName));

                setState(() {
                  subjectList = tmpSubject;
                  selectedSubject = subjectList![0].subjectName;
                  selectedSubjectId = subjectList![0].subjectId;
                  showSubjectDropdown = true;
                });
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
          title: 'Add Content',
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
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium!
                        .copyWith(color: Colors.white),
                  ),
                ),
              ),
              onTap: () {
                String title = titleController.text;
                String description = descriptionController.text;

                if (title.isNotEmpty &&
                    description.isNotEmpty &&
                    _file != null &&
                    _file!.path.isNotEmpty) {
                  setState(() {
                    isResponse = true;
                  });
                  uploadContent(_schoolId);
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
    return Column(
      children: <Widget>[
        Expanded(
          child: FutureBuilder<SubjectClassList>(
            future: classes,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return ListView(
                  children: <Widget>[
                    SizedBox(height: 20),
                    getContentTypeDropdown(),
                    SizedBox(height: 5),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: TextFormField(
                        keyboardType: TextInputType.text,
                        style: Theme.of(context).textTheme.headlineMedium,
                        controller: titleController,
                        decoration: InputDecoration(
                            hintText: "Title",
                            labelText: "Title",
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
                    SizedBox(
                      height: 5,
                    ),
                    FutureBuilder<SubjectClassList>(
                      future: classes,
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          if (snapshot.data?.classes.length == 0) {
                            return Center(
                              child: Text('No Classes Assigned',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium!
                                      .copyWith(fontSize: 15.0)),
                            );
                          }
                          return Column(
                            children: <Widget>[
                              // GestureDetector(
                              //   child: RadioListTile(
                              //     groupValue: allClasses,
                              //     title: Text("All Student",
                              //         style: Theme.of(context)
                              //             .textTheme
                              //             .headlineMedium!
                              //             .copyWith(fontSize: 15.0)),
                              //     value: 1,
                              //     onChanged: (dynamic val) {
                              //       setState(() {
                              //         allClasses = val;
                              //         print('ALL CLASS: $allClasses');
                              //       });
                              //     },
                              //     activeColor: Colors.purple,
                              //   ),
                              //   onTap: () {
                              //     setState(() {
                              //       if (allClasses == 0) {
                              //         allClasses = 1;
                              //       } else {
                              //         allClasses = 0;
                              //       }
                              //     });
                              //   },
                              // ),
                              Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Container(
                                  width: MediaQuery.of(context).size.width,
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12.0, vertical: 4.0),
                                  decoration: BoxDecoration(
                                    border:
                                        Border.all(color: Colors.grey.shade400),
                                    borderRadius: BorderRadius.circular(5.0),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton(
                                      elevation: 0,
                                      isExpanded: true,
                                      items: snapshot.data!.classes.map((item) {
                                        return DropdownMenuItem<String>(
                                          value: item.name,
                                          child: Text(item.name!),
                                        );
                                      }).toList(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium!
                                          .copyWith(fontSize: 15.0),
                                      onChanged: (dynamic value) {
                                    setState(() {
                                      showSectionDropdown = false;
                                      showSubjectDropdown = false;
                                    });
                                    setState(() {
                                      _selectedClass = value;
                                      classId = getClassCode(
                                          snapshot.data!.classes, value);
                                      sections = getAllSection(int.parse(_id!),
                                          classId, int.parse(_schoolId!));
                                      sections!.then((sectionValue) {
                                        sectionValue.sections = sectionValue
                                            .sections
                                            .where(
                                                (sec) => sec.classId == classId)
                                            .toList();
                                        final subjectName = Set();
                                        List<SubjectSection> tmpSubject = [];
                                        tmpSubject = sectionValue.sections
                                            .where((element) =>
                                                element.classId == classId &&
                                                element.sectionId == sectionId)
                                            .toList();
                                        tmpSubject.retainWhere((element) =>
                                            subjectName
                                                .add(element.subjectName));

                                        final name = Set();
                                        sectionValue.sections.retainWhere(
                                            (element) =>
                                                name.add(element.sectionName));
                                        _selectedSection = sectionValue
                                            .sections[0].sectionName;
                                        sectionId =
                                            sectionValue.sections[0].sectionId;
                                        // sectionValue.sections.forEach((element) {
                                        showSectionDropdown = true;
                                        //   if (element.classId == classId) {

                                        //   }
                                        // });
                                        setState(() {
                                          subjectList = tmpSubject;
                                          selectedSubject =
                                              tmpSubject[0].subjectName;
                                          selectedSubjectId = getSubjectCode(
                                              subjectList, selectedSubject);
                                        });
                                        showSubjectDropdown = true;
                                      });

                                        debugPrint('User select $classId');
                                      });
                                    },
                                    value: _selectedClass,
                                  ),
                                ),
                              ),
                            ),
                              FutureBuilder<SubjectSectionList>(
                                future: sections,
                                builder: (context, secSnap) {
                                  if (secSnap.hasData &&
                                      showSectionDropdown == true) {
                                    if (secSnap.data?.sections.length == 0) {
                                      return Text('No Secions Assigned',
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineMedium!
                                              .copyWith(fontSize: 15.0));
                                    }
                                    return Padding(
                                      padding: const EdgeInsets.all(10.0),
                                      child: Container(
                                        width: MediaQuery.of(context).size.width,
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 12.0, vertical: 4.0),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: Colors.grey.shade400),
                                          borderRadius:
                                              BorderRadius.circular(5.0),
                                        ),
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton(
                                            elevation: 0,
                                            isExpanded: true,
                                            items: secSnap.data!.sections
                                                .map((item) {
                                              return DropdownMenuItem<String>(
                                                value: item.sectionName,
                                                child: Text(item.sectionName!),
                                              );
                                            }).toList(),
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium!
                                                .copyWith(fontSize: 15.0),
                                            onChanged: (dynamic value) {
                                          setState(() {
                                            showSubjectDropdown = false;
                                          });
                                          setState(() {
                                            _selectedSection = value;

                                            sectionId = getCode(
                                                secSnap.data!.sections, value);

                                            debugPrint(
                                                'User select $sectionId');

                                            final subjectName = Set();
                                            List<SubjectSection>? tmpSubject =
                                                [];
                                            initialSubjectList!
                                                .forEach((element) {});
                                            tmpSubject = initialSubjectList!
                                                .where((element) =>
                                                    element.classId ==
                                                        classId &&
                                                    element.sectionId ==
                                                        sectionId)
                                                .toList();
                                            tmpSubject.retainWhere((element) =>
                                                subjectName
                                                    .add(element.subjectName));
                                            setState(() {
                                              subjectList = tmpSubject;
                                              selectedSubject =
                                                  tmpSubject![0].subjectName;
                                              selectedSubjectId =
                                                  getSubjectCode(subjectList,
                                                      selectedSubject);
                                            });

                                              showSubjectDropdown = true;
                                            });
                                          },
                                          value: _selectedSection,
                                        ),
                                      ),
                                    ),
                                  );
                                  } else {
                                    return Center(
                                        child: CupertinoActivityIndicator());
                                  }
                                },
                              ),
                              subjectList != null && showSubjectDropdown == true
                                  ? Padding(
                                      padding: const EdgeInsets.all(10.0),
                                      child: Container(
                                        width: MediaQuery.of(context).size.width,
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 12.0, vertical: 4.0),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: Colors.grey.shade400),
                                          borderRadius:
                                              BorderRadius.circular(5.0),
                                        ),
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton(
                                            elevation: 0,
                                            isExpanded: true,
                                            items: subjectList!.map((item) {
                                              return DropdownMenuItem<String>(
                                                value: item.subjectName,
                                                child: Text(item.subjectName!),
                                              );
                                            }).toList(),
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium!
                                                .copyWith(fontSize: 15.0),
                                            onChanged: (dynamic value) {
                                              setState(() {
                                                selectedSubject = value;
                                                selectedSubjectId =
                                                    getSubjectCode(
                                                        subjectList, value);
                                              });
                                            },
                                            value: selectedSubject,
                                          ),
                                        ),
                                      ),
                                    )
                                  : Center(child: CupertinoActivityIndicator())
                            ],
                          );
                        } else {
                          return Center(child: CupertinoActivityIndicator());
                        }
                      },
                    ),
                    // Padding(
                    //   padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    //   child: Text(
                    //     'Available for',
                    //     style: Theme.of(context)
                    //         .textTheme
                    //         .headlineMedium!
                    //         .copyWith(fontSize: ScreenUtil().setSp(12)),
                    //   ),
                    // ),
                    // RadioListTile(
                    //   groupValue: radioStr,
                    //   title: Text("All Admin",
                    //       style: Theme.of(context)
                    //           .textTheme
                    //           .headlineMedium!
                    //           .copyWith(fontSize: ScreenUtil().setSp(12))),
                    //   value: 'admin',
                    //   onChanged: (dynamic val) {
                    //     setState(() {
                    //       radioStr = val;
                    //       allClasses = 0;
                    //       print('ALL CLASS: $allClasses');
                    //     });
                    //   },
                    //   activeColor: Colors.purple,
                    //   selected: true,
                    //   dense: true,
                    // ),
                    // RadioListTile(
                    //   groupValue: radioStr,
                    //   title: Text("Student",
                    //       style: Theme.of(context)
                    //           .textTheme
                    //           .headlineMedium!
                    //           .copyWith(fontSize: ScreenUtil().setSp(12))),
                    //   value: 'student',
                    //   onChanged: (dynamic val) {
                    //     setState(() {
                    //       radioStr = val;
                    //       showAlertDialog(context);
                    //     });
                    //   },
                    //   activeColor: Colors.purple,
                    //   dense: true,
                    // ),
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
                                      : _file!.path.split('/').last,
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
                        minLines:
                            (MediaQuery.of(context).size.height / 120).floor(),
                        maxLines:
                            (MediaQuery.of(context).size.height / 120).floor(),
                        keyboardType: TextInputType.text,
                        style: Theme.of(context).textTheme.headlineMedium,
                        controller: descriptionController,
                        decoration: InputDecoration(
                            hintText: "Description",
                            labelText: "Description",
                            labelStyle:
                                Theme.of(context).textTheme.headlineMedium,
                            errorStyle: TextStyle(
                                color: Colors.pinkAccent, fontSize: 15.0),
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
    );
  }

  Widget getContentTypeDropdown() {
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
            items: contentType.map((item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              );
            }).toList(),
            style: Theme.of(context)
                .textTheme
                .headlineMedium!
                .copyWith(fontSize: 15.0),
            onChanged: (dynamic value) {
              setState(() {
                _selectedContentType = value;
                debugPrint('User select $_selectedContentType');
              });
            },
            value: _selectedContentType,
          ),
        ),
      ),
    );
  }

  void uploadContent(String? schoolId) async {
    // print(_token);
    print("Class $classId");
    print("Section $sectionId");
    print("SubjectId $selectedSubjectId");
    print("SchoolId $schoolId");
    print("Upload Date $_selectedaAssignDate");
    print("available_for $radioStr");
    print("description ${descriptionController.text}");
    print("all_classes $allClasses");
    print("content_title ${titleController.text}");
    print("content_file ${_file?.path}");
    String contentType =
        _selectedContentType!.toLowerCase().substring(0, 2) == "cl"
            ? "cn"
            : _selectedContentType!.toLowerCase().substring(0, 2) == 'ho'
                ? "as"
                : _selectedContentType!.toLowerCase().substring(0, 2);
    print("content_type ${contentType}");
    FormData formData = FormData.fromMap({
      "class": '$classId',
      "section": '$sectionId',
      "subject_id": selectedSubjectId,
      "upload_date": _selectedaAssignDate,
      "available_for": 'student',
      "description": descriptionController.text,
      // "created_by": '$_id',
      // "all_classes": Null,
      "content_title": titleController.text,
      "content_type": contentType,
      "content_file":
          await MultipartFile.fromFile(_file!.path, filename: _file!.path),
    });
    print(formData.fields);
    print(InfixApi.uploadContent(schoolId));
    response = await dio.post(
      InfixApi.uploadContent(schoolId),
      data: formData,
      options: Options(
        // contentType: Headers.formUrlEncodedContentType,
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
      print(e);
    });
    print('Status CODE # ${response.statusCode}');
    if (response.statusCode == 200) {
      Utils.showToast('Upload successful');
      sentNotificationTo(2);

      if (radioStr == 'admin') {
        sentNotificationTo(1);
      } else {
        //sentNotificationToSection(classId, sectionId);
        if (allClasses == 1) {
          sentNotificationTo(2);
        } else {
          sentNotificationToSection(classId, sectionId);
        }
      }
      Navigator.pop(context);
    }
  }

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

  int? getSubjectCode<T>(T t, String? title) {
    int? code;
    for (var cls in t as Iterable<SubjectSection>) {
      if (cls.subjectName == title) {
        code = cls.subjectId;
        break;
      }
    }
    return code;
  }

  Future<SubjectClassList> getAllClass(int id, int schoolId) async {
    print(_token);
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

  showAlertDialog(BuildContext context) {
    showDialog<void>(
      barrierDismissible: true,
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(0),
                  child: Container(
                    height: MediaQuery.of(context).size.height / 3,
                    width: MediaQuery.of(context).size.width,
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10.0, top: 20.0),
                      child: Scaffold(
                        backgroundColor: Colors.white,
                        body: FutureBuilder<SubjectClassList>(
                          future: classes,
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              return ListView(
                                children: <Widget>[
                                  // GestureDetector(
                                  //   child: RadioListTile(
                                  //     groupValue: allClasses,
                                  //     title: Text("All Student",
                                  //         style: Theme.of(context)
                                  //             .textTheme
                                  //             .headlineMedium!
                                  //             .copyWith(fontSize: 15.0)),
                                  //     value: 1,
                                  //     onChanged: (dynamic val) {
                                  //       setState(() {
                                  //         allClasses = val;
                                  //         print('ALL CLASS: $allClasses');
                                  //       });
                                  //     },
                                  //     activeColor: Colors.purple,
                                  //   ),
                                  //   onTap: () {
                                  //     setState(() {
                                  //       if (allClasses == 0) {
                                  //         allClasses = 1;
                                  //       } else {
                                  //         allClasses = 0;
                                  //       }
                                  //     });
                                  //   },
                                  // ),
                                  Container(
                                    width: MediaQuery.of(context).size.width,
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 10.0),
                                    child: DropdownButton(
                                      elevation: 0,
                                      isExpanded: true,
                                      items: snapshot.data!.classes.map((item) {
                                        return DropdownMenuItem<String>(
                                          value: item.name,
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                                left: 8.0),
                                            child: Text(item.name!),
                                          ),
                                        );
                                      }).toList(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium!
                                          .copyWith(fontSize: 15.0),
                                      onChanged: (dynamic value) {
                                        setState(() {
                                          _selectedClass = value;
                                          classId = getClassCode(
                                              snapshot.data!.classes, value);
                                          sections = getAllSection(
                                              int.parse(_id!),
                                              classId,
                                              int.parse(_schoolId!));
                                          sections!.then((sectionValue) {
                                            sectionValue.sections = sectionValue
                                                .sections
                                                .where((sec) =>
                                                    sec.classId == classId)
                                                .toList();

                                            final name = Set();
                                            sectionValue.sections.retainWhere(
                                                (element) => name
                                                    .add(element.sectionName));
                                            _selectedSection = sectionValue
                                                .sections[0].sectionName;
                                            sectionId = sectionValue
                                                .sections[0].sectionId;
                                            // sectionValue.sections.forEach((element) {
                                            //   if (element.classId == classId) {

                                            //   }
                                            // });
                                          });
                                          debugPrint('User select $classId');
                                        });
                                      },
                                      value: _selectedClass,
                                    ),
                                  ),
                                  FutureBuilder<SubjectSectionList>(
                                    future: sections,
                                    builder: (context, secSnap) {
                                      if (secSnap.hasData) {
                                        return Container(
                                          width:
                                              MediaQuery.of(context).size.width,
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 10.0),
                                          child: DropdownButton(
                                            elevation: 0,
                                            isExpanded: true,
                                            items: secSnap.data!.sections
                                                .map((item) {
                                              return DropdownMenuItem<String>(
                                                value: item.sectionName,
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          left: 8.0),
                                                  child:
                                                      Text(item.sectionName!),
                                                ),
                                              );
                                            }).toList(),
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium!
                                                .copyWith(fontSize: 15.0),
                                            onChanged: (dynamic value) {
                                              setState(() {
                                                _selectedSection = value;

                                                sectionId = getCode(
                                                    secSnap.data!.sections,
                                                    value);

                                                debugPrint(
                                                    'User select $sectionId');
                                              });
                                            },
                                            value: _selectedSection,
                                          ),
                                        );
                                      } else {
                                        return Center(
                                            child: Text("loading..."));
                                      }
                                    },
                                  ),
                                ],
                              );
                            } else {
                              return Center(child: Text("loading..."));
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                )
              ],
            );
          },
        );
      },
    );
  }

  String getAbsoluteDate(int date) {
    return date < 10 ? '0$date' : '$date';
  }

  Future pickDocument() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      setState(() {
        _file = File(result.files.single.path!);
      });
    } else {
      Utils.showToast('Cancelled');
    }
  }

  void sentNotificationToSection(int? classCode, int? sectionCode) async {
    final response = await http.get(Uri.parse(
        InfixApi.sentNotificationToSection(
            'Content',
            'New content request has come',
            '$classCode',
            '$sectionCode',
            '$_schoolId')));
    if (response.statusCode == 200) {}
  }

  void sentNotificationTo(int role) async {
    final response = await http.get(Uri.parse(InfixApi.sentNotificationForAll(
        role, 'Content', 'New content request has come')));
    if (response.statusCode == 200) {}
  }

  Future<bool> checkPermissions(BuildContext context) async {
    PermissionStatus permissionStatus = await Permission.storage.status;
    
    if (permissionStatus.isGranted) {
      print("Storage permission already granted");
      return true;
    }

    if (permissionStatus.isDenied) {
      permissionStatus = await Permission.storage.request();
      
      if (permissionStatus.isGranted) {
        print("Storage permission granted");
        return true;
      } else if (permissionStatus.isDenied) {
        print("Storage permission denied by user");
        return false;
      }
    }

    if (permissionStatus.isPermanentlyDenied) {
      showOpenSettingsDialog(context);
      return false;
    }

    return false;
  }

  void showOpenSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Permission Required'),
        content: Text(
            'Storage permission is required. Please enable it in app settings.'),
        actions: <Widget>[
          TextButton(
            child: Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: Text('Open Settings'),
            onPressed: () {
              openAppSettings();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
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
