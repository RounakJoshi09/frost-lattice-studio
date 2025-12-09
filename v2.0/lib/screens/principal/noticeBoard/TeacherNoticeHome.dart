import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/DailyAttendanceReportModel.dart';
import 'package:infixedu/utils/widget/TeacherNoticeRow.dart';

class TeacherNoticeHome extends StatefulWidget {
  @override
  _TeacherNoticeHome createState() => _TeacherNoticeHome();
}

class _TeacherNoticeHome extends State<TeacherNoticeHome> {
  String? _token;
  String? _schoolId;
  Future<DailyAttendanceReportModelList>? dailyAttendanceReportList;
  bool showLoader = false;
  String _searchString = "";
  TextEditingController searchController = new TextEditingController();
  @override
  void initState() {
    super.initState();
    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
      });
      Utils.getStringValue('id').then((value) {
        Utils.getStringValue('schoolId').then((value) {
          setState(() {
            _schoolId = value;
            dailyAttendanceReportList =
                getDailyAttendanceReport(_schoolId, DateTime.now().toString());
            showLoader = true;
          });
        });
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
        appBar: CustomAppBarWidget(
          title: 'Teacher Notice',
        ),
        backgroundColor: Colors.white,
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(8.0),
              child: Container(
                height: 60,
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: TextFormField(
                          onChanged: (text) {
                            setState(() {
                              _searchString = text;
                            });
                          },
                          keyboardType: TextInputType.text,
                          style: Theme.of(context).textTheme.headlineMedium,
                          controller: searchController,
                          decoration: InputDecoration(
                              hintText: "Search By Name",
                              labelText: "Search By Name",
                              labelStyle:
                                  Theme.of(context).textTheme.headlineMedium,
                              errorStyle: TextStyle(
                                  color: Colors.pinkAccent, fontSize: 15.0),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade400,
                                  width: 1.0,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(
                                  color: Color.fromARGB(255, 255, 190, 0),
                                  width: 2.0,
                                ),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(
                                  color: Colors.pinkAccent,
                                  width: 1.0,
                                ),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(
                                  color: Colors.pinkAccent,
                                  width: 2.0,
                                ),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                              )),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: FutureBuilder<DailyAttendanceReportModelList>(
                      future: dailyAttendanceReportList,
                      builder: ((context, snapshot) {
                        if (snapshot.hasData && showLoader == false) {
                          return ListView.builder(
                            itemCount:
                                snapshot.data!.dailyAttendanceReportList.length,
                            itemBuilder: (context, index) {
                              return snapshot
                                              .data!
                                              .dailyAttendanceReportList[index]
                                              .roleId ==
                                          '4' ||
                                      snapshot
                                              .data!
                                              .dailyAttendanceReportList[index]
                                              .roleId ==
                                          '9'
                                  ? snapshot
                                          .data!
                                          .dailyAttendanceReportList[index]
                                          .fullName!
                                          .toLowerCase()
                                          .contains(_searchString.toLowerCase())
                                      ? TeacherNoticeRow(
                                          snapshot.data!
                                              .dailyAttendanceReportList[index],
                                          _token,
                                          _schoolId)
                                      : Container()
                                  : Container();
                            },
                          );
                        } else {
                          // print('Here Loading');
                          // print(snapshot.data?.dailyAttendanceReportList.length);
                          // print(showLoader);
                          return Center(child: CupertinoActivityIndicator());
                        }
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: GestureDetector(
          child: Padding(
            padding: EdgeInsets.all(10),
            child: Container(
              alignment: Alignment.center,
              width: MediaQuery.of(context).size.width,
              height: 50.0,
              decoration: Utils.gradientBtnDecoration,
              child: Text(
                "Continue",
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.white, fontSize: ScreenUtil().setSp(14)),
              ),
            ),
          ),
          onTap: () {},
        ),
      ),
    );
  }

  String getAbsoluteDate(int date) {
    return date < 10 ? '0$date' : '$date';
  }

  Future<DailyAttendanceReportModelList> getDailyAttendanceReport(
      dynamic schoolId, String? date) async {
    print(_token.toString());
    print(InfixApi.getDailyAttendanceReport(schoolId, date));
    final response = await http.get(
        Uri.parse(InfixApi.getDailyAttendanceReport(schoolId, date)),
        headers: Utils.setHeader(_token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      showLoader = false;
      // messageToaster = jsonData['message'];
      // Utils.showToast(messageToaster!);
      return DailyAttendanceReportModelList.fromJson(jsonData['data']);
    } else {
      Utils.showToast('Something Went Wrong');
      return DailyAttendanceReportModelList([]);
    }
  }
}
