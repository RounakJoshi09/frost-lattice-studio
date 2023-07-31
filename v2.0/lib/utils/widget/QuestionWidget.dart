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
  QuestionWidget({required this.question, required this.currentIndex});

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
            padding: const EdgeInsets.only(top:8.0),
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
            padding: const EdgeInsets.only(top: 8.0,bottom: 4.0),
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
        int selectedOptionIndex = 2;
        return Column(
            children: List.generate(question.options!.length, (index) {
          return RadioListTile<int>(
            contentPadding: EdgeInsets.symmetric(horizontal: 4.0,),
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
            groupValue: selectedOptionIndex,
            onChanged: (int? value) {
              print(value);
            },
            controlAffinity: ListTileControlAffinity.trailing,
            tileColor: Colors.transparent,
          );
        }));
      }
      return Container();
    } else if (question.type == 'T') {
      return Container();
    } else {
      return Container();
    }
  }
}
