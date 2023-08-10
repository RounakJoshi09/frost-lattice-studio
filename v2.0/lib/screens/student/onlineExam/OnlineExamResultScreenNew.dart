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
import 'package:infixedu/utils/model/ActiveOnlineExam.dart';
import 'package:infixedu/utils/model/ONlineExamResult.dart';
import 'package:infixedu/utils/model/OnlineExamResultModel.dart';
import 'package:infixedu/utils/widget/ActiveOnlineExam.dart';
import 'package:infixedu/utils/widget/OnlineExamResultRow.dart';
import 'package:infixedu/utils/widget/OnlineExamResultRowNew.dart';

// ignore: must_be_immutable
class OnlineExamResultScreenNew extends StatefulWidget {
  var id;
  var schoolId;
  OnlineExamResultScreenNew({this.id, this.schoolId});

  @override
  _OnlineExamResultScreenNewState createState() =>
      _OnlineExamResultScreenNewState(id: id, schoolId: schoolId);
}

class _OnlineExamResultScreenNewState extends State<OnlineExamResultScreenNew> {
  Future<OnlineExamResultNewList>? examResultList;
  var id;
  String? schoolId;
  String? _token;

  _OnlineExamResultScreenNewState({this.id, this.schoolId});

  @override
  void initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;
      Utils.getStringValue('id').then((value) {
        setState(() {
          id = id != null ? id : value;
          
          Utils.getStringValue('schoolId').then((schoolId){
          setState(() {
            examResultList = getAllResults(id, schoolId);
          });
          });
        });
      });
    });
    super.initState();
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
        appBar: CustomAppBarWidget(title: 'Result'),
        backgroundColor: Colors.white,
        body: FutureBuilder<OnlineExamResultNewList>(
          future: examResultList,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              if (snapshot.data!.results.length > 0) {
                return ListView.builder(
                  itemCount: snapshot.data!.results.length,
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    return OnlineExamResultRowNew(
                        snapshot.data!.results[index]);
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
    );
  }
  Future<OnlineExamResultNewList> getAllResults(var id, String? schoolId) async {

    try {
    print(InfixApi.getStudentOnlineExamResultList(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getStudentOnlineExamResultList(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return OnlineExamResultNewList.fromJson(jsonData['data']['result_views']);
    } else {
      throw Exception('Failed to load');
    }  
    } catch (e) {
      print(e);
       throw Exception('Failed to load');
    }

    
  }
}
