// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/Schedule.dart';
import 'package:infixedu/utils/model/ScheduleList.dart';
import 'package:infixedu/utils/widget/ShimmerListWidget.dart';
import 'package:infixedu/utils/widget/StudentRoutineRowWidget.dart';
import '../Utils.dart';

// ignore: must_be_immutable
class RoutineRow extends StatefulWidget {
  String? title;
  dynamic classCode;
  dynamic sectionCode;
  String? id;
  List<ClassRoutine> classRoutine;
  RoutineRow({this.title, this.classCode, this.sectionCode, this.id,required this.classRoutine});

  @override
  _ClassRoutineState createState() =>
      _ClassRoutineState(title, classCode, sectionCode,classRoutine);
}

class _ClassRoutineState extends State<RoutineRow> {
  String? title;
  dynamic classCode;
  dynamic sectionCode;
  Future<ScheduleList>? routine;
  String? _token;
  String? _school_Id;
  List<ClassRoutine> classRoutine;

  _ClassRoutineState(this.title, this.classCode, this.sectionCode,this.classRoutine);

 

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(title!,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge!
                  .copyWith(fontSize: ScreenUtil().setSp(20))),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 16.0, left: 10.0, right: 10.0),
               child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Text('Time',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall!
                                      .copyWith(),
                                       textAlign: TextAlign.center),
                            ),
                            Expanded(
                              child: Text('Subject',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall!
                                      .copyWith(), 
                                      textAlign: TextAlign.center),
                            ),
                            Expanded(
                              child: Text('Teacher',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall!
                                      .copyWith()),
                            ),
                            // Expanded(
                            //   child: Text(
                            //     'Room',
                            //     style: Theme.of(context)
                            //         .textTheme
                            //         .headlineSmall!
                            //         .copyWith(),
                            //     textAlign: TextAlign.center,
                            //   ),
                            // ),
                          ],
                        ),
                      ),
                      ListView.builder(
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: classRoutine.length,
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          return StudentRoutineRowDesign(
                            classRoutine[index].startTime! +
                                '-' +
                                classRoutine[index].endTime!,
                            classRoutine[index].isBreak == 'No'? classRoutine[index].subject : 'Break',
                            classRoutine[index].teacher,
                            classRoutine[index].room,
                          );
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Container(
                          height: 0.5,
                          decoration: BoxDecoration(
                            color: Color(0xFF415094),
                          ),
                        ),
                      )
                    ],
                  )
        ),
      ],
    );
  }

  
 
}
