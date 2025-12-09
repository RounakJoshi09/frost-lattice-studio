import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:flutter_cupertino_date_picker_fork/flutter_cupertino_date_picker_fork.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:infixedu/screens/principal/studentAttendanceReport/ListofStudentAttendance.dart';

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/AttendanceClassModel.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

class StudentAttendanceReport extends StatefulWidget {
  @override
  _StudentAttendanceReport createState() => _StudentAttendanceReport();
}

class _StudentAttendanceReport extends State<StudentAttendanceReport> {
  String? className;
  String? classId;
  Future<AtClassList>? allclasses;
  DateTime? date;
  String? day, year, month;
  String? _selectedDate;
  String? _selectedOption;
  String? allClasses;
  late String ErrorMessage;
  late String maxDateTime;
  String minDateTime = '2019-01-01';
  String? _format;
  DateTimePickerLocale _locale = DateTimePickerLocale.en_us;
  String? _token;
  String? _schoolId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    date = DateTime.now();
    maxDateTime = DateTime.now().toLocal().toString();

    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
      });
      Utils.getStringValue('id').then((value) {
        Utils.getStringValue('schoolId').then((value) {
          setState(() {
            _schoolId = value;
            year = '${date!.year}';
            month = getAbsoluteDate(date!.month);
            day = getAbsoluteDate(date!.day);
            _selectedDate =
                '${date!.year}-${getAbsoluteDate(date!.month)}-${getAbsoluteDate(date!.day)}';
            allclasses = getClass(int.parse(_schoolId!), className);
            allclasses!.then((value) {
              final uniqueClass = Set();
              value.classat
                  .retainWhere((element) => uniqueClass.add(element.Id));
              className = value.classat[0].className.toString();
              classId = value.classat[0].Id.toString();
            });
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
          title: 'Check Attendance',
        ),
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: FutureBuilder<AtClassList>(
              future: allclasses,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return ListView(
                    children: <Widget>[
                      getClassDropdown(
                          snapshot.data!.classat, int.parse(_schoolId!)),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: InkWell(
                        onTap: () {
                          DatePicker.showDatePicker(
                            context,
                            pickerTheme: DateTimePickerTheme(
                              confirm: Text('Done',
                                  style: TextStyle(color: Colors.red)),
                              cancel: Text('cancel',
                                  style: TextStyle(color: Colors.cyan)),
                            ),
                            minDateTime: DateTime.parse(minDateTime),
                            maxDateTime: DateTime.parse(maxDateTime),
                            initialDateTime: date,
                            dateFormat: _format,
                            locale: _locale,
                            onClose: () => print("----- onClose -----"),
                            onCancel: () => print('onCancel'),
                            onChange: (dateTime, List<int> index) {
                              setState(() {
                                date = dateTime;
                                print(
                                    ' --onChange-- ${date!.year}-${getAbsoluteDate(date!.month)}-${getAbsoluteDate(date!.day)}');
                                _selectedDate =
                                    '${date!.year}-${getAbsoluteDate(date!.month)}-${getAbsoluteDate(date!.day)}';
                              });
                            },
                            onConfirm: (dateTime, List<int> index) {
                              setState(() {
                                date = dateTime;
                                print(
                                    ' --onConfirm-- ${date!.year}-${getAbsoluteDate(date!.month)}-${getAbsoluteDate(date!.day)}');
                                _selectedDate =
                                    '${date!.year}-${getAbsoluteDate(date!.month)}-${getAbsoluteDate(date!.day)}';
                              });
                            },
                          );
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Date',
                            labelStyle: Theme.of(context).textTheme.headlineMedium,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(color: Colors.grey, width: 1.0),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(color: Color.fromARGB(255, 255, 190, 0), width: 1.5),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(color: Colors.grey, width: 1.0),
                            ),
                            contentPadding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 15.0),
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  _selectedDate == null
                                      ? "Select Date"
                                      : _selectedDate!,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium!
                                      .copyWith(
                                          fontSize: ScreenUtil().setSp(12)),
                                ),
                              ),
                              Icon(
                                Icons.calendar_today,
                                color:
                                    Theme.of(context).textTheme.titleMedium!.color,
                                size: 20.0,
                              ),
                            ],
                          ),
                        ),
                      ),
                      ),
                    ],
                  );
                } else {
                  return Center(child: CupertinoActivityIndicator());
                }
              },
            ),
          ),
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
          onTap: () {
            if (_selectedOption != null) {
              var passedDate =
                  _selectedDate == null ? "$year-$month-$day" : _selectedDate;
              Navigator.push(
                  context,
                  ScaleRoute(
                      page: StudentAttendanceList(
                    date: passedDate,
                    token: _token,
                    classCode: classId,
                    All_Classes: allClasses,
                    schoolId: _schoolId,
                  )));

            } else {
              Utils.showToast('Please Select Class');
            }
            Text(ErrorMessage,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium!
                    .copyWith(fontSize: ScreenUtil().setSp(16)));
          },
        ),
      ),
    );
  }

  Widget getClassDropdown(List<AllClassAttendance> classes, int _schoolId) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Class',
          labelStyle: Theme.of(context).textTheme.headlineMedium,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5.0),
            borderSide: BorderSide(color: Colors.grey, width: 1.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5.0),
            borderSide: BorderSide(color: Color.fromARGB(255, 255, 190, 0), width: 1.5),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5.0),
            borderSide: BorderSide(color: Colors.grey, width: 1.0),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton(
            hint: Text(
              _selectedOption ?? "Select Class",
              style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    fontSize: ScreenUtil().setSp(15),
                  ),
            ),
            value: _selectedOption,
            onChanged: (dynamic newvalue) {
              setState(() {
                _selectedOption = newvalue;
                if(newvalue == 'All Classes')
                {
                  classId = null;
                }
                else
                {
                classId = getClassCode(classes, newvalue);
                }
              });
            },
            isDense: true,
            isExpanded: true,
            items: [
              DropdownMenuItem(
                child: Text("All Classes"),
                value: "All Classes",
              ),
              ...classes.map((item) {
                return DropdownMenuItem<String>(
                  value: item.className,
                  child: Text(item.className!,
                      style: Theme.of(context).textTheme.headlineMedium),
                );
              })
            ],
            style: Theme.of(context)
                .textTheme
                .headlineMedium!
                .copyWith(fontSize: ScreenUtil().setSp(15)),
          ),
        ),
      ),
    );
  }

  String getAbsoluteDate(int date) {
    return date < 10 ? '0$date' : '$date';
  }

  String? getClassCode<T extends Iterable<AllClassAttendance>>(T t, String? title) {
    String? code;
    for (var cls in t ) {
      if (cls.className == title) {
        code = cls.Id.toString();
        break;
      }
    }
    return code;
  }

  Future<AtClassList> getClass(int schoolId, String? className) async {
    print(InfixApi.getClasses(schoolId, className));
    final response = await http.get(
        Uri.parse(InfixApi.getClasses(schoolId, className)),
        headers: Utils.setHeader(_token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return AtClassList.fromJson(jsonData['data']['classes']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
