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
import 'package:infixedu/utils/model/MasterWorkingDay.dart';
import 'package:infixedu/utils/widget/MasterWorkingDayRow.dart';

class WorkingDayListScreen extends StatefulWidget {
  dynamic class_id;
  dynamic section_id;
  dynamic school_id;
  String? sectionName;
  WorkingDayListScreen(
      {this.class_id, this.section_id, this.school_id, this.sectionName});
  _WorkingDayListScreenState createState() => _WorkingDayListScreenState(
      class_id: class_id,
      section_id: section_id,
      school_id: school_id,
      sectionName: sectionName);
}

class _WorkingDayListScreenState extends State<WorkingDayListScreen> {
  Future<MasterWorkingDayList>? masterWorkingDayList;
  String? _token;
  dynamic class_id;
  dynamic section_id;
  dynamic school_id;
  String? sectionName;
  _WorkingDayListScreenState(
      {this.class_id, this.section_id, this.school_id, this.sectionName});
  @override
  void initState() {
    super.initState();

    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
      });
      setState(() {
        masterWorkingDayList = fetchMasterWorkingDayList(school_id, class_id);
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
        appBar: CustomAppBarWidget(title: 'Group List'),
        backgroundColor: Colors.white,
        body: FutureBuilder<MasterWorkingDayList>(
          future: masterWorkingDayList,
          builder: (context, snapshot) {
            if (snapshot.hasData &&
                snapshot.data!.masterWorkingDays.length > 0) {
              return ListView.builder(
                itemCount: snapshot.data!.masterWorkingDays.length,
                itemBuilder: (context, index) {
                  return MasterWorkingDayRow(
                      snapshot.data!.masterWorkingDays[index],
                      section_id,
                      sectionName);
                },
              );
            } else if (snapshot.hasData &&
                snapshot.data!.masterWorkingDays.length == 0) {
              return Utils.noInfoWidget('Exam Group');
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

  Future<MasterWorkingDayList> fetchMasterWorkingDayList(
      dynamic schoolId, dynamic classId) async {
    print(InfixApi.getMasterWorkingDayList(schoolId, classId));
    final response = await http.get(
        Uri.parse(InfixApi.getMasterWorkingDayList(schoolId, classId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.body);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);

      return MasterWorkingDayList.fromJson(jsonData['data']);
    } else {
      throw Exception('failed to load');
    }
  }
}
