// Dart imports:
import 'dart:convert';
import 'dart:math';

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
import 'package:infixedu/utils/model/OnlineExamQuestion.dart';
import 'package:intl/intl.dart';

import '../../../utils/apis/Apis.dart';
import '../../../utils/model/ActiveOnlineExam.dart';
import '../../../utils/widget/ExamAppBar.dart';
import '../../../utils/widget/QuestionNavigation.dart';
import 'OnlineExamAttemptScreen.dart';

class OnlineExamQuestionScreen extends StatefulWidget {
  ActiveOnlineExam exam;
  OnlineExamQuestionScreen(this.exam);

  @override
  State<OnlineExamQuestionScreen> createState() =>
      _OnlineExamQuestionScreenState();
}

class _OnlineExamQuestionScreenState extends State<OnlineExamQuestionScreen> {
  Future<QuestionList>? questionList;
 
  var _token = null;

  @override
  void initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;
      setState(() {
        questionList = getAllQuestion();
      });
    });
    super.initState();
  }
  
  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.indigo, //or set color with: Color(0xFF0000FF)
    ));
    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight ),
      child: Scaffold(
        appBar: ExamAppBar(title: widget.exam.title,activeOnlineExam:widget.exam),
        backgroundColor: Colors.white,
        body: Padding(
            padding: const EdgeInsets.symmetric(horizontal:8.0,vertical: 0),
            child: FutureBuilder<QuestionList>(
                future: questionList,
                builder: ((context, snapshot) {
                  if (snapshot.hasData) {
                    return OnlineExamAttemptScreen(
                          questionList: snapshot.data!.questions,
                          exam: widget.exam,)
                     ;
                  } else {
                    return Center(
                      child: CupertinoActivityIndicator(),
                    );
                  }
                }))),
        // bottomNavigationBar: GestureDetector(
        //   child: Padding(
        //     padding: EdgeInsets.all(20),
        //     child: Container(
        //       alignment: Alignment.center,
        //       width: MediaQuery.of(context).size.width,
        //       height: 50.0,
        //       decoration: Utils.gradientBtnDecoration,
        //       child: Text(
        //         "Start",
        //         style: Theme.of(context).textTheme.headlineMedium!.copyWith(
        //             color: Colors.white, fontSize: ScreenUtil().setSp(16)),
        //       ),
        //     ),
        //   ),
        //   onTap: () {},
        // ),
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
