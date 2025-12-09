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
import 'package:infixedu/utils/widget/TeacherMyRoutineItem.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/TeacherMyRoutine.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/widget/ShimmerListWidget.dart';

class TeacherMyRoutineScreen extends StatefulWidget {
  @override
  _TeacherMyRoutineScreenState createState() => _TeacherMyRoutineScreenState();
}

class _TeacherMyRoutineScreenState extends State<TeacherMyRoutineScreen> {
  List<String> weeks = AppFunction.weeks;
  Future<TeacherMyRoutineList>? _routineFuture;
  String? _token;
  String? _id;
  String? _schoolId;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    _token = await Utils.getStringValue('token');
    _id = await Utils.getStringValue('id');
    _schoolId = await Utils.getStringValue('schoolId');
    
    if (_id != null && _schoolId != null) {
      setState(() {
        _routineFuture = _fetchRoutine(int.parse(_id!), _schoolId!);
      });
    }
  }

  Future<TeacherMyRoutineList> _fetchRoutine(dynamic id, dynamic schoolId) async {
    try {
      print(InfixApi.getTeacherMyRoutine(id, schoolId));
      final response = await http.get(
          Uri.parse(InfixApi.getTeacherMyRoutine(id, schoolId)),
          headers: Utils.setHeader(_token.toString()));
      print(response.statusCode);
      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        print(jsonData);
        return TeacherMyRoutineList.fromJson(
            jsonData['data']['original']['class_routines']);
      } else {
        return TeacherMyRoutineList([]);
      }
    } catch (e) {
      print('Error fetching routine: $e');
      return TeacherMyRoutineList([]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Color.fromARGB(
          255, 255, 190, 0),
    ));
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      systemNavigationBarColor: Color.fromARGB(255, 255, 213, 88),
    ));

    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(title: 'My Routine'),
        backgroundColor: Colors.white,
        body: FutureBuilder<TeacherMyRoutineList>(
          future: _routineFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return ShimmerList(
                height: 100,
                itemCount: 7,
              );
            }
            
            if (snapshot.hasError) {
              return Center(child: Text('Error loading routine'));
            }
            
            if (!snapshot.hasData) {
              return Center(child: Text('No routine data available'));
            }

            return ListView.builder(
              itemCount: weeks.length,
              itemBuilder: (context, index) {
                return TeacherRoutineRow(
                  title: weeks[index],
                  routineData: snapshot.data!,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
