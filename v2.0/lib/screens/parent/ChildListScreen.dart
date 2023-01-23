// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/AllColors.dart';
import 'package:infixedu/utils/model/Child.dart';
import 'package:infixedu/utils/widget/ChildRow.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<bool> saveStringValue(String key, String value) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  return prefs.setString(key, value);
}

class ChildListScreen extends StatefulWidget {
  @override
  String id;
  ChildListScreen({this.id});
  _ChildListScreenState createState() => _ChildListScreenState(id);
}

class _ChildListScreenState extends State<ChildListScreen> {
  Future<ChildList> childs;
  String _token;
  String _schoolId;
  String _id;
  _ChildListScreenState(this._id);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Utils.getStringValue('schoolId').then((value) {
      setState(() {
        //  print(value);
        _schoolId = value;
      });
    });
    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;

        Utils.getStringValue('id').then((value) {
          setState(() {
            childs = getAllStudent(value);
          });
        });
      });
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
        // appBar: CustomAppBarWidget(
        //   title: 'Child List',
        // ),
        backgroundColor: Colors.white,
        floatingActionButton: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
                shape: BoxShape.circle, color: AllColors.mainColor),
            child: Icon(Icons.document_scanner),
          ),
        ),
        body: FutureBuilder<ChildList>(
          future: childs,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return ListView.builder(
                itemCount: snapshot.data.students.length,
                itemBuilder: (context, index) {
                  return ChildRow(
                      _id, snapshot.data.students[index], _token, _schoolId);
                },
              );
            } else {
              return Center(child: CupertinoActivityIndicator());
            }
          },
        ),
      ),
    );
  }

  Future<ChildList> getAllStudent(String id) async {
    // print(_schoolId);
    print(InfixApi.getParentChildList(id, _schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getParentChildList(id, _schoolId)),
        headers: Utils.setHeader(_token.toString()));
    //print(id);
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);

      return ChildList.fromJson(jsonData['data']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
