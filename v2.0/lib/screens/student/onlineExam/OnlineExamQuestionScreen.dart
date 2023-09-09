// Dart imports:
import 'dart:convert';
import 'dart:math';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/model/OnlineExamQuestion.dart';
import 'package:infixedu/utils/model/OnlineExamQuestionMarking.dart';
import 'package:intl/intl.dart';

import '../../../utils/apis/Apis.dart';
import '../../../utils/model/ActiveOnlineExam.dart';
import '../../../utils/widget/ExamAppBar.dart';
import '../../../utils/widget/QuestionNavigation.dart';
import 'OnlineExamAttemptScreen.dart';

class OnlineExamQuestionScreen extends StatefulWidget {
  ActiveOnlineExam exam;
  String? userId;
  OnlineExamQuestionScreen(this.exam, this.userId);

  @override
  State<OnlineExamQuestionScreen> createState() =>
      _OnlineExamQuestionScreenState(userId);
}

class _OnlineExamQuestionScreenState extends State<OnlineExamQuestionScreen> {
  Future<QuestionList>? questionList;
  var marking = new Map();
  String? userId;
  var _token = null;
  _OnlineExamQuestionScreenState(this.userId);
  @override
  void initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;
        Utils.getStringValue('id').then((value) {
            userId = value;
            getStudentMarking().then((value) {
              setState(() {  
              questionList = getAllQuestion();
              value.questionMarking.forEach((element) { 
                marking[element.id] = element.response;
              });
              });
            });

        });
    });

    super.initState();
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
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.white,
        body: FutureBuilder<QuestionList>(
            future: questionList,
            builder: ((context, snapshot) {
              if (snapshot.hasData) {
                return OnlineExamAttemptScreen(
                  questionList: snapshot.data!.questions,
                  exam: widget.exam,
                  token: _token,
                  userId: userId,
                  marking: marking,
                );
              } else {
                return Center(
                  child: CircularProgressIndicator(),
                );
              }
            })),
      ),
    );
  }

  Future<QuestionList> getAllQuestion() async {
    try {
      print(InfixApi.getOnlineExamQuestions(
          widget.exam.id, widget.exam.schoolId.toString()));
      final response = await http.get(
          Uri.parse(InfixApi.getOnlineExamQuestions(
              widget.exam.id, widget.exam.schoolId.toString())),
          headers: Utils.setHeader(_token.toString()));
      print(response.statusCode);
      if (response.statusCode == 200) {
        var jsonData = jsonDecode(response.body);
        print(jsonData);
        return QuestionList.fromJson(jsonData['data']['questions']);
      } else {
        Utils.showToast('Something Went Wrong');
        throw Exception('Failed to load');
      }
    } catch (e) {
      print(e);
      return QuestionList([]);
    }
  }

  Future<QuestionMarkingList> getStudentMarking() async {
    try {
      print(InfixApi.getOnlineExamMarking(
          widget.exam.id, userId, widget.exam.schoolId.toString()));
      final response = await http.get(
          Uri.parse(  InfixApi.getOnlineExamMarking(
          widget.exam.id, widget.exam.schoolId.toString(), userId.toString())),
          headers: Utils.setHeader(_token.toString()));
      print(response.statusCode);
      if (response.statusCode == 200) {
        var jsonData = jsonDecode(response.body);
        print(jsonData);
        return QuestionMarkingList.fromJson(
            jsonData['data']['student-marking']);
      } else {
        Utils.showToast('Something Went Wrong');
        throw Exception('Failed to load');
      }
    } catch (e) {
      print(e);
      return QuestionMarkingList([]);
    }
  }
}
