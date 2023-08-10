import 'dart:convert';
import 'dart:math';

// Package imports:
import 'package:flutter_windowmanager/flutter_windowmanager.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infixedu/screens/student/onlineExam/ExamSubmissionScreen.dart';
import 'package:infixedu/utils/model/ActiveOnlineExam.dart';
import 'package:infixedu/utils/model/OnlineExamQuestion.dart';
import 'package:infixedu/utils/model/OnlineExamQuestionResponse.dart';
import 'package:infixedu/utils/model/OnlineExamResultModel.dart';
import 'package:infixedu/utils/model/Response.dart';
import 'package:infixedu/utils/widget/QuestionNavigation.dart';

import '../../../utils/Utils.dart';
import '../../../utils/apis/Apis.dart';
import '../../../utils/widget/ExamAppBar.dart';
import '../../../utils/widget/QuestionResponseNavigation.dart';
import '../../../utils/widget/QuestionResponseWidget.dart';
import '../../../utils/widget/QuestionWidget.dart';

// ignore: must_be_immutable
class OnlineExamAttemptResponseScreen extends StatefulWidget {
  OnlineExamResultNew result;
  List<QuestionResponse> responseList;
  String? token;
  String? userId;
  OnlineExamAttemptResponseScreen(
      {required this.result,
      required this.responseList,
      this.token,
      this.userId});

  @override
  State<OnlineExamAttemptResponseScreen> createState() =>
      _OnlineExamAttemptResponseScreenState(token, userId);
}

class _OnlineExamAttemptResponseScreenState
    extends State<OnlineExamAttemptResponseScreen> {
  int currentQuestionIndex = 0;
  Map<int, dynamic> answers = {};
  Set<int> attemptedQuestions = new Set();
  Set<int> markForReviewQuestions = new Set();
  String? _token;
  String? id;
  bool showLoader = false;
  late PageController _pageController;
  bool isQuestionEdited = false;
  _OnlineExamAttemptResponseScreenState(this._token, this.id);

  @override
  void initState() {
    _pageController = PageController(initialPage: currentQuestionIndex)
      ..addListener(_onPageChanged);
    if (_token == null) {
      Utils.getStringValue('token').then((value) {
        _token = value;
      });
    }
    if (id == null) {
      Utils.getStringValue('id').then((value) {
        id = value;
      });
    }
    super.initState();
  }

  changeQuestionIndex(index) {
    _pageController.animateToPage(index,
        duration: Duration(milliseconds: 300), curve: Curves.ease);
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageChanged);
    _pageController.dispose();
    super.dispose();
    super.dispose();
  }

  void _onPageChanged() {
    setState(() {
      currentQuestionIndex = _pageController.page!.round();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            QuestionResponseNavigation(
                responseList: widget.responseList,
                changeQuestionIndex: changeQuestionIndex,
                currentQuestionIndex: currentQuestionIndex,
                attemptedQuestions: attemptedQuestions,
                answers: answers),
            Expanded(
              child: PageView.builder(
                  controller: _pageController,
                  itemCount: widget.responseList.length,
                  itemBuilder: (context, index) {
                    return QuestionResponseWidget(
                      response: widget.responseList[index],
                      currentIndex: index,
                      answers: answers,
                      attemptedQuestions: attemptedQuestions,
                    );
                  }),
            ),
          ],
        ),
      ),
      bottomNavigationBar: bottomNavigationButton(context),
    );
  }

  Widget bottomNavigationButton(context) {
    return currentQuestionIndex == widget.responseList.length - 1
        ? GestureDetector(
            child: Padding(
              padding: EdgeInsets.all(10),
              child: Container(
                alignment: Alignment.center,
                width: MediaQuery.of(context).size.width,
                height: 50.0,
                decoration: Utils.gradientBtnDecoration,
                child: Text(
                  "Exit",
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: Colors.white, fontSize: ScreenUtil().setSp(14)),
                ),
              ),
            ),
            onTap: () {
              Navigator.pop(context);
            })
        : Container(
            width: MediaQuery.of(context).size.width,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                GestureDetector(
                  child: Padding(
                    padding: EdgeInsets.all(15),
                    child: Container(
                      alignment: Alignment.center,
                      height: 65.0,
                      width: 65.0,
                      decoration: Utils.gradientBtnPrev,
                      child: Text(
                        "Previous",
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium!
                            .copyWith(
                                color: Colors.white,
                                fontSize: ScreenUtil().setSp(14)),
                      ),
                    ),
                  ),
                  onTap: () {
                    changeQuestionIndex(max(currentQuestionIndex - 1, 0));
                  },
                ),
                GestureDetector(
                  child: Padding(
                    padding: EdgeInsets.all(15),
                    child: Container(
                      alignment: Alignment.center,
                      height: 65.0,
                      width: 65.0,
                      decoration: Utils.gradientBtnPrev,
                      child: Text(
                        "Next",
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium!
                            .copyWith(
                                color: Colors.white,
                                fontSize: ScreenUtil().setSp(14)),
                      ),
                    ),
                  ),
                  onTap: () {
                    changeQuestionIndex(min(currentQuestionIndex + 1,
                        widget.responseList.length - 1));
                  },
                ),
              ],
            ),
          );
  }
}
