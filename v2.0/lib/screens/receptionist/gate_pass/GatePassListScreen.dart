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
import 'package:infixedu/utils/model/AdmissionEnquiry.dart';
import 'package:infixedu/utils/model/GatePass.dart';
import 'package:infixedu/utils/model/UploadedContent.dart';
import 'package:infixedu/utils/model/Visitor.dart';
import 'package:infixedu/utils/widget/AdmissionEnquiryListRow.dart';
import 'package:infixedu/utils/widget/GatePassListRow.dart';
import 'package:infixedu/utils/widget/StudyMaterial_row.dart';
import 'package:infixedu/utils/widget/VisitorListRow.dart';
import 'package:intl/intl.dart';

// ignore: must_be_immutable
class GatePassListScreen extends StatefulWidget {
  @override
  _GatePassListScreenState createState() => _GatePassListScreenState();
}

class _GatePassListScreenState extends State<GatePassListScreen> {
  Future<AdmissionEnquiryList> admissionEnquiry;

  String _token;
  String _schoolId;
  String maxDateTime = '2031-11-25';
  String initDateTime = '2019-05-17';
  String minDateTime = '1999-01-01';

  String _format = 'dd-MM-yyyy';
  DateTime _dateTime;
  DateTime date;
  DateTimePickerLocale _locale = DateTimePickerLocale.en_us;
  String _selectedStartDate;
  String _selectedEndDate;
  Future<GatePassList> gatePassList;
  bool showLoader;
  @override
  void initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;

      Utils.getStringValue('schoolId').then((value) {
        setState(() {
          _schoolId = value;

          date = DateTime.now();
          initDateTime =
              '${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}';

          _dateTime = DateTime.parse(initDateTime);
          gatePassList = fetchGatePassList(_schoolId);
          showLoader = false;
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
      statusBarColor: Colors.indigo, //or set color with: Color(0xFF0000FF)
    ));

    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(title: 'Gate Pass List'),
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
                    .headline5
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
                  maxDateTime: DateTime.parse(initDateTime),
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
                      _dateTime = dateTime;
                      print(
                          '${_dateTime.year}-0${_dateTime.month}-${_dateTime.day}');
                      _selectedStartDate =
                          '${_dateTime.year}-${getAbsoluteDate(_dateTime.month)}-${getAbsoluteDate(_dateTime.day)}';
                    });
                  },
                );
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Text(
                          _selectedStartDate == null
                              ? 'FROM'
                              : DateFormat('dd-MM-yyyy')
                                  .format(DateTime.parse(_selectedStartDate))
                                  .toString(),
                          style: Theme.of(context)
                              .textTheme
                              .headline4
                              .copyWith(fontSize: ScreenUtil().setSp(18)),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.calendar_today,
                      color: Colors.black12,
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
                    .headline5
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
                  maxDateTime: DateTime.parse(initDateTime),
                  initialDateTime: _dateTime,
                  dateFormat: _format,
                  locale: _locale,
                  onClose: () => print("----- onClose -----"),
                  onCancel: () => print('onCancel'),
                  onChange: (dateTime, List<int> index) {
                    setState(() {
                      //  showLoader = true;
                      _dateTime = dateTime;
                    });
                  },
                  onConfirm: (dateTime, List<int> index) {
                    setState(() {
                      _dateTime = dateTime;
                      print(
                          '${_dateTime.year}-0${_dateTime.month}-${_dateTime.day}');
                      _selectedEndDate =
                          '${_dateTime.year}-${getAbsoluteDate(_dateTime.month)}-${getAbsoluteDate(_dateTime.day)}';
                    });
                  },
                );
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Text(
                          _selectedEndDate == null
                              ? 'TO'
                              : DateFormat('dd-MM-yyyy')
                                  .format(DateTime.parse(_selectedEndDate))
                                  .toString(),
                          style: Theme.of(context)
                              .textTheme
                              .headline4
                              .copyWith(fontSize: ScreenUtil().setSp(18)),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.calendar_today,
                      color: Colors.black12,
                      size: ScreenUtil().setSp(16),
                    ),
                  ],
                ),
              ),
            ),
            Center(
              child: InkWell(
                child: Container(
                  width: MediaQuery.of(context).size.width / 3,
                  child: Icon(
                    Icons.search_outlined,
                    color: Colors.black,
                    size: ScreenUtil().setSp(25),
                  ),
                ),
                onTap: () {
                  if (_selectedStartDate == null || _selectedEndDate == null) {
                    Utils.showToast("Select Start Date and End Date");
                  } else if (DateTime.parse(_selectedStartDate)
                      .isAfter(DateTime.parse(_selectedEndDate))) {
                    Utils.showToast("End Date Must Be After Start Date");
                  } else {
                    setState(() {
                      showLoader = true;
                    });
                    setState(() {
                      gatePassList = fetchGatePassListByDate(
                          _schoolId,
                          _selectedStartDate ?? initDateTime,
                          _selectedEndDate ?? initDateTime);
                    });
                  }
                },
              ),
            ),
            Container(
              height: 0.5,
              margin: EdgeInsets.only(top: 10.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                    colors: [Colors.purple, Colors.deepPurple]),
              ),
            ),
            showLoader == false
                ? Expanded(
                    child: FutureBuilder<GatePassList>(
                      future: gatePassList,
                      builder: (context, snapshot) {
                        if (snapshot.hasData && snapshot != null) {
                          if (snapshot.data.gatePass.length > 0) {
                            return ListView.builder(
                              itemCount: snapshot.data.gatePass.length,
                              itemBuilder: (context, index) {
                                return GatePassListRow(
                                    snapshot.data.gatePass[index]);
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
                  )
                : Center(child: CupertinoActivityIndicator()),
          ],
        ),
      ),
    );
  }

  String getAbsoluteDate(int date) {
    return date < 10 ? '0$date' : '$date';
  }

  Future<AdmissionEnquiryList> fetchAdmissionEnquiryListByDate(
      dynamic school_id, String startDate, String endDate) async {
    print(
        InfixApi.getAdmissionEnquiryListByDate(_schoolId, startDate, endDate));
    final response = await http.get(
        Uri.parse(InfixApi.getAdmissionEnquiryListByDate(
            _schoolId, startDate, endDate)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      setState(() {
        showLoader = false;
      });
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return AdmissionEnquiryList.fromJson(jsonData['data']);
    } else {
      throw Exception('failed to load');
    }
  }

  Future<GatePassList> fetchGatePassList(dynamic school_id) async {
    print(InfixApi.getGatePass(_schoolId));
    final response = await http.get(Uri.parse(InfixApi.getGatePass(_schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      setState(() {
        showLoader = false;
      });
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return GatePassList.fromJson(jsonData['data']);
    } else {
      throw Exception('failed to load');
    }
  }

  Future<GatePassList> fetchGatePassListByDate(
      dynamic school_id, String startDate, String endDate) async {
    print(InfixApi.getGatePassListByDate(_schoolId, startDate, endDate));
    final response = await http.get(
        Uri.parse(
            InfixApi.getGatePassListByDate(_schoolId, startDate, endDate)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      setState(() {
        showLoader = false;
      });
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return GatePassList.fromJson(jsonData['data']);
    } else {
      throw Exception('failed to load');
    }
  }
}
