// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;
import 'package:infixedu/screens/teacher/examination/AddMarksScreen.dart';

// Project imports:
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/CustomButton/ButtonTextStyle.dart';
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/custom_radio_button.dart';
import 'package:infixedu/utils/model/Attendance.dart';
import 'package:infixedu/utils/model/ExamStudent.dart';
import 'package:infixedu/utils/model/GlobalClass.dart';
import 'package:infixedu/utils/model/MarksEntry.dart';
import 'package:infixedu/utils/model/MarksGrade.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

// ignore: must_be_immutable
class StudentExamGradeRow extends StatefulWidget {
  // Student student;
  ExamStudent examStudent;
  final attendanceId;
  final attendanceStatus;
  dynamic mClass, mSection;
  dynamic mSubject, mExam;
  String className;
  String sectionName;
  String examName;
  String subjectName;
  String token;
  dynamic schoolId;
  Function changeAttenStatus;
  List<MarksEntry> marksEntryList;
  final marksStore;
  final remarksStore;
  Map<String, dynamic> gradeToMarks;
  Map<dynamic, String> marksToGrade;
  MarksGradeList marksGradeList;

  StudentExamGradeRow(
      {this.examStudent,
      this.mClass,
      this.mSection,
      this.mExam,
      this.mSubject,
      this.token,
      this.schoolId,
      this.className,
      this.examName,
      this.sectionName,
      this.subjectName,
      this.changeAttenStatus,
      this.attendanceId,
      this.attendanceStatus,
      this.marksEntryList,
      this.marksStore,
      this.remarksStore,
      this.gradeToMarks,
      this.marksToGrade,
      this.marksGradeList});

  @override
  _StudentExamGradeRowState createState() => _StudentExamGradeRowState(
        examStudent,
        mClass,
        mSection,
        mSubject,
        mExam,
        token,
        schoolId,
        className,
        sectionName,
        examName,
        subjectName,
        changeAttenStatus,
      );
}

class _StudentExamGradeRowState extends State<StudentExamGradeRow> {
  ExamStudent examStudent;
  Function changeAttenStatus;
  int marksFormLength;
  List<TextEditingController> marksController;
  TextEditingController remarkController;
  bool isSelected = false;
  dynamic mClass, mSection, mSubject, mExam;
  String atten = 'P';
  var function = GlobalDatae();
  Future<bool> isChecked;
  String token;
  dynamic schoolId;
  Future getAttend;
  String className;
  String sectionName;
  String examName;
  String subjectName;
  String _selectedGrade;
  _StudentExamGradeRowState(
    this.examStudent,
    this.mClass,
    this.mSection,
    this.mSubject,
    this.mExam,
    this.token,
    this.schoolId,
    this.className,
    this.sectionName,
    this.examName,
    this.subjectName,
    this.changeAttenStatus,
  );
  @override
  void initState() {
    super.initState();
    setState(() {
      marksController = List.generate(
          widget.marksEntryList.length, (i) => TextEditingController());
      dynamic intitalMarks;
      if (widget.marksStore["${widget.examStudent.id}"]
                      ["${widget.marksEntryList[0].id}"]
                  .toString() ==
              "null" ||
          widget.marksStore["${widget.examStudent.id}"]
                      ["${widget.marksEntryList[0].id}"]
                  .toString() ==
              "0") {
        widget.marksStore["${widget.examStudent.id}"]
            ["${widget.marksEntryList[0].id}"] = 0;

        _selectedGrade = widget.marksGradeList.marksGrades[0].gradeName;
      } else {
        intitalMarks = widget.marksStore["${widget.examStudent.id}"]
            ["${widget.marksEntryList[0].id}"];
        _selectedGrade = widget.marksToGrade[intitalMarks];
        dynamic marks =
            getMarks(widget.marksGradeList.marksGrades, _selectedGrade);
        widget.marksStore["${widget.examStudent.id}"]
                ["${widget.marksEntryList[0].id}"] =
            marks != null ? double.parse(marks) : 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    String image =
        examStudent.studentPhoto == null || examStudent.studentPhoto == ''
            ? 'http://saskolhmg.com/images/studentprofile.png'
            : InfixApi.root + examStudent.studentPhoto;
    //String image = 'http://saskolhmg.com/images/studentprofile.png';
    return InkWell(
      // onTap: () {
      //   // Navigator.push(context, ScaleRoute(page: AddMarksScreen()));
      // },
      splashColor: Colors.purple.shade200,
      child: Column(
        children: <Widget>[
          ListTile(
            contentPadding: EdgeInsets.only(left: 8.0),
            leading: CircleAvatar(
              radius: 25.0,
              backgroundImage: NetworkImage(image),
              backgroundColor: Colors.grey,
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    examStudent.fullName,
                    style: Theme.of(context).textTheme.headline6,
                  ),
                ),
                examStudent.attendanceType == "P"
                    ? ElevatedButton(
                        onPressed: () => {},
                        child: Text("Present"),
                        style: ElevatedButton.styleFrom(primary: Colors.green),
                      )
                    : examStudent.attendanceType == "A"
                        ? ElevatedButton(
                            onPressed: () => {},
                            child: Text("Absent"),
                            style:
                                ElevatedButton.styleFrom(primary: Colors.red))
                        : examStudent.attendanceType == "M"
                            ? ElevatedButton(
                                onPressed: () => {},
                                child: Text("Medical"),
                                style: ElevatedButton.styleFrom(
                                    primary: Colors.yellow[700]))
                            : ElevatedButton(
                                onPressed: () => {},
                                child: Text("N/A"),
                                style: ElevatedButton.styleFrom(
                                    primary: Colors.blue))
              ],
            ),
            subtitle: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Class : ${className} | Section : ${sectionName}',
                    style: Theme.of(context).textTheme.headline4),
                Text(
                    'Admission No: ${examStudent.admissionNo} | Roll No :${examStudent.rollNo}',
                    style: Theme.of(context).textTheme.headline4),
              ],
            ),
          ),
          (widget.examStudent.attendanceType == "A" ||
                      widget.examStudent.attendanceType == "M" ||
                      widget.examStudent.attendanceType == null) ==
                  false
              ? Container(child: getGradeDropdown(widget.marksGradeList))
              : Container(),
          (widget.examStudent.attendanceType == "A" ||
                      widget.examStudent.attendanceType == "M" ||
                      widget.examStudent.attendanceType == null) ==
                  false
              ? Padding(
                  padding: const EdgeInsets.only(top: 0, left: 16.0),
                  child: TextFormField(
                    initialValue:
                        widget.remarksStore["${widget.examStudent.id}"]
                            ["${widget.mSubject}"],
                    onChanged: (String remark) {
                      widget.remarksStore.addAll(<String, Map<String, String>>{
                        widget.examStudent.id.toString(): <String, String>{
                          widget.mSubject.toString(): remark
                        },
                        // widget.remarksStore[widget.examStudent.id.toString()][widget.mSubject.toString()]=remark;
                      });
                    },
                    //  controller: remarkController,
                    keyboardType: TextInputType.text,
                    style: Theme.of(context).textTheme.headline6,
                    decoration: InputDecoration(
                      hintText: "Remarks",
                      labelText: "Remarks",
                      labelStyle: Theme.of(context).textTheme.headline4,
                      errorStyle:
                          TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                      errorMaxLines: 3,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                    ),
                  ),
                )
              : Container(),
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
    );
  }

  Widget getGradeDropdown(MarksGradeList marksGradeList) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0),
      child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: marksGradeList.marksGrades.map((item) {
          return DropdownMenuItem<String>(
            value: item.gradeName,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(item.gradeName,
                  style: Theme.of(context).textTheme.headline4),
            ),
          );
        }).toList(),
        style: Theme.of(context)
            .textTheme
            .headline4
            .copyWith(fontSize: ScreenUtil().setSp(15)),
        onChanged: (value) {
          setState(() {
            dynamic marks = getMarks(marksGradeList.marksGrades, value);
            widget.marksStore["${widget.examStudent.id}"]
                    ["${widget.marksEntryList[0].id}"] =
                marks != null ? double.parse(marks) : 0;
          });
        },
        value: _selectedGrade,
      ),
    );
  }

  dynamic getMarks<T>(T t, String grade) {
    dynamic marks;
    for (var g in t) {
      if (g.gradeName == grade) {
        marks = g.percentUpto;
        break;
      }
    }
    return marks;
  }
}
