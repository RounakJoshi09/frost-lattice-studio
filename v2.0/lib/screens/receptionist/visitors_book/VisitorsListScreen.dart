// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cupertino_date_picker_fork/flutter_cupertino_date_picker_fork.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/Visitor.dart';
import 'package:infixedu/utils/widget/VisitorListRow.dart';
import 'package:intl/intl.dart';

// ignore: must_be_immutable
class VisitorsList extends StatefulWidget {
  @override
  _VisitorsListState createState() => _VisitorsListState();
}

class _VisitorsListState extends State<VisitorsList> {
  Future<VisitorList>? visitors;

  String? _token;
  String? _schoolId;
  String maxDateTime = '2031-11-25';
  String initDateTime = '2019-05-17';
  String minDateTime = '1999-01-01';

  String _format = 'dd-MM-yyyy';
  DateTime? _dateTime;
  late DateTime date;
  DateTimePickerLocale _locale = DateTimePickerLocale.en_us;
  String? _selectedStartDate;
  String? _selectedEndDate;
  bool? showLoader;
  @override
  void initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;

      Utils.getStringValue('schoolId').then((value) {
        setState(() {
          _schoolId = value;

          date = DateTime.now();
          DateTime startDate = DateTime(date.year, date.month - 4, date.day);
          
          _selectedStartDate =
              '${startDate.year}-${getAbsoluteDate(startDate.month)}-${getAbsoluteDate(startDate.day)}';
          _selectedEndDate =
              '${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}';
          
          initDateTime = _selectedEndDate!;
          _dateTime = DateTime.parse(initDateTime);
          visitors =
              fetchVisitorList(_schoolId, _selectedStartDate, _selectedEndDate);
        });
      });
    });

    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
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
        appBar: CustomAppBarWidget(title: 'Visitor List'),
        backgroundColor: Colors.white,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0),
              child: Text(
                "FROM",
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall!
                    .copyWith(fontSize: 18),
              ),
            ),
            InkWell(
              onTap: () {
                DatePicker.showDatePicker(
                  context,
                  pickerTheme: DateTimePickerTheme(
                    confirm: Text('Done', style: TextStyle(color: Colors.red)),
                    cancel:
                        Text('Cancel', style: TextStyle(color: Colors.cyan)),
                  ),
                  minDateTime: DateTime.parse(minDateTime),
                  maxDateTime: DateTime.parse(maxDateTime),
                  initialDateTime: _dateTime,
                  dateFormat: _format,
                  locale: _locale,
                  onClose: () => print("----- onClose -----"),
                  onCancel: () => print('onCancel'),
                  onChange: (dateTime, List<int> index) {
                    setState(() {
                      _dateTime = dateTime;
                    });
                  },
                  onConfirm: (dateTime, List<int> index) {
                    setState(() {
                      setState(() {
                        _dateTime = dateTime;
                        print(
                            '${_dateTime!.year}-0${_dateTime!.month}-${_dateTime!.day}');
                        _selectedStartDate =
                            '${_dateTime!.year}-${getAbsoluteDate(_dateTime!.month)}-${getAbsoluteDate(_dateTime!.day)}';

                        visitors = fetchVisitorList(
                            _schoolId, _selectedStartDate, _selectedEndDate);
                      });
                    });
                  },
                );
              },
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0),
                padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300, width: 1.5),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        _selectedStartDate == null
                            ? 'FROM'
                            : DateFormat('dd-MM-yyyy')
                                .format(DateTime.parse(_selectedStartDate!))
                                .toString(),
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium!
                            .copyWith(fontSize: ScreenUtil().setSp(18)),
                      ),
                    ),
                    Icon(
                      Icons.calendar_today,
                      color: Colors.black54,
                      size: ScreenUtil().setSp(16),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0),
              child: Text(
                "TO",
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall!
                    .copyWith(fontSize: 18),
              ),
            ),
            InkWell(
              onTap: () {
                DatePicker.showDatePicker(
                  context,
                  pickerTheme: DateTimePickerTheme(
                    confirm: Text('Done', style: TextStyle(color: Colors.red)),
                    cancel:
                        Text('Cancel', style: TextStyle(color: Colors.cyan)),
                  ),
                  minDateTime: DateTime.parse(minDateTime),
                  maxDateTime: DateTime.parse(maxDateTime),
                  initialDateTime: _dateTime,
                  dateFormat: _format,
                  locale: _locale,
                  onClose: () => print("----- onClose -----"),
                  onCancel: () => print('onCancel'),
                  onChange: (dateTime, List<int> index) {
                    setState(() {
                      _dateTime = dateTime;
                    });
                  },
                  onConfirm: (dateTime, List<int> index) {
                    setState(() {
                      setState(() {
                        _dateTime = dateTime;
                        print(
                            '${_dateTime!.year}-0${_dateTime!.month}-${_dateTime!.day}');
                        _selectedEndDate =
                            '${_dateTime!.year}-${getAbsoluteDate(_dateTime!.month)}-${getAbsoluteDate(_dateTime!.day)}';

                        visitors = fetchVisitorList(
                            _schoolId, _selectedStartDate, _selectedEndDate);
                      });
                    });
                  },
                );
              },
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0),
                padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300, width: 1.5),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        _selectedEndDate == null
                            ? 'TO'
                            : DateFormat('dd-MM-yyyy')
                                .format(DateTime.parse(_selectedEndDate!))
                                .toString(),
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium!
                            .copyWith(fontSize: ScreenUtil().setSp(18)),
                      ),
                    ),
                    Icon(
                      Icons.calendar_today,
                      color: Colors.black54,
                      size: ScreenUtil().setSp(16),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<VisitorList>(
                future: visitors,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    if (snapshot.data!.visitorList.length > 0) {
                      return ListView.builder(
                        itemCount: snapshot.data!.visitorList.length,
                        itemBuilder: (context, index) {
                          return VisitorListRow(
                              snapshot.data!.visitorList[index]);
                        },
                      );
                    } else {
                      return Utils.noDataWidget();
                    }
                  } else {
                    return Center(child: CupertinoActivityIndicator());
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String getAbsoluteDate(int date) {
    return date < 10 ? '0$date' : '$date';
  }

  Future<VisitorList> fetchVisitorList(
      dynamic schoolId, String? startDate, String? endDate) async {
    print(InfixApi.getVisitorList(_schoolId, startDate, endDate));
    final response = await http.get(
        Uri.parse(InfixApi.getVisitorList(_schoolId, startDate, endDate)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return VisitorList.fromJson(jsonData['data']);
    } else {
      throw Exception('failed to load');
    }
  }
}
