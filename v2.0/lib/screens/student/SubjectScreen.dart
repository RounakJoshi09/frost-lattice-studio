// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/Subject.dart';
import 'package:infixedu/utils/widget/SubjectRowLayout.dart';

// ignore: must_be_immutable
class SubjectScreen extends StatefulWidget {
  String? id;

  SubjectScreen({this.id});

  @override
  _SubjectScreenState createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
  Future<SubjectList>? subjects;

  String? _token;
  String? _schoolId;
  @override
  void initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;
    });
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Utils.getStringValue('schoolId').then((value1) {
      _schoolId = value1;
      Utils.getStringValue('id').then((value) {
        setState(() {
          subjects = getAllSubject(
              widget.id != null ? int.parse(widget.id!) : int.parse(value!),
              _schoolId);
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
        appBar: CustomAppBarWidget(title: 'Subjects'),
        backgroundColor: Colors.white,
        body: Container(
          margin: EdgeInsets.all(15.0),
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(bottom: 5.0),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text('Subject',
                          style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                              fontSize: ScreenUtil().setSp(16),
                              fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      child: Text('Teacher',
                          style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                              fontSize: ScreenUtil().setSp(16),
                              fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      child: Text('Type',
                          style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                              fontSize: ScreenUtil().setSp(16),
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<SubjectList>(
                  future: subjects,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      if (snapshot.data!.subjects.length > 0) {
                        return ListView.builder(
                          shrinkWrap: true,
                          itemCount: snapshot.data!.subjects.length,
                          itemBuilder: (context, index) {
                            return SubjectRowLayout(
                                snapshot.data!.subjects[index]);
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
      ),
    );
  }

  Future<SubjectList> getAllSubject(dynamic id, String? _schoolId) async {
    print(InfixApi.getSubjectsUrl(id, _schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getSubjectsUrl(id, _schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return SubjectList.fromJson(jsonData['data']['student_subjects']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
