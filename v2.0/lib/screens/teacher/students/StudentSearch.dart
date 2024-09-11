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
import 'package:infixedu/utils/model/Classes.dart';
import 'package:infixedu/utils/model/Section.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';
import 'StudentListScreen.dart';

// ignore: must_be_immutable
class StudentSearch extends StatefulWidget {
  String? status;

  StudentSearch({this.status});

  @override
  _StudentSearchState createState() => _StudentSearchState(status: status);
}

class _StudentSearchState extends State<StudentSearch> {
  String? _id;
  dynamic classId;
  dynamic sectionId;
  TextEditingController nameController = TextEditingController();
  TextEditingController rollController = TextEditingController();
  TextEditingController admissionController = TextEditingController();
  String? _selectedClass;
  String? _selectedSection;
  Future<ClassList>? classes;
  Future<ClassList>? sections;
  String? url;
  String? status;
  String? _token;
  String? _schoolId;
  _StudentSearchState({this.status});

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

            classes!.then((value) {
              final uniqueClass = Set();
              value.classes
                  .retainWhere((element) => uniqueClass.add(element.className));
              _selectedClass = value.classes[0].className;
              classId = value.classes[0].classId;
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
            : CustomAppBarWidget(title: 'Search'),
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: FutureBuilder<ClassList>(
              future: classes,
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data!.classes.length > 0) {
                  return ListView(
                    children: <Widget>[
                      getClassDropdown(snapshot.data!.classes),
                      FutureBuilder<ClassList>(
                        future: sections,
                        builder: (context, secSnap) {
                          if (secSnap.hasData) {
                            return getSectionDropdown(secSnap.data!.classes);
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
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color: Colors.blue), // Default border color
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color:
                                      Colors.green), // Color when not focused
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color: Colors.purple), // Color when focused
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color: Colors
                                      .pinkAccent), // Color when there's an error
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color: Colors
                                      .red), // Color when focused with an error
                            ),
                          ),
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
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color: Colors.blue), // Default border color
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color: Colors.teal), // Color when not focused
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color: Colors.indigo), // Color when focused
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color: Colors
                                      .pinkAccent), // Color when there's an error
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color: Colors
                                      .red), // Color when focused with an error
                            ),
                          ),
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
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color: Colors.blue), // Default border color
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color: Colors.cyan), // Color when not focused
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color:
                                      Colors.deepPurple), // Color when focused
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color: Colors
                                      .pinkAccent), // Color when there's an error
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color: Colors
                                      .red), // Color when focused with an error
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                } else if (snapshot.hasData &&
                    snapshot.data!.classes.length == 0) {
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
//
//                          if (!name.isEmpty) {
//                            Utils.showToast('$name');
//                            Navigator.push(
//                                context,
//                                ScaleRoute(
//                                    page: StudentListScreen(
//                                  name: name,
//                                )));
//                          } else if (!roll.isEmpty) {
//                            Utils.showToast('$roll');
//                            Navigator.push(
//                                context,
//                                ScaleRoute(
//                                    page: StudentListScreen(
//                                  roll: roll,
//                                )));
//                          } else {
//                            Navigator.push(
//                                context,
//                                ScaleRoute(
//                                    page: StudentListScreen(
//                                  classCode: classId,
//                                  sectionCode: sectionId,
//                                )));
//                          }
          },
        ),
      ),
    );
  }

  Widget getClassDropdown(List<Classes> classes) {
    return Builder(builder: (context) {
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
              .copyWith(fontSize: ScreenUtil().setSp(15)),
          onChanged: (dynamic value) {
            setState(() {
              _selectedClass = value;
              classId = getClassCode(classes, value);
              print("CLass Id $classId");
              // final uniqueClass = Set();
              // value.classes
              //     .retainWhere((element) => uniqueClass.add(element.name));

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
                url = InfixApi.getStudentByClassAndSection(
                    classId, sectionId, _schoolId.toString());
              });
              debugPrint('User select class $classId');
            });
          },
          value: _selectedClass,
        ),
      );
    });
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
              child: Text(
                item.sectionName ?? "",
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
            _selectedSection = value;

            sectionId = getSectionCode(sectionlist, value);

            // sections =
            //     getAllSection(int.parse(_id), classId, int.parse(_schoolId));

            debugPrint('User select section $sectionId');
          });
        },
        value: _selectedSection,
      ),
    );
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
}
