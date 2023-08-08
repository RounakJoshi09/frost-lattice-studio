// Dart imports:
import 'dart:convert';
import 'dart:math';

// Flutter imports:
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;
import 'package:infixedu/screens/student/onlineExam/OnlineExamQuestionScreen.dart';

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/model/Response.dart';
import 'package:intl/intl.dart';

import '../../../utils/apis/Apis.dart';
import '../../../utils/model/ActiveOnlineExam.dart';
import '../../../utils/widget/ScaleRoute.dart';

class OnlineExamStartScreen extends StatefulWidget {
  ActiveOnlineExam exam;
  OnlineExamStartScreen(this.exam);

  @override
  State<OnlineExamStartScreen> createState() => _OnlineExamStartScreenState();
}

class _OnlineExamStartScreenState extends State<OnlineExamStartScreen> {
  late DateTime _currentTime;
  String? _token;
  String? userId;
  bool showLoader = false;
  @override
  void initState() {
    super.initState();
    Utils.getStringValue('token').then((value) => _token = value);
    Utils.getStringValue('id').then((value) => userId = value);
    _updateTime();
  }

  void _updateTime() {
    if (mounted) {
      setState(() {
        _currentTime = DateTime.now();
        if(_currentTime.compareTo(widget.exam.endDateTime) > 0 )
        {
          Navigator.pop(context);
        }
      });
      Future.delayed(Duration(seconds: 1), _updateTime);
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Color.fromARGB(
          255, 255, 190, 0), //or set color with: Color(0xFF0000FF)
    ));
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      systemNavigationBarColor: Color.fromARGB(255, 255, 213, 88),
    ));
    int timeRemainingSeconds =
        widget.exam.endDateTime.difference(_currentTime).inSeconds;
    int timeRemainingStartSeconds =
        widget.exam.startTime.difference(_currentTime).inSeconds;
    int hoursStartRemaining = timeRemainingStartSeconds ~/ 3600;
    int minutesStartRemaining = (timeRemainingStartSeconds % 3600) ~/ 60;
    int secondsStartRemaining = (timeRemainingStartSeconds % 60);
    int hoursRemaining = timeRemainingSeconds ~/ 3600;
    int minutesRemaining = (timeRemainingSeconds % 3600) ~/ 60;
    int secondsRemaining = timeRemainingSeconds % 60;
    int totalDurationMinutes =
        widget.exam.endTime.difference(widget.exam.startTime).inMinutes;
    String formattedStartTime =
        DateFormat('hh:mm a').format(widget.exam.startTime);
    String formattedTotalDuration =
        '${totalDurationMinutes ~/ 60} hours ${totalDurationMinutes % 60} minutes';
    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(title: widget.exam.title),
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.exam.title}',
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(
                              fontSize: ScreenUtil().setSp(20),
                              fontWeight: FontWeight.w600,
                              color: Color.fromARGB(255, 255, 190, 0),
                            ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Exam Instructions:',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                            border: Border.all(width: 1, color: Colors.purple)),
                        height: min(130.h,
                            ((widget.exam.instruction.length / 30) * 20.h)),
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: SingleChildScrollView(
                            child: Text(
                              widget.exam.instruction,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium!
                                  .copyWith(fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 12),
                      (_currentTime.compareTo(widget.exam.startTime) < 0)
                          ? Text(
                              'Time Remaining to Start Exam:',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            )
                          : Text(
                              'Time Remaining to End Exam:',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                      (_currentTime.compareTo(widget.exam.startTime) < 0)
                          ? Text(
                              '$hoursStartRemaining hours, $minutesStartRemaining minutes, $secondsStartRemaining seconds',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium!
                                  .copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: Colors.green),
                            )
                          : Text(
                              '$hoursRemaining hours, $minutesRemaining minutes, $secondsRemaining seconds',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium!
                                  .copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: Colors.red),
                            ),
                      SizedBox(height: 12),
                      Text(
                        'Total Duration of Exam:',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        formattedTotalDuration,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium!
                            .copyWith(fontWeight: FontWeight.w500),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Total Marks:',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${widget.exam.totalMarks}',
                        style: TextStyle(fontSize: 16),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Minimum Marks:',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${widget.exam.percentage}',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium!
                            .copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.redAccent),
                      ),
                    ],
                  ),
                ),
              ),
            ),
              showLoader == true
                ? Center(
                    child: CircularProgressIndicator(),
                  )
                : Container(),
          ],
        ),
        bottomNavigationBar: GestureDetector(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Container(
              alignment: Alignment.center,
              width: MediaQuery.of(context).size.width,
              height: 50.0,
              decoration: Utils.gradientBtnDecoration,
              child: Text(
                "Start",
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.white, fontSize: ScreenUtil().setSp(16)),
              ),
            ),
          ),
          onTap: () async {
            if (DateTime.now().compareTo(widget.exam.startTime) < 0) {
              Utils.showToast('Exam Not Started Yet');
            } else if(DateTime.now().compareTo(widget.exam.endDateTime) > 0)
            {
              Utils.showToast('Exam is Finished');
            } 
            else {
              ResponseObject response = await startExam();
              if(response.statusCode == '200')
              {
              Utils.showToast(response.message);
              Navigator.pushReplacement(context,
                  ScaleRoute(page: OnlineExamQuestionScreen(widget.exam,userId)));
              }
              else
              {
                Utils.showToast(response.message);
              }
            }
          },
        ),
      ),
    );
  }

  Future<ResponseObject> startExam() async {
    setState(() {
      showLoader = true;
    });
    print(InfixApi.startOnlineExam(widget.exam.schoolId.toString()));
    final response = await http.post(
        Uri.parse(InfixApi.startOnlineExam(widget.exam.schoolId.toString())),
        headers: Utils.setHeader(_token.toString()),
        body: jsonEncode(<String, dynamic>{
          "online_exam_id": widget.exam.id,
          "user_id": userId,
          "submit": "0"
        }));
    print(response.statusCode);
    setState(() {
      showLoader = false;
    });
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return new ResponseObject(
          message: jsonData['message'],
          statusCode: jsonData['data'],
          success: true);
    } else {
      return new ResponseObject(
          message: 'Something Went Wrong', statusCode: '400', success: true);
    }
  }
}
