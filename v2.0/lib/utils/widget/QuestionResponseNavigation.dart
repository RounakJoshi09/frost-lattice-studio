import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:infixedu/utils/model/OnlineExamQuestion.dart';
import 'package:infixedu/utils/model/OnlineExamQuestionResponse.dart';

class QuestionResponseNavigation extends StatefulWidget {
   List<QuestionResponse> responseList;
   int currentQuestionIndex;
   Function(int) changeQuestionIndex;
   Set<int> attemptedQuestions;
   Map<int, dynamic> answers;
  QuestionResponseNavigation(
      {required this.responseList,
      required this.changeQuestionIndex,
      required this.currentQuestionIndex,
      required this.attemptedQuestions,
      required this.answers});

  @override
  State<QuestionResponseNavigation> createState() => _QuestionResponseNavigationState();
}

class _QuestionResponseNavigationState extends State<QuestionResponseNavigation> {
   ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scrollToCurrentQuestion();
    });
  }

  @override
  void didUpdateWidget(covariant QuestionResponseNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    scrollToCurrentQuestion();
  }

  void scrollToCurrentQuestion() {
    if (_scrollController.hasClients) {
      final double navItemWidth = 50.0; // Adjust this based on your navigation item width
      final double screenWidth = MediaQuery.of(context).size.width;
      final double currentNavItemPosition =
          widget.currentQuestionIndex * navItemWidth;
      final double scrollToPosition = currentNavItemPosition - screenWidth / 2;
      _scrollController.animateTo(
        scrollToPosition,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    // widget.questionList = [...widget.questionList,...widget.questionList];
    print(widget.responseList.length);
    return Padding(
      padding: const EdgeInsets.only(top:4.0),
      child: Container(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          controller: _scrollController,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Text(
              //   'Question ${currentQuestionIndex + 1} of ${questionList.length}',
              //   style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
              // ),
              Row(
                children: List.generate(
                  widget.responseList.length,
                  (index) => _buildNavItem(index, context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    ;
  }

  Widget _buildNavItem(int index, BuildContext context) {
    bool isSelected = index == widget.currentQuestionIndex;
    return Row(
      children: [
        GestureDetector(
          onTap: () => widget.changeQuestionIndex(index),
          child: Container(
            padding: EdgeInsets.all(8.0),
            // margin: EdgeInsets.all(4.0),
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.green
              ),
              color: isSelected ? Colors.green : Colors.white,
            ),
            child: Text(
              (index + 1).toString(),
              style: TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.green,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        (index != widget.responseList.length -1) ? Container(
          height: 1,
          width: 10,
          decoration: BoxDecoration(
            color: Colors.green
          ),
        ):Container()
      ],
    );
  }
}
