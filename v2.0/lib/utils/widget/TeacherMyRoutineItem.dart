// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/TeacherMyRoutine.dart';
import 'package:infixedu/utils/widget/ShimmerListWidget.dart';
import '../Utils.dart';
import 'RoutineRowWidget.dart';

// ignore: must_be_immutable
class TeacherRoutineRow extends StatefulWidget {
  String? title;

  TeacherRoutineRow({this.title});

  @override
  _ClassRoutineState createState() => _ClassRoutineState(title);
}

class _ClassRoutineState extends State<TeacherRoutineRow> {
  String? title;
  Future<TeacherMyRoutineList>? routine;

  _ClassRoutineState(this.title);
  String? _token;
  String? _id;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
      });
      Utils.getStringValue('id').then((value) {
        _id = value;
        Utils.getStringValue('schoolId').then((value) {
          setState(() {
            print(title);
            routine = fetchRoutine(int.parse(_id!), value, title);
            routine!.then((value) {
              if (value.schedules.length > 0) {
                value.schedules.removeWhere((element) => element.day != title);
                value.schedules.forEach((element) {
                  print(element.day);
                  print(element.subject);
                  print(element.mClass);
                  print(element.mSection);
                  print(element.room);
                  print(element.startTime);
                  print(element.endTime);
                });
              }
            });
          });
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(title!,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge!
                  .copyWith(fontSize: ScreenUtil().setSp(20))),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 10.0, right: 10.0),
          child: FutureBuilder<TeacherMyRoutineList>(
            future: routine,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                if (snapshot.data!.schedules.length > 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5.0),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text('Time',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall!
                                      .copyWith()),
                            ),
                            Expanded(
                              child: Text(
                                'Class',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall!
                                    .copyWith(),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            Expanded(
                              child: Text('Section',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall!
                                      .copyWith()),
                            ),
                            Expanded(
                              child: Text('Subject',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall!
                                      .copyWith()),
                            ),
                            Expanded(
                              child: Text(
                                'Room',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall!
                                    .copyWith(),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ListView.builder(
                        itemCount: snapshot.data!.schedules.length,
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          return RoutineRowDesign(
                              snapshot.data!.schedules[index].startTime! +
                                  ' - ' +
                                  snapshot.data!.schedules[index].endTime!,
                              snapshot.data!.schedules[index].mClass,
                              snapshot.data!.schedules[index].mSection,
                              snapshot.data!.schedules[index].subject,
                              snapshot.data!.schedules[index].room);
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Container(
                          height: 0.5,
                          decoration: BoxDecoration(
                            color: Color(0xFF415094),
                          ),
                        ),
                      )
                    ],
                  );

                  //Text(AppFunction.getAmPm(snapshot.data.schedules[0].startTime)+' - '+AppFunction.getAmPm(snapshot.data.schedules[0].endTime));
                } else {
                  return Text("");
                }
              } else {
                return ShimmerList(
                  height: 100,
                  itemCount: 7,
                );
              }
            },
          ),
        ),
      ],
    );
  }

  Future<TeacherMyRoutineList> fetchRoutine(
      dynamic id, dynamic schoolId, String? title) async {
    try {
      print(InfixApi.getTeacherMyRoutine(id, schoolId));
      final response = await http.get(
          Uri.parse(InfixApi.getTeacherMyRoutine(id, schoolId)),
          headers: Utils.setHeader(_token.toString()));
      print(response.statusCode);
      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        // If server returns an OK response, parse the JSON.
        print(jsonData);
        return TeacherMyRoutineList.fromJson(
            jsonData['data']['original']['class_routines']);
      } else {
        // If that response was not OK, throw an error.
        return new TeacherMyRoutineList([]);
      }
    } catch (e) {
      return new TeacherMyRoutineList([]);
    }
  }
}
