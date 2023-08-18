// Dart imports:
import 'dart:math';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Project imports:
import 'package:infixedu/utils/model/ActiveOnlineExam.dart';

import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/model/ONlineExamResult.dart';
import 'package:infixedu/utils/model/OnlineExamResultModel.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

import '../../screens/student/onlineExam/OnlinExamReviewQuestionScreen.dart';
import '../../screens/student/onlineExam/OnlineExamStartScreen.dart';

// ignore: must_be_immutable
class OnlineExamResultRowNew extends StatelessWidget {
  OnlineExamResultNew result;

  OnlineExamResultRowNew(this.result);

  Random random = Random();

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Text(
                    result.examName,
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          fontSize: ScreenUtil().setSp(20),
                          fontWeight: FontWeight.w600,
                          color: Color.fromARGB(255, 255, 190, 0),
                        ),
                  ),
                ),
                InkWell(
                  onTap: (){
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => OnlineExamReviewQuestionScreen(result)));
                  },
                  child: Container(
                    width: MediaQuery.of(context).size.width/3,
                    decoration: BoxDecoration(color: Colors.purple),
                    child: Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: Text(
                    'Review',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium!
                        .copyWith(
                            color: Colors.white, fontWeight: FontWeight.w500),
                  ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10.0),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Subject',
                          maxLines: 1,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(fontWeight: FontWeight.w500),
                        ),
                        SizedBox(
                          height: 10.0,
                        ),
                        Text(
                          result.subjectName,
                          maxLines: 1,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Date',
                          maxLines: 1,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(fontWeight: FontWeight.w500),
                        ),
                        SizedBox(
                          height: 10.0,
                        ),
                        Text(
                          '${result.examEndTime.day.toString().padLeft(2, '0')}-${result.examEndTime.month.toString().padLeft(2, '0')}-${result.examEndTime.year}',
                          maxLines: 1,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Result',
                          maxLines: 1,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(fontWeight: FontWeight.w500),
                        ),
                        SizedBox(
                          height: 5.0,
                        ),
                        getStatus(context, result.totalMarks, result.minMarks),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10.0),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Total Marks',
                          maxLines: 1,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        SizedBox(
                          height: 10.0,
                        ),
                        Text(
                          result.totalExamMarks.toString(),
                          maxLines: 1,
                          style: Theme.of(context).textTheme.headlineMedium!,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Marks Obtained',
                          maxLines: 1,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(fontWeight: FontWeight.w500),
                        ),
                        SizedBox(
                          height: 10.0,
                        ),
                        Text(
                          result.totalMarks.toString(),
                          maxLines: 1,
                          style: Theme.of(context).textTheme.headlineMedium!,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Percentage',
                          maxLines: 1,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(fontWeight: FontWeight.w500),
                        ),
                        SizedBox(
                          height: 10.0,
                        ),
                        Text(
                          calculatePercentage(result.totalMarks.toDouble(),result.totalExamMarks.toDouble()).toString() + '%',
                          maxLines: 1,
                          style: Theme.of(context).textTheme.headlineMedium!,
                        ),
                      ],
                    ),
                  ),
                ],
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
          ],
        ),
      ),
    );
  }
  double truncateTo2DecimalPlaces(double num) {
  return (num * 100).truncateToDouble() / 100;
}
double calculatePercentage(double marksObtained, double totalMarks) {
  if (totalMarks == 0) {
    throw ArgumentError('Total marks cannot be zero.');
  }
    double percentage = (marksObtained / totalMarks) * 100;
  return truncateTo2DecimalPlaces(percentage);
}

  Widget getStatus(
      BuildContext context, int totalObtainedMarks, int minimumnMarks) {
    if (calculatePercentage(result.totalMarks.toDouble(),result.totalExamMarks.toDouble()) <= minimumnMarks) {
      return Container(
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(color: Colors.red.shade500),
        child: Padding(
          padding: const EdgeInsets.all(5.0),
          child: Text(
            'Fail',
            textAlign: TextAlign.center,
            maxLines: 1,
            style: Theme.of(context)
                .textTheme
                .headlineMedium!
                .copyWith(color: Colors.white, fontWeight: FontWeight.w500),
          ),
        ),
      );
    } else {
      return Container(
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(color: Colors.green.shade600),
        child: Padding(
          padding: const EdgeInsets.all(5.0),
          child: Text(
            'Pass',
            textAlign: TextAlign.center,
            maxLines: 1,
            style: Theme.of(context)
                .textTheme
                .headlineMedium!
                .copyWith(color: Colors.white, fontWeight: FontWeight.w500),
          ),
        ),
      );
    }
  }
}
