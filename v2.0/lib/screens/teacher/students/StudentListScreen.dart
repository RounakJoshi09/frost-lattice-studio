// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/model/Student.dart';
import 'package:infixedu/utils/widget/ShimmerListWidget.dart';
import 'package:infixedu/utils/widget/StudentSearchRow.dart';

// ignore: must_be_immutable
class StudentListScreen extends StatefulWidget {
  dynamic classCode;
  dynamic sectionCode;
  String? name;
  String? roll;
  String? url;
  String? status;
  String? token;

  StudentListScreen(
      {this.classCode,
      this.sectionCode,
      this.name,
      this.roll,
      this.url,
      this.status,
      this.token});

  @override
  _StudentListScreenState createState() => _StudentListScreenState(
        classCode: classCode,
        sectionCode: sectionCode,
        name: name,
        roll: roll,
        url: url,
        status: status,
        token: token,
      );
}

class _StudentListScreenState extends State<StudentListScreen> {
  dynamic classCode;
  dynamic sectionCode;
  String? name;
  String? roll;
  String? url;
  Future<StudentList>? students;
  String? status;
  String? token;

  _StudentListScreenState(
      {this.classCode,
      this.sectionCode,
      this.name,
      this.roll,
      this.url,
      this.status,
      this.token});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  void initState() {
    // TODO: implement initState
    setState(() {
      students = getAllStudent();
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
        appBar: CustomAppBarWidget(title: 'Student List'),
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: FutureBuilder<StudentList>(
          future: students,
          builder: (context, snapshot) {
            print("${snapshot.data}");
            if (snapshot.hasData && snapshot.data!.students.length > 0) {
              print('STATUS::: $status');
              print("Size   ${snapshot.data!.students.length}");
              snapshot.data!.students.sort((a, b) {
                return a.name
                    .toString()
                    .toLowerCase()
                    .compareTo(b.name.toString().toLowerCase());
              });
              return ListView.builder(
                itemCount: snapshot.data!.students.length,
                itemBuilder: (context, index) {
                  return StudentRow(
                    snapshot.data!.students[index],
                    status: status,
                    token: token,
                  );
                },
              );
            } else if (snapshot.hasData && snapshot.data!.students.length == 0) {
              return Center(
                child: Utils.noInfoWidget('Student'),
              );
            } else {
              return ListView.builder(
                itemCount: 10,
                itemBuilder: (context, index) {
                  return ShimmerList(
                    itemCount: 1,
                    height: 80,
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }

  Future<StudentList> getAllStudent() async {
    print(url);
    final response = await http.get(Uri.parse(url!),
        headers: Utils.setHeader(token.toString()));

    print(response.body);

    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      if (jsonData['data']['students'] is List)
        return StudentList.fromJson(jsonData['data']['students']);
      else
        return StudentList.fromJson2(jsonData['data']['students']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
