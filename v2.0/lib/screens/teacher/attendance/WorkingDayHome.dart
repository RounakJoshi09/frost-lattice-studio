// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;
import 'package:infixedu/screens/teacher/attendance/WorkingDayListScreen.dart';

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/Classes.dart';
import 'package:infixedu/utils/model/Section.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

// ignore: must_be_immutable
class WorkingDayHome extends StatefulWidget {
  WorkingDayHome();

  @override
  _WorkingDayHomeState createState() => _WorkingDayHomeState();
}

class _WorkingDayHomeState extends State<WorkingDayHome> {
  String? _id;
  dynamic classId;
  dynamic sectionId;
  TextEditingController nameController = TextEditingController();
  TextEditingController rollController = TextEditingController();
  TextEditingController admissionController = TextEditingController();
  String? _selectedClass;
  String? _selectedSection;
  // dynamic _selectedClassId;
  // dynamic _selectedSectionId;
  Future<ClassList>? classes;
  Future<ClassList>? sections;
  String? url;
  String? status;
  String? _token;
  String? _schoolId;
  _WorkingDayHomeState();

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
        appBar: CustomAppBarWidget(title: 'Working Days'),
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
            url = InfixApi.getStudentByClassAndSection(
                classId, sectionId, _schoolId);
            print('URL: $url');
            Navigator.push(
                context,
                ScaleRoute(
                    page: WorkingDayListScreen(
                        class_id: classId,
                        section_id: sectionId,
                        school_id: _schoolId,
                        sectionName: _selectedSection)));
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
    print(InfixApi.getClassById(id, schoolId));
    response = await http.get(Uri.parse(InfixApi.getClassById(id, schoolId)),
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
}
