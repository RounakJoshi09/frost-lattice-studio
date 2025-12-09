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
import 'package:infixedu/utils/model/ActiveOnlineExam.dart';
import 'package:infixedu/utils/widget/ActiveOnlineExam.dart';

// ignore: must_be_immutable
class ActiveOnlineExamScreen extends StatefulWidget {
  var id;
  var schoolId;
  ActiveOnlineExamScreen({this.id, this.schoolId});

  @override
  _ActiveOnlineExamScreenState createState() =>
      _ActiveOnlineExamScreenState(id: id, schoolId: schoolId);
}

class _ActiveOnlineExamScreenState extends State<ActiveOnlineExamScreen> {
  Future<ActiveExamList>? exams;
  var id;
  String? schoolId;
  String? _token;

  _ActiveOnlineExamScreenState({this.id, this.schoolId});

  @override
  void initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;
      Utils.getStringValue('id').then((value) {
        setState(() {
          id = id != null ? id : value;
          updateExam(id, schoolId);
        });
      });
    });
    super.initState();
  }

  updateExam(id, schoolId) {
    if (mounted) {
      setState(() {
        exams = getAllActiveExam(id, schoolId);
      });
      Future.delayed(Duration(minutes: 2), () => updateExam(id, schoolId));
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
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
        appBar: CustomAppBarWidget(title: 'Active Exam'),
        backgroundColor: Colors.white,
        body: FutureBuilder<ActiveExamList>(
          future: exams,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              if (snapshot.data!.activeExams.length > 0) {
                return Column(
                  children: <Widget>[Expanded(child: getExamList())],
                );
              } else {
                return Utils.noDataWidget('No active exam found.');
              }
            } else {
              return Center(child: CupertinoActivityIndicator());
            }
          },
        ),
      ),
    );
  }

  Widget getExamList() {
    return FutureBuilder<ActiveExamList>(
      future: exams,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return ListView.builder(
            itemCount: snapshot.data!.activeExams.length,
            shrinkWrap: true,
            itemBuilder: (context, index) {
              return ActiveOnlineExamRow(snapshot.data!.activeExams[index]);
            },
          );
        } else {
          return Center(child: CupertinoActivityIndicator());
        }
      },
    );
  }

  Future<ActiveExamList> getAllActiveExam(var id, String? schoolId) async {
    print(InfixApi.getStudentOnlineActiveExam(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getStudentOnlineActiveExam(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return ActiveExamList.fromJson(jsonData['data']['online_exams']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
