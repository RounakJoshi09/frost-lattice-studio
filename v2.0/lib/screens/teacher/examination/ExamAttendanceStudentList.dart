// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/Attendance.dart';
import 'package:infixedu/utils/model/ExamStudent.dart';
import 'package:infixedu/utils/model/ExamStudentAttendance.dart';
import 'package:infixedu/utils/model/GlobalClass.dart';
import 'package:infixedu/utils/model/Student.dart';
import 'package:infixedu/utils/widget/ShimmerListWidget.dart';
import 'package:infixedu/utils/widget/StudentAttendanceRow.dart';
import 'package:infixedu/utils/widget/StudentExamAttendanceRow.dart';

// ignore: must_be_immutable
class StudentListExamAttendance extends StatefulWidget {
  int classCode;
  int sectionCode;
  int subjectCode;
  int examCode;
  String className;
  String sectionName;
  String examName;
  String subjectName;
  String token;
  dynamic schoolId;
  StudentListExamAttendance(
      {this.classCode,
      this.sectionCode,
      this.subjectCode,
      this.examCode,
      this.token,
      this.schoolId,
      this.className,
      this.sectionName,
      this.examName,
      this.subjectName});

  @override
  _StudentListExamAttendanceState createState() =>
      _StudentListExamAttendanceState(
          classCode: classCode,
          sectionCode: sectionCode,
          examCode: examCode,
          subjectCode: subjectCode,
          token: token,
          schoolId: schoolId,
          className: className,
          examName: examName,
          sectionName: sectionName,
          subjectName: subjectName);
}

class _StudentListExamAttendanceState extends State<StudentListExamAttendance> {
  int classCode;
  int sectionCode;
  int subjectCode;
  int examCode;
  String className;
  String sectionName;
  String examName;
  String subjectName;
  Future<ExamStudentAttendanceList> attendances;
  List<String> absent = [];
  int totalStudent = 0;
  var function = GlobalDatae();
  GlobalKey _key = GlobalKey();
  String token;
  bool attendanceDone = false;
  dynamic schoolId;
  int present = 0;
  int absentno = 0;
  int medical = 0;
  int total = 0;
  int marked = 0;
  bool isResponse = false;
  final List<dynamic> attendanceId = [];
  final Map<String, dynamic> attendanceStatus = {};
  bool setAttendance = false;

  Future<ExamStudentList> newStudents;

  _StudentListExamAttendanceState({
    this.classCode,
    this.sectionCode,
    this.subjectCode,
    this.examCode,
    this.token,
    this.schoolId,
    this.className,
    this.sectionName,
    this.examName,
    this.subjectName,
  });
  void changeAttendStatus() {
    setState(() {
      present = function.getPresent();
      absentno = function.getAbsent();
      medical = function.getMedical();
      marked = present + absentno + medical;
    });
  }

  void saveAttendance() async {
    // attendanceId.forEach((element) {
    //   print(element);
    // });
    // attendanceStatus.forEach((key, value) {
    //   print("$key -> $value");
    // });
    setState(() {
      isResponse = true;
    });
    print(InfixApi.examAttendanceStore(widget.schoolId));
    final response = await http.post(
      Uri.parse(InfixApi.examAttendanceStore(widget.schoolId)),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        "Authorization": widget.token.toString(),
      },
      body: json.encode(<String, dynamic>{
        "class_id": widget.classCode.toString(),
        "section_id": widget.sectionCode.toString(),
        "subject_id": widget.subjectCode.toString(),
        "exam_id": widget.examCode.toString(),
        "id": attendanceId,
        "attendance": attendanceStatus,
      }),
    );
    print(response.body);
    var jsonString = jsonDecode(response.body);
    if (jsonString['message'] == 'Attendance Marks success') {
      Utils.showToast('Attendance Added Successfully');
      setState(() {
        isResponse = false;
      });
      Navigator.of(context).pop();
    } else {
      Utils.showToast('Something went wrong');
      setState(() {
        isResponse = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    function.setZero();
    setState(() {
      newStudents = getExamStudent(schoolId);
      attendances = getStudentAttendance(schoolId);
      newStudents.then((value) {
        total = value.examStudents.length;
        value.examStudents.forEach((element) {
          attendanceId.add(element.id);
          attendanceStatus
              .addAll(<String, dynamic>{element.id.toString(): "P"});
          function.addPresent();
        });
      });
      attendances.then((value) {
        value.examStudentAttendance.forEach((element) {
//print("${element.id} ->  ${element.attendanceType}");
          newStudents.then((students) {
            students.examStudents.forEach((stud) {
              if (stud.id == element.id) {
                attendanceStatus[stud.id.toString()] = element.attendanceType;
                stud.attendanceType = element.attendanceType;
                if (stud.attendanceType == "P") {
                } else if (stud.attendanceType == "A") {
                  {
                    function.addAbsent();
                    function.subPrsent();
                  }
                } else if (stud.attendanceType == "M") {
                  {
                    function.addMedical();
                    function.subPrsent();
                  }
                }
              }

              // print(stud.id);
              // print(stud.fullName);
              // print(stud.admissionNo);
              // print(stud.attendanceType);
              // print(stud.rollNo);
            });
            setState(() {
              present = function.getPresent();
              absentno = function.getAbsent();
              medical = function.getMedical();

              marked = present + absentno + medical;
            });
          });
        });
        setState(() {
          setAttendance = true;
        });
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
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
          title: '$examName',
        ),
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            attendanceDone == true
                ? Padding(
                    padding: const EdgeInsets.only(
                        left: 12.0, top: 2.0, bottom: 2.0, right: 2.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Student attendance not done yet.",
                          style: Theme.of(context)
                              .textTheme
                              .headline4
                              .copyWith(fontSize: ScreenUtil().setSp(15)),
                        ),
                      ],
                    ),
                  )
                : Container(),
            Padding(
              padding: const EdgeInsets.only(
                  left: 12.0, top: 2.0, bottom: 2.0, right: 2.0),
              child: Text(
                "$subjectName",
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .headline4
                    .copyWith(fontSize: ScreenUtil().setSp(18)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(
                  left: 12.0, top: 2.0, bottom: 2.0, right: 2.0),
              child: Text(
                "Total- $total | Marked - $marked",
                style: Theme.of(context)
                    .textTheme
                    .headline4
                    .copyWith(fontSize: ScreenUtil().setSp(16)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                "Present - $present | Absent - $absentno | Medical- $medical ",
                style: Theme.of(context)
                    .textTheme
                    .headline4
                    .copyWith(fontSize: ScreenUtil().setSp(16)),
              ),
            ),
            Expanded(
              child: FutureBuilder<ExamStudentList>(
                future: newStudents,
                builder: (context, snapshot) {
                  if (snapshot.hasData && setAttendance == true) {
                    totalStudent = snapshot.data.examStudents.length;
                    //    print(totalStudent);
                    snapshot.data.examStudents.sort((a, b) {
                      return a.fullName
                          .toString()
                          .toLowerCase()
                          .compareTo(b.fullName.toString().toLowerCase());
                    });
                    return ListView.builder(
                      itemCount: snapshot.data.examStudents.length,
                      itemBuilder: (context, index) {
                        return StudentExamAttendanceRow(
                          examStudent: snapshot.data.examStudents[index],
                          mClass: classCode,
                          mSection: sectionCode,
                          token: token,
                          schoolId: schoolId,
                          className: className,
                          examName: examName,
                          mExam: examCode,
                          mSubject: subjectCode,
                          sectionName: sectionName,
                          subjectName: subjectName,
                          changeAttenStatus: () => changeAttendStatus(),
                          attendanceId: attendanceId,
                          attendanceStatus: attendanceStatus,
                        );
                      },
                    );
                  } else {
                    return ListView.builder(
                      itemCount: 10,
                      itemBuilder: (context, index) {
                        return ShimmerList(
                          itemCount: 1,
                          height: 80,
                        );
                      },
                    );
                  }
                },
              ),
            ),
            Center(
              child: Padding(
                padding: EdgeInsets.all(2.0),
                child: GestureDetector(
                  child: Container(
                    alignment: Alignment.center,
                    width: MediaQuery.of(context).size.width * 0.5,
                    height: 50.0,
                    decoration: Utils.gradientBtnDecoration,
                    child: Text(
                      "Save",
                      style: Theme.of(context).textTheme.headline4.copyWith(
                          color: Colors.white,
                          fontSize: ScreenUtil().setSp(14)),
                    ),
                  ),
                  onTap: () {
                    //   print(attendanceStatus);
                    saveAttendance();
                    // showAlertDialog(context);
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: isResponse == true
                  ? LinearProgressIndicator(
                      backgroundColor: Colors.transparent,
                    )
                  : Text(''),
            ),
          ],
        ),
      ),
    );
  }

  Future<ExamStudentAttendanceList> getStudentAttendance(
      dynamic schoolId) async {
    print(InfixApi.examAttendanceSearch(schoolId, widget.classCode,
        widget.sectionCode, widget.examCode, widget.subjectCode));
    final response = await http.get(
      Uri.parse(InfixApi.examAttendanceSearch(schoolId, widget.classCode,
          widget.sectionCode, widget.examCode, widget.subjectCode)),
      headers: Utils.setHeader(token),
    );

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print("Check Attendance");
      print(jsonData);
      return ExamStudentAttendanceList.fromJson(
          jsonData['data']['exam_attendance_childs']);
    } else {
      throw Exception('Failed to load');
    }
  }

  Future<ExamStudentList> getExamStudent(dynamic schoolId) async {
    print(InfixApi.examAttendanceSearch(schoolId, widget.classCode,
        widget.sectionCode, widget.examCode, widget.subjectCode));
    final response = await http.get(
      Uri.parse(InfixApi.examAttendanceSearch(schoolId, widget.classCode,
          widget.sectionCode, widget.examCode, widget.subjectCode)),
      headers: Utils.setHeader(token),
    );

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print("Check Attendance");
      print(jsonData);
      if (jsonData['data'] == "exam schedules Not found") {
        Utils.showToast("Exam Schedule Not Found");
        Navigator.pop(context);
      }
      return ExamStudentList.fromJson(jsonData['data']['students']);
    } else {
      throw Exception('Failed to load');
    }
  }

  void sentNotificationToSection() async {
    final response = await http.get(Uri.parse(
        InfixApi.sentNotificationToSection('Attendance', 'Attendance sunmitted',
            '$classCode', '$sectionCode', '$schoolId')));
    if (response.statusCode == 200) {}
  }

  // Future<StudentList> getAllStudent() async {
  //   final response = await http.get(Uri.parse(url),
  //       headers: Utils.setHeader(token.toString()));

  //   if (response.statusCode == 200) {
  //     var jsonData = jsonDecode(response.body);

  //     return StudentList.fromJson(jsonData['data']['students']);
  //   } else {
  //     throw Exception('Failed to load');
  //   }
  // }

  // showAlertDialog(BuildContext context) {
  //   showDialog<void>(
  //     barrierDismissible: false,
  //   //  context: _key.currentContext,
  //     builder: (BuildContext context) {
  //       // if (function.getAbsent() == 0) {
  //       //   setDefaultAttendance();
  //       // }

  //       return Column(
  //         mainAxisAlignment: MainAxisAlignment.end,
  //         children: <Widget>[
  //           Padding(
  //             padding: const EdgeInsets.all(0),
  //             child: Container(
  //               height: MediaQuery.of(context).size.height / 2,
  //               width: MediaQuery.of(context).size.width,
  //               color: Colors.white,
  //               child: Padding(
  //                 padding: const EdgeInsets.only(left: 10.0, top: 20.0),
  //                 child: Column(
  //                   mainAxisAlignment: MainAxisAlignment.center,
  //                   children: <Widget>[
  //                     Padding(
  //                       padding: EdgeInsets.only(bottom: 20.0),
  //                       child: Card(
  //                           child: CircleAvatar(
  //                             radius: 30.0,
  //                             backgroundColor: Colors.greenAccent.shade700,
  //                             child: Icon(
  //                               Icons.done,
  //                               color: Colors.white,
  //                             ),
  //                           ),
  //                           elevation: 18.0,
  //                           shape: CircleBorder(),
  //                           clipBehavior: Clip.antiAlias),
  //                     ),
  //                     Padding(
  //                       padding: const EdgeInsets.only(bottom: 10.0),
  //                       child: Text(
  //                         'Success!',
  //                         textAlign: TextAlign.center,
  //                         maxLines: 1,
  //                         style: Theme.of(context).textTheme.headline6.copyWith(
  //                             fontWeight: FontWeight.w500, fontSize: 18.0),
  //                       ),
  //                     ),
  //                     Padding(
  //                       padding: const EdgeInsets.only(bottom: 10.0),
  //                       child: Text(
  //                         'Total student : $totalStudent',
  //                         textAlign: TextAlign.center,
  //                         maxLines: 1,
  //                         style: Theme.of(context)
  //                             .textTheme
  //                             .headline6
  //                             .copyWith(fontWeight: FontWeight.w500),
  //                       ),
  //                     ),
  //                     Padding(
  //                       padding: const EdgeInsets.only(bottom: 10.0),
  //                       child: Text(
  //                         'Total Absent : ${function.getAbsent()}',
  //                         textAlign: TextAlign.center,
  //                         maxLines: 1,
  //                         style: Theme.of(context)
  //                             .textTheme
  //                             .headline6
  //                             .copyWith(fontWeight: FontWeight.w500),
  //                       ),
  //                     ),
  //                     Padding(
  //                       padding: EdgeInsets.only(
  //                           bottom: 10.0, left: 10.0, right: 10.0, top: 15.0),
  //                       child: GestureDetector(
  //                         child: Container(
  //                           alignment: Alignment.center,
  //                           width: MediaQuery.of(context).size.width,
  //                           height: 50.0,
  //                           decoration: BoxDecoration(
  //                             borderRadius: BorderRadius.circular(20.0),
  //                             color: Colors.purple,
  //                           ),
  //                           child: Text(
  //                             "OK",
  //                             style: Theme.of(context)
  //                                 .textTheme
  //                                 .headline4
  //                                 .copyWith(
  //                                     color: Colors.white, fontSize: 16.0),
  //                           ),
  //                         ),
  //                         onTap: () {
  //                           sentNotificationToSection();
  //                      //     Navigator.pop(_key.currentContext);
  //                           Navigator.pop(context);
  //                         },
  //                       ),
  //                     )
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           )
  //         ],
  //       );
  //     },
  //   );
  // }

  // void setDefaultAttendance() async {
  //   print(InfixApi.attendanceDefaultSent(
  //       date, '$classCode', '$sectionCode', '$schoolId'));
  //   final response = await http.get(
  //       Uri.parse(InfixApi.attendanceDefaultSent(
  //           date, '$classCode', '$sectionCode', '$schoolId')),
  //       headers: Utils.setHeader(token));
  //   print(response.statusCode);
  //   if (response.statusCode == 200) {
  //     debugPrint('Attendance default successful');
  //   } else {
  //     throw Exception('Failed to load');
  //   }
  // }
}
