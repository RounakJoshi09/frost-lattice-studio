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
        print(value.reports.length);
        studentAttendanceReportList = value;
        setState(() {
          attendanceDone = true;
        });
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    print('Date:  ${widget.date}');
    print(' token: ${widget.token}');
    print('User Checked Attendance: ${widget.All_Classes} ');
    print('class code:  ${widget.classCode}');
    print('SchoolId:  ${widget.schoolId}');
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
                    CupertinoActivityIndicator(),
                    SizedBox(height: 20),
                    Center(
                        child: Text(
                            "Fetching Attendance  of ${widget.classCode}",
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium!
                                .copyWith(fontSize: ScreenUtil().setSp(16)))),
                  ],
                )
              : ListView(children: <Widget>[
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
                  ...List.generate(studentAttendanceReportList.reports.length,
                      (i) {
                    AttendanceReport sctnWiseClassAtteRprt =
                        studentAttendanceReportList.reports[i];

                    if (sctnWiseClassAtteRprt.className == widget.classCode) {
                      return buildAttendenceReportRow(
                          className: sctnWiseClassAtteRprt.className,
                          context: context,
                          present: sctnWiseClassAtteRprt.present,
                          section: sctnWiseClassAtteRprt.section,
                          absent: sctnWiseClassAtteRprt.absent,
                          total: sctnWiseClassAtteRprt.total);
                    } else if (widget.classCode == "All Classes") {
                      return buildAttendenceReportRow(
                          className: sctnWiseClassAtteRprt.className,
                          context: context,
                          present: sctnWiseClassAtteRprt.present,
                          section: sctnWiseClassAtteRprt.section,
                          absent: sctnWiseClassAtteRprt.absent,
                          total: sctnWiseClassAtteRprt.total);
                    }
                    return SizedBox.shrink();
                  }),
                ])),
    );
  }

  buildAttendenceReportRow(
      {required BuildContext context, className, section, present, total, absent}) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0),
      child: Row(
        children: [
          Expanded(
              child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text('$className'),
              )
            ],
          )),
          Expanded(
              child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text("$section"),
              )
            ],
          )),
          Expanded(
              child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text("$total"),
              )
            ],
          )),
          Expanded(
              child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text("$present"),
              )
            ],
          )),
          Expanded(
              child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text("$absent"),
              )
            ],
          )),
        ],
      ),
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
