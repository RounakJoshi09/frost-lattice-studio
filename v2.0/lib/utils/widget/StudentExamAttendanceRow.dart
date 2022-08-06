// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/CustomButton/ButtonTextStyle.dart';
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/custom_radio_button.dart';
import 'package:infixedu/utils/model/Attendance.dart';
import 'package:infixedu/utils/model/ExamStudent.dart';
import 'package:infixedu/utils/model/GlobalClass.dart';

// ignore: must_be_immutable
class StudentExamAttendanceRow extends StatefulWidget {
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

  StudentExamAttendanceRow({
    this.examStudent,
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
  });

  @override
  _StudentExamAttendanceRowState createState() =>
      _StudentExamAttendanceRowState(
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

class _StudentExamAttendanceRowState extends State<StudentExamAttendanceRow> {
  ExamStudent examStudent;
  Function changeAttenStatus;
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
  _StudentExamAttendanceRowState(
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
    // TODO: implement initState
    super.initState();

    if (examStudent.attendanceType != null) {
      isSelected = true;
      atten = examStudent.attendanceType;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // isChecked = checkAttendance();
    // isChecked.then((value){
    //   if(value){
    //     setDefaultAttendance();
    //   }
    // });
    // getAttend = getAttendance();
  }

  @override
  Widget build(BuildContext context) {
    String image =
        examStudent.studentPhoto == null || examStudent.studentPhoto == ''
            ? 'http://saskolhmg.com/images/studentprofile.png'
            : InfixApi.root + examStudent.studentPhoto;
    //String image = 'http://saskolhmg.com/images/studentprofile.png';
    return InkWell(
      onTap: () {
        setState(() {
          // isSelected = !isSelected;
          // atten = isSelected ? 'P' : 'A';
          // isSelected ? function.sub() : function.add();
          // setAttendance();
        });
      },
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

            //  !isSelected
            //     ? CircleAvatar(
            //         radius: 25.0,
            //         backgroundColor: Colors.red.shade700,
            //         child: Icon(
            //           Icons.cancel_outlined,
            //           color: Colors.white,
            //         ),
            //       ):

            title: Text(
              examStudent.fullName,
              style: Theme.of(context).textTheme.headline6,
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
                CustomRadioButton(
                  defaultSelected: examStudent.attendanceType,
                  elevation: 0,
                  unSelectedColor: Theme.of(context).canvasColor,
                  buttonLables: ['Present', 'Absent', 'Medical'],
                  buttonValues: [
                    "P",
                    "A",
                    "M",
                  ],
                  buttonTextStyle: ButtonTextStyle(
                      selectedColor: Colors.white,
                      unSelectedColor: Color(0xff415094),
                      textStyle: TextStyle(fontSize: ScreenUtil().setSp(14))),
                  radioButtonValue: (value) {
                    print(value);
                    setState(() {
                      // isSelected ? function.sub() : function.add();
                      if (isSelected == false) {
                        if (value == "P") {
                          function.addPresent();
                        } else if (value == "A") {
                          function.addAbsent();
                        } else if (value == "M") {
                          function.addMedical();
                        }
                        atten = value;
                      } else {
                        if (atten == "P") {
                          function.subPrsent();
                        } else if (atten == "A") {
                          function.subAbsent();
                        } else if (atten == "M") {
                          function.subMedical();
                        }
                        if (value == "P") {
                          function.addPresent();
                        } else if (value == "A") {
                          function.addAbsent();
                        } else if (value == "M") {
                          function.addMedical();
                        }
                        atten = value;
                      }
                      isSelected = true;
                      print("Present ${function.getPresent()}");
                      print("Absent  ${function.getAbsent()}");
                      print("Medical ${function.getMedical()}");
                      //      setAttendance();
                      //widget.attendanceId.add(examStudent.id);
                      widget.attendanceStatus[examStudent.id.toString()] =
                          atten;

                      // widget.attendanceStatus.addAll(
                      //     <String, dynamic>{examStudent.id.toString(): atten});
                      changeAttenStatus();
                    });
                  },
                  selectedColor: Theme.of(context).accentColor,
                  enableShape: true,
                  customShape: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.transparent, width: 1),
                    borderRadius: BorderRadius.all(Radius.circular(5)),
                  ),
                  horizontal: false,
                  width: ScreenUtil().setWidth(65),
                  height: ScreenUtil().setHeight(25),
                  enableButtonWrap: false,
                  wrapAlignment: WrapAlignment.start,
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
          )
        ],
      ),
    );
  }
}
