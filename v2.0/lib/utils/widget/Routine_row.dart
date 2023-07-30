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

  void initState() {
    classRoutine.sort(((a, b) =>  _parseTime(a.startTime).compareTo(_parseTime(b.startTime))));
  //   classRoutine.forEach((timeSlot) {
  //   print("Start Time: ${timeSlot.startTime}, End Time: ${timeSlot.endTime}");
  // });
    super.initState();
  }
  // Function to parse time strings in the format "hh:mm AM/PM" to DateTime
  DateTime _parseTime(String? timeString) {
    if(timeString == null)
    {
      return DateTime.now();
    }
  List<String> timeParts = timeString.split(' ');
  String time = timeParts[0];
  String amPm = timeParts[1];

  List<String> timeValues = time.split(':');
  int hour = int.parse(timeValues[0]);
  int minute = int.parse(timeValues[1]);

  if (amPm == 'PM' && hour != 12) {
    hour += 12;
  } else if (amPm == 'AM' && hour == 12) {
    hour = 0;
  }

  return DateTime(0, 1, 1, hour, minute);
}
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
                              child: Text('Period',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall!
                                      .copyWith(),
                                       textAlign: TextAlign.center),
                            ),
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
                            classRoutine[index].period,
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
