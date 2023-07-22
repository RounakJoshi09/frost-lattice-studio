// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:infixedu/screens/principal/profileInformation/StaffProfile.dart';

// Package imports:
import 'package:infixedu/screens/principal/staffAttendanceReport/MonthlyAttendanceReport.dart';
import 'package:infixedu/utils/Utils.dart';

// Project imports:
import 'package:infixedu/utils/apis/Apis.dart';

import 'package:infixedu/utils/model/DailyAttendanceReportModel.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

import '../model/StaffInfo.dart';
import '../model/StaffProfileInfo.dart';

// ignore: must_be_immutable
class StaffInfoRow extends StatefulWidget {
  StaffProfileInfo staffProfileInfo;
  String? token;
  String? schoolId;
  StaffInfoRow(
      this.staffProfileInfo, this.token, this.schoolId);

  @override
  _StaffInfoRowState createState() =>
      _StaffInfoRowState();
}

class _StaffInfoRowState
    extends State<StaffInfoRow> {
  late Future<StaffInfo> _staffInfo;
  bool loadingDialog = false;
  @override
  void initState() {}

  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    String image = widget.staffProfileInfo.photo == '' || widget.staffProfileInfo.photo == null
        ? 'https://eduwhiz.in/public/uploads/staff/demo/staff.jpg'
        : InfixApi.root + widget.staffProfileInfo.photo!;
    return InkWell(
      onTap: () {
          Navigator.push(
                  context,
                  ScaleRoute(
                      page: StaffProfile(widget.staffProfileInfo.userId.toString())));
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
            title: Text(
              widget.staffProfileInfo.name!,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            subtitle:Text(
                    'Designation : ${widget.staffProfileInfo.title ?? 'N/A'}',
                    style: Theme.of(context).textTheme.headlineMedium),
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
