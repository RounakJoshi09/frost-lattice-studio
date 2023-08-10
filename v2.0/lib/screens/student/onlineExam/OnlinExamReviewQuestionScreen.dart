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
import 'package:infixedu/utils/model/OnlineExamResultModel.dart';
import 'package:intl/intl.dart';

import '../../../utils/apis/Apis.dart';
import '../../../utils/model/ActiveOnlineExam.dart';
import '../../../utils/model/OnlineExamQuestionResponse.dart';
import '../../../utils/widget/ExamAppBar.dart';
import '../../../utils/widget/QuestionNavigation.dart';
import 'OnlineExamAttemptResponseScreen.dart';
import 'OnlineExamAttemptScreen.dart';

class OnlineExamReviewQuestionScreen extends StatefulWidget {
  OnlineExamResultNew result;
  OnlineExamReviewQuestionScreen(this.result);

  @override
  State<OnlineExamReviewQuestionScreen> createState() =>
      _OnlineExamReviewQuestionScreenState();
}

class _OnlineExamReviewQuestionScreenState extends State<OnlineExamReviewQuestionScreen> {
  Future<QuestionResponseList>? questionResponseList;
  String? userId;
  var _token = null;
  _OnlineExamReviewQuestionScreenState();
  @override
  void initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;
      Utils.getStringValue('id').then((value) => {
        setState(() {
          userId = value;
        questionResponseList = getAllQuestionResponse();
      })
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
        appBar: CustomAppBarWidget(title:'${widget.result.examName} Review'),
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.white,
        body: FutureBuilder<QuestionResponseList>(
            future: questionResponseList,
            builder: ((context, snapshot) {
              if (snapshot.hasData) {
                return OnlineExamAttemptResponseScreen(
                  responseList: snapshot.data!.questionResponses,
                  result: widget.result,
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
    );
  }

  Future<QuestionResponseList> getAllQuestionResponse() async {
    try {
      print(InfixApi.getOnlineExamResponse(
          widget.result.id, widget.result.schoolId.toString(),userId ?? ""));
      print(_token);
      final response = await http.get(
          Uri.parse(InfixApi.getOnlineExamResponse(
          widget.result.onlineExamId, widget.result.schoolId.toString(),userId ?? "")),
          headers: Utils.setHeader(_token.toString()));
      print(response.statusCode);
      if (response.statusCode == 200) {
        var jsonData = jsonDecode(response.body);
        print(jsonData);
        return QuestionResponseList.fromJson(jsonData['data']['questions']);
      } else {
        Utils.showToast('Something Went Wrong');
        throw Exception('Failed to load');
      }
    } catch (e) {
      print(e);
      return QuestionResponseList([]);
    }
  }
}
