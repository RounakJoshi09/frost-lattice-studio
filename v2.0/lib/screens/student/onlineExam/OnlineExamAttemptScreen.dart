import 'dart:convert';
import 'dart:math';

// Package imports:
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infixedu/screens/student/onlineExam/ExamSubmissionScreen.dart';
import 'package:infixedu/utils/model/ActiveOnlineExam.dart';
import 'package:infixedu/utils/model/OnlineExamQuestion.dart';
import 'package:infixedu/utils/model/Response.dart';
import 'package:infixedu/utils/widget/QuestionNavigation.dart';

import '../../../utils/Utils.dart';
import '../../../utils/apis/Apis.dart';
import '../../../utils/widget/ExamAppBar.dart';
import '../../../utils/widget/QuestionWidget.dart';

class OnlineExamAttemptScreen extends StatefulWidget {
  ActiveOnlineExam exam;
  List<Question> questionList;
  String? token;
  String? userId;
  Map marking;
  OnlineExamAttemptScreen(
      {required this.exam,
      required this.questionList,
      this.token,
      this.userId,
      required this.marking});

  @override
  State<OnlineExamAttemptScreen> createState() =>
      _OnlineExamAttemptScreenState(token, userId);
}

class _OnlineExamAttemptScreenState extends State<OnlineExamAttemptScreen> {
  int currentQuestionIndex = 0;
  Map<int, dynamic> answers = {};
  Set<int> attemptedQuestions = new Set();
  Set<int> markForReviewQuestions = new Set();
  String? _token;
  String? id;
  bool showLoader = false;
  late PageController _pageController;

  bool isQuestionEdited = false;
  _OnlineExamAttemptScreenState(this._token, this.id);
  Future<void> secureScreen() async {
    // await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
  }

  Future<void> removeSecurity() async {
    // await FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
  }

  @override
  void initState() {
    secureScreen();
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

  @override
  void dispose() {
    removeSecurity();
    _pageController.removeListener(_onPageChanged);
    _pageController.dispose();
    super.dispose();
  }

  questionEdited() {
    setState(() {
      isQuestionEdited = true;
    });
  }

  resetQuestion() {
    setState(() {
      isQuestionEdited = false;
    });
  }

  changeQuestionIndex(index, willAnimate) {
    if (isQuestionEdited == true) {
      submitAnswer(widget.questionList[currentQuestionIndex],
          answers[widget.questionList[currentQuestionIndex].id]);
      resetQuestion();
    }
    if (willAnimate) {
      _pageController.animateToPage(index,
          duration: Duration(milliseconds: 300), curve: Curves.ease);
    }
  }
  // changeQuestionIndex(index) {
  //   if (isQuestionEdited == true) {
  //     submitAnswer(widget.questionList[currentQuestionIndex],
  //         answers[widget.questionList[currentQuestionIndex].id]);
  //     resetQuestion();
  //   }
  //   setState(() {
  //     currentQuestionIndex = index;
  //   });
  // }

  addAnswer(String questionType, dynamic answer, Question question) {
    setState(() {
      answers.addAll(<int, dynamic>{question.id: answer});
    });
  }

  addAttemptQuestion(int index) {
    setState(() {
      attemptedQuestions.add(index);
    });
  }

  addMarkForReviewQuestion(int index) {
    setState(() {
      if (markForReviewQuestions.contains(index)) {
        markForReviewQuestions.remove(index);
      } else {
        markForReviewQuestions.add(index);
      }
    });
  }

  void _onPageChanged() {
    setState(() {
      currentQuestionIndex = _pageController.page!.round();
    });
    changeQuestionIndex(currentQuestionIndex, false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ExamAppBar(
          title: widget.exam.title,
          activeOnlineExam: widget.exam,
          submitExamFunction: submitExamFunction),
      resizeToAvoidBottomInset: false,
      body: WillPopScope(
        onWillPop: () async {
          return Utils.showExitAlertDialog(context, submitExamFunction) as bool;
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              QuestionNavigation(
                  questionList: widget.questionList,
                  changeQuestionIndex: changeQuestionIndex,
                  currentQuestionIndex: currentQuestionIndex,
                  attemptedQuestions: attemptedQuestions,
                  answers: answers),
              Expanded(
                child: PageView.builder(
                    controller: _pageController,
                    itemCount: widget.questionList.length,
                    itemBuilder: (context, index) {
                      return QuestionWidget(
                          question: widget.questionList[currentQuestionIndex],
                          currentIndex: currentQuestionIndex,
                          addAnswer: addAnswer,
                          answers: answers,
                          addAttemptQuestion: addAttemptQuestion,
                          attemptedQuestions: attemptedQuestions,
                          questionEdited: questionEdited,
                          marking: widget.marking[
                              widget.questionList[currentQuestionIndex].id]);
                    }),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: bottomNavigationButton(context),
    );
  }

  Widget bottomNavigationButton(context) {
    return currentQuestionIndex == widget.questionList.length - 1
        ? GestureDetector(
            child: Padding(
              padding: EdgeInsets.all(10),
              child: Container(
                alignment: Alignment.center,
                width: MediaQuery.of(context).size.width,
                height: 50.0,
                decoration: Utils.gradientBtnDecoration,
                child: Text(
                  "Submit",
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: Colors.white, fontSize: ScreenUtil().setSp(14)),
                ),
              ),
            ),
            onTap: () {
              changeQuestionIndex(currentQuestionIndex, true);
              Utils.showQuizResult(
                  context,
                  widget.questionList.length,
                  calcAttemptedQuestion(),
                  calcSkippedQuestion(),
                  submitExamFunction,
                  showLoader);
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
                    changeQuestionIndex(max(currentQuestionIndex - 1, 0), true);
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
                    changeQuestionIndex(
                        min(currentQuestionIndex + 1,
                            widget.questionList.length - 1),
                        true);
                  },
                ),
              ],
            ),
          );
  }

  calcAttemptedQuestion() {
    return min(
        answers.length + widget.marking.length, widget.questionList.length);
  }

  calcSkippedQuestion() {
    return widget.questionList.length -
        min(answers.length + widget.marking.length, widget.questionList.length);
  }

  Future<ResponseObject> submitAnswer(Question question, answer) async {
    print(InfixApi.submitAnswerOnline(widget.exam.schoolId.toString()));
    print(jsonEncode(<String, dynamic>{
      "user_id": id,
      "online_exam_id": widget.exam.id,
      "qType": question.type,
      "question_id": question.id,
      "option_id": question.type == "M" ? answer.id : "",
      "ans": question.type != "M" ? answer : "",
    }));
    final response = await http.post(
        Uri.parse(InfixApi.submitAnswerOnline(widget.exam.schoolId.toString())),
        headers: Utils.setHeader(_token.toString()),
        body: jsonEncode(<String, dynamic>{
          "user_id": id,
          "online_exam_id": widget.exam.id,
          "qType": question.type,
          "question_id": question.id,
          "option_id": question.type == "M" ? answer.id : "",
          "ans": question.type != "M" ? answer : "",
        }));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return new ResponseObject(
          message: jsonData['message'],
          statusCode: jsonData['data'],
          success: true);
    } else {
      return new ResponseObject(
          message: 'Something Went Wrong', statusCode: '400', success: true);
    }
  }

  submitExamFunction() async {
    ResponseObject response = await submitExam();
    // setState(() {
    //   showLoader = false;
    // });

    if (response.statusCode == '200') {
      Navigator.pop(context);
      Navigator.pop(context);

      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
              builder: (context) => ExamSubmissionScreen(response)),
          ((route) => false));
    }
  }

  Future<ResponseObject> submitExam() async {
    setState(() {
      showLoader = true;
    });
    print(InfixApi.startOnlineExam(widget.exam.schoolId.toString()));
    final response = await http.post(
        Uri.parse(InfixApi.startOnlineExam(widget.exam.schoolId.toString())),
        headers: Utils.setHeader(_token.toString()),
        body: jsonEncode(<String, dynamic>{
          "online_exam_id": widget.exam.id,
          "user_id": id,
          "submit": "1"
        }));
    print(response.statusCode);

    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return new ResponseObject(
          message: jsonData['message'],
          statusCode: jsonData['data'],
          success: true);
    } else {
      return new ResponseObject(
          message: 'Something Went Wrong', statusCode: '400', success: true);
    }
  }
}
