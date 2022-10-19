// Dart imports:
import 'dart:async';
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;
import 'package:infixedu/screens/receptionist/admission_enquiry/AddFollowupScreen.dart';

// Project imports:
import 'package:infixedu/screens/teacher/homework/EvaluateScreen.dart';
import 'package:infixedu/screens/teacher/homework/UploadedFilesView.dart';
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/AdmissionEnquiry.dart';
import 'package:infixedu/utils/model/FollowupList.dart';
import 'package:infixedu/utils/model/HomeworkEvaluation.dart';
import 'package:infixedu/utils/widget/AdmissionQueryDetailRow.dart';
import 'package:infixedu/utils/widget/HomeWorkEvaluationDetailsRow.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';
import 'package:intl/intl.dart';

class FollowupListScreen extends StatefulWidget {
  FollowupListScreen({this.admissionQueryId});

  final dynamic admissionQueryId;
  @override
  _FollowupListScreenState createState() => _FollowupListScreenState();
}

class _FollowupListScreenState extends State<FollowupListScreen> {
  Future<FollowupList> followupList;
  Future<AdmissionEnquiry> admissionEnquery;
  String schoolId;
  String _token;
  var totalMarks;
  bool isExpand = false;
  @override
  void initState() {
    super.initState();

    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
        Utils.getStringValue('schoolId').then((school_id) {
          setState(() {
            schoolId = school_id;
          });
          followupList = fetchFollowupList(schoolId, widget.admissionQueryId);
          admissionEnquery =
              fetchAdmissionQueryDetails(schoolId, widget.admissionQueryId);
        });
      });
    });
  }

  FutureOr onGoBack(dynamic value) {
    setState(() {
      followupList = fetchFollowupList(schoolId, widget.admissionQueryId);
    });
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
        appBar: CustomAppBarWidget(title: 'Admission Enquiry FollowUp'),
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Container(
                width: double.maxFinite,
                child: FutureBuilder<AdmissionEnquiry>(
                  future: admissionEnquery,
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot != null) {
                      return ExpansionPanelList(
                        elevation: 0,
                        expansionCallback: (panelIndex, isExpanded) {
                          setState(() {
                            isExpand = !isExpand;
                          });
                        },
                        children: [
                          ExpansionPanel(
                            canTapOnHeader: true,
                            headerBuilder: (context, isExpanded) {
                              return Column(
                                children: [
                                  Text(
                                    snapshot.data.name,
                                    maxLines: 1,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headline5
                                        .copyWith(
                                            fontWeight: FontWeight.w500,
                                            fontSize: ScreenUtil().setSp(18)),
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              'Query Date',
                                              maxLines: 1,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headline4
                                                  .copyWith(
                                                      fontSize: 17,
                                                      fontWeight:
                                                          FontWeight.w500),
                                            ),
                                            SizedBox(
                                              height: 3.0,
                                            ),
                                            Text(
                                              snapshot.data.date == null
                                                  ? 'N/A'
                                                  : DateFormat('dd-MM-yyyy')
                                                      .format(DateTime.parse(
                                                          snapshot.data.date))
                                                      .toString(),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headline6
                                                  .copyWith(fontSize: 15),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              'Last Followup',
                                              //  maxLines: 1,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headline4
                                                  .copyWith(
                                                      fontSize: 17,
                                                      fontWeight:
                                                          FontWeight.w500),
                                            ),
                                            SizedBox(
                                              height: 3.0,
                                            ),
                                            Text(
                                              snapshot.data.follow_up_date ==
                                                      null
                                                  ? 'N/A'
                                                  : DateFormat('dd-MM-yyyy')
                                                      .format(DateTime.parse(
                                                          snapshot.data
                                                              .follow_up_date))
                                                      .toString(),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headline6
                                                  .copyWith(fontSize: 15),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              'Next Followup',
                                              //  maxLines: 1,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headline4
                                                  .copyWith(
                                                      fontSize: 17,
                                                      fontWeight:
                                                          FontWeight.w500),
                                            ),
                                            SizedBox(
                                              height: 3.0,
                                            ),
                                            Text(
                                              snapshot.data
                                                          .next_follow_up_date ==
                                                      null
                                                  ? 'N/A'
                                                  : DateFormat('dd-MM-yyyy')
                                                      .format(DateTime.parse(
                                                          snapshot.data
                                                              .next_follow_up_date))
                                                      .toString(),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headline6
                                                  .copyWith(fontSize: 15),
                                            ),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ],
                              );
                            },
                            body: AdmissionQueryDetailRow(snapshot.data),
                            isExpanded: isExpand,
                          )
                        ],
                      );
                    } else {
                      return Center(
                        child: CupertinoActivityIndicator(),
                      );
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
              Expanded(
                child: FutureBuilder<FollowupList>(
                  future: followupList,
                  builder: (context, snapshot) {
                    print("Snapshot ${snapshot.data}");
                    if (snapshot.hasData && snapshot != null) {
                      // print(snapshot.data.studentEvaluation.length);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Text(
                                'Follow Up',
                                style: Theme.of(context)
                                    .textTheme
                                    .headline3
                                    .copyWith(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.w500,
                                        fontSize: ScreenUtil().setSp(20),
                                        decoration: TextDecoration.underline),
                              ),
                              Expanded(
                                child: Padding(
                                  padding:
                                      EdgeInsetsDirectional.only(start: 10),
                                  child: InkWell(
                                    radius: 100,
                                    child: Container(
                                      width: 70,
                                      height: 30,
                                      child: Icon(
                                        Icons.add_box_rounded,
                                        size: 30,
                                        color: Colors.red,
                                      ),
                                    ),
                                    onTap: () {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (_) => AddFollowupScreen(
                                                    widget.admissionQueryId,
                                                  ))).then(onGoBack);

                                      ;
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Expanded(
                            child: ListView.builder(
                              itemCount: snapshot.data.followup.length,
                              itemBuilder: (context, index) {
                                return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: <Widget>[
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  'Followed By',
                                                  maxLines: 1,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .headline4
                                                      .copyWith(
                                                          fontSize: 17,
                                                          fontWeight:
                                                              FontWeight.w500),
                                                ),
                                                SizedBox(
                                                  height: 3.0,
                                                ),
                                                Text(
                                                  snapshot.data.followup[index]
                                                              .created_by_name ==
                                                          null
                                                      ? 'N/A'
                                                      : snapshot
                                                          .data
                                                          .followup[index]
                                                          .created_by_name,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .headline6
                                                      .copyWith(fontSize: 15),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  'Date',
                                                  maxLines: 1,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .headline4
                                                      .copyWith(
                                                          fontSize: 17,
                                                          fontWeight:
                                                              FontWeight.w500),
                                                ),
                                                SizedBox(
                                                  height: 3.0,
                                                ),
                                                Text(
                                                  snapshot.data.followup[index]
                                                              .date ==
                                                          null
                                                      ? 'N/A'
                                                      : DateFormat('dd-MM-yyyy')
                                                          .format(
                                                              DateTime.parse(
                                                                  snapshot
                                                                      .data
                                                                      .followup[
                                                                          index]
                                                                      .date))
                                                          .toString(),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .headline6
                                                      .copyWith(fontSize: 15),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              'Response',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headline4
                                                  .copyWith(
                                                      fontSize: 17,
                                                      fontWeight:
                                                          FontWeight.w500),
                                            ),
                                            Text(
                                              snapshot.data.followup[index]
                                                              .response ==
                                                          null ||
                                                      snapshot
                                                              .data
                                                              .followup[index]
                                                              .response ==
                                                          ''
                                                  ? 'N/A'
                                                  : "${snapshot.data.followup[index].response}",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headline6
                                                  .copyWith(fontSize: 15),
                                              softWrap: true,
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 5.0,
                                      ),
                                      Container(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              'Note',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headline4
                                                  .copyWith(
                                                      fontSize: 17,
                                                      fontWeight:
                                                          FontWeight.w500),
                                            ),
                                            Text(
                                              snapshot.data.followup[index]
                                                              .note ==
                                                          null ||
                                                      snapshot
                                                              .data
                                                              .followup[index]
                                                              .note ==
                                                          ''
                                                  ? 'N/A'
                                                  : "${snapshot.data.followup[index].note}",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headline6
                                                  .copyWith(fontSize: 15),
                                              softWrap: true,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        height: 0.5,
                                        margin: EdgeInsets.only(top: 10.0),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                              begin: Alignment.centerRight,
                                              end: Alignment.centerLeft,
                                              colors: [
                                                Colors.purple,
                                                Colors.deepPurple
                                              ]),
                                        ),
                                      ),
                                    ]);
                              },
                            ),
                          ),
                        ],
                      );
                    } else {
                      return Center(
                        child: CupertinoActivityIndicator(),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<FollowupList> fetchFollowupList(
      dynamic schoolId, dynamic admissionQueryId) async {
    print(InfixApi.getFollowup(schoolId, admissionQueryId));
    final response = await http.get(
        Uri.parse(InfixApi.getFollowup(schoolId, admissionQueryId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return FollowupList.fromJson(jsonData['data']);
    } else {
      throw Exception('failed to load');
    }
  }

  Future<AdmissionEnquiry> fetchAdmissionQueryDetails(
      dynamic schoolId, dynamic admissionQueryId) async {
    print(InfixApi.getAdmissionQueryById(schoolId, admissionQueryId));
    final response = await http.get(
        Uri.parse(InfixApi.getAdmissionQueryById(schoolId, admissionQueryId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return AdmissionEnquiry.fromJson(jsonData['data']);
    } else {
      throw Exception('failed to load');
    }
  }
}
