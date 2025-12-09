// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/AllClass.dart';
import 'package:infixedu/utils/model/Classes.dart';
import 'package:infixedu/utils/model/Section.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

import '../../teacher/students/StudentListScreen.dart';
// import 'StudentListScreen.dart';

// ignore: must_be_immutable
class StudentProfileSearch extends StatefulWidget {
  String? status;

  StudentProfileSearch({this.status});

  @override
  _StudentProfileSearchState createState() =>
      _StudentProfileSearchState(status: status);
}

class _StudentProfileSearchState extends State<StudentProfileSearch> {
  String? _id;
  dynamic classId;
  dynamic sectionId;
  TextEditingController nameController = TextEditingController();
  TextEditingController rollController = TextEditingController();
  TextEditingController admissionController = TextEditingController();
  String? _selectedClass;
  String? _selectedSection;
  Future<AllClassesList>? allClassList;
  Future<ClassList>? classes;
  Future<SectionList>? sections;
  String? url;
  String? status;
  String? _token;
  String? _schoolId;
  _StudentProfileSearchState({this.status});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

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
            allClassList = fetchClassList(_schoolId);

            allClassList?.then((value) {
              _selectedClass = value.allClasses[0].className;
              classId = value.allClasses[0].classId;
              sections = getAllSection(
                  int.parse(_id!), classId, int.parse(_schoolId!));
              sections?.then((value) {
                sectionId = value.sections[0].id;
                _selectedSection = value.sections[0].name;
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
        appBar: status == 'attendance'
            ? CustomAppBarWidget(title: 'Attendance')
            : CustomAppBarWidget(title: 'Student Search'),
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: FutureBuilder<AllClassesList>(
              future: allClassList,
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data!.allClasses.length > 0) {
                  return ListView(
                    children: <Widget>[
                      getClassDropdown(snapshot.data!.allClasses),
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
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: TextFormField(
                          keyboardType: TextInputType.text,
                          style: Theme.of(context).textTheme.headlineMedium,
                          controller: nameController,
                          decoration: InputDecoration(
                              hintText: "Search by name",
                              labelText: "Name",
                              labelStyle:
                                  Theme.of(context).textTheme.headlineMedium,
                              errorStyle: TextStyle(
                                  color: Colors.pinkAccent, fontSize: 15.0),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(color: Colors.grey, width: 1.0),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(color: Color.fromARGB(255, 255, 190, 0), width: 1.5),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(color: Colors.grey, width: 1.0),
                              )),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: TextFormField(
                          keyboardType: TextInputType.text,
                          style: Theme.of(context).textTheme.headlineMedium,
                          controller: rollController,
                          decoration: InputDecoration(
                              hintText: "Search by roll",
                              labelText: "Roll",
                              labelStyle:
                                  Theme.of(context).textTheme.headlineMedium,
                              errorStyle: TextStyle(
                                  color: Colors.pinkAccent, fontSize: 15.0),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(color: Colors.grey, width: 1.0),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(color: Color.fromARGB(255, 255, 190, 0), width: 1.5),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(color: Colors.grey, width: 1.0),
                              )),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: TextFormField(
                          keyboardType: TextInputType.text,
                          style: Theme.of(context).textTheme.headlineMedium,
                          controller: admissionController,
                          decoration: InputDecoration(
                              hintText: "Search by Admission Number",
                              labelText: "Admission Number",
                              labelStyle:
                                  Theme.of(context).textTheme.headlineMedium,
                              errorStyle: TextStyle(
                                  color: Colors.pinkAccent, fontSize: 15.0),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(color: Colors.grey, width: 1.0),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(color: Color.fromARGB(255, 255, 190, 0), width: 1.5),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(color: Colors.grey, width: 1.0),
                              )),
                        ),
                      ),
                    ],
                  );
                } else if (snapshot.hasData &&
                    snapshot.data!.allClasses.length == 0) {
                  return Center(child: Utils.noInfoWidget('Class'));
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
                "Search",
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.white, fontSize: ScreenUtil().setSp(14)),
              ),
            ),
          ),
          onTap: () {
            String name = nameController.text;
            String roll = rollController.text;
            String admission = admissionController.text;
            if (name.isNotEmpty) {
              url = InfixApi.getStudentByName(name, _schoolId);
              Navigator.push(
                  context,
                  ScaleRoute(
                      page: StudentListScreen(
                    classCode: classId,
                    sectionCode: sectionId,
                    url: url,
                    status: status,
                    token: _token,
                  )));
            } else if (roll.isNotEmpty) {
              url = InfixApi.getStudentByRoll(roll, _schoolId);
              Navigator.push(
                  context,
                  ScaleRoute(
                      page: StudentListScreen(
                    classCode: classId,
                    sectionCode: sectionId,
                    url: url,
                    status: status,
                    token: _token,
                  )));
            } else if (admission.isNotEmpty) {
              url = InfixApi.getStudentByAdmission(admission, _schoolId);
              Navigator.push(
                  context,
                  ScaleRoute(
                      page: StudentListScreen(
                    classCode: classId,
                    sectionCode: sectionId,
                    url: url,
                    status: status,
                    token: _token,
                  )));
            } else {
              url = InfixApi.getStudentByClassAndSection(
                  classId, sectionId, _schoolId);
              print('URL: $url');
              Navigator.push(
                  context,
                  ScaleRoute(
                      page: StudentListScreen(
                    classCode: classId,
                    sectionCode: sectionId,
                    url: url,
                    status: status,
                    token: _token,
                  )));
            }

            //  if (!name.isEmpty) {
            //    Utils.showToast('$name');
            //    Navigator.push(
            //        context,
            //        ScaleRoute(
            //            page: StudentListScreen(
            //          name: name,
            //        )));
            //  } else if (!roll.isEmpty) {
            //    Utils.showToast('$roll');
            //    Navigator.push(
            //        context,
            //        ScaleRoute(
            //            page: StudentListScreen(
            //          roll: roll,
            //        )));
            //  } else {
            //    Navigator.push(
            //        context,
            //        ScaleRoute(
            //            page: StudentListScreen(
            //          classCode: classId,
            //          sectionCode: sectionId,
            //        )));
            //  }
          },
        ),
      ),
    );
  }

  Widget getClassDropdown(List<AllClasses> classes) {
    return Builder(builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(10.0),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: 'Class',
            labelStyle: Theme.of(context).textTheme.headlineMedium,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5.0),
              borderSide: BorderSide(color: Colors.grey, width: 1.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5.0),
              borderSide: BorderSide(color: Color.fromARGB(255, 255, 190, 0), width: 1.5),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5.0),
              borderSide: BorderSide(color: Colors.grey, width: 1.0),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton(
              isDense: true,
              isExpanded: true,
              items: classes.map((item) {
                return DropdownMenuItem<String>(
                  value: item.className,
                  child: Text(
                    item.className!,
                    style: Theme.of(context).textTheme.headlineMedium,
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
                  print("CLass Id $classId");

                  sections = getAllSection(
                      int.parse(_id!), classId, int.parse(_schoolId!));
                  sections!.then((sectionValue) {
                    setState(() {
                      _selectedSection = sectionValue.sections[0].name;
                      sectionId = sectionValue.sections[0].id;
                      url = InfixApi.getStudentByClassAndSection(
                          classId, sectionId, _schoolId.toString());
                    });
                  });
                  debugPrint('User select class $classId');
                });
              },
              value: _selectedClass,
            ),
          ),
        ),
      );
    });
  }

  Widget getSectionDropdown(List<Section> sectionlist) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Section',
          labelStyle: Theme.of(context).textTheme.headlineMedium,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5.0),
            borderSide: BorderSide(color: Colors.grey, width: 1.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5.0),
            borderSide: BorderSide(color: Color.fromARGB(255, 255, 190, 0), width: 1.5),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5.0),
            borderSide: BorderSide(color: Colors.grey, width: 1.0),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton(
            isDense: true,
            isExpanded: true,
            items: sectionlist.map((item) {
              return DropdownMenuItem<String>(
                value: item.name,
                child: Text(
                  item.name ?? "",
                  style: Theme.of(context).textTheme.headlineMedium,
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
              });
            },
            value: _selectedSection,
          ),
        ),
      ),
    );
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
    for (var cls in t as Iterable<AllClasses>) {
      if (cls.className == title) {
        code = cls.classId;
        break;
      }
    }
    return code;
  }

  Future<ClassList> getAllClass(int id, int schoolId) async {
    dynamic response;
    if (widget.status == 'attendance') {
      print(InfixApi.getClassById(id, schoolId));
      response = await http.get(Uri.parse(InfixApi.getClassById(id, schoolId)),
          headers: Utils.setHeader(_token.toString()));
    } else {
      print(InfixApi.getClassAndSubjectClassById(id, schoolId));
      response = await http.get(
          Uri.parse(InfixApi.getClassAndSubjectClassById(id, schoolId)),
          headers: Utils.setHeader(_token.toString()));
    }

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return ClassList.fromJson(jsonData['data']['teacher_classes']);
    } else {
      throw Exception('Failed to load');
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

  Future<SectionList> getAllSection(int id, int classId, int schoolId) async {
    print(InfixApi.getClassSectionById(id, classId, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getClassSectionById(id, classId, schoolId)),
        headers: Utils.setHeader(_token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return SectionList.fromJson(jsonData['data']['sections']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
