// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/AttendanceListModel.dart';
import 'package:infixedu/utils/model/GlobalClass.dart';

import '../../../utils/widget/AttendanceReportRow.dart';

class StudentAttendanceList extends StatefulWidget {
  final String? classCode;

  final String? date;
  final String? token;
  final dynamic All_Classes;
  final dynamic schoolId;

  StudentAttendanceList(
      {this.date, this.classCode, this.All_Classes, this.schoolId, this.token});
  @override
  _StudentAttendanceListState createState() => _StudentAttendanceListState();
}

class _StudentAttendanceListState extends State<StudentAttendanceList> {
  String? date;
  bool? isResponse;
  int? classId;
  String? classname;
  String? section;
  int total = 0;
  int present = 0;
  int absentno = 0;
  int totalStudent = 0;
  var function = GlobalDatae();
  GlobalKey _key = GlobalKey();
  String? token;
  bool attendanceDone = false;
  late Future<ReportsList> studentAttendance;
  late ReportsList studentAttendanceReportList;
  final List<dynamic> attendanceList = [];
  final Map<String, dynamic> attendances = {};
  String? attendanceType;

  @override
  void initState() {
    super.initState();
    setState(() {
      isResponse = false;
      function.setZero();
      studentAttendance =
          getAttendance(widget.date, widget.schoolId, widget.classCode);
      studentAttendance.then((value) {
        setState(() {
        studentAttendanceReportList = value;
          attendanceDone = true;
        });
      });
    });
  }

  void changeAttendStatus() {
    setState(() {
      present = function.getPresent();
      absentno = function.getAbsent();
      // "INCLUDE LATER"
      // lateno = function.getLate();
      // halfDay = function.getHalfDay();

      // marked = present + absentno + lateno + halfDay;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Color.fromARGB(
          255, 255, 190, 0), //or set color with: Color(0xFF0000FF)
    ));

    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
          key: _key,
          appBar: CustomAppBarWidget(
            title: 'Student\'s Attendance',
          ),
          backgroundColor: Colors.white,
          resizeToAvoidBottomInset: true,
          body: attendanceDone == false
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: 20),
                    SizedBox(height: 20),
                    Center(
                        child: CupertinoActivityIndicator()),
                  ],
                )
              : Column(children: <Widget>[
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                          child: Column(
                        children: [
                          Text("Class",
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium!
                                  .copyWith(fontSize: ScreenUtil().setSp(16))),
                        ],
                      )),
                      Expanded(
                          child: Column(
                        children: [
                          Text("Section",
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium!
                                  .copyWith(fontSize: ScreenUtil().setSp(16))),
                        ],
                      )),
                      Expanded(
                          child: Column(
                        children: [
                          Text("Total",
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium!
                                  .copyWith(fontSize: ScreenUtil().setSp(16))),
                        ],
                      )),
                      Expanded(
                          child: Column(
                        children: [
                          Text(
                            "Present",
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium!
                                .copyWith(fontSize: ScreenUtil().setSp(16)),
                          ),
                        ],
                      )),
                      Expanded(
                          child: Column(
                        children: [
                          Text(
                            "Absent",
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium!
                                .copyWith(fontSize: ScreenUtil().setSp(16)),
                          ),
                        ],
                      ))
                    ],
                  ),
                   Expanded(
                child: FutureBuilder<ReportsList>(
                  future: studentAttendance,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      if (snapshot.data!.reports.length > 0) {
                        return ListView.builder(
                          shrinkWrap: true,
                          itemCount: snapshot.data!.reports.length,
                          itemBuilder: (context, index) {
                            return AttendanceReportRow(
                                snapshot.data!.reports[index]);
                          },
                        );
                      } else {
                        return Utils.noDataWidget();
                      }
                    } else {
                      return Center(child: CupertinoActivityIndicator());
                    }
                  },
                ),
              ),
                ])),
    );
  }

  
  Future<ReportsList> getAttendance(
      String? attendancedate, dynamic schoolId, String? classId) async {
    print(InfixApi.getClassDetailsReport(attendancedate, schoolId, classId));
    final response = await http.get(
        Uri.parse(
            InfixApi.getClassDetailsReport(attendancedate, schoolId, classId)),
        headers: Utils.setHeader(widget.token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return ReportsList.fromJson(jsonData['data']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
