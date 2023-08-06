import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infixedu/utils/model/ActiveOnlineExam.dart';
import 'package:infixedu/utils/model/OnlineExamQuestion.dart';
import 'package:infixedu/utils/widget/QuestionNavigation.dart';

import '../../../utils/Utils.dart';
import '../../../utils/widget/ExamAppBar.dart';
import '../../../utils/widget/QuestionWidget.dart';

class OnlineExamAttemptScreen extends StatefulWidget {
  ActiveOnlineExam exam;
  List<Question> questionList;
  OnlineExamAttemptScreen({required this.exam, required this.questionList});

  @override
  State<OnlineExamAttemptScreen> createState() =>
      _OnlineExamAttemptScreenState();
}

class _OnlineExamAttemptScreenState extends State<OnlineExamAttemptScreen> {
  int currentQuestionIndex = 0;
  Map<int, dynamic> answers = {};
  Set<int> attemptedQuestions = new Set();
  Set<int> markForReviewQuestions = new Set(); 
  changeQuestionIndex(index) {
    setState(() {
      currentQuestionIndex = index;
    });
  }

  addAnswer(String questionType, dynamic answer, Question question) {
    print('${question.id} , ${answer}');
    setState(() {
      answers.addAll(<int, dynamic>{question.id: answer});
    });
  }
  
  addAttemptQuestion(int index){
    setState(() {
      attemptedQuestions.add(index);
    });
  }

  addMarkForReviewQuestion(int index){
    setState(() {
      if(markForReviewQuestions.contains(index))
      {
        markForReviewQuestions.remove(index);
      }
      else
      {
      markForReviewQuestions.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset:false,
      body: Padding(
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
            QuestionWidget(
                question: widget.questionList[currentQuestionIndex],
                currentIndex: currentQuestionIndex,
                addAnswer: addAnswer,
                answers: answers,
                addAttemptQuestion: addAttemptQuestion,
                attemptedQuestions: attemptedQuestions),
          ],
        ),
      ),
      bottomNavigationBar:Container(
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
                      changeQuestionIndex(max(currentQuestionIndex - 1,0));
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
                      changeQuestionIndex(min(currentQuestionIndex + 1,widget.questionList.length-1));
    
                    },
                  ),
                ],
              ),
            ), 
    );
  }
}
