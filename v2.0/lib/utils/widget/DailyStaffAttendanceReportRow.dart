// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Package imports:
import 'package:infixedu/screens/principal/staffAttendanceReport/DailyAttendanceReport.dart';
import 'package:infixedu/screens/principal/staffAttendanceReport/MonthlyAttendanceReport.dart';
import 'package:infixedu/utils/Utils.dart';

// Project imports:
import 'package:infixedu/utils/apis/Apis.dart';

import 'package:infixedu/utils/model/DailyAttendanceReportModel.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

import '../model/StaffInfo.dart';

// ignore: must_be_immutable
class DailyStaffAttendanceReportRow extends StatefulWidget {
  DailyAttendanceReportModel dailyAttendanceReport;
  String token;
  String schoolId;
  DailyStaffAttendanceReportRow(
      this.dailyAttendanceReport, this.token, this.schoolId);

  @override
  _DailyStaffAttendanceReportRowState createState() =>
      _DailyStaffAttendanceReportRowState();
}

class _DailyStaffAttendanceReportRowState
    extends State<DailyStaffAttendanceReportRow> {
  Future<StaffInfo> _staffInfo;
  bool loadingDialog = false;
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
        showMonthlyReportDialog(context, widget.dailyAttendanceReport.fullName);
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
                    'Start Time : ${widget.dailyAttendanceReport.startTime ?? 'N/A'}',
                    style: Theme.of(context).textTheme.headline4),
                Text(
                    'End Time : ${widget.dailyAttendanceReport.endTime ?? 'N/A'}',
                    style: Theme.of(context).textTheme.headline4)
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

  Future<StaffInfo> getStaffInfo(dynamic schoolId, String userId) async {
    print(InfixApi.getStaffInfoApi(schoolId, userId));
    final response = await http.get(
        Uri.parse(InfixApi.getStaffInfoApi(schoolId, userId)),
        headers: Utils.setHeader(widget.token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      if (jsonData['data'] == null) {
        //Navigator.pop(context);
        Utils.showToast(jsonData['message']);
      }
      return StaffInfo.fromJson(jsonData['data'][0]);
    } else {
      Navigator.pop(context);
      Utils.showToast('Something Went Wrong');
    }
  }

  showMonthlyReportDialog(BuildContext context, String staffName) {
    // set up the buttons
    Widget monthlyReportButton = TextButton(
      child: Text("Show Monthly Report"),
      onPressed: () {
        Navigator.push(
            context,
            ScaleRoute(
                page: MonthlyAttendanceReport(
              staffName,
              id: widget.dailyAttendanceReport.staffId,
              schoolId: widget.schoolId,
              token: widget.token,
            )));
      },
    );
    Widget detailsButton = TextButton(
      child: Text("Show Details"),
      onPressed: () {
        _staffInfo = getStaffInfo(
            widget.schoolId, widget.dailyAttendanceReport.user_id.toString());
        _staffInfo.then((value) {
          showAlertDialog(context, value);
        });
        //Navigator.of(context, rootNavigator: true).pop('dialog');
      },
    );

    AlertDialog alert = AlertDialog(
      title: Text(
        "Attendance Report",
        style: Theme.of(context)
            .textTheme
            .headline4
            .copyWith(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      content: Text("What Would you like to view ?",
          style: Theme.of(context)
              .textTheme
              .headline4
              .copyWith(color: Colors.black, fontWeight: FontWeight.normal)),
      actions: [
        monthlyReportButton,
        detailsButton,
      ],
    );

    // show the dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  showAlertDialog(BuildContext context, StaffInfo staffInfo) {
    showDialog<void>(
      barrierDismissible: true,
      context: context,
      builder: (BuildContext context) {
        if (staffInfo != null) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(0),
                child: Container(
                  height: MediaQuery.of(context).size.height / 2,
                  width: MediaQuery.of(context).size.width,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.only(
                        left: 10.0, top: 20.0, right: 10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                staffInfo.fullName ?? 'N/A',
                                style: Theme.of(context).textTheme.headline5,
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 10.0),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Class',
                                      maxLines: 1,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headline4
                                          .copyWith(
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black),
                                    ),
                                    SizedBox(
                                      height: 10.0,
                                    ),
                                    Text(
                                      staffInfo.className ?? 'N/A',
                                      maxLines: 1,
                                      style:
                                          Theme.of(context).textTheme.headline4,
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Section',
                                      maxLines: 1,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headline4
                                          .copyWith(
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black),
                                    ),
                                    SizedBox(
                                      height: 10.0,
                                    ),
                                    Text(
                                      staffInfo.sectionName ?? 'N/A',
                                      maxLines: 1,
                                      style:
                                          Theme.of(context).textTheme.headline4,
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Role',
                                      maxLines: 1,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headline4
                                          .copyWith(
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black),
                                    ),
                                    SizedBox(
                                      height: 10.0,
                                    ),
                                    Text(
                                      staffInfo.roleName ?? 'N/A',
                                      maxLines: 1,
                                      style:
                                          Theme.of(context).textTheme.headline4,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 10.0),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Mobile',
                                      maxLines: 1,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headline4
                                          .copyWith(
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black),
                                    ),
                                    SizedBox(
                                      height: 10.0,
                                    ),
                                    Text(
                                      staffInfo.mobile ?? 'N/A',
                                      maxLines: 1,
                                      style:
                                          Theme.of(context).textTheme.headline4,
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Email',
                                      maxLines: 1,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headline4
                                          .copyWith(
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black),
                                    ),
                                    SizedBox(
                                      height: 10.0,
                                    ),
                                    Text(
                                      staffInfo.email ?? 'N/A',
                                      maxLines: 1,
                                      style:
                                          Theme.of(context).textTheme.headline4,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        } else {
          return Center(
            child: CupertinoActivityIndicator(),
          );
        }
      },
    );
  }
}
