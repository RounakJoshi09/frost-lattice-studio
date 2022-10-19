// Dart imports:
import 'dart:io';
import 'dart:math';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:dio/dio.dart';
import 'package:file_utils/file_utils.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infixedu/utils/model/Notifications.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permissions_plugin/permissions_plugin.dart';

// Project imports:
import 'package:infixedu/screens/student/homework/UploadHomework.dart';
import 'package:infixedu/screens/student/studyMaterials/StudyMaterialViewer.dart';
import 'package:infixedu/utils/FunctinsData.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/StudentHomework.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

// ignore: must_be_immutable
class NotificationsRow extends StatefulWidget {
  Notifications notification;

  NotificationsRow(this.notification);

  @override
  _NotificationsRowState createState() => _NotificationsRowState();
}

class _NotificationsRowState extends State<NotificationsRow> {
  GlobalKey _globalKey = GlobalKey();
  String _id;

  @override
  void initState() {
    Utils.getStringValue('id').then((value) {
      _id = value;
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: _globalKey,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: InkWell(
          onTap: () {
            showAlertDialog(context);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      widget.notification.date == null
                          ? ""
                          : DateFormat.MMMd()
                              .format(DateTime.parse(widget.notification.date))
                              .toString(),
                      style: Theme.of(context).textTheme.headline6.copyWith(),
                    ),
                  ),
                  // Expanded(
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: <Widget>[
                  //       getStatus(context, widget.homework.status),
                  //     ],
                  //   ),
                  // ),
                  // Container(
                  //   child: GestureDetector(
                  //     onTap: () {
                  //       showAlertDialog(context);
                  //     },
                  //     child: Text(
                  //       'View',
                  //       textAlign: TextAlign.end,
                  //       style: Theme.of(context).textTheme.headline6.copyWith(
                  //           color: Colors.deepPurpleAccent,
                  //           decoration: TextDecoration.underline),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
              SizedBox(
                height: 10.0,
              ),
              Text(
                widget.notification.message == null
                    ? ""
                    : widget.notification.message,
                maxLines: 3,
                style: Theme.of(context)
                    .textTheme
                    .headline4
                    .copyWith(fontWeight: FontWeight.w500),
              ),
              Text(
                widget.notification.url == null ? "" : widget.notification.url,
                style: Theme.of(context)
                    .textTheme
                    .headline4
                    .copyWith(fontWeight: FontWeight.w500),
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  showAlertDialog(BuildContext context) {
    showDialog<void>(
      barrierDismissible: true,
      context: context,
      builder: (BuildContext context) {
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
                  padding:
                      const EdgeInsets.only(left: 10.0, top: 20.0, right: 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              widget.notification.date,
                              style: Theme.of(context).textTheme.headline5,
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: <Widget>[
                              SizedBox(
                                height: 10.0,
                              ),
                              Text(
                                widget.notification.message == null
                                    ? ''
                                    : widget.notification.message,
                                style: Theme.of(context)
                                    .textTheme
                                    .headline4
                                    .copyWith(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
