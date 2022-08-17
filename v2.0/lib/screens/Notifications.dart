// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/Notifications.dart';
import 'package:infixedu/utils/model/StudentHomework.dart';
import 'package:infixedu/utils/widget/Homework_row.dart';
import 'package:infixedu/utils/widget/NotificationsRow.dart';

// ignore: must_be_immutable
class NotificationsScreen extends StatefulWidget {
  String id;

  NotificationsScreen({this.id});

  @override
  _NotificationsScreenState createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  Future<NotificationsList> notifications;
  String _token;
  String _school_Id;
  @override
  void initState() {
    Utils.getStringValue('schoolId').then((value) {
      _school_Id = value;
    });
    Utils.getStringValue('token').then((value) {
      _token = value;
    });
    Utils.getStringValue('id').then((value) {
      setState(() {
        notifications = fetchNotifications(
            widget.id != null ? int.parse(widget.id) : int.parse(value));
      });
    });
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.indigo, //or set color with: Color(0xFF0000FF)
    ));

    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(title: 'Notifications'),
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
          child: FutureBuilder<NotificationsList>(
            future: notifications,
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot != null) {
                if (snapshot.data.notifications.length != 0) {
                  return ListView.builder(
                    itemCount: snapshot.data.notifications.length,
                    itemBuilder: (context, index) {
                      return NotificationsRow(
                          snapshot.data.notifications[index]);
                    },
                  );
                } else {
                  return Utils.noDataWidget();
                }
              } else {
                return Center(
                  child: CupertinoActivityIndicator(),
                );
              }
            },
          ),
        ),
      ),
    );
  }

  Future<NotificationsList> fetchNotifications(dynamic id) async {
    print(InfixApi.getNotifiactions(id));
    final response = await http.get(Uri.parse(InfixApi.getNotifiactions(id)),
        headers: Utils.setHeader(_token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);

      // debugPrint(jsonData);

      return NotificationsList.fromJson(jsonData['data']['notifications']);
    } else {
      throw Exception('failed to load');
    }
  }
}
