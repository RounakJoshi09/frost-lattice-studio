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
import 'package:infixedu/utils/model/StudentHomework.dart';
import 'package:infixedu/utils/widget/TeacherHomeworkRow.dart';

class TeacherHomework extends StatefulWidget {
  @override
  _TeacherHomeworkState createState() => _TeacherHomeworkState();
}

class _TeacherHomeworkState extends State<TeacherHomework> {
  Future<HomeworkList>? homeworks;

  String? _token;
  String? _id;
  String? _schoolId;
  @override
  void initState() {
    super.initState();

    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
        Utils.getStringValue('id').then((value) {
          _id = value;
          Utils.getStringValue('schoolId').then((value) {
            _schoolId = value;
            setState(() {
              homeworks = fetchHomework(int.parse(_id!), _schoolId);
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
        appBar: CustomAppBarWidget(title: 'Assignments'),
        backgroundColor: Colors.white,
        body: FutureBuilder<HomeworkList>(
          future: homeworks,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              print(snapshot.data!.homeworks.length);
              return ListView.builder(
                itemCount: snapshot.data!.homeworks.length,
                itemBuilder: (context, index) {
                  return TeacherHomeworkRow(snapshot.data!.homeworks[index]);
                },
              );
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

  Future<HomeworkList> fetchHomework(int id, String? schoolId) async {
    print(InfixApi.getHomeWorkListUrl(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getHomeWorkListUrl(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print('HOMEWORK $jsonData');

      return HomeworkList.fromJson(jsonData['data']['homeworkLists']);
    } else {
      throw Exception('failed to load');
    }
  }
}
