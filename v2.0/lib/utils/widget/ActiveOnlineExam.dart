// Dart imports:
import 'dart:math';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Project imports:
import 'package:infixedu/utils/model/ActiveOnlineExam.dart';

import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

import '../../screens/student/onlineExam/OnlineExamStartScreen.dart';

// ignore: must_be_immutable
class ActiveOnlineExamRow extends StatelessWidget {
  ActiveOnlineExam exam;

  ActiveOnlineExamRow(this.exam);

  Random random = Random();

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    exam.title,
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          fontSize: ScreenUtil().setSp(20),
                          fontWeight: FontWeight.w600,
                          color: Color.fromARGB(255, 255, 190, 0),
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
                          exam.subjectName,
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
                          '${exam.date.day.toString().padLeft(2,'0')}-${exam.date.month.toString().padLeft(2,'0')}-${exam.date.year}',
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
                          'Action',
                          maxLines: 1,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(fontWeight: FontWeight.w500),
                        ),
                        SizedBox(
                          height: 5.0,
                        ),
                        getStatus(context, exam.status, exam.isRunning,
                            exam.isClosed, exam.endDateTime, exam.startTime),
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
                          'Start Time',
                          maxLines: 1,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(fontWeight: FontWeight.w500,color: Colors.green),
                        ),
                        SizedBox(
                          height: 10.0,
                        ),
                        Text(
                          Utils.formatTimeToAMPM(exam.startTime),
                          maxLines: 1,
                          style: Theme.of(context).textTheme.headlineMedium!.copyWith(color: Colors.green),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'End Time',
                          maxLines: 1,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(fontWeight: FontWeight.w500,color: Colors.red),
                        ),
                        SizedBox(
                          height: 10.0,
                        ),
                        Text(
                          Utils.formatTimeToAMPM(exam.endTime),
                          maxLines: 1,
                          style: Theme.of(context).textTheme.headlineMedium!.copyWith(color: Colors.red),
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

  Widget getExamStatusWidget(
      {BuildContext? context,
      dynamic isRunning,
      dynamic isWaiting,
      dynamic isClosed}) {
    if (isRunning == 1) {
      return Text(
        'Running',
        textAlign: TextAlign.center,
        maxLines: 1,
        style: Theme.of(context!)
            .textTheme
            .headlineMedium!
            .copyWith(color: Colors.black, fontWeight: FontWeight.w500),
      );
    } else if (isWaiting == 1) {
      return Text(
        'Pending',
        textAlign: TextAlign.center,
        maxLines: 1,
        style: Theme.of(context!)
            .textTheme
            .headlineMedium!
            .copyWith(color: Colors.black, fontWeight: FontWeight.w500),
      );
    } else if (isClosed == 1) {
      return Text(
        'Closed',
        textAlign: TextAlign.center,
        maxLines: 1,
        style: Theme.of(context!)
            .textTheme
            .headlineMedium!
            .copyWith(color: Colors.black, fontWeight: FontWeight.w500),
      );
    } else {
      return Text(
        'not assigned',
        textAlign: TextAlign.center,
        maxLines: 1,
        style: Theme.of(context!)
            .textTheme
            .headlineMedium!
            .copyWith(color: Colors.black, fontWeight: FontWeight.w500),
      );
    }
  }

  Widget getStatus(BuildContext context, dynamic status, dynamic isRunning,
      dynamic isClosed, DateTime endDateTime, DateTime startDateTime) {
        print(DateTime.now().compareTo(endDateTime) > 0);
        print(startDateTime.subtract(Duration(minutes: 10)));
        print(DateTime.now().compareTo(startDateTime.subtract(Duration(minutes: 10))) < 0);
    if (DateTime.now().compareTo(endDateTime) > 0 ||
        DateTime.now().compareTo(startDateTime.subtract(Duration(minutes: 10))) < 0) {
      return Container(
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(color: Colors.red.shade500),
        child: Padding(
          padding: const EdgeInsets.all(5.0),
          child: Text(
            'Not Active',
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
      return InkWell(
        onTap: () {
            Navigator.pushReplacement(context, ScaleRoute(page: OnlineExamStartScreen(exam)));
        },
        child: Container(
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(color: Colors.indigo.shade500),
          child: Padding(
            padding: const EdgeInsets.all(5.0),
            child: Text(
              'Take Exam',
              textAlign: TextAlign.center,
              maxLines: 1,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium!
                  .copyWith(color: Colors.white, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      );

      /* if(isClosed == 0){
        return InkWell(
          onTap: (){
            print('TAKE EXAM'); // TODO:: ONLINE EXAM TAKE
          },
          child: Container(
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(color: Colors.indigo.shade500),
            child: Padding(
              padding: const EdgeInsets.all(5.0),
              child: Text(
                'Take Exam',
                textAlign: TextAlign.center,
                maxLines: 1,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium!
                    .copyWith(color: Colors.white, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        );
      }else{
        return Container(
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(color: Colors.red.shade500),
          child: Padding(
            padding: const EdgeInsets.all(5.0),
            child: Text(
              'Closed',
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
      */
    }
  }
}
