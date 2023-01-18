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
import 'package:infixedu/utils/model/Notice.dart';
import 'package:infixedu/utils/widget/NoticeRow.dart';

class NoticeScreen extends StatefulWidget {
  @override
  _NoticeScreenState createState() => _NoticeScreenState();
}

class _NoticeScreenState extends State<NoticeScreen> {
  Future<NoticeList> notices;

  String _token;
  String _schoolId;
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
          notices = getNotices(int.parse(value), _schoolId);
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
        appBar: CustomAppBarWidget(title: 'Notice'),
        backgroundColor: Colors.white,
        body: FutureBuilder<NoticeList>(
          future: notices,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              if (snapshot.data.notices.length > 0) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ListView.separated(
                    itemCount: snapshot.data.notices.length,
                    itemBuilder: (context, index) {
                      return NoticRowLayout(
                        notice: snapshot.data.notices[index],
                        schoolId: _schoolId,
                        token: _token,
                      );
                    },
                    separatorBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 12.0, right: 12.0),
                        child: Divider(
                          color: Colors.deepPurple,
                          thickness: 0.5,
                        ),
                      );
                    },
                  ),
                );
              } else {
                return Utils.noDataWidget();
              }
            } else {
              return Center(
                child: CupertinoActivityIndicator(),
              );
            }
          },
        ),
      ),
    );
  }

  Future<NoticeList> getNotices(dynamic id, String schoolId) async {
    print(InfixApi.getNoticeUrl(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getNoticeUrl(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return NoticeList.fromJson(jsonData['data']['allNotices']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
