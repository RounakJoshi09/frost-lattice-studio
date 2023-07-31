import 'package:flutter/cupertino.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:infixedu/utils/model/ActiveOnlineExam.dart';
import 'package:infixedu/utils/model/OnlineExamQuestion.dart';
import 'package:infixedu/utils/widget/QuestionNavigation.dart';

class OnlineExamAttemptScreen extends StatefulWidget {
 ActiveOnlineExam exam;
 List<Question> questionList;
  OnlineExamAttemptScreen({required this.exam , required this.questionList}) ;

  @override
  State<OnlineExamAttemptScreen> createState() => _OnlineExamAttemptScreenState();
}

class _OnlineExamAttemptScreenState extends State<OnlineExamAttemptScreen> {
  
   int currentQuestionIndex = 0;
  changeQuestionIndex(index)
  {
    setState(() {
      currentQuestionIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        QuestionNavigation(questionList: widget.questionList, changeQuestionIndex: changeQuestionIndex, currentQuestionIndex: currentQuestionIndex)
      ],
    );
  }
}