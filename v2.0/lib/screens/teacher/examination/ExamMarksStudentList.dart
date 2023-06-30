// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/ExamStudent.dart';
import 'package:infixedu/utils/model/ExamStudentAttendance.dart';
import 'package:infixedu/utils/model/GlobalClass.dart';
import 'package:infixedu/utils/model/MarksEntry.dart';
import 'package:infixedu/utils/model/MarksGrade.dart';
import 'package:infixedu/utils/model/StudentMarks.dart';
import 'package:infixedu/utils/model/StudentRemarks.dart';
import 'package:infixedu/utils/widget/ShimmerListWidget.dart';
import 'package:infixedu/utils/widget/StudentExamMarksRow.dart';

// ignore: must_be_immutable
class StudentListExamMarks extends StatefulWidget {
  int? classCode;
  int? sectionCode;
  int? subjectCode;
  int? examCode;
  String? className;
  String? sectionName;
  String? examName;
  String? subjectName;
  String? token;
  dynamic schoolId;
  dynamic coScholasticGrade;

  StudentListExamMarks(
      {this.classCode,
      this.sectionCode,
      this.subjectCode,
      this.examCode,
      this.token,
      this.schoolId,
      this.className,
      this.sectionName,
      this.examName,
      this.subjectName,
      this.coScholasticGrade});

  @override
  _StudentListExamMarksState createState() => _StudentListExamMarksState(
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

class _StudentListExamMarksState extends State<StudentListExamMarks> {
  int? classCode;
  int? sectionCode;
  int? subjectCode;
  int? examCode;
  String? className;
  String? sectionName;
  String? examName;
  String? subjectName;
  bool timeWindow = true;
  late Future<ExamStudentAttendanceList> attendances;
  List<String> absent = [];
  int totalStudent = 0;
  var function = GlobalDatae();
  GlobalKey _key = GlobalKey();
  String? token;
  bool attendanceDone = false;
  dynamic schoolId;
  int present = 0;
  int absentno = 0;
  int medical = 0;
  int total = 0;
  int marked = 0;
  bool isResponse = false;
  bool marksField = false;
  final List<dynamic> attendanceId = [];
  final Map<String, dynamic> attendanceStatus = {};
  final List<dynamic> studentids = [];
  Map<String, Map<String, dynamic>> marksStore = {};
  Map<String, Map<String, String?>> remarksStore = {};
  Map<String, List<dynamic>> examSids = {};
  Map<String, String?> studentRollNo = {};
  List<MarksEntry>? marksEntry;
  Map<String, String?> admissionNo = {};
  Future<ExamStudentList>? newStudents;
  Future<MarksEntryList>? marksEntryForm;
  late Future<StudentMarksList> studentMarks;
  late Future<StudentRemarks> studentRemarks;
  Future<MarksGradeList>? marksGradeList;
  Map<String, String> studentGrade = {};
  bool isShow = false;
  _StudentListExamMarksState({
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

  @override
  void initState() {
    super.initState();
    function.setZero();
    setState(() {
      studentMarks = getStudentMarks(
          schoolId); //Storing Students Already Existing Marks [student_id][exam_setup_id] = marks
      studentRemarks =
          getStudentRemarks(schoolId); //Storing Students Already Existing Marks

      marksEntryForm = getMarksEntryForm(schoolId);
      marksEntryForm != null
          ? marksEntryForm!.then((value) {
              setState(() {
                marksEntry = value.marksEntries;
                marksField = true;
              });
            })
          : {};
      newStudents = getExamStudent(schoolId);
      attendances = getStudentAttendance(schoolId);
      setState(() {
        newStudents!.then((value) {
          value.examStudents.forEach((element) {
            List<dynamic> markFormIds = [];
            marksEntryForm != null
                ? marksEntryForm!.then((mE) {
                    setState(() {
                      mE.marksEntries.forEach((e) {
                        markFormIds.add(e.id);
                        marksStore.addAll(<String, Map<String, dynamic>>{
                          element.id.toString(): <String, dynamic>{
                            e.id.toString(): 0
                          }
                        });
                        remarksStore.addAll(<String, Map<String, String?>>{
                          element.id.toString(): <String, String?>{
                            widget.subjectCode.toString(): ""
                          }
                        });
                      });
                    });
                  })
                : {};
            examSids.addAll(
                <String, List<dynamic>>{element.id.toString(): markFormIds});
          });
        });
      });
      int check = 0;
      attendances.then((value) {
        value.examStudentAttendance.forEach((element) {
          newStudents!.then((students) {
            students.examStudents.forEach((stud) {
              if (check == 0) {
                studentids.add(stud.id);
              }
              studentRollNo
                  .addAll(<String, String?>{stud.id.toString(): stud.rollNo});
              admissionNo.addAll(
                  <String, String?>{stud.id.toString(): stud.admissionNo});
              if (stud.id == element.id) {
                stud.attendanceType = element.attendanceType;
                if (stud.attendanceType == "P") {
                  function.addPresent();
                } else if (stud.attendanceType == "A") {
                  function.addAbsent();
                } else if (stud.attendanceType == "M") {
                  function.addMedical();
                }
              }
            });
            check = 1;
            setState(() {
              total = students.examStudents.length;
              present = function.getPresent();
              absentno = function.getAbsent();
              medical = function.getLate();

              marked = present + absentno + medical;
            });
          });
        });
      });
    });
    setState(() {
      studentMarks.then((valueSM) {
        studentRemarks.then((valueSRM) {
          setState(() {
            isShow = true;
          });

          if (valueSRM.remarks.isNotEmpty && valueSM.marksList.isNotEmpty) {
            newStudents!.then((studentList) {
              marksEntryForm!.then((marksFormList) {
                studentList.examStudents.forEach((student) {
                  marksFormList.marksEntries.forEach((form) {
                    marksStore[student.id.toString()]![form.id.toString()] =
                        valueSM.marksList[student.id.toString()]!
                            [form.id.toString()];
                    remarksStore[student.id.toString()]!
                            [widget.subjectCode.toString()] =
                        valueSRM.remarks[student.id.toString()]!
                            [widget.subjectCode.toString()];
                  });
                });
              });
            });
          }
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
            Padding(
              padding: const EdgeInsets.only(
                  left: 12.0, top: 2.0, bottom: 2.0, right: 2.0),
              child: Text(
                "$subjectName",
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium!
                    .copyWith(fontSize: ScreenUtil().setSp(18)),
              ),
            ),
            Expanded(
              child: FutureBuilder<ExamStudentList>(
                future: newStudents,
                builder: (context, snapshot) {
                  if (snapshot.hasData &&
                      marksField == true &&
                      isShow == true) {
                    totalStudent = snapshot.data!.examStudents.length;

                    snapshot.data!.examStudents.sort((a, b) {
                      return a.fullName
                          .toString()
                          .toLowerCase()
                          .compareTo(b.fullName.toString().toLowerCase());
                    });
                    return ListView.builder(
                      itemCount: snapshot.data!.examStudents.length,
                      itemBuilder: (context, index) {
                        return StudentExamMarksRow(
                          examStudent: snapshot.data!.examStudents[index],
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
                          marksEntryList: marksEntry,
                          marksStore: marksStore,
                          remarksStore: remarksStore,
                          timeWindow: timeWindow,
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
                    decoration: isResponse == true
                        ? Utils.gradientBtnDisable
                        : Utils.gradientBtnDecoration,
                    child: Text(
                      "Save",
                      style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                          color: Colors.white,
                          fontSize: ScreenUtil().setSp(14)),
                    ),
                  ),
                  onTap: () {
                    // print("MArks");
                    // print(marksStore);
                    // print(admissionNo);
                    // print(studentids);
                    // print(examSids);
                    // print(remarksStore);
                    if (isResponse == true) {
                    } else {
                      saveMarks();
                    }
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

  Future<StudentRemarks> getStudentRemarks(dynamic schoolId) async {
    print(InfixApi.marksRegisterSearch(schoolId, widget.classCode,
        widget.sectionCode, widget.examCode, widget.subjectCode));

    final response = await http.get(
      Uri.parse(InfixApi.marksRegisterSearch(schoolId, widget.classCode,
          widget.sectionCode, widget.examCode, widget.subjectCode)),
      headers: Utils.setHeader(token),
    );

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);

      print(jsonData);
      return StudentRemarks.fromJson(jsonData['data']['marks']);
    } else if (response.statusCode == 404) {
      var jsonData = jsonDecode(response.body);

      print(jsonData);
      if (jsonData['message'] ==
          "Exam Attendance not taken yet, please check exam attendance") {
        Utils.showToast("Student Attendance Not Done Yet");
        Navigator.pop(context);
        return StudentRemarks({});
      } else if (jsonData['message'] == "Please set Marks Time Window") {
        Utils.showToast("Please set Marks Time Window");
        Navigator.pop(context);
        return StudentRemarks({});
      } else
        throw Exception('Failed to load');
    } else {
      throw Exception('Failed to load');
    }
  }

  Future<StudentMarksList> getStudentMarks(dynamic schoolId) async {
    print(InfixApi.marksRegisterSearch(schoolId, widget.classCode,
        widget.sectionCode, widget.examCode, widget.subjectCode));

    final response = await http.get(
      Uri.parse(InfixApi.marksRegisterSearch(schoolId, widget.classCode,
          widget.sectionCode, widget.examCode, widget.subjectCode)),
      headers: Utils.setHeader(token),
    );

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      // debugPrint(jsonData, wrapWidth: 1026);
      print('Marks Time Window');
      print(jsonData['data']['marks_time_window']);
      if (jsonData['data']['marks_time_window'] == false) {
        setState(() {
          timeWindow = false;
        });
      }
      return StudentMarksList.fromJson(jsonData['data']['marks']);
    } else if (response.statusCode == 404) {
      var jsonData = jsonDecode(response.body);

      if (jsonData['message'] ==
          "Exam Attendance not taken yet, please check exam attendance") {
        Utils.showToast("Student Attendance Not Done Yet");
        Navigator.pop(context);
        return StudentMarksList({});
      } else if (jsonData['message'] == "Please set Marks Time Window") {
        Utils.showToast("Please set Marks Time Window");
        Navigator.pop(context);
        return StudentMarksList({});
      } else
        throw Exception('Failed to load');
    } else {
      throw Exception('Failed to load');
    }
  }

  Future<MarksEntryList> getMarksEntryForm(dynamic schoolId) async {
    print(InfixApi.marksRegisterSearch(schoolId, widget.classCode,
        widget.sectionCode, widget.examCode, widget.subjectCode));

    final response = await http.get(
      Uri.parse(InfixApi.marksRegisterSearch(schoolId, widget.classCode,
          widget.sectionCode, widget.examCode, widget.subjectCode)),
      headers: Utils.setHeader(token),
    );

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);

      print(jsonData);
      return MarksEntryList.fromJson(jsonData['data']['marks_entry_form']);
    } else if (response.statusCode == 404) {
      var jsonData = jsonDecode(response.body);

      print(jsonData);
      if (jsonData['message'] ==
          "Exam Attendance not taken yet, please check exam attendance") {
        Utils.showToast("Student Attendance Not Done Yet");
        return MarksEntryList([]);
        //  Navigator.pop(context);
      } else if (jsonData['message'] == "Please set Marks Time Window") {
        Utils.showToast("Please set Marks Time Window");
        return MarksEntryList([]);
        //Navigator.pop(context);
      } else
        Utils.showToast(jsonData['message']);
      Navigator.pop(context);
      return MarksEntryList([]);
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
      if (jsonData['data'] == 'Student Not found') {
        Utils.showToast('Students Not Assigned To This Subject');
        Navigator.pop(context);
      }
      return ExamStudentList.fromJson(jsonData['data']['students']);
    } else {
      throw Exception('Failed to load');
    }
  }

  void saveMarks() async {
    // attendanceId.forEach((element) {
    //   print(element);
    // });
    // attendanceStatus.forEach((key, value) {
    //   print("$key -> $value");
    // });
    setState(() {
      isResponse = true;
    });
    print(InfixApi.examMarksStore(widget.schoolId));
    print("The Ultimate Body");
    debugPrint(
        json.encode(<String, dynamic>{
          "marks": marksStore,
          "teacher_remarks": remarksStore,
          "exam": widget.examCode.toString(),
          "subject": widget.subjectCode.toString(),
          "class": widget.classCode.toString(),
          "section": widget.sectionCode.toString(),
          "student_ids": studentids,
          "student_admissions": admissionNo,
          "student_grade": studentGrade,
          "student_rolls": studentRollNo,
          "exam_Sids": examSids,
        }),
        wrapWidth: 1024);
    final response = await http.post(
      Uri.parse(InfixApi.examMarksStore(widget.schoolId)),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        "Authorization": widget.token.toString(),
      },
      body: json.encode(<String, dynamic>{
        "exam": widget.examCode.toString(),
        "subject": widget.subjectCode.toString(),
        "class": widget.classCode.toString(),
        "section": widget.sectionCode.toString(),
        "student_ids": studentids,
        "student_admissions": admissionNo,
        "marks": marksStore,
        "student_grade": studentGrade,
        "student_rolls": studentRollNo,
        "teacher_remarks": remarksStore,
        "exam_Sids": examSids,
      }),
    );
    print(response.body);
    var jsonString = jsonDecode(response.body);
    if (jsonString['message'] == 'Operation successful') {
      Utils.showToast('Exam Marks Added Successfully');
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

  void sentNotificationToSection() async {
    final response = await http.get(Uri.parse(
        InfixApi.sentNotificationToSection('Attendance', 'Attendance sunmitted',
            '$classCode', '$sectionCode', '$schoolId')));
    if (response.statusCode == 200) {}
  }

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
}
