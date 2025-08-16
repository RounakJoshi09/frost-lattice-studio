// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/download_dialog.dart';
import 'package:infixedu/utils/model/LeaveAdmin.dart';
import 'package:infixedu/utils/model/StudentLeave.dart';
import 'package:infixedu/utils/permission_check.dart';
import 'package:infixedu/utils/widget/Line.dart';

// ignore: must_be_immutable
class LeaveListStudent extends StatefulWidget {
  String? id;
  String? schoolId;
  LeaveListStudent({this.id, this.schoolId});

  @override
  _LeaveListStudentState createState() => _LeaveListStudentState(schoolId);
}

class _LeaveListStudentState extends State<LeaveListStudent> {
  var id;

  String? _token;
  String? _schoolId;
  Future? myLeaves;
  Future? pendingLeaves;
  Future? approvedLeaves;
  Future? rejectedLeaves;

  var progress = "Download";

  var received;
  _LeaveListStudentState(_schoolId);
  // final _globalKey = GlobalKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    Utils.getStringValue('schoolId').then((value) {
      setState(() {
        _schoolId = value;
      });
      Utils.getStringValue('token').then((value) {
        setState(() {
          _token = value;
        });
        Utils.getStringValue('id').then((value) {
          setState(() {
            myLeaves = getMyLeaves(
                widget.id != null ? int.parse(widget.id!) : int.parse(value!),
                _schoolId);
            pendingLeaves = getPendingLeaves(
                widget.id != null ? int.parse(widget.id!) : int.parse(value!),
                _schoolId);
            approvedLeaves = getApprovedLeaves(
                widget.id != null ? int.parse(widget.id!) : int.parse(value!),
                _schoolId);
            rejectedLeaves = getRejectedLeaves(
                widget.id != null ? int.parse(widget.id!) : int.parse(value!),
                _schoolId);
          });
        });
      });
    });

    //  print("didChangeDependencies $_schoolId");
  }

  static const List<Tab> tabs = <Tab>[
    Tab(
      text: 'Pending',
    ),
    Tab(
      text: 'Approved',
    ),
    Tab(
      text: 'Rejected',
    ),
  ];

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
          appBar: CustomAppBarWidget(title: 'Leave List'),
          backgroundColor: Colors.white,
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  child: Text(
                    'My Leaves',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Container(
                  child: FutureBuilder<StudentMyLeavesList>(
                    future:
                        myLeaves?.then((value) => value as StudentMyLeavesList),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Container(
                          child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: snapshot.data!.studentMyLeave.length,
                              physics: NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 10.0),
                                  child: Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          snapshot.data!.studentMyLeave[index]
                                              .type!,
                                          maxLines: 1,
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineMedium,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          snapshot.data!.studentMyLeave[index]
                                                  .days
                                                  .toString() +
                                              ' Days',
                                          maxLines: 1,
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                        );
                      } else {
                        return Center(child: CupertinoActivityIndicator());
                      }
                    },
                  ),
                ),
                SizedBox(
                  height: 5,
                ),
                Container(
                  height: 15.0,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xfff3e5f5).withOpacity(0.5),
                          Colors.white
                        ]),
                  ),
                ),
                SizedBox(
                  height: 5,
                ),
                Container(
                  child: Text(
                    'Leave List',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                SizedBox(
                  height: 5,
                ),
                Expanded(
                  child: PreferredSize(
                    preferredSize: Size.fromHeight(0),
                    child: DefaultTabController(
                      length: tabs.length,
                      initialIndex: 0,
                      child: Builder(
                        builder: (context) {
                          final TabController tabController =
                              DefaultTabController.of(context);
                          tabController.addListener(() {
                            if (tabController.indexIsChanging) {
                              print(tabController.index);
                            }
                          });
                          return Scaffold(
                            backgroundColor: Colors.white,
                            bottomNavigationBar: TabBar(
                              labelColor: Colors.black,
                              labelPadding: EdgeInsets.zero,
                              indicatorColor: Colors.purple,
                              tabs: tabs,
                              indicatorPadding: EdgeInsets.zero,
                              labelStyle:
                                  Theme.of(context).textTheme.headlineMedium,
                            ),
                            body: Padding(
                              padding: const EdgeInsets.only(top: 14.0),
                              child: TabBarView(
                                children: [
                                  getLeaves(pendingLeaves),
                                  getLeaves(approvedLeaves),
                                  getLeaves(rejectedLeaves),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )),
    );
  }

  Widget getLeaves(Future? future) {
    return Container(
      height: MediaQuery.of(context).size.height,
      child: FutureBuilder<LeaveAdminList>(
        future: future?.then((value) => value as LeaveAdminList),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            if (snapshot.data!.leaves.length > 0) {
              var data = snapshot.data!.leaves;
              return ListView.builder(
                  shrinkWrap: true,
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    return InkWell(
                      onTap: () {
                        showAlertDialog(context, data[index]);
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  data[index].type == ''
                                      ? 'N/A'
                                      : data[index].type!,
                                  maxLines: 1,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              Container(
                                width: 80.0,
                                child: Text(
                                  'View',
                                  textAlign: TextAlign.end,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium!
                                      .copyWith(
                                          color: Colors.deepPurpleAccent,
                                          decoration: TextDecoration.underline,
                                          fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 5,
                          ),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Apply Date',
                                      maxLines: 1,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium!
                                          .copyWith(
                                              fontWeight: FontWeight.w500),
                                    ),
                                    SizedBox(
                                      height: 10.0,
                                    ),
                                    Text(
                                      data[index].applyDate == null
                                          ? 'N/A'
                                          : data[index].applyDate!,
                                      maxLines: 1,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium,
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'From',
                                      maxLines: 1,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium!
                                          .copyWith(
                                              fontWeight: FontWeight.w500),
                                    ),
                                    SizedBox(
                                      height: 10.0,
                                    ),
                                    Text(
                                      data[index].leaveFrom == null
                                          ? 'N/A'
                                          : data[index].leaveFrom!,
                                      maxLines: 1,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium,
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'To',
                                      maxLines: 1,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium!
                                          .copyWith(
                                              fontWeight: FontWeight.w500),
                                    ),
                                    SizedBox(
                                      height: 10.0,
                                    ),
                                    Text(
                                      data[index].leaveTo == null
                                          ? 'N/A'
                                          : data[index].leaveTo!,
                                      maxLines: 1,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium,
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Status',
                                      maxLines: 1,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium!
                                          .copyWith(
                                              fontWeight: FontWeight.w500),
                                    ),
                                    SizedBox(
                                      height: 10.0,
                                    ),
                                    getStatus(context, data[index].status),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Container(
                            height: 0.5,
                            margin: EdgeInsets.only(top: 10.0, bottom: 10.0),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                  begin: Alignment.centerRight,
                                  end: Alignment.centerLeft,
                                  colors: [Colors.purple, Colors.deepPurple]),
                            ),
                          ),
                        ],
                      ),
                    );
                  });
            } else {
              return Utils.noDataWidget();
            }
          } else {
            return Center(child: CupertinoActivityIndicator());
          }
        },
      ),
    );
  }

  Widget getStatus(BuildContext context, String? status) {
    if (status == 'P') {
      return Container(
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(color: Colors.yellow.shade600),
        child: Padding(
          padding: const EdgeInsets.only(left: 5.0, right: 5.0),
          child: Text(
            'Pending',
            textAlign: TextAlign.center,
            maxLines: 1,
            style: Theme.of(context)
                .textTheme
                .headlineMedium!
                .copyWith(color: Colors.white, fontWeight: FontWeight.w500),
          ),
        ),
      );
    } else if (status == 'A') {
      return Container(
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(color: Colors.green.shade400),
        child: Padding(
          padding: const EdgeInsets.only(left: 5.0, right: 5.0),
          child: Text(
            'Approved',
            textAlign: TextAlign.center,
            maxLines: 1,
            style: Theme.of(context)
                .textTheme
                .headlineMedium!
                .copyWith(color: Colors.white, fontWeight: FontWeight.w500),
          ),
        ),
      );
    } else if (status == 'R' || status == 'C') {
      return Container(
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(color: Colors.red),
        child: Padding(
          padding: const EdgeInsets.only(left: 5.0, right: 5.0),
          child: Text(
            'Rejected',
            textAlign: TextAlign.center,
            maxLines: 1,
            style: Theme.of(context)
                .textTheme
                .headlineMedium!
                .copyWith(color: Colors.white, fontWeight: FontWeight.w500),
          ),
        ),
      );
    } else {
      return Container();
    }
  }

  showAlertDialog(BuildContext context, LeaveAdmin data) {
    showDialog<void>(
      barrierDismissible: true,
      context: context,
      builder: (BuildContext context) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(0),
              child: Container(
                height: MediaQuery.of(context).size.height / 2.5,
                width: MediaQuery.of(context).size.width,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.only(left: 20.0, top: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Reason: ' + data.reason!,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 20.0),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Leave To',
                                    maxLines: 1,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium!
                                        .copyWith(fontWeight: FontWeight.w500),
                                  ),
                                  SizedBox(
                                    height: 10.0,
                                  ),
                                  Text(
                                    data.leaveTo!,
                                    maxLines: 1,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium,
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Apply Date',
                                    maxLines: 1,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium!
                                        .copyWith(fontWeight: FontWeight.w500),
                                  ),
                                  SizedBox(
                                    height: 10.0,
                                  ),
                                  Text(
                                    data.applyDate!,
                                    maxLines: 1,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 10.0),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Leave Type',
                                    maxLines: 1,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium!
                                        .copyWith(fontWeight: FontWeight.w500),
                                  ),
                                  SizedBox(
                                    height: 10.0,
                                  ),
                                  Text(
                                    data.type!,
                                    maxLines: 1,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium,
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Leave From',
                                    maxLines: 1,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium!
                                        .copyWith(fontWeight: FontWeight.w500),
                                  ),
                                  SizedBox(
                                    height: 10.0,
                                  ),
                                  Text(
                                    data.leaveFrom!,
                                    maxLines: 1,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      BottomLine(),
                      data.file == ''
                          ? Container()
                          : GestureDetector(
                              onTap: () {
                                PermissionCheck().checkPermissions(context);
                                showDialog<void>(
                                  barrierDismissible: true,
                                  context: context,
                                  builder: (BuildContext context) {
                                    return DownloadDialog(
                                      file: data.file,
                                      title: data.reason,
                                    );
                                  },
                                );
                              },
                              child: Row(
                                children: [
                                  Text(
                                    'Attached File: ',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium!
                                        .copyWith(fontSize: 16),
                                  ),
                                  SizedBox(
                                    width: 5,
                                  ),
                                  Text(
                                    'Download',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium!
                                        .copyWith(
                                            decoration:
                                                TextDecoration.underline,
                                            fontSize: 16),
                                  ),
                                ],
                              ),
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<StudentMyLeavesList> getMyLeaves(var id, var schoolId) async {
    print(InfixApi.studentApplyLeave(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.studentApplyLeave(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return StudentMyLeavesList.fromJson(jsonData['data']['my_leaves']);
    } else {
      throw Exception('Failed to load');
    }
  }

  Future<LeaveAdminList> getApprovedLeaves(var id, var schoolId) async {
    print(InfixApi.approvedLeaves(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.approvedLeaves(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      print(jsonData['data']['aprrove_request']);
      return LeaveAdminList.fromJson(jsonData['data']['aprrove_request']);
    } else {
      throw Exception('Failed to load');
    }
  }

  Future<LeaveAdminList> getPendingLeaves(var id, var schoolId) async {
    print(InfixApi.pendingLeaves(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.pendingLeaves(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData['data']['pending_leaves']);
      return LeaveAdminList.fromJson(jsonData['data']['pending_leaves']);
    } else {
      throw Exception('Failed to load');
    }
  }

  Future<LeaveAdminList> getRejectedLeaves(var id, var schoolId) async {
    print(InfixApi.rejectedLeaves(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.rejectedLeaves(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData['data']['rejected_request']);
      return LeaveAdminList.fromJson(jsonData['data']['rejected_request']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
