// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/MasterWorkingDay.dart';
import 'package:infixedu/utils/model/WorkindDayStudent.dart';
import 'package:infixedu/utils/widget/ShimmerListWidget.dart';
import 'package:infixedu/utils/widget/StudentWorkingDayRow.dart';

// ignore: must_be_immutable
class WorkingDayStudentListScreen extends StatefulWidget {
  int? sectionCode;
  MasterWorkingDay? masterWorkingDay;
  String? sectionName;

  WorkingDayStudentListScreen({
    this.masterWorkingDay,
    this.sectionCode,
    this.sectionName,
  });

  @override
  _WorkingDayStudentListScreenState createState() =>
      _WorkingDayStudentListScreenState();
}

class _WorkingDayStudentListScreenState
    extends State<WorkingDayStudentListScreen> {
  Future<WorkingDayStudentList>? workingDayStudentList;
  String? token;
  bool isResponse = false;
  final Map<String, dynamic> studentWorkingDayData = {};
  @override
  void initState() {
    super.initState();

    Utils.getStringValue('token').then((value) {
      setState(() {
        token = value;
      });
      setState(() {
        workingDayStudentList =
            fetchWorkingDayStudent(widget.masterWorkingDay!.schoolId);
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

    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: '${widget.masterWorkingDay!.examGroupName}',
        ),
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: FutureBuilder<WorkingDayStudentList>(
                future: workingDayStudentList,
                builder: (context, snapshot) {
                  if (snapshot.hasData &&
                      snapshot.data!.workingDayStudents.length > 0) {
                    snapshot.data!.workingDayStudents.sort((a, b) {
                      return a.name
                          .toString()
                          .toLowerCase()
                          .compareTo(b.name.toString().toLowerCase());
                    });
                    return ListView.builder(
                      itemCount: snapshot.data!.workingDayStudents.length,
                      itemBuilder: (context, index) {
                        return StudentWorkingDayRow(
                            totalWorkingDays:
                                widget.masterWorkingDay!.totalWorkingDays,
                            workingDayStudent:
                                snapshot.data!.workingDayStudents[index],
                            studentWorkingDayData: studentWorkingDayData);
                      },
                    );
                  } else if (snapshot.hasData &&
                      snapshot.data!.workingDayStudents.length == 0) {
                    return Utils.noInfoWidget('Student');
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
            Center(
              child: Padding(
                padding: EdgeInsets.all(2.0),
                child: GestureDetector(
                  child: Container(
                    alignment: Alignment.center,
                    width: MediaQuery.of(context).size.width * 0.5,
                    height: 50.0,
                    decoration: Utils.gradientBtnDecoration,
                    child: Text(
                      "Save",
                      style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                          color: Colors.white,
                          fontSize: ScreenUtil().setSp(14)),
                    ),
                  ),
                  onTap: () {
                    print(studentWorkingDayData);
                    saveWorkingDay();
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: isResponse == true
                  ? LinearProgressIndicator(
                      backgroundColor: Colors.transparent,
                    )
                  : Text(''),
            ),
          ],
        ),
      ),
    );
  }

  Future<WorkingDayStudentList> fetchWorkingDayStudent(dynamic schoolId) async {
    print(InfixApi.workingDayStudentSearch(schoolId.toString(),
        widget.masterWorkingDay!.masterId, widget.sectionCode));

    final response = await http.get(
      Uri.parse(InfixApi.workingDayStudentSearch(schoolId.toString(),
          widget.masterWorkingDay!.masterId, widget.sectionCode)),
      headers: Utils.setHeader(token),
    );

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print("Check Attendance");
      print(response.body);
      return WorkingDayStudentList.fromJson(jsonData['data']);
    } else {
      throw Exception('Failed to load');
    }
  }

  void saveWorkingDay() async {
    // attendanceId.forEach((element) {
    //   print(element);
    // });
    // attendanceStatus.forEach((key, value) {
    //   print("$key -> $value");
    // });
    print(json.encode(<String, dynamic>{}));
    setState(() {
      isResponse = true;
    });
    print(InfixApi.workingDayStore(
        widget.masterWorkingDay!.schoolId, widget.masterWorkingDay!.masterId));
    final response = await http.post(
      Uri.parse(InfixApi.workingDayStore(
          widget.masterWorkingDay!.schoolId, widget.masterWorkingDay!.masterId)),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        "Authorization": token.toString(),
      },
      body: json.encode(studentWorkingDayData),
    );
    print(response.body);
    var jsonString = jsonDecode(response.body);
    if (jsonString['message'] ==
        'Student Working Days has been created successfully.') {
      Utils.showToast('Working Days Stored Successfully');
      setState(() {
        isResponse = false;
      });
      Navigator.of(context).pop();
    } else if (jsonString['success'] == true) {
      Utils.showToast('Working Days Stored Successfully');
      setState(() {
        isResponse = false;
      });
      Navigator.of(context).pop();
    } else {
      Utils.showToast('Something went wrong');
      setState(() {
        isResponse = false;
      });
    }
  }
}
