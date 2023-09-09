// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:infixedu/screens/teacher/examination/ExamGradeStudentList.dart';
import 'package:infixedu/screens/teacher/examination/ExamMarksStudentList.dart';

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/Classes.dart';
import 'package:infixedu/utils/model/ExamSubject.dart';
import 'package:infixedu/utils/model/ExamType.dart';
import 'package:infixedu/utils/model/Section.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

class StudentExamMarksHome extends StatefulWidget {
  @override
  _StudentExamMarksHomeState createState() => _StudentExamMarksHomeState();
}

class _StudentExamMarksHomeState extends State<StudentExamMarksHome> {
  String? _id;
  int? classId;
  int? sectionId;
  String? _selectedClass;
  String? _selectedSection;
  String? _selectedSubjectType;
  dynamic coScholasticGradeId;
  Future<ClassList>? classes;
  Future<ClassList>? sections;
  Future<ExamTypeList>? examTypes;
  Future<ExamSubjectList>? examSubjectList;
  int showSubject = 0;
  String? url;
  String? _selectedSubject;
  int? _selectedSubjectId;
  String? _selectedExamType;
  int? _selectedExamTypeId;
  String? _token;
  String? _schoolId;
  bool? showExam;
  bool? showSection;
  @override
  void initState() {
    super.initState();

    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
      });
      Utils.getStringValue('id').then((value) {
        _id = value;
        Utils.getStringValue('schoolId').then((value) {
          setState(() {
            setState(() {
              showSection = false;
              showExam = false;
              showSubject = 0;
            });
            _schoolId = value;

            classes = getAllClass(int.parse(_id!), int.parse(_schoolId!));

            classes!.then((value) {
              final uniqueClass = Set();
              value.classes
                  .retainWhere((element) => uniqueClass.add(element.className));

              _selectedClass = value.classes[0].className;
              classId = value.classes[0].classId;

              examTypes = getAllExams(classId, _schoolId);
              examSubjectList = getAllExamSubject(classId, _schoolId);
              examTypes!.then((value) {
                _selectedExamType = value.examTypes[0].exam_title;
                _selectedExamTypeId = value.examTypes[0].exam_type_id;
                examSubjectList!.then((value) {
                  setState(() {
                    value.examSubjects!.retainWhere(
                        (element) => element.examTypeId == _selectedExamTypeId);
                    _selectedSubject = value.examSubjects![0].subjectName;
                    _selectedSubjectId = value.examSubjects![0].subjectId;
                    _selectedSubjectType = value.examSubjects![0].subjectType;
                  });
                });
                setState(() {
                  showSubject = 1;
                  showExam = true;
                });
              });

              sections = getAllClass(int.parse(_id!), int.parse(_schoolId!));
              sections!.then((sectionValue) {
                sectionValue.classes = sectionValue.classes
                    .where((sec) => sec.classId == classId)
                    .toList();
                final set = Set();
                sectionValue.classes
                    .retainWhere((element) => set.add(element.sectionName));
                _selectedSection = sectionValue.classes[0].sectionName;
                sectionId = sectionValue.classes[0].sectionId;
                coScholasticGradeId = sectionValue.classes[0].coScholasticGrade;
                setState(() {
                  showSection = true;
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
          title: 'Marks Register',
        ),
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: false,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: FutureBuilder<ClassList>(
              future: classes,
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data!.classes.length > 0) {
                  return ListView(
                    children: <Widget>[
                      getClassDropdown(
                          snapshot.data!.classes, int.parse(_schoolId!)),
                      FutureBuilder<ClassList>(
                        future: sections,
                        builder: (context, secSnap) {
                          if (secSnap.hasData && showSection == true) {
                            return getSectionDropdown(secSnap.data!.classes);
                          } else {
                            return Center(child: CupertinoActivityIndicator());
                          }
                        },
                      ),
                      FutureBuilder<ExamTypeList>(
                          future: examTypes,
                          builder: (context, snapshot) {
                            if (snapshot.hasData &&
                                snapshot.data!.examTypes.length == 0) {
                              return Utils.noExamWidget();
                            } else if (snapshot.hasData && showExam == true) {
                              return getExamTypeDropdown(
                                  snapshot.data!.examTypes);
                            } else {
                              return Center(
                                  child: CupertinoActivityIndicator());
                            }
                          }),
                      FutureBuilder<ExamSubjectList>(
                          future: examSubjectList,
                          builder: (context, snapshot) {
                            if (snapshot.hasData &&
                                snapshot.data!.examSubjects!.length == 0) {
                              return Container();
                            } else if (snapshot.hasData && showSubject == 1) {
                              return getExamSubjectDropdown(
                                  snapshot.data!.examSubjects!);
                            } else {
                              return Center(
                                  child: CupertinoActivityIndicator());
                            }
                          }),
                    ],
                  );
                } else if (snapshot.hasData &&
                    snapshot.data!.classes.length == 0) {
                  return Center(
                    child: Utils.noInfoWidget('Classes'),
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
            print(
                'Subject : $_selectedSubject Subject Id: $_selectedSubjectId');
            print(
                'Exam Name : $_selectedExamType Exam Id: $_selectedExamTypeId');
            print('Subject_Type : $_selectedSubjectType ');
            _selectedSubjectType == 'C'
                ? Navigator.push(
                    context,
                    ScaleRoute(
                        page: ExamGradeStudentList(
                      classCode: classId,
                      sectionCode: sectionId,
                      examCode: _selectedExamTypeId,
                      subjectCode: _selectedSubjectId,
                      token: _token,
                      schoolId: _schoolId,
                      className: _selectedClass,
                      sectionName: _selectedSection,
                      examName: _selectedExamType,
                      subjectName: _selectedSubject,
                      coScholasticGrade: coScholasticGradeId,
                    )))
                : Navigator.push(
                    context,
                    ScaleRoute(
                        page: StudentListExamMarks(
                      classCode: classId,
                      sectionCode: sectionId,
                      examCode: _selectedExamTypeId,
                      subjectCode: _selectedSubjectId,
                      token: _token,
                      schoolId: _schoolId,
                      className: _selectedClass,
                      sectionName: _selectedSection,
                      examName: _selectedExamType,
                      subjectName: _selectedSubject,
                      coScholasticGrade: coScholasticGradeId,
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
            showSection = false;
            showExam = false;
            showSubject = 0;
          });
          setState(() {
            showSubject = 0;
            _selectedClass = value;

            classId = getClassCode(classes, value);
            coScholasticGradeId = getCoscholasticCode(classes, classId);
            print('Coscholastic Grade - ' + coScholasticGradeId.toString());
            sections = getAllClass(int.parse(_id!), _schoolId);
            sections!.then((sectionValue) {
              setState(() {
                sectionValue.classes = sectionValue.classes
                    .where((sec) => sec.classId == classId)
                    .toList();
                final set = Set();
                sectionValue.classes
                    .retainWhere((element) => set.add(element.sectionName));
                _selectedSection = sectionValue.classes[0].sectionName;
                sectionId = sectionValue.classes[0].sectionId;
                showSection = true;
              });
              examTypes = getAllExams(classId, _schoolId.toString());
              examSubjectList =
                  getAllExamSubject(classId, _schoolId.toString());
              examTypes!.then((value) {
                _selectedExamType = value.examTypes[0].exam_title;
                _selectedExamTypeId = value.examTypes[0].exam_type_id;
                examSubjectList!.then((value) {
                  setState(() {
                    value.examSubjects!.retainWhere(
                        (element) => element.examTypeId == _selectedExamTypeId);
                    _selectedSubject = value.examSubjects![0].subjectName;
                    _selectedSubjectId = value.examSubjects![0].subjectId;
                    _selectedSubjectType = value.examSubjects![0].subjectType;
                    setState(() {
                      showSubject = 1;
                      showExam = true;
                    });
                  });
                });
              });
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

  Widget getExamTypeDropdown(List<ExamType> examTypeList) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0),
      child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: examTypeList.map((item) {
          return DropdownMenuItem<String>(
            value: item.exam_title,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text('${item.exam_title}~${item.exam_group}',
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
            _selectedExamType = value;
            _selectedExamTypeId = getExamTypeCode(examTypeList, value);
            examSubjectList = getAllExamSubject(classId, _schoolId);
            showSubject = 0;
            examSubjectList!.then((value) {
              value.examSubjects!.retainWhere(
                  (element) => element.examTypeId == _selectedExamTypeId);
              showSubject = 1;
              _selectedSubject = value.examSubjects![0].subjectName;
              _selectedSubjectId =
                  getSubjectExamCode(value.examSubjects, _selectedSubject);
              _selectedSubjectType = value.examSubjects![0].subjectType;
            });

            print("Selected Exam $_selectedExamType");
            print("Selected Exam Type Code $_selectedExamTypeId");
            debugPrint('User select section $sectionId');
          });
        },
        value: _selectedExamType,
      ),
    );
  }

  Widget getExamSubjectDropdown(List<ExamSubject> examSubjectList) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0),
      child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: examSubjectList.map((item) {
          return DropdownMenuItem<String>(
            value: item.subjectName,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(item.subjectName!,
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
            _selectedSubject = value;
            _selectedSubjectId = getSubjectExamCode(examSubjectList, value);
            _selectedSubjectType =
                getSubjectType(examSubjectList, _selectedSubjectId);
            print("Selected Exam Subject $_selectedSubject");
            print("Selected Exam Subject Code $_selectedSubjectId");
            print("Selected Exam Subject Type $_selectedSubjectType");

            debugPrint('User select section $sectionId');
          });
        },
        value: _selectedSubject,
      ),
    );
  }

  Widget getSectionDropdown(List<Classes> sectionlist) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0),
      child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: sectionlist.map((item) {
          return DropdownMenuItem<String>(
            value: item.sectionName,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(item.sectionName!,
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

  int? getSubjectExamCode<T>(T t, String? title) {
    int? code;
    for (var sub in t as Iterable<ExamSubject>) {
      if (sub.subjectName == title) {
        code = sub.subjectId;
        break;
      }
    }
    return code;
  }

  String? getSubjectType<T>(T t, dynamic id) {
    String? subjectType;
    for (var sub in t as Iterable<ExamSubject>) {
      if (sub.subjectId == id) {
        subjectType = sub.subjectType;
        break;
      }
    }
    return subjectType;
  }

  int? getExamTypeCode<T>(T t, String? title) {
    int? code;
    for (var exam in t as Iterable<ExamType>) {
      if (exam.exam_title == title) {
        code = exam.exam_type_id;
        break;
      }
    }
    return code;
  }

  int? getSectionCode<T>(T t, String? title) {
    int? code;
    for (var cls in t as Iterable<Classes>) {
      if (cls.sectionName == title) {
        code = cls.sectionId;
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

  int? getCoscholasticCode<T>(T t, dynamic classId) {
    dynamic code;
    for (var cls in t as Iterable<Classes>) {
      if (cls.classId == classId) {
        code = cls.coScholasticGrade;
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

  Future<SectionList> getAllSection(int id, int classId, int schoolId) async {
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

  Future<ExamTypeList> getAllExams(int? classId, String? schoolId) async {
    print(InfixApi.getExamType(classId, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getExamType(classId, schoolId)),
        headers: Utils.setHeader(_token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      print(response.body);
      var jsonData = jsonDecode(response.body);

      return ExamTypeList.fromJson(jsonData['data']);
    } else {
      throw Exception('Failed to load');
    }
  }

  Future<ExamSubjectList> getAllExamSubject(
      int? classId, String? schoolId) async {
    print(InfixApi.getExamType(classId, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getExamType(classId, schoolId)),
        headers: Utils.setHeader(_token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      print(response.body);
      var jsonData = jsonDecode(response.body);

      return ExamSubjectList.fromJson(jsonData['data']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
