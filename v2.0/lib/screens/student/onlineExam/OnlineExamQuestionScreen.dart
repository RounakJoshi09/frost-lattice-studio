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
  String? userId;
  var _token = null;
  _OnlineExamQuestionScreenState(this.userId);
  @override
  void initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;
      setState(() {
        questionList = getAllQuestion();
      });
    });
    if (userId == null) {
      Utils.getStringValue('id').then((value) {
        setState(() {
          userId = value;
        });
      });
    }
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
        appBar:
            ExamAppBar(title: widget.exam.title, activeOnlineExam: widget.exam),
        backgroundColor: Colors.white,
        body: WillPopScope(
          onWillPop: () async {
            return Utils.showExitAlertDialog(context) as bool;
          },
          child: FutureBuilder<QuestionList>(
              future: questionList,
              builder: ((context, snapshot) {
                if (snapshot.hasData) {
                  return OnlineExamAttemptScreen(
                    questionList: snapshot.data!.questions,
                    exam: widget.exam,
                    token: _token,
                    userId: userId,
                  );
                } else {
                  return Center(
                    child: CircularProgressIndicator(),
                  );
                }
              })),
        ),
      ),
    );
  }

  Future<QuestionList> getAllQuestion() async {
    try {
      print(InfixApi.getOnlineExamQuestions(
          widget.exam.id, widget.exam.schoolId.toString()));
      print(_token);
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
}
