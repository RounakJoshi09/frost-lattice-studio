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
import 'package:infixedu/utils/model/GlobalClass.dart';

// ignore: must_be_immutable
class StudentAttendanceRow extends StatefulWidget {
  // Student student;
  Attendance attendanceStudents;
  dynamic mClass, mSection;
  String date, token;
  dynamic schoolId;
  Function changeAttenStatus;
  final attendances;
  StudentAttendanceRow(
      {this.attendanceStudents,
      this.mClass,
      this.mSection,
      this.date,
      this.token,
      this.schoolId,
      this.changeAttenStatus,
      this.attendances});

  @override
  _StudentAttendanceRowState createState() => _StudentAttendanceRowState(
      attendanceStudents,
      mClass,
      mSection,
      date,
      token,
      schoolId,
      changeAttenStatus);
}

class _StudentAttendanceRowState extends State<StudentAttendanceRow> {
  Attendance attendanceStudents;
  Function changeAttenStatus;
  bool isSelected = true;
  dynamic mClass, mSection;
  String date;
  String atten = 'P';
  var function = GlobalDatae();
  Future<bool> isChecked;
  String token;
  dynamic schoolId;
  Future getAttend;

  _StudentAttendanceRowState(
      this.attendanceStudents,
      this.mClass,
      this.mSection,
      this.date,
      this.token,
      this.schoolId,
      this.changeAttenStatus);

  @override
  void initState() {
    super.initState();
    setState(() {
      atten = widget.attendances[attendanceStudents.sId.toString()];
    });
  }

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
        attendanceStudents.photo == null || attendanceStudents.photo == ''
            ? 'http://saskolhmg.com/images/studentprofile.png'
            : InfixApi.root + attendanceStudents.photo;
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
              attendanceStudents.name,
              style: Theme.of(context).textTheme.headline6,
            ),
            subtitle: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                    'Class : ${attendanceStudents.className} | Section : ${attendanceStudents.sectionName}',
                    style: Theme.of(context).textTheme.headline4),
                CustomRadioButton(
                  defaultSelected: atten,
                  elevation: 0,
                  unSelectedColor: Theme.of(context).canvasColor,
                  buttonLables: [
                    'Present',
                    'Late',
                    'Absent',
                    'Half Day',
                  ],
                  buttonValues: [
                    "P",
                    "L",
                    "A",
                    "H",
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
                        function.subPrsent();
                        if (value == "P") {
                          function.addPresent();
                        } else if (value == "A") {
                          function.addAbsent();
                        } else if (value == "L") {
                          function.addLate();
                        } else if (value == "H") {
                          function.addhalfDay();
                        }
                        atten = value;
                      } else {
                        if (atten == "P") {
                          function.subPrsent();
                        } else if (atten == "A") {
                          function.subAbsent();
                        } else if (atten == "L") {
                          function.subLate();
                        } else if (atten == "H") {
                          function.subhalfDay();
                        }

                        if (value == "P") {
                          function.addPresent();
                        } else if (value == "A") {
                          function.addAbsent();
                        } else if (value == "L") {
                          function.addLate();
                        } else if (value == "H") {
                          function.addhalfDay();
                        }
                        atten = value;
                      }
                      isSelected = true;
                      print("Present ${function.getPresent()}");
                      print("Absent  ${function.getAbsent()}");
                      print("Late ${function.getLate()}");
                      print("Half Day ${function.getHalfDay()}");
                      //setAttendance();
                      widget.attendances[attendanceStudents.sId.toString()] =
                          value;
                      widget.changeAttenStatus();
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

  // void setAttendance() async {
  //   print(
  //       'ATTEN: ${InfixApi.attendanceDataSend('${attendanceStudents.sId}', atten, date, mClass, mSection, schoolId)}');
  //   final response = await http.get(
  //       Uri.parse(InfixApi.attendanceDataSend('${attendanceStudents.sId}',
  //           atten, date, mClass, mSection, schoolId)),
  //       headers: Utils.setHeader(token));
  //   print(response.request.url);
  //   print(response.statusCode);
  //   if (response.statusCode == 200) {
  //     debugPrint('Attendance successful');
  //     print(response.body);
  //     Utils.showToast('Attendance set');
  //   } else {
  //     throw Exception('Failed to load');
  //   }
  // }

//  void setDefaultAttendance() async {
//    final response = await http.get(InfixApi.attendance_defalut_send(date, mClass, mSection));
//    if (response.statusCode == 200) {
//      debugPrint('Attendance default successful');
//    } else {
//      throw Exception('Failed to load');
//    }
//  }
  // Future<bool> checkAttendance() async {
  //   print(InfixApi.attendanceCheck(date, mClass, mSection, schoolId));
  //   final response = await http.get(
  //       Uri.parse(InfixApi.attendanceCheck(date, mClass, mSection, schoolId)),
  //       headers: Utils.setHeader(token));
  //   print(response.statusCode);

  //   if (response.statusCode == 200) {
  //     var jsonData = jsonDecode(response.body);
  //     print(jsonData);
  //     return jsonData['success'];
  //   } else {
  //     throw Exception('Failed to load');
  //   }
  // }
}
