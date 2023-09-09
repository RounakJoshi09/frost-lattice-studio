// Flutter imports:
import 'package:flutter/material.dart';
import 'package:infixedu/screens/receptionist/gate_pass/GatePassFormScreen.dart';

// Project imports:
import 'package:infixedu/screens/student/Profile.dart';
import 'package:infixedu/screens/student/StudentAttendance.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/Student.dart';
import 'ScaleRoute.dart';

// ignore: must_be_immutable
class StudentRow extends StatefulWidget {
  Student student;
  String? status;
  String? token;

  StudentRow(this.student, {this.status, this.token});

  @override
  _StudentRowState createState() =>
      _StudentRowState(student, status: status, token: token);
}

class _StudentRowState extends State<StudentRow> {
  Student student;
  String? status;
  String? token;

  _StudentRowState(this.student, {this.status, this.token});

  @override
  void initState() {
    print(student);
    print("SchoolId ${student.schoolId}");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    String image = student.photo == '' || student.photo == null
        ? ''
        : InfixApi.root + student.photo!;
    return InkWell(
      onTap: () {
        if (status == 'attendance') {
          Navigator.push(
              context,
              ScaleRoute(
                  page: StudentAttendanceScreen(
                id: student.uid,
                token: token,
                schoolId: student.schoolId.toString(),
              )));
        } else if (status == 'gate_pass') {
          Navigator.push(
              context,
              ScaleRoute(
                  page: GatePassFormScreen(
                sid: student.uid,
                token: token,
                schoolId: student.schoolId.toString(),
              )));
        } else {
          Navigator.push(
              context,
              ScaleRoute(
                  page: Profile(
                id: student.uid.toString(),
                image: image,
                schoolId: student.schoolId.toString(),
              )));
        }
      },
      splashColor: Colors.purple.shade200,
      child: Column(
        children: <Widget>[
          ListTile(
            leading: image != '' ? CircleAvatar(
              radius: 25.0,
              backgroundImage: NetworkImage(image),
              backgroundColor: Colors.grey,
            ):CircleAvatar(
              radius: 25.0,
              backgroundImage: AssetImage('assets/images/students.png'),
              backgroundColor: Colors.transparent,
            ),
            title: Text(
              student.name != null ? student.name! : "" ,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            subtitle: Text(
                'Class : ${student.className != null ? student.className : "" } | Section : ${student.sectionName != null ? student.sectionName : "" }',
                style: TextStyle(
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.w400,
                    fontSize: 14)),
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
