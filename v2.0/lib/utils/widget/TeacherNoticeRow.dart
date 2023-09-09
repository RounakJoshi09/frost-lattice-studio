import 'package:flutter/material.dart';
import 'package:infixedu/screens/principal/noticeBoard/TeacherNoticeScreen.dart';

// Project imports:
import 'package:infixedu/utils/apis/Apis.dart';

import 'package:infixedu/utils/model/DailyAttendanceReportModel.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

// ignore: must_be_immutable
class TeacherNoticeRow extends StatelessWidget {
  DailyAttendanceReportModel teacherInfo;
  String? token;
  String? schoolId;
  TeacherNoticeRow(
      this.teacherInfo, this.token, this.schoolId);

  @override
  Widget build(BuildContext context) {
    String image = teacherInfo.staffPhoto == '' || teacherInfo.staffPhoto == null
        ? 'https://eduwhiz.in/public/uploads/staff/demo/staff.jpg'
        : InfixApi.root + teacherInfo.staffPhoto!;
    return Column(
      children: <Widget>[
        ListTile(
          onTap: () {
            Navigator.of(context).push(ScaleRoute(page: TeacherNoticeScreen(teacherName: teacherInfo.fullName ?? "", teacherUserId: teacherInfo.user_id.toString(),)));
          },
          contentPadding: EdgeInsets.only(left: 8.0),
          leading: CircleAvatar(
            radius: 25.0,
            backgroundImage: NetworkImage(image),
            backgroundColor: Colors.grey,
          ),
          title: Text(
            teacherInfo.fullName!,
            style: Theme.of(context).textTheme.titleLarge,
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
    );
  }
}
