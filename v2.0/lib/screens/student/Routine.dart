// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/FunctinsData.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/ScheduleList.dart';
import 'package:infixedu/utils/widget/Routine_row.dart';
import 'package:infixedu/utils/widget/ShimmerListWidget.dart';

import '../../utils/Utils.dart';

// ignore: must_be_immutable
class Routine extends StatefulWidget {
  String? id;

  Routine({this.id});

  @override
  State<Routine> createState() => _RoutineState();
}

class _RoutineState extends State<Routine> {
  List<String> weeks = AppFunction.weeks;
  String? _token;
  String? _schoolId;
  Future<ScheduleList>? routine;
  void initState() {
    Utils.getStringValue('schoolId').then((value) {
      _schoolId = value;
    });
    Utils.getStringValue('token').then((value) {
      _token = value;
    });
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    Utils.getStringValue('id').then((value) {
      setState(() {
        //if (classCode == null && sectionCode == null) {
        routine = fetchRoutine(
            int.parse(widget.id != null ? widget.id! : value!), _schoolId);
        //  else {
        //   routine = fetchRoutineByClsSec(int.parse(value), title);
        // }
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
        appBar: CustomAppBarWidget(title: 'Routine'),
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ListView.builder(
            itemCount: weeks.length,
            itemBuilder: (context, index) {
              return FutureBuilder<ScheduleList>(
                  future: routine,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      return RoutineRow(
                        title: weeks[index],
                        id: widget.id,
                        classRoutine: snapshot.data?.schedules
                                .where((element) => element.day == weeks[index])
                                .toList() ??
                            [],
                      );
                    } else {
                      return ShimmerList(
                        height: 100,
                        itemCount: 7,
                      );
                    }
                  });
            },
          ),
        ),
      ),
    );
  }

  Future<ScheduleList> fetchRoutine(dynamic id, String? schoolId) async {
    print(InfixApi.getRoutineUrl(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getRoutineUrl(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));

    if (response.statusCode == 200) {
      var jsonData = json.decode(response.body);
      // If server returns an OK response, parse the JSON.
      print(jsonData);
      return ScheduleList.fromJson(jsonData['class_routines']);
    } else {
      // If that response was not OK, throw an error.
      throw Exception('Failed to load post');
    }
  }
}
