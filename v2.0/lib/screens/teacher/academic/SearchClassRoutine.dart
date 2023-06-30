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
import 'package:infixedu/utils/model/SubjectClasses.dart';
import 'package:infixedu/utils/model/SubjectSection.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';
import 'RoutineListScreen.dart';

class SearchRoutineScreen extends StatefulWidget {
  @override
  _SearchRoutineScreenState createState() => _SearchRoutineScreenState();
}

class _SearchRoutineScreenState extends State<SearchRoutineScreen> {
  String? _id;
  int? classId;
  int? sectionId;
  String? _selectedClass;
  String? _selectedSection;
  Future<SubjectClassList>? classes;
  Future<SubjectSectionList>? sections;
  String? _token;
  String? _schoolId;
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
              _selectedClass = value.classes[0].name;
              classId = value.classes[0].id;
              sections =
                  getAllSection(int.parse(_id!), classId, int.parse(_schoolId!));
              sections!.then((sectionValue) {
                sectionValue.sections = sectionValue.sections
                    .where((sec) => sec.classId == classId)
                    .toList();

                final name = Set();
                sectionValue.sections
                    .retainWhere((element) => name.add(element.sectionName));
                _selectedSection = sectionValue.sections[0].sectionName;
                sectionId = sectionValue.sections[0].sectionId;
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
      statusBarColor: Colors.indigo, //or set color with: Color(0xFF0000FF)
    ));

    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(title: 'Search routine'),
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: FutureBuilder<SubjectClassList>(
              future: classes,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return ListView(
                    children: <Widget>[
                      getClassDropdown(snapshot.data!.classes),
                      FutureBuilder<SubjectSectionList>(
                        future: sections,
                        builder: (context, secSnap) {
                          if (secSnap.hasData) {
                            return getSectionDropdown(secSnap.data!.sections);
                          } else {
                            return Center(child: CupertinoActivityIndicator());
                          }
                        },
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
            padding: EdgeInsets.all(20),
            child: Container(
              alignment: Alignment.center,
              width: MediaQuery.of(context).size.width,
              height: 50.0,
              decoration: Utils.gradientBtnDecoration,
              child: Text(
                "Search",
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.white, fontSize: ScreenUtil().setSp(16)),
              ),
            ),
          ),
          onTap: () {
            Navigator.push(
                context, ScaleRoute(page: StudentRoutine(classId, sectionId)));
          },
        ),
      ),
    );
  }

  Widget getClassDropdown(List<SubjectClasses> classes) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0),
      child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: classes.map((item) {
          return DropdownMenuItem<String>(
            value: item.name,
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
            .copyWith(fontSize: ScreenUtil().setSp(15)),
        onChanged: (dynamic value) {
          setState(() {
            _selectedClass = value;

            classId = getClassCode(classes, value);
            sections =
                getAllSection(int.parse(_id!), classId, int.parse(_schoolId!));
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
            debugPrint('User select $classId');
          });
        },
        value: _selectedClass,
      ),
    );
  }

  Widget getSectionDropdown(List<SubjectSection> sectionlist) {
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

            sectionId = getCode(sectionlist, value);

            debugPrint('User select $sectionId');
          });
        },
        value: _selectedSection,
      ),
    );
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
}
