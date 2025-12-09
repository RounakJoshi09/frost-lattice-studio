// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;
import 'package:infixedu/screens/teacher/students/StudentListScreen.dart';

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/AllClass.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

// ignore: must_be_immutable
class SearchStudentScreen extends StatefulWidget {
  String? status;

  SearchStudentScreen({this.status});

  @override
  _SearchStudentScreenState createState() =>
      _SearchStudentScreenState(status: status);
}

class _SearchStudentScreenState extends State<SearchStudentScreen> {
  String? _id;
  dynamic classId;
  dynamic sectionId;
  TextEditingController nameController = TextEditingController();
  TextEditingController rollController = TextEditingController();
  TextEditingController admissionController = TextEditingController();
  String? _selectedClass;

  Future<AllClassesList>? classes;

  String? url;
  String? status;
  String? _token;
  String? _schoolId;
  _SearchStudentScreenState({this.status});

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
            _schoolId = value;

            classes = fetchClassList(int.parse(_schoolId!));

            classes!.then((value) {
              final uniqueClass = Set();
              value.allClasses
                  .retainWhere((element) => uniqueClass.add(element.className));
              _selectedClass = value.allClasses[0].className;
              classId = value.allClasses[0].classId;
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
            ? CustomAppBarWidget(title: 'Attendance search')
            : status == "gate_pass"
                ? CustomAppBarWidget(title: 'Gate Pass')
                : CustomAppBarWidget(title: 'Student search'),
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: FutureBuilder<AllClassesList>(
              future: classes,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return ListView(
                    children: <Widget>[
                      // getClassDropdown(snapshot.data.allClasses),
                      // SizedBox(
                      //   height: 5,
                      // ),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: TextFormField(
                          keyboardType: TextInputType.text,
                          style: Theme.of(context).textTheme.headlineMedium,
                          controller: nameController,
                          decoration: InputDecoration(
                              hintText: "Search by name",
                              labelText: "Name",
                              labelStyle: Theme.of(context).textTheme.headlineMedium,
                              errorStyle: TextStyle(
                                  color: Colors.pinkAccent, fontSize: 15.0),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(color: Colors.grey, width: 1.0),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2.0),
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
                              labelStyle: Theme.of(context).textTheme.headlineMedium,
                              errorStyle: TextStyle(
                                  color: Colors.pinkAccent, fontSize: 15.0),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(color: Colors.grey, width: 1.0),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2.0),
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
                              labelStyle: Theme.of(context).textTheme.headlineMedium,
                              errorStyle: TextStyle(
                                  color: Colors.pinkAccent, fontSize: 15.0),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(color: Colors.grey, width: 1.0),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2.0),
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
          },
        ),
      ),
    );
  }

  Widget getClassDropdown(List<AllClasses> classes) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 10),
      child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: classes.map((item) {
          return DropdownMenuItem<String>(
            value: item.className,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 10),
              child: Text(
                item.className!,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          );
        }).toList(),
        style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontSize: 15.0),
        onChanged: (dynamic value) {
          print(value);
          setState(() {
            _selectedClass = value;
            classId = getClassId(value, classes);
            print(_selectedClass);
          });
        },
        value: _selectedClass,
      ),
    );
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

  int? getClassCode<T>(T t, String title) {
    int? code;
    for (var cls in t as Iterable<AllClasses>) {
      if (cls.className == title) {
        code = cls.classId;
        break;
      }
    }
    return code;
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
}
