// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/FunctinsData.dart';
import 'package:infixedu/utils/widget/Routine_row.dart';

import '../../../utils/Utils.dart';
import '../../../utils/apis/Apis.dart';
import '../../../utils/model/ScheduleList.dart';
import '../../../utils/widget/ShimmerListWidget.dart';

// ignore: must_be_immutable
class StudentRoutine extends StatefulWidget {
  int? classCode;
  int? sectionCode;

  StudentRoutine(this.classCode, this.sectionCode);

  @override
  State<StudentRoutine> createState() => _StudentRoutineState();
}

class _StudentRoutineState extends State<StudentRoutine> {
  List<String> weeks = AppFunction.weeks;
  String? _token;
  String? _schoolId;
  String? id;
  Future<ScheduleList>? routine;
void initState() {
      Utils.getStringValue('id').then((value) {
      id = value;
    });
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
        routine = fetchRoutineByClsSec( value,_schoolId);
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
        body: ListView.builder(
          itemCount: weeks.length,
          itemBuilder: (context, index) {
            return  FutureBuilder<ScheduleList>(
                future: routine,
                builder: (context,snapshot) {
                  if(snapshot.hasData)
                  {
                  return RoutineRow(
                    title: weeks[index],
                    id: id,
                    classRoutine:snapshot.data?.schedules.where((element) => element.day == weeks[index]).toList() ?? [] ,
                  );
                  }
                  else
                  {
                  return ShimmerList(
                  height: 100,
                  itemCount: 7,
                );
              
                  }
                }
              );
          },
        ),
      ),
    );
  }

   Future<ScheduleList> fetchRoutineByClsSec(dynamic id,String? _schoolId) async {
    print(InfixApi.getRoutineByClassAndSection(
        id, widget.classCode, widget.sectionCode, _schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getRoutineByClassAndSection(
        id, widget.classCode, widget.sectionCode, _schoolId)),
        headers: Utils.setHeader(_token.toString()));

    if (response.statusCode == 200) {
      var jsonData = json.decode(response.body);
      print(jsonData);
      // If server returns an OK response, parse the JSON.
      return ScheduleList.fromJson(jsonData['data']['class_routine']);
    } else {
      // If that response was not OK, throw an error.
      throw Exception('Failed to load post');
    }
  }
}
