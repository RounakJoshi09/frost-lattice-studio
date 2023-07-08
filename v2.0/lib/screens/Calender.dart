import 'dart:convert';
// Dart imports:

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:flutter_calendar_carousel/classes/event.dart';
import 'package:flutter_calendar_carousel/flutter_calendar_carousel.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/FunctinsData.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/EventDay.dart';
import 'package:infixedu/utils/model/Holiday.dart';
import 'package:infixedu/utils/model/StudentAttendance.dart';

// ignore: must_be_immutable
class Calendar extends StatefulWidget {
  var id;
  var token;
  var schoolId;
  Calendar({this.id, this.token, this.schoolId});

  @override
  _CalendarState createState() =>
      _CalendarState(id: id, token: token, schoolId: schoolId);
}

class _CalendarState extends State<Calendar> {
  var id;
  String? token;
  String? schoolId;
  Future<EventDayList>? events;
  Future<HolidayList>? holidays;
  Future<List<dynamic>>? eventsAndHolidays;
  List<String> holidayName = [];
  List<String> eventName = [];
  List<String> eventDescription = [];
  List<String> holidayDescription = [];
  _CalendarState({this.id, this.token, this.schoolId});
  DateTime _currentDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    print('SchoolId Before: $schoolId');
    Utils.getStringValue('token').then((value) {
      setState(() {
        token = value;
      });
      print('Token: $token');
    });
    Utils.getStringValue('schoolId').then((value) {
      setState(() {
        schoolId = value;
      });
      print('SchholId: $schoolId');
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (id != null && token != null && schoolId != null) {
      DateTime date = DateTime.now();
      eventsAndHolidays = getAllEvents(id, token ?? '', schoolId ?? '');
    } else {
      Utils.getStringValue('id').then((id) {
        Utils.getStringValue('token').then((token) {
          Utils.getStringValue('schoolId').then((schoolId) {
            Future<List<dynamic>> eventsAndHolidays =
                getAllEvents(id, token ?? '', schoolId ?? '');
            eventsAndHolidays.then((value) {
              events = value[1];
              holidays = value[0];
              getEventName().then((value) {
                setState(() {
                  eventName = value['event'] ?? [];
                  holidayName = value['holiday'] ?? [];
                  eventDescription = value['eventDescription'] ?? [];
                  holidayDescription = value['holidayDescription'] ?? [];
                });
              });
            });
          });
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var _markedDateMap;
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.indigo, //or set color with: Color(0xFF0000FF)
    ));

    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(title: 'Calendar'),
        backgroundColor: Colors.white,
        body: Column(
          children: <Widget>[
            Expanded(
              flex: 7,
              child: CalendarCarousel<Event>(
                  // height: MediaQuery.of(context).size.height ,
                  weekDayPadding: EdgeInsets.zero,
                  childAspectRatio: 1.1,
                  onDayPressed: (DateTime date, List<Event> events) async {
                    setState(() {
                      print(date);
                      _currentDate = date;
                    });
                    Map<String, List<String>> value = await getEventName();
                    print(
                          '${eventName} ${holidayName} ${eventDescription} Event and Holiday');
                    
                  },
                  onCalendarChanged: (DateTime date) {
                    setState(() {
                      // attendances = getAllStudentAttendance(
                      //     widget.id, date.month, date.year, token, schoolId);
                    });
                  },
                  weekendTextStyle: Theme.of(context).textTheme.titleLarge,
                  thisMonthDayBorderColor: Colors.grey,
                  daysTextStyle: Theme.of(context).textTheme.headlineMedium,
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
                          headerMargin: EdgeInsets.only(bottom: 0,top: 1),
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
                    return FutureBuilder<List<dynamic>>(
                      future: eventsAndHolidays,
                      builder: (context, snapshot) {
                        if (snapshot.hasData && snapshot.data!.length >=2) {
                          //Utils.showToast(getAttendanceStatus(day.day, snapshot.data.attendances));

                          Map<String, String> status =
                              getEventStatus(day, snapshot.data!);
                          // print('DAY : ${day.day} STATUS : $status');
                          // print('STATUS : $status');
                          if (isThisMonthDay) {
                            if (isToday) {
                              return Center(
                                child: Container(
                                  width: ScreenUtil().setWidth(50),
                                  height: ScreenUtil().setHeight(45),
                                  decoration: BoxDecoration(
                                      color: Colors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.withOpacity(0.5),
                                          spreadRadius: 2,
                                          blurRadius: 5,
                                          offset: Offset(0, 3),
                                        ),
                                      ]),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Text(day.day.toString(),
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineMedium!
                                              .copyWith(
                                                color: Color(0xFF5F75EF),
                                                fontSize:
                                                    ScreenUtil().setSp(14.0),
                                              )),
                                      SizedBox(
                                        width: 1.5,
                                      ),
                                      Container(
                                        width: 8.0,
                                        height: 8.0,
                                        decoration: BoxDecoration(
                                          color: getStatusColor(status['type']),
                                          borderRadius:
                                              BorderRadius.circular(5.0),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            } else {
                              return Center(
                                child: Container(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Text(
                                        day.day.toString(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium!
                                            .copyWith(
                                              color: Color(0xFF727FC8),
                                              fontSize:
                                                  ScreenUtil().setSp(14.0),
                                            ),
                                      ),
                                      SizedBox(
                                        width: 1.5,
                                      ),
                                      Container(
                                        width: 8.0,
                                        height: 8.0,
                                        decoration: BoxDecoration(
                                          color: getStatusColor(status['type']),
                                          borderRadius:
                                              BorderRadius.circular(5.0),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                          } else {
                            return Center(
                              child: Container(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Text(day.day.toString(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium!
                                            .copyWith(
                                                fontSize:
                                                    ScreenUtil().setSp(14.0),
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
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(day.day.toString(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium!
                                          .copyWith(color: Color(0xFF727FC8))),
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
                  selectedDateTime: _currentDate,
                  // daysHaveCircularBorder: true,
                  todayButtonColor: Colors.transparent,
                  todayBorderColor: Colors.transparent,
                  todayTextStyle: Theme.of(context)
                      .textTheme
                      .headlineMedium!
                      .copyWith(color: Colors.white)),
            ),
            Expanded(
              flex: 5,
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                child: ListView(
                  children: <Widget>[
                    bottomDesign('Event', 'E', Colors.purpleAccent),
                    ListView.builder(
                        shrinkWrap: true,
                        itemCount: eventName.length,
                        physics: NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                eventName[index],
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall!
                                    .copyWith(
                                        color: Colors.purpleAccent,
                                        fontWeight: FontWeight.w500),
                              ),
                              SizedBox(
                                width: 10.h,
                              ),
                              Text(
                                eventDescription[index],
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall!
                                    .copyWith(
                                        color: Color.fromARGB(255, 255, 190, 0),
                                        fontWeight: FontWeight.w400,
                                        fontSize: 14.0),
                              )
                            ],
                          );
                        }),
                    bottomDesign('Holiday', 'H', Colors.deepPurpleAccent),
                    ListView.builder(
                        shrinkWrap: true,
                        itemCount: holidayName.length,
                        physics: NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                holidayName[index],
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall!
                                    .copyWith(
                                        color: Colors.deepPurpleAccent,
                                        fontWeight: FontWeight.w500),
                              ),
                              SizedBox(
                                width: 10.h,
                              ),
                              Text(
                                holidayDescription[index],
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall!
                                    .copyWith(
                                        color: Color.fromARGB(255, 255, 190, 0),
                                        fontWeight: FontWeight.w400,
                                        fontSize: 14.0),
                              )
                            ],
                          );
                        }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<Map<String, List<String>>> getEventName() async {
    List<String> event = [];
    List<String> holiday = [];
    List<String> holidayDes = [];
    List<String> eventDes = [];
    List<dynamic>? eventsAndHolidaysList = await eventsAndHolidays;
    List<EventDay> eventList = eventsAndHolidaysList?[1].eventList;
    List<Holiday> holidayList = eventsAndHolidaysList?[0].holidayList;
    for (int a = 0; a < holidayList.length; a++) {
      if (DateTime.parse(holidayList[a].fromDate).compareTo(_currentDate) <= 0  && DateTime.parse(holidayList[a].toDate).compareTo(_currentDate) >= 0) {
        holiday.add(holidayList[a].holidayTitle);
        holidayDes.add(holidayList[a].details);
      }
    }
    for (int a = 0; a < eventList.length; a++) {
      if (DateTime.parse(eventList[a].fromDate).compareTo(_currentDate) <= 0  && DateTime.parse(eventList[a].toDate).compareTo(_currentDate) >= 0   ) {
        event.add(eventList[a].eventTitle);
        eventDes.add(eventList[a].eventDes);
      }
    }
    setState(() {
      eventName = event;
      holidayName = holiday;
      eventDescription = eventDes;
      holidayDescription = holidayDes;
    });
    return {
      'event': event,
      'holiday': holiday,
      'eventDescription': eventDes,
      'holidayDescription': holidayDes
    };
  }

  Widget bottomDesign(String title, String titleVal, Color color) {
    return FutureBuilder<List<dynamic>>(
        future: eventsAndHolidays,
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
                  // Text(getStatusCount(titleVal, snapshot.data!.attendances),
                  //     style: Theme.of(context).textTheme.headlineSmall),
                ],
              ),
            );
          } else {
            return Container();
          }
        });
  }

  Future<StudentAttendanceList> getAllStudentAttendance(
      var id, int month, int year, String? token, String? schoolId) async {
    print(InfixApi.getStudentAttendence(id, schoolId, month, year));
    final response = await http.get(
        Uri.parse(InfixApi.getStudentAttendence(id, schoolId, month, year)),
        headers: Utils.setHeader(token));

    debugPrint(InfixApi.getStudentAttendence(id, schoolId, month, year));
    print(response.statusCode);

    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);

      print("JSON: $jsonData");

      return StudentAttendanceList.fromJson(jsonData['data']['attendances']);
    } else {
      throw Exception('Failed to load');
    }
  }

  Future<List<dynamic>> getAllEvents(
      var id, String token, String schoolId) async {
    print(InfixApi.getAllEvents(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getAllEvents(id, schoolId)),
        headers: Utils.setHeader(token));

    debugPrint(InfixApi.getAllEvents(id, schoolId));
    print(response.statusCode);

    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);

      print("JSON: $jsonData");

      return [
        HolidayList.fromJson(jsonData['data']['holiday']),
        EventDayList.fromJson(jsonData['data']['event'])
      ];
    } else {
      return [];
    }
  }

  Map<String, String> getEventStatus(
      DateTime date, List<dynamic> eventAndHoliday) {
    return getStatus(eventAndHoliday, date);
  }

  Map<String, String> getStatus(List<dynamic> eventsAndHoliday, DateTime date) {
    Map<String, String> status = {};
    List<EventDay> eventList = eventsAndHoliday[1].eventList;
    List<Holiday> holidayList = eventsAndHoliday[0].holidayList;
    for (int a = 0; a < eventList.length; a++) {
      if (DateTime.parse(eventList[a].fromDate).compareTo(date) <= 0  && DateTime.parse(eventList[a].toDate).compareTo(date) >= 0   ) {
        status.addAll({'type': 'E'});
        status.addAll({'name': eventList[a].eventTitle});
        break;
      }
    }
    for (int a = 0; a < holidayList.length; a++) {
      if (DateTime.parse(holidayList[a].fromDate).compareTo(date) <= 0  && DateTime.parse(holidayList[a].toDate).compareTo(date) >= 0) {
        status.addAll({'type': 'H'});
        status.addAll({'name': holidayList[a].holidayTitle});
        break;
      }
    }
    return status;
  }

  getStatusColor(String? status) {
    switch (status) {
      case 'E':
        return Colors.purpleAccent;
        
      case 'H':
        return Colors.deepPurple;
        
    }
  }
}
