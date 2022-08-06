import 'package:flutter/material.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/model/AcademicYear.dart';
import 'package:infixedu/utils/server/AcademicYearService.dart';
// Dart imports:
import 'dart:async';
import 'dart:convert';
// import 'dart:developer';
import 'dart:io';
// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:developer';

// Package imports:
import 'package:flutter/src/material/dropdown.dart';
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/Fee.dart';
import 'package:infixedu/utils/widget/ShimmerListWidget.dart';
import '../Utils.dart';
import '../model/AcademicYear.dart';

// Flutter imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:dio/dio.dart';
import 'package:file_utils/file_utils.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permissions_plugin/permissions_plugin.dart';
import 'package:url_launcher/url_launcher.dart';

class DropDownDemo extends StatefulWidget {
  String _schoolId;
  String _token;
  DropDownDemo(_schoolId, _token) {
    this._schoolId = _schoolId;
    this._token = _token;
  }
  _DropDownDemoState createState() =>
      _DropDownDemoState(schoolId: _schoolId, token: _token);
}

class _DropDownDemoState extends State<DropDownDemo> {
  String schoolId;
  String token;

  _DropDownDemoState({this.schoolId, this.token});
  AcademicService academicService;
  static int cnt = 0;
  @override
  void initState() {
    // TODO: implement initState
    academicService = new AcademicService(schoolId: schoolId, token: token);
    super.initState();
  }

  //  Utils.getStringValue('schoolId').then((value) {
  //         print("Inside UTLi");
  //         schoolId = value;
  //         Utils.getStringValue('token').then((value) {
  //           print("Drop down in school ID.");
  //           print(schoolId);
  //           token = value;
  //           // futureAcademicYear = AcademicService(schoolId: schoolId, token: token)
  //           //     .fetchAcademicYear();
  //           academicList = AcademicService(schoolId: schoolId, token: token)
  //               .fetchAcademicYear();
  //         });
  //       }),
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: Utils.getStringValue('token'),
        builder: (context, _token) {
          return FutureBuilder(
              future: Utils.getStringValue('schoolId'),
              builder: (context, school_Id) {
                return FutureBuilder<List<AcademicYearElement>>(
                    future: academicService.fetchAcademicYear(
                        school_Id.data, _token.data, cnt),
                    builder: (context, snapshot) {
                      if (snapshot.data != null) {
                        itemCount:
                        snapshot.data.length;
                      }
                      if (snapshot.hasData) {
                        return DropdownButtonHideUnderline(
                            child: ButtonTheme(
                          alignedDropdown: true,
                          child: DropdownButton(
                              iconSize: 30,
                              icon: (null),
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 16,
                              ),
                              hint: Text('Select Academic Year'),
                              onChanged: (String newValue) {
                                setState(() {
                                  _myState = newValue;
                                  print(_myState);
                                });
                              },
                              items: snapshot.data?.map((item) {
                                print("Count");
                                cnt++;
                                print(item.title.toString());
                                print(item.id.toString());
                                return new DropdownMenuItem(
                                  child: Text(item.title.toString()),
                                  value: item.id.toString(),
                                );
                              }).toList()

                              // items: [
                              //   DropdownMenuItem(
                              //       child: Text("New York"), value: "New York"),
                              //   DropdownMenuItem(
                              //     child: Text("Tokyo"),
                              //     value: "Tokyo",
                              //   )
                              // ],
                              ),
                        ));
                      } else
                        return ShimmerList(
                          itemCount: 1,
                          height: 5,
                        );
                    });
              });
        });
  }

  List acadList;
  String _myState;

  Future<String> _getAcadList(String _schoolId) async {
    // await http.post(stateInfoUrl, headers: {
    //   'Content-Type': 'application/x-www-form-urlencoded'
    // }, body: {
    //   "api_key": '25d55ad283aa400af464c76d713c07ad',
    // }).then((response) {
    //   var data = json.decode(response.body);
    print(InfixApi.getAcademicYear(_schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getAcademicYear(_schoolId)),
        headers: Utils.setHeader(token.toString()));
    var data = json.decode(response.body);
    print(data);
    setState(() {
      acadList = data['state'];
    });
  }
}
