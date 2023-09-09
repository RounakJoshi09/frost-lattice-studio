// Dart imports:
import 'dart:convert';
import 'dart:math';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:flutter_calendar_carousel/classes/event.dart';
import 'package:flutter_calendar_carousel/flutter_calendar_carousel.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:infixedu/screens/teacher/TeacherProfile.dart';

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/FunctinsData.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/AllColors.dart';
import 'package:infixedu/utils/model/AttendanceStatus.dart';
import 'package:infixedu/utils/model/StaffInfo.dart';
import 'package:infixedu/utils/model/StaffMonthlyAttendanceReport.dart';
import 'package:infixedu/utils/widget/OutTimeRowInfo.dart';

// ignore: must_be_immutable
class TeacherAttendanceScreen extends StatefulWidget {
  TeacherAttendanceScreen();

  @override
  _TeacherAttendanceScreenState createState() =>
      _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  var id;
  String? token;
  String? schoolId;
  Future<StaffMonthlyAttendanceReportList>? attendances;
  int? totalDays;
  _TeacherAttendanceScreenState();
  Future<StaffInfo>? _staffInfo;
  DateTime currentMonth = DateTime.now();
  String? endTime;
  String? startTime;
  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    currentMonth = DateTime.now();
    super.initState();
    Utils.getStringValue('id').then((value) {
      setState(() {
        id = value;
      });
      Utils.getStringValue('schoolId').then((value) {
        setState(() {
          schoolId = value;
        });
        Utils.getStringValue('token').then((value) {
          setState(() {
            token = value;
            DateTime date = DateTime.now();
            _staffInfo = getStaffInfo(schoolId, id.toString());
            _staffInfo?.then((value) {
              attendances = getStaffMonthlyAttendance(
                  value.staffId, date.month, date.year, token, schoolId);
              attendances?.then((value) {
                AttendanceStatus attendanceStatus =
                    getAttendanceStatus(date.day, value.attendances);
                setState(() {
                  startTime = attendanceStatus.startTime;
                  endTime = attendanceStatus.endTime;
                });
              });
            });
          });
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    var _currentDate;
    var _markedDateMap;
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor:
          AllColors.mainColor, //or set color with: Color(0xFF0000FF)
    ));

    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(title: 'My Attendance'),
        backgroundColor: Colors.white,
        body: FutureBuilder<StaffInfo>(
            future: _staffInfo,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return Column(
                  children: [
                    Expanded(
                      child: CalendarCarousel<Event>(
                          // height: MediaQuery.of(context).size.height * 0.5,
                          weekDayPadding: EdgeInsets.zero,
                          onDayPressed: (DateTime date, List<Event> events) {
                            this.setState(() {
                              _currentDate = date;
                              selectedDate = date;
                            });
                            attendances?.then((value) {
                              AttendanceStatus attendanceStatus =
                                  getAttendanceStatus(
                                      date.day, value.attendances);
                              setState(() {
                                startTime = attendanceStatus.startTime;
                                endTime = attendanceStatus.endTime;
                              });
                            });
                          },
                          onCalendarChanged: (DateTime date) {
                            setState(() {
                              currentMonth = date;
                              selectedDate = date;
                              attendances = getStaffMonthlyAttendance(
                                  snapshot.data!.staffId,
                                  date.month,
                                  date.year,
                                  token,
                                  schoolId);
                              attendances?.then((value) {
                                AttendanceStatus attendanceStatus =
                                    getAttendanceStatus(
                                        date.day, value.attendances);
                                setState(() {
                                  startTime = attendanceStatus.startTime;
                                  endTime = attendanceStatus.endTime;
                                });
                              });
                            });
                          },
                          weekendTextStyle:
                              Theme.of(context).textTheme.titleLarge,
                          thisMonthDayBorderColor: Colors.grey,
                          daysTextStyle:
                              Theme.of(context).textTheme.headlineMedium,
                          showOnlyCurrentMonthDate: false,
                          headerTextStyle: Theme.of(context)
                              .textTheme
                              .titleLarge!
                              .copyWith(fontSize: ScreenUtil().setSp(15.0)),
                          weekdayTextStyle: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(
                                  fontSize: ScreenUtil().setSp(15.0),
                                  fontWeight: FontWeight.w500),
                          customDayBuilder: (
                            /// you can provide your own build function to make custom day containers
                            bool isSelectable,
                            int index,
                            bool isSelectedDay,
                            bool isToday,
                            bool isPrevMonthDay,
                            TextStyle textStyle,
                            bool isNextMonthDay,
                            bool isThisMonthDay,
                            DateTime day,
                          ) {
                            return FutureBuilder<
                                StaffMonthlyAttendanceReportList>(
                              future: attendances,
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  // Utils.showToast(getAttendanceStatus(
                                  //     day.day, snapshot.data.attendances));

                                  AttendanceStatus attendanceStatus =
                                      getAttendanceStatus(
                                          day.day, snapshot.data!.attendances);
                                  String? status = attendanceStatus.status;

                                  // print('DAY : ${day.day} STATUS : $status');
                                  //print('STATUS : $status');
                                  if (isThisMonthDay) {
                                    if (isToday) {
                                      return Center(
                                        child: Container(
                                          width: ScreenUtil().setWidth(50),
                                          height: ScreenUtil().setHeight(45),
                                          decoration: BoxDecoration(
                                              color: isSelectedDay
                                                  ? Colors.green
                                                  : Colors.white,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.grey
                                                      .withOpacity(0.5),
                                                  spreadRadius: 2,
                                                  blurRadius: 5,
                                                  offset: Offset(0, 3),
                                                ),
                                              ]),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: <Widget>[
                                              Text(day.day.toString(),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .headlineMedium!
                                                      .copyWith(
                                                        color: isSelectedDay
                                                            ? Colors.white
                                                            : Color(0xFF727FC8),
                                                        fontSize: ScreenUtil()
                                                            .setSp(14.0),
                                                      )),
                                              SizedBox(
                                                width: 1.5,
                                              ),
                                              day.weekday != DateTime.sunday
                                                  ? Container(
                                                      width: 8.0,
                                                      height: 8.0,
                                                      decoration: BoxDecoration(
                                                        color: getStatusColor(
                                                            status),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5.0),
                                                      ),
                                                    )
                                                  : Container(),
                                            ],
                                          ),
                                        ),
                                      );
                                    } else {
                                      return Center(
                                        child: Container(
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: <Widget>[
                                              Text(
                                                day.day.toString(),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .headlineMedium!
                                                    .copyWith(
                                                      color: isSelectedDay
                                                          ? Colors.white
                                                          : Color(0xFF727FC8),
                                                      fontSize: ScreenUtil()
                                                          .setSp(14.0),
                                                    ),
                                              ),
                                              SizedBox(
                                                width: 1.5,
                                              ),
                                              (day.compareTo(DateTime.now()) <
                                                          0 &&
                                                      day.weekday !=
                                                          DateTime.sunday)
                                                  ? Container(
                                                      width: 8.0,
                                                      height: 8.0,
                                                      decoration: BoxDecoration(
                                                        color: getStatusColor(
                                                            status),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5.0),
                                                      ),
                                                    )
                                                  : Container(),
                                            ],
                                          ),
                                        ),
                                      );
                                    }
                                  } else {
                                    return Center(
                                      child: Container(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: <Widget>[
                                            Text(day.day.toString(),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .headlineMedium!
                                                    .copyWith(
                                                        fontSize: ScreenUtil()
                                                            .setSp(14.0),
                                                        color: isToday == true
                                                            ? Colors.white
                                                            : Colors.grey)),
                                          ],
                                        ),
                                      ),
                                    );
                                  }
                                } else {
                                  return Center(
                                    child: Container(
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: <Widget>[
                                          Text(day.day.toString(),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headlineMedium!
                                                  .copyWith(
                                                      color:
                                                          Color(0xFF727FC8))),
                                        ],
                                      ),
                                    ),
                                  );
                                }
                              },
                            );
                          },
                          weekFormat: false,
                          markedDatesMap: _markedDateMap,
                          selectedDateTime: selectedDate,
                          // daysHaveCircularBorder: true,
                          todayButtonColor: Colors.transparent,
                          todayBorderColor: Colors.transparent,
                          todayTextStyle: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(color: Colors.white)),
                    ),
                    Container(
                      width: 250.0,
                      height: 150.0,
                      padding: EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AllColors.mainColor,
                            Color.fromARGB(255, 248, 205, 77)
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue[400]!.withOpacity(0.5),
                            spreadRadius: 5,
                            blurRadius: 10,
                            offset: Offset(0, 5), // changes position of shadow
                          ),
                        ],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: <Widget>[
                          RowInfo(
                              label: "In Time:",
                              time: startTime != null
                                  ? Utils.convertToAmPm(startTime!)
                                  : 'N/A'),
                          RowInfo(
                              label: "Out Time:",
                              time: endTime != null
                                  ? Utils.convertToAmPm(endTime!)
                                  : 'N/A'),
                        ],
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 16.0),
                      child: Column(
                        // physics: NeverScrollableScrollPhysics(),
                        children: <Widget>[
                          bottomDesign('Present', 'P', Colors.green),
                          bottomDesign('Absent', 'A', Colors.red),
                        ],
                      ),
                    ),
                  ],
                );
              } else {
                return Center(child: CircularProgressIndicator());
              }
            }),
      ),
    );
  }

  Widget bottomDesign(String title, String titleVal, Color color) {
    return FutureBuilder<StaffMonthlyAttendanceReportList>(
        future: attendances,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return Center(
              child: Row(
                children: <Widget>[
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 5.0),
                    height: 20.0,
                    width: 50.0,
                    decoration: BoxDecoration(
                      color: color,
                    ),
                  ),
                  SizedBox(
                    width: 10.0,
                  ),
                  Expanded(
                      child: Text(
                    title,
                    style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        color: Colors.black45, fontWeight: FontWeight.w500),
                  )),
                  Text(getStatusCount(titleVal, snapshot.data!.attendances),
                      style: Theme.of(context).textTheme.headlineSmall),
                ],
              ),
            );
          } else {
            return Container();
          }
        });
  }

  Future<StaffMonthlyAttendanceReportList> getStaffMonthlyAttendance(
      var id, int month, int year, String? token, String? schoolId) async {
    print(InfixApi.getMonthlyStaffAttendance(id, schoolId, month, year));
    final response = await http.get(
        Uri.parse(
            InfixApi.getMonthlyStaffAttendance(id, schoolId, month, year)),
        headers: Utils.setHeader(token));

    print(response.statusCode);

    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);

      print("JSON: $jsonData");

      if (isNullOrEmpty(jsonData['data']['attendances'])) {
        Utils.showToast('Data not Found');
        Navigator.pop(context);
      }
      setState(() {
        totalDays = jsonData['data']['days'];
      });

      return StaffMonthlyAttendanceReportList.fromJson(
          jsonData['data']['attendances']);
    } else {
      throw Exception('Failed to load');
    }
  }

  AttendanceStatus getAttendanceStatus(
      int date, List<StaffMonthlyAttendanceReport> attendances) {
    // print("ATTENTDENCE LEN : ${attendances.length}");
    //print(date);
    // attendances.forEach((attend) {
    //   // print(int.parse(AppFunction.getDay(attend.date)));
    //   if (int.parse(AppFunction.getDay(attend.date)) == date) {
    //     //  print('Present');
    //     return 'P';
    //   }
    // });

    return getStatus(0, attendances.length - 1, attendances, date);
  }

  AttendanceStatus getStatus(
      int i, int j, List<StaffMonthlyAttendanceReport> attendances, int date) {
    String? status = 'A';
    String? start;
    String? end;
    for (int a = i; a <= j; a++) {
      if (int.parse(AppFunction.getDay(attendances[a].date!)) == date) {
        status = attendances[a].type;
        start = attendances[a].startTime;
        end = attendances[a].endTime;
        // print(AppFunction.getDay(attendances[a].date).substring(1));
        // print(date.toString());
        // break;
      }
    }
    return AttendanceStatus(status: status, endTime: end, startTime: start);
  }

  getStatusColor(String? status) {
    switch (status) {
      case 'P':
        return Colors.green;
        break;
      case 'A':
        return Colors.red;
        break;
      case 'L':
        return Color(0xFFEDD200);
        break;
      case 'H':
        return Colors.purpleAccent;
        break;
      case 'F':
        return Colors.deepPurple;
        break;
      default:
        return Colors.transparent;
        break;
    }
  }

  String getStatusCount(
      String titleVal, List<StaffMonthlyAttendanceReport> attendances) {
    if (titleVal == 'A') {
      int count = 0;
      for (int i = 0; i < attendances.length; i++) {
        if (attendances[i].type == 'P') {
          count = count + 1;
        }
      }
      int absent = max(
          0,
          totalDays! -
              count -
              countSundaysInMonth(currentMonth) -
              calculateReaminingDays());
      return '$absent days';
    }
    int count = 0;
    for (int i = 0; i < attendances.length; i++) {
      if (attendances[i].type == titleVal) {
        count = count + 1;
      }
    }
    //debugPrint('count $count');
    return '$count days';
  }

  int countSundaysInMonth(DateTime dateTime) {
    int year = dateTime.year;
    int month = dateTime.month;

    int sundayCount = 0;

    DateTime firstDayOfMonth = DateTime(year, month, 1);

    DateTime lastDayOfMonth =
        DateTime(year, month + 1, 1).subtract(Duration(days: 1));

    for (DateTime date = firstDayOfMonth;
        date.isBefore(lastDayOfMonth);
        date = date.add(Duration(days: 1))) {
      if (date.weekday == DateTime.sunday) {
        sundayCount++;
      }
    }

    return sundayCount;
  }

  int calculateReaminingDays() {
    DateTime today = DateTime.now();
    if (currentMonth.month == today.month && currentMonth.year == today.year) {
      DateTime lastDayOfMonth = DateTime(today.year, today.month + 1, 0);
      int remainingDays = 0;
      for (DateTime date = today;
          date.isBefore(lastDayOfMonth);
          date = date.add(Duration(days: 1))) {
        if (date.weekday != DateTime.sunday) {
          remainingDays++;
        }
      }

      return remainingDays;
    }
    return 0;
  }

  Future<StaffInfo> getStaffInfo(dynamic schoolId, String userId) async {
    print(InfixApi.getStaffInfoApi(schoolId, userId));
    final response = await http.get(
        Uri.parse(InfixApi.getStaffInfoApi(schoolId, userId)),
        headers: Utils.setHeader(token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      if (jsonData['data'] == null) {
        //Navigator.pop(context);
        Utils.showToast(jsonData['message']);
      }
      return StaffInfo.fromJson(jsonData['data'][0]);
    } else {
      Navigator.pop(context);
      Utils.showToast('Something Went Wrong');
      return StaffInfo(userId: 0);
    }
  }
}
