// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:flutter_cupertino_date_picker_fork/flutter_cupertino_date_picker_fork.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/Classes.dart';
import 'package:infixedu/utils/model/Section.dart';
import 'package:infixedu/utils/model/TeacherSubject.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';
import 'attendance/AttendanceStudentList.dart';

class SubAttendanceHome extends StatefulWidget {
  @override
  _SubAttendanceHomeState createState() => _SubAttendanceHomeState();
}

class _SubAttendanceHomeState extends State<SubAttendanceHome> {
  String? _id;
  int? classId;
  int? sectionId;
  int? subjectId;

  String? _selectedClass;
  String? _selectedSection;
  Future<ClassList>? classes;
  Future<SectionList>? sections;
  Future<TeacherSubjectList>? subjects;
  TeacherSubjectList? subjectList;
  DateTime? date;
  String? day, year, month;
  String? url;
  String? _selectedDate;
  String? _selectedSubject;
  late String maxDateTime;
  String minDateTime = '2019-01-01';
  String? _format;
  DateTimePickerLocale _locale = DateTimePickerLocale.en_us;
  String? _token;
  String? _schoolId;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    date = DateTime.now();
    maxDateTime = DateTime.now().toLocal().toString();

    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
      });
      Utils.getStringValue('id').then((value) {
        _id = value;
        Utils.getStringValue('schoolId').then((value) {
          setState(() {
            _schoolId = value;
            year = '${date!.year}';
            month = getAbsoluteDate(date!.month);
            day = getAbsoluteDate(date!.day);
            classes = getAllClass(int.parse(_id!), int.parse(_schoolId!));
            classes!.then((value) {
              _selectedClass = value.classes[0].className;
              classId = value.classes[0].classId;
              sections =
                  getAllSection(int.parse(_id!), classId, int.parse(_schoolId!));
              sections!.then((sectionValue) {
                _selectedSection = sectionValue.sections[0].name;
                sectionId = sectionValue.sections[0].id;
                subjects = getAllSubject(int.parse(_id!), int.parse(_schoolId!));
                subjects!.then((subVal) {
                  setState(() {
                    subjectList = subVal;
                    subjectId = subVal.subjects[0].subjectId;
                    _selectedSubject = subVal.subjects[0].subjectName;
                    print("SELECTED SUBJECT $_selectedSubject");
                  });
                });
                url = InfixApi.getStudentByClassAndSection(
                    classId, sectionId, _schoolId);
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
          title: 'Set Attendance',
        ),
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: FutureBuilder<ClassList>(
              future: classes,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return ListView(
                    children: <Widget>[
                      getClassDropdown(
                          snapshot.data!.classes, int.parse(_schoolId!)),

                      FutureBuilder<SectionList>(
                        future: sections,
                        builder: (context, secSnap) {
                          if (secSnap.hasData) {
                            return getSectionDropdown(secSnap.data!.sections);
                          } else {
                            return Center(child: CupertinoActivityIndicator());
                          }
                        },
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

                      // Padding(
                      //   padding: EdgeInsets.symmetric(horizontal: 10.0),
                      //   child: Row(
                      //     children: <Widget>[
                      //       Expanded(
                      //         child: Padding(
                      //           padding:
                      //               const EdgeInsets.only(left: 8.0, top: 8.0),
                      //           child: Text(
                      //             '$year - $month - $day',
                      //             style: Theme.of(context)
                      //                 .textTheme
                      //                 .headline4
                      //                 .copyWith(fontSize: 15.0),
                      //           ),
                      //         ),
                      //       ),
                      //       Icon(
                      //         Icons.calendar_today,
                      //         color: Colors.black12,
                      //         size: 20.0,
                      //       ),
                      //     ],
                      //   ),
                      // ),
                      InkWell(
                        onTap: () {
                          DatePicker.showDatePicker(
                            context,
                            pickerTheme: DateTimePickerTheme(
                              confirm: Text('Done',
                                  style: TextStyle(color: Colors.red)),
                              cancel: Text('cancel',
                                  style: TextStyle(color: Colors.cyan)),
                            ),
                            minDateTime: DateTime.parse(minDateTime),
                            maxDateTime: DateTime.parse(maxDateTime),
                            initialDateTime: date,
                            dateFormat: _format,
                            locale: _locale,
                            onClose: () => print("----- onClose -----"),
                            onCancel: () => print('onCancel'),
                            onChange: (dateTime, List<int> index) {
                              setState(() {
                                date = dateTime;
                                print(
                                    ' --onChange-- ${date!.year}-${getAbsoluteDate(date!.month)}-${getAbsoluteDate(date!.day)}');
                                _selectedDate =
                                    '${date!.year}-${getAbsoluteDate(date!.month)}-${getAbsoluteDate(date!.day)}';
                              });
                            },
                            onConfirm: (dateTime, List<int> index) {
                              setState(() {
                                date = dateTime;
                                print(
                                    ' --onConfirm-- ${date!.year}-${getAbsoluteDate(date!.month)}-${getAbsoluteDate(date!.day)}');
                                _selectedDate =
                                    '${date!.year}-${getAbsoluteDate(date!.month)}-${getAbsoluteDate(date!.day)}';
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
                                  padding: const EdgeInsets.only(
                                      left: 8.0, top: 8.0),
                                  child: Text(
                                    _selectedDate == null
                                        ? "$year-$month-$day"
                                        : _selectedDate!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium!
                                        .copyWith(
                                            fontSize: ScreenUtil().setSp(12)),
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.calendar_today,
                                color:
                                    Theme.of(context).textTheme.titleMedium!.color,
                                size: 20.0,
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
                    ],
                  );
                } else {
                  return Center(child: CupertinoActivityIndicator());
                }
              },
            ),
          ),
        ),
        bottomNavigationBar: GestureDetector(
          child: Padding(
            padding: EdgeInsets.all(10),
            child: Container(
              alignment: Alignment.center,
              width: MediaQuery.of(context).size.width,
              height: 50.0,
              decoration: Utils.gradientBtnDecoration,
              child: Text(
                "Continue",
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.white, fontSize: ScreenUtil().setSp(14)),
              ),
            ),
          ),
          onTap: () {
            print('CLASS: $classId');
            print('SECTION: $sectionId');
            print('URL: $url');
            print('DATE: $year-$month-$day');
            var passedDate =
                _selectedDate == null ? "$year-$month-$day" : _selectedDate;
            // print(passedDate);
            Navigator.push(
                context,
                ScaleRoute(
                    page: StudentListAttendance(
                  classCode: classId,
                  sectionCode: sectionId,
                  url: url,
                  date: passedDate,
                  token: _token,
                  schoolId: _schoolId,
                )));
          },
        ),
      ),
    );
  }

  Widget getClassDropdown(List<Classes> classes, int _schoolId) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0),
      child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: classes.map((item) {
          return DropdownMenuItem<String>(
            value: item.className,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(item.className!,
                  style: Theme.of(context).textTheme.headlineMedium),
            ),
          );
        }).toList(),
        style: Theme.of(context)
            .textTheme
            .headlineMedium!
            .copyWith(fontSize: ScreenUtil().setSp(15)),
        onChanged: (dynamic value) {
          setState(() {
            _selectedClass = value;

            classId = getClassCode(classes, value);

            sections = getAllSection(int.parse(_id!), classId, _schoolId);
            sections!.then((sectionValue) {
              _selectedSection = sectionValue.sections[0].name;
              sectionId = sectionValue.sections[0].id;
              url = InfixApi.getStudentByClassAndSection(
                  classId, sectionId, _schoolId.toString());
            });

            debugPrint('User select class $classId');
          });
        },
        value: _selectedClass,
      ),
    );
  }

  Widget getSectionDropdown(List<Section> sectionlist) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0),
      child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: sectionlist.map((item) {
          return DropdownMenuItem<String>(
            value: item.name,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child:
                  Text(item.name!, style: Theme.of(context).textTheme.headlineMedium),
            ),
          );
        }).toList(),
        style: Theme.of(context)
            .textTheme
            .headlineMedium!
            .copyWith(fontSize: ScreenUtil().setSp(15)),
        onChanged: (dynamic value) {
          setState(() {
            _selectedSection = value;

            sectionId = getSectionCode(sectionlist, value);

            url = InfixApi.getStudentByClassAndSection(
                classId, sectionId, _schoolId);

            debugPrint('User select section $sectionId');
          });
        },
        value: _selectedSection,
      ),
    );
  }

  String getAbsoluteDate(int date) {
    return date < 10 ? '0$date' : '$date';
  }

  int? getSectionCode<T>(T t, String? title) {
    int? code;
    for (var cls in t as Iterable<Section>) {
      if (cls.name == title) {
        code = cls.id;
        break;
      }
    }
    return code;
  }

  int? getClassCode<T>(T t, String? title) {
    int? code;
    for (var cls in t as Iterable<Classes>) {
      if (cls.className == title) {
        code = cls.classId;
        break;
      }
    }
    return code;
  }

  Future<ClassList> getAllClass(int id, int schoolId) async {
    print(InfixApi.getClassById(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getClassById(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return ClassList.fromJson(jsonData['data']['teacher_classes']);
    } else {
      throw Exception('Failed to load');
    }
  }

  Future<SectionList> getAllSection(int id, int? classId, int schoolId) async {
    print(InfixApi.getSectionById(id, classId, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getSectionById(id, classId, schoolId)),
        headers: Utils.setHeader(_token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return SectionList.fromJson(jsonData['data']['teacher_sections']);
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

  Widget getSubjectDropdown(List<TeacherSubject> subjectList) {
    subjectList.forEach((object) {
      print("Subject Name: ${object.subjectName}");
      print("Subject Id: ${object.subjectId}");
      print("Subject Code: ${object.subjectCode}");
      print("Subject Type: ${object.subjectType}");
    });
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 10),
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
        style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontSize: 15.0),
        onChanged: (dynamic value) {
          setState(() {
            _selectedSubject = value;
            subjectId = getSubjectId(subjectList, value);
            debugPrint('User select $subjectId');
          });
        },
        value: _selectedSubject,
      ),
    );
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
}
