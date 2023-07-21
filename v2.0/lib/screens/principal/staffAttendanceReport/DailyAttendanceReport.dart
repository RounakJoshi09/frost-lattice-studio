// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:flutter_cupertino_date_picker_fork/flutter_cupertino_date_picker_fork.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/AllColors.dart';
import 'package:infixedu/utils/model/DailyAttendanceReportModel.dart';
import 'package:infixedu/utils/widget/DailyStaffAttendanceReportRow.dart';

class DailyAttendanceReport extends StatefulWidget {
  @override
  _DailyAttendanceReportState createState() => _DailyAttendanceReportState();
}

class _DailyAttendanceReportState extends State<DailyAttendanceReport> {
  String? _id;

  String? day, year, month;
  String? messageToaster;
  late String maxDateTime;
  String minDateTime = '2019-01-01';
  String? _format;
  DateTimePickerLocale _locale = DateTimePickerLocale.en_us;
  String? _token;
  String? _schoolId;
  bool showLoader = true;
  bool _onlyAbsent = false;
  Future<DailyAttendanceReportModelList>? dailyAttendanceReportList;
  DateTime date = DateTime.now();
  String? _selectedDate;
  TextEditingController searchController = new TextEditingController(text: '');
  String _searchString = '';
  List<String> staffType = ['Teaching', 'Non-Teaching'];
  String? _selectedStaffType = 'Teaching';
  @override
  void initState() {
    super.initState();
    _selectedDate =
        '${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}';

    maxDateTime = DateTime.now().toLocal().toString();

    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
      });
      Utils.getStringValue('id').then((value) {
        _id = value;
        Utils.getStringValue('schoolId').then((value) {
          setState(() {
            _schoolId = value;
            _selectedDate =
                '${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}';
            dailyAttendanceReportList =
                getDailyAttendanceReport(_schoolId, _selectedDate);

            year = '${date.year}';
            month = getAbsoluteDate(date.month);
            day = getAbsoluteDate(date.day);
          });
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor:
          AllColors.mainColor, //or set color with: Color(0xFF0000FF)
    ));

    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: 'Daily Attendance',
        ),
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.all(5.0),
          child: InkWell(
            onTap: () {
              DatePicker.showDatePicker(
                context,
                pickerTheme: DateTimePickerTheme(
                  confirm: Text('Done', style: TextStyle(color: Colors.red)),
                  cancel: Text('cancel', style: TextStyle(color: Colors.cyan)),
                ),
                minDateTime: DateTime.parse(minDateTime),
                maxDateTime: DateTime.parse(maxDateTime),
                initialDateTime: date,
                dateFormat: _format,
                locale: _locale,
                onClose: () => print("----- onClose -----"),
                onCancel: () => print('onCancel'),
                onChange: (dateTime, List<int> index) {
                  // setState(() {
                  //   date = dateTime;
                  //   print(
                  //       ' --onChange-- ${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}');
                  //   _selectedDate =
                  //       '${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}';
                  // });
                },
                onConfirm: (dateTime, List<int> index) {
                  setState(() {
                    date = dateTime;
                    year = '${date.year}';
                    month = getAbsoluteDate(date.month);
                    day = getAbsoluteDate(date.day);
                    print(
                        ' --onConfirm-- ${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}');
                    _selectedDate =
                        '${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}';
                    showLoader = true;
                    dailyAttendanceReportList =
                        getDailyAttendanceReport(_schoolId, _selectedDate);
                  });
                },
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.0),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8.0, top: 8.0),
                          child: Text(
                            _selectedDate == null
                                ? "$day-$month-$year"
                                : "$day-$month-$year",
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium!
                                .copyWith(
                                    fontSize: ScreenUtil().setSp(16),
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.calendar_today,
                        color: Theme.of(context).textTheme.titleMedium!.color,
                        size: 20.0,
                      ),
                    ],
                  ),
                ),
                getStaffTypeDropDown(staffType),
                Container(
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
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(5.0),
                                )),
                          ),
                        ),
                      ),
                      // Padding(
                      //     padding: EdgeInsets.all(8.0),
                      //     child: InkWell(
                      //       onTap: () {
                      //         setState(() {
                      //           _onlyAbsent = !_onlyAbsent;
                      //         });
                      //       },
                      //       child: Container(
                      //         width: 80,
                      //         height: 30,
                      //         decoration: BoxDecoration(
                      //             borderRadius: BorderRadius.circular(8.0),
                      //             border: Border.all(
                      //                 color: AllColors.mainColor, width: 2.0),
                      //             color: _onlyAbsent
                      //                 ? AllColors.mainColor
                      //                 : Colors.white),
                      //         child: Center(
                      //             child: Text('Absent',
                      //                 style: Theme.of(context)
                      //                     .textTheme
                      //                     .headline4
                      //                     .copyWith(
                      //                         fontSize: 18.sp,
                      //                         color: _onlyAbsent
                      //                             ? Colors.white
                      //                             : Colors.black))),
                      //       ),
                      //     )),
                    ],
                  ),
                ),
                _schoolId != null
                    ? Expanded(
                        child: Padding(
                            padding: EdgeInsets.only(top: 8.0),
                            child:
                                FutureBuilder<DailyAttendanceReportModelList>(
                              future: dailyAttendanceReportList,
                              builder: ((context, snapshot) {
                                if (snapshot.hasData && showLoader == false) {
                                  return ListView.builder(
                                    itemCount: snapshot
                                        .data!.dailyAttendanceReportList.length,
                                    itemBuilder: (context, index) {
                                      if (_selectedStaffType == 'Teaching') {
                                        return snapshot
                                                        .data!
                                                        .dailyAttendanceReportList[
                                                            index]
                                                        .roleId ==
                                                    '4' ||
                                                snapshot
                                                        .data!
                                                        .dailyAttendanceReportList[
                                                            index]
                                                        .roleId ==
                                                    '9'
                                            ? snapshot
                                                    .data!
                                                    .dailyAttendanceReportList[
                                                        index]
                                                    .fullName!
                                                    .toLowerCase()
                                                    .contains(_searchString
                                                        .toLowerCase())
                                                ? DailyStaffAttendanceReportRow(
                                                    snapshot.data!.dailyAttendanceReportList[index],
                                                    _token,
                                                    _schoolId)
                                                : Container()
                                            : Container();
                                      } else {
                                        return snapshot
                                                        .data!
                                                        .dailyAttendanceReportList[
                                                            index]
                                                        .roleId !=
                                                    '4' &&
                                                snapshot
                                                        .data!
                                                        .dailyAttendanceReportList[
                                                            index]
                                                        .roleId !=
                                                    '9'
                                            ? snapshot
                                                    .data!
                                                    .dailyAttendanceReportList[
                                                        index]
                                                    .fullName!
                                                    .toLowerCase()
                                                    .contains(_searchString
                                                        .toLowerCase())
                                                ? DailyStaffAttendanceReportRow(
                                                    snapshot.data!
                                                            .dailyAttendanceReportList[
                                                        index],
                                                    _token,
                                                    _schoolId)
                                                : Container()
                                            : Container();
                                      }
                                    },
                                  );
                                } else {
                                  // print('Here Loading');
                                  // print(snapshot.data?.dailyAttendanceReportList.length);
                                  // print(showLoader);
                                  return Center(
                                      child: CupertinoActivityIndicator());
                                }
                              }),
                            )),
                      )
                    : Expanded(
                        child: Center(child: CupertinoActivityIndicator()))
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget getStaffTypeDropDown(List<String> staffType) {
    return Builder(builder: (context) {
      return Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.symmetric(horizontal: 10.0),
        child: DropdownButton(
          elevation: 0,
          isExpanded: true,
          items: staffType.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  item,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            );
          }).toList(),
          style: Theme.of(context)
              .textTheme
              .headlineMedium!
              .copyWith(fontSize: ScreenUtil().setSp(15)),
          onChanged: (dynamic value) {
            setState(() {
              _selectedStaffType = value;
            });
          },
          value: _selectedStaffType,
        ),
      );
    });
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
