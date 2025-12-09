// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/ClassExamList.dart';
import 'package:infixedu/utils/model/ClassExamSchedule.dart';
import 'package:infixedu/utils/widget/ExamRow.dart';

// ignore: must_be_immutable
class ScheduleScreen extends StatefulWidget {
  var id;
  var schoolId;
  ScheduleScreen({this.id, this.schoolId});

  @override
  _ScheduleScreenState createState() =>
      _ScheduleScreenState(id: id, schoolId: schoolId);
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  var _selected;

  Future<ClassExamList>? exams;
  Future<classExamScheduleList>? examlist;
  var id;
  dynamic code;
  String? schoolId;
  String? _token;

  _ScheduleScreenState({this.id, this.schoolId});

  @override
  void initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;
    });
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Utils.getStringValue('id').then((value) {
      setState(() {
        id = id != null ? id : value;
        exams = getAllClassExam(id, schoolId);
        examlist = getAllClassExamSchedule(id, code, schoolId);
        exams!.then((val) {
          _selected = val.exams.length != 0 ? val.exams[0].examName : '';
          code = val.exams.length != 0 ? val.exams[0].examId : 0;
          examlist = getAllClassExamSchedule(id, code, schoolId);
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
        appBar: CustomAppBarWidget(title: 'Schedule'),
        backgroundColor: Colors.white,
        body: FutureBuilder<ClassExamList>(
          future: exams,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              if (snapshot.data!.exams.length > 0) {
                return Column(
                  children: <Widget>[
                    getDropdown(snapshot.data!.exams),
                    SizedBox(
                      height: 15.0,
                    ),
                    Expanded(child: getExamList())
                  ],
                );
              } else {
                return Utils.noDataWidget();
              }
            } else {
              return Center(
                child: CupertinoActivityIndicator(),
              );
            }
          },
        ),
      ),
    );
  }

  Widget getDropdown(List<ClassExamName> exams) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0),
      child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: exams.map((item) {
          return DropdownMenuItem<String>(
            value: item.examName,
            child: Text(
              item.examName!,
              style: Theme.of(context).textTheme.titleMedium!.copyWith(),
            ),
          );
        }).toList(),
        style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontSize: 15.0),
        onChanged: (dynamic value) {
          setState(() {
            _selected = value;

            code = getExamCode(exams, value);

            debugPrint('User select $value');

            examlist = getAllClassExamSchedule(id, code, schoolId);

            getExamList();
          });
        },
        value: _selected,
      ),
    );
  }

  Widget getExamList() {
    return FutureBuilder<classExamScheduleList>(
      future: examlist,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          if (snapshot.data!.exams.length > 0) {
            snapshot.data!.exams.sort((a, b) =>
                DateTime.parse(a.date!).compareTo(DateTime.parse(b.date!)));

            return ListView.builder(
              itemCount: snapshot.data!.exams.length,
              shrinkWrap: true,
              itemBuilder: (context, index) {
                return StudentExamRow(snapshot.data!.exams[index]);
              },
            );
          } else {
            return Center(
              child: Text(
                'No schedule present for this exam',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            );
          }
        } else {
          return Center(
            child: CupertinoActivityIndicator(),
          );
        }
      },
    );
  }

  int? getExamCode(List<ClassExamName> exams, String? title) {
    int? code;

    for (ClassExamName exam in exams) {
      if (exam.examName == title) {
        code = exam.examId;
        break;
      }
    }
    return code;
  }

  Future<ClassExamList> getAllClassExam(var id, String? schoolId) async {
    print(InfixApi.getStudentClassExamName(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getStudentClassExamName(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return ClassExamList.fromJson(jsonData['data']);
    } else {
      throw Exception('Failed to load');
    }
  }

  Future<classExamScheduleList> getAllClassExamSchedule(
      var id, dynamic code, String? schoolId) async {
    print('ID: $id code $code');
    print(InfixApi.getStudentClsExamShedule(id, code, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getStudentClsExamShedule(id, code, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print('JSON: $jsonData');
      return classExamScheduleList.fromJson(jsonData['data']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
