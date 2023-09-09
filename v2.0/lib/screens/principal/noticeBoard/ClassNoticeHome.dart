import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:flutter_cupertino_date_picker_fork/flutter_cupertino_date_picker_fork.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:infixedu/screens/principal/noticeBoard/ClassNoticeScreen.dart';
import 'package:infixedu/screens/principal/studentAttendanceReport/ListofStudentAttendance.dart';

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/AttendanceClassModel.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

class ClassNoticeHome extends StatefulWidget {
  @override
  _ClassNoticeHome createState() => _ClassNoticeHome();
}

class _ClassNoticeHome extends State<ClassNoticeHome> {
  String? className;
  String? classId;
  Future<AtClassList>? allclasses;
  String? _selectedOption;
  String? allClasses;
  String? _token;
  String? _schoolId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
        
      });
      Utils.getStringValue('id').then((value) {
        Utils.getStringValue('schoolId').then((value) {
          setState(() {
            _schoolId = value;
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
          title: 'Class Notice',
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
                      SizedBox(height: 5),
                      Padding(
                        padding: EdgeInsets.all(10.0),
                        child: Container(
                          height: 1,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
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
            Navigator.of(context).push(ScaleRoute(page:ClassNoticeScreen(classId: classId ?? "", className: className ?? "",)));
          },
        ),
      ),
    );
  }

  Widget getClassDropdown(List<AllClassAttendance> classes, int _schoolId) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0),
      child: DropdownButton(
        hint: Text(
          className ?? "Select Class",
          style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                fontSize: ScreenUtil().setSp(15),
              ),
        ),
        value: className,
        onChanged: (dynamic newvalue) {
          setState(() {
            className = newvalue;
            classId = getClassCode(classes, newvalue);
            
          });
        },
        elevation: 0,
        isExpanded: true,
        items: [
          ...classes.map((item) {
            return DropdownMenuItem<String>(
              value: item.className,
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(item.className!,
                    style: Theme.of(context).textTheme.headlineMedium),
              ),
            );
          })
        ],
        style: Theme.of(context)
            .textTheme
            .headlineMedium!
            .copyWith(fontSize: ScreenUtil().setSp(15)),
      ),
    );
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
    print(_token);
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
