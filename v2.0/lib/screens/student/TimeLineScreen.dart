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
import 'package:infixedu/utils/model/Timeline.dart';
import 'package:infixedu/utils/widget/TimeLineView.dart';

// ignore: must_be_immutable
class TimelineScreen extends StatefulWidget {
  String? id;

  TimelineScreen({this.id});

  @override
  _TimelineScreenState createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  Future<TimelineList>? timelinelist;

  String? _token;
  String? _schoolId;
  @override
  void initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;
    });
    Utils.getStringValue('schoolId').then((value) {
      _schoolId = value;
    });

    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Utils.getStringValue('id').then((value) {
      setState(() {
        timelinelist = getAllTimeline(
            widget.id != null ? int.parse(widget.id!) : int.parse(value!));
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
   SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Color.fromARGB(
          255, 255, 190, 0), //or set color with: Color(0xFF0000FF)
    ));
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    systemNavigationBarColor: Color.fromARGB(255, 255, 213, 88),
  ));

    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(title: 'Timeline'),
        backgroundColor: Colors.white,
        body: FutureBuilder<TimelineList>(
          future: timelinelist,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              if (snapshot.data!.timelines.length > 0) {
                return Padding(
                  padding: EdgeInsets.only(top: 10.0),
                  child: ListView.builder(
                    reverse: true,
                    shrinkWrap: true,
                    itemCount: snapshot.data!.timelines.length,
                    itemBuilder: (context, index) {
                      return TimeLineView(snapshot.data!.timelines[index]);
                    },
                  ),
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
    );
  }

  Future<TimelineList> getAllTimeline(dynamic id) async {
    print(InfixApi.getStudentTimeline(id, _schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getStudentTimeline(id, _schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return TimelineList.fromJson(jsonData['data']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
