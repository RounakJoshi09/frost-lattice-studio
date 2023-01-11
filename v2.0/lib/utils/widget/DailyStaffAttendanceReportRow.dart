// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:infixedu/screens/principal/staffAttendanceReport/DailyAttendanceReport.dart';

// Project imports:
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/DailyAttendanceReportModel.dart';

// ignore: must_be_immutable
class DailyStaffAttendanceReportRow extends StatefulWidget {
  DailyAttendanceReportModel dailyAttendanceReport;
  DailyStaffAttendanceReportRow(this.dailyAttendanceReport);

  @override
  _DailyStaffAttendanceReportRowState createState() =>
      _DailyStaffAttendanceReportRowState();
}

class _DailyStaffAttendanceReportRowState
    extends State<DailyStaffAttendanceReportRow> {
  @override
  void initState() {}

  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    String image = widget.dailyAttendanceReport.staffPhoto == null ||
            widget.dailyAttendanceReport.staffPhoto == ''
        ? 'https://eduwhiz.in/public/uploads/staff/demo/staff.jpg'
        : InfixApi.root + widget.dailyAttendanceReport.staffPhoto;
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
            title: Text(
              widget.dailyAttendanceReport.fullName,
              style: Theme.of(context).textTheme.headline6,
            ),
            subtitle: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                    'Start Time : ${widget.dailyAttendanceReport.startTime ?? 'N/A'} | End Time : ${widget.dailyAttendanceReport.endTime ?? 'N/A'}',
                    style: Theme.of(context).textTheme.headline4),
              ],
            ),
            trailing: Container(
              height: 20,
              width: 70,
              decoration: BoxDecoration(
                  color: widget.dailyAttendanceReport.attendenceType == null ||
                          widget.dailyAttendanceReport.attendenceType == 'A'
                      ? Colors.red
                      : Colors.green,
                  borderRadius: BorderRadius.circular(8.0)),
              child: Center(
                child: widget.dailyAttendanceReport.attendenceType == null ||
                        widget.dailyAttendanceReport.attendenceType == 'A'
                    ? Text(
                        'Absent',
                        style: TextStyle(color: Colors.white),
                      )
                    : Text('Present', style: TextStyle(color: Colors.white)),
              ),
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
