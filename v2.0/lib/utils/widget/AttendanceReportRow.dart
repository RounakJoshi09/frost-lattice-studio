// Flutter imports:
import 'package:flutter/material.dart';
import 'package:infixedu/utils/model/AttendanceListModel.dart';

// Project imports:

// ignore: must_be_immutable
class AttendanceReportRow extends StatelessWidget {
  AttendanceReport attendanceReport;

  AttendanceReportRow(this.attendanceReport);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Center(
                  child: Text(attendanceReport.className ?? "N/A",
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontSize: 16),
                      textAlign: TextAlign.center),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(attendanceReport.section ?? "N/A",
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontSize: 16),
                      textAlign: TextAlign.center),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                      attendanceReport.total != null
                          ? attendanceReport.total.toString()
                          : "N/A",
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontSize: 16),
                      textAlign: TextAlign.center),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                      attendanceReport.present != null
                          ? attendanceReport.present.toString()
                          : "N/A",
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontSize: 16),
                      textAlign: TextAlign.center),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                      attendanceReport.absent != null
                          ? attendanceReport.absent.toString()
                          : "N/A",
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontSize: 16),
                      textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ),
        Container(
          height: 0.5,
          margin: EdgeInsets.only(top: 5.0, bottom: 5.0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [Colors.purple, Colors.deepPurple]),
          ),
        ),
      ],
    );
  }
}
