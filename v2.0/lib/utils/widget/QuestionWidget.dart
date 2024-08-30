import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:infixedu/utils/model/OnlineExamQuestion.dart';

class QuestionWidget extends StatefulWidget {
  Question question;
  int currentIndex;
  Map<int, dynamic> answers;
  Set<int> attemptedQuestions;
  Function(String, dynamic, Question) addAnswer;
  Function(int) addAttemptQuestion;
  Function questionEdited;
  String? marking;
  QuestionWidget(
      {required this.question,
      required this.currentIndex,
      required this.addAnswer,
      required this.answers,
      required this.attemptedQuestions,
      required this.addAttemptQuestion,
      required this.questionEdited,
      this.marking});
  @override
  State<QuestionWidget> createState() => _QuestionWidgetState();
}

class _QuestionWidgetState extends State<QuestionWidget> {
  @override
  Widget build(BuildContext context) {
    Question question = widget.question;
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
                  maxHeight: MediaQuery.of(context).size.height / 2.8),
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
          getOptions()
        ],
      ),
    );
  }

  int? findIndexOfOption(List<Option> options, String marking) {
    for (int i = 0; i < options.length; i++) {
      if (options[i].title == marking) {
        return i;
      }
    }
    return null;
  }

  Widget getOptions() {
    Question question = widget.question;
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
                          : widget.marking != null
                              ? widget.marking == question.options![index].title
                                  ? findIndexOfOption(
                                      question.options!, widget.marking!)
                                  : null
                              : null,
                      onChanged: (int? value) {
                        widget.questionEdited();
                        widget.addAnswer(
                            'M', question.options![index], question);
                      },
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
              selected: widget.marking == null ? false : widget.marking == "T",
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
                      : widget.marking != null
                          ? widget.marking == 'T'
                              ? 1
                              : 0
                          : 0
                  : 0,
              onChanged: (int? value) {
                widget.addAnswer('T', 'T', question);
              },
              controlAffinity: ListTileControlAffinity.trailing,
              tileColor: Colors.transparent,
            ),
            RadioListTile<int>(
              selected: widget.marking == null ? false : widget.marking == "F",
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
                      : widget.marking != null
                          ? widget.marking == 'T'
                              ? 1
                              : 0
                          : 0
                  : 0,
              onChanged: (int? value) {
                widget.questionEdited();
                widget.addAnswer('T', 'F', question);
              },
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
                initialValue: widget.answers.containsKey(question.id) != null
                    ? widget.answers.containsKey(question.id)
                        ? widget.answers[question.id]
                        : widget.marking != null
                            ? widget.marking
                            : ""
                    : "",
                onChanged: ((value) {
                  widget.questionEdited();
                  widget.addAnswer('F', value, question);
                }),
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
