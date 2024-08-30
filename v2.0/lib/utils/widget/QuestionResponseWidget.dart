import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:infixedu/utils/model/OnlineExamQuestion.dart';
import 'package:infixedu/utils/widget/AnswerReview.dart';

import '../model/OnlineExamQuestionResponse.dart';

class QuestionResponseWidget extends StatefulWidget {
  QuestionResponse response;
  int currentIndex;
  Map<int, dynamic> answers;
  Set<int> attemptedQuestions;
  QuestionResponseWidget({
    required this.response,
    required this.currentIndex,
    required this.answers,
    required this.attemptedQuestions,
  });
  @override
  State<QuestionResponseWidget> createState() => _QuestionResponseWidgetState();
}

class _QuestionResponseWidgetState extends State<QuestionResponseWidget> {
  @override
  Widget build(BuildContext context) {
    QuestionResponse question = widget.response;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Question No. ${widget.currentIndex + 1}',
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontSize: ScreenUtil().setSp(20),
                        fontWeight: FontWeight.w600,
                        color: Color.fromARGB(255, 255, 190, 0),
                      ),
                ),
                Text(
                  'Marks - ${question.marks}',
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontSize: ScreenUtil().setSp(18),
                        fontWeight: FontWeight.w600,
                        color: Colors.redAccent,
                      ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
            child: Container(
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height / 3.6),
              child: Scrollbar(
                thickness: 10, //width of scrollbar
                radius: Radius.circular(20), //corner radius of scrollbar
                scrollbarOrientation: ScrollbarOrientation.right,
                trackVisibility: true,
                thumbVisibility: true,
                child: SingleChildScrollView(
                    child: HtmlWidget(
                  question.question,
                  enableCaching: true,
                  textStyle:
                      Theme.of(context).textTheme.headlineLarge!.copyWith(
                            fontSize: ScreenUtil().setSp(16),
                            fontWeight: FontWeight.w400,
                          ),
                )),
              ),
            ),
          ),
          Container(
            height: 0.5,
            margin: EdgeInsets.only(top: 10.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                  colors: [Colors.purple, Colors.deepPurple]),
            ),
          ),
          // getOptions()
          AnswerReview(
            correctAnswer: widget.response.correctAns,
            userAnswer: widget.response.response,
          )
        ],
      ),
    );
  }

  Widget getOptions() {
    QuestionResponse question = widget.response;
    if (question.type == 'M') {
      if (question.options != null) {
        return Container(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height / 3.8),
          child: Scrollbar(
            thumbVisibility: true,
            child: SingleChildScrollView(
              child: Column(
                children: List.generate(question.options!.length, (index) {
                  return Container(
                    height: 35.h,
                    child: RadioListTile<int>(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 4.0,
                      ),
                      title: Text(
                        question.options![index].title,
                        style: TextStyle(
                          fontSize: 16.0,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      activeColor: Colors.blue,
                      value: index,
                      groupValue: widget.answers.containsKey(question.id)
                          ? question.options!
                              .indexOf(widget.answers[question.id])
                          : null,
                      onChanged: (int? value) {},
                      controlAffinity: ListTileControlAffinity.trailing,
                      tileColor: Colors.transparent,
                    ),
                  );
                }),
              ),
            ),
          ),
        );
      }
      return Container();
    } else if (question.type == 'T') {
      return Container(
        height: 120.h,
        child: Column(
          children: [
            RadioListTile<int>(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 4.0,
              ),
              title: Text(
                'True',
                style: TextStyle(
                  fontSize: 16.0,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              activeColor: Colors.blue,
              value: 1,
              groupValue: widget.answers.containsKey(question.id)
                  ? widget.answers[question.id] == 'T'
                      ? 1
                      : 0
                  : null,
              onChanged: (int? value) {},
              controlAffinity: ListTileControlAffinity.trailing,
              tileColor: Colors.transparent,
            ),
            RadioListTile<int>(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 4.0,
              ),
              title: Text(
                'False',
                style: TextStyle(
                  fontSize: 18.0,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              activeColor: Colors.blue,
              value: 0,
              groupValue: widget.answers.containsKey(question.id)
                  ? widget.answers[question.id] == 'T'
                      ? 1
                      : 0
                  : null,
              onChanged: (int? value) {},
              controlAffinity: ListTileControlAffinity.trailing,
              tileColor: Colors.transparent,
            ),
          ],
        ),
      );
    } else {
      // TextEditingController textEditingController =
      // new TextEditingController(text: widget.answers[question.id]);
      return Container(
        height: 100.h,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: TextFormField(
                enableSuggestions: true,
                mouseCursor: MouseCursor.defer,
                initialValue: widget.answers[question.id] ?? "",
                onChanged: ((value) {}),
                cursorColor: Colors.blue,
                decoration: InputDecoration(
                  hintText: 'Enter Your Answer',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: BorderSide(color: Colors.blue, width: 2.0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: BorderSide(color: Colors.blue, width: 2.0),
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                )),
          ),
        ),
      );
    }
  }
}
