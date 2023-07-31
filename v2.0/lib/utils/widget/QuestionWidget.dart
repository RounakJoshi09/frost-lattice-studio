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
  QuestionWidget(
      {required this.question,
      required this.currentIndex,
      required this.addAnswer,
      required this.answers,
      required this.attemptedQuestions,
      required this.addAttemptQuestion,
      });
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
            child: HtmlWidget(
              question.question,
              enableCaching: true,
              textStyle: Theme.of(context).textTheme.headlineLarge!.copyWith(
                    fontSize: ScreenUtil().setSp(20),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          getOptions()
        ],
      ),
    );
  }

  Widget getOptions() {
    Question question = widget.question;
    if (question.type == 'M') {
      if (question.options != null) {
        return Column(
            children: List.generate(question.options!.length, (index) {
          return RadioListTile<int>(
            contentPadding: EdgeInsets.symmetric(
              horizontal: 4.0,
            ),
            title: Text(
              question.options![index].title,
              style: TextStyle(
                fontSize: 18.0,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            activeColor: Colors.blue,
            value: index,
            groupValue: widget.answers.containsKey(question.id)
                ? question.options!.indexOf(widget.answers[question.id])
                : null,
            onChanged: (int? value) {
              widget.addAnswer('M', question.options![index], question);
            },
            controlAffinity: ListTileControlAffinity.trailing,
            tileColor: Colors.transparent,
          );
        }));
      }
      return Container();
    } else if (question.type == 'T') {
      return Column(
        children: [
          RadioListTile<int>(
            contentPadding: EdgeInsets.symmetric(
              horizontal: 4.0,
            ),
            title: Text(
              'True',
              style: TextStyle(
                fontSize: 18.0,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            activeColor: Colors.blue,
            value: 1,
            groupValue: widget.answers.containsKey(question.id) ? widget.answers[question.id] == 'T' ? 1 : 0 : null,
            onChanged: (int? value) {
              widget.addAnswer('T', 'T', question);
            },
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
            groupValue:  widget.answers.containsKey(question.id) ? widget.answers[question.id] == 'T' ? 1 : 0 : null,
            onChanged: (int? value) {
              widget.addAnswer('T', 'F', question);
            },
            controlAffinity: ListTileControlAffinity.trailing,
            tileColor: Colors.transparent,
          ),
        ],
      );
    } else {
      print(question.id);
      print(widget.answers[question.id]);
      TextEditingController textEditingController = new TextEditingController(text: widget.answers[question.id]);
      return Padding(
        padding: const EdgeInsets.only(top:16.0),
        child: TextFormField(
          controller: textEditingController,
          onEditingComplete: () {
            
          widget.addAnswer('F',textEditingController.text,question);
          },
          onTapOutside: (event) {
            widget.addAnswer('F',textEditingController.text,question);
          },
          onFieldSubmitted: (value) {
            widget.addAnswer('F',textEditingController.text,question);
          },
          onSaved: (newValue) {
            widget.addAnswer('F',textEditingController.text,question);
          },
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
          contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        )),
      );
      
    }
  }
}
