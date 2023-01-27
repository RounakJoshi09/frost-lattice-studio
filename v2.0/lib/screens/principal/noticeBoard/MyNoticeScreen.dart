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
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/AllColors.dart';
import 'package:infixedu/utils/model/Notice.dart';
import 'package:infixedu/utils/widget/NoticeRow.dart';

class MyNoticeScreen extends StatefulWidget {
  @override
  _MyNoticeScreenState createState() => _MyNoticeScreenState();
}

class _MyNoticeScreenState extends State<MyNoticeScreen> {
  Future<NoticeList> notices;

  String _token;
  String _schoolId;
  String _id;
  bool showLoader = false;
  String role_id;
  @override
  initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;
    });
    Utils.getStringValue('schoolId').then((value1) {
      _schoolId = value1;
      Utils.getStringValue('id').then((value) {
        Utils.getStringValue('rule').then((role) {
          setState(() {
            _id = value;
            notices = getNotices(int.parse(value), _schoolId);
            role_id = role;
            print('Role Id');
            print(role);
          });
        });
      });
    });
    super.initState();
  }

  Future<void> _onRefresh() {
    setState(() {
      notices = getNotices(_id, _schoolId);
    });
    return Future.delayed(Duration(seconds: 4), () {
      setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  void refresh(String noticeId) {
    setState(() {
      notices.then((value) {
        value.notices.removeWhere((element) => element.id == noticeId);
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
        appBar: CustomAppBarWidget(title: 'My Notice'),
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Container(
              alignment: Alignment.topCenter,
              height: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/background.png'),
                  fit: BoxFit.fitWidth,
                ),
              ),
            ),
            RefreshIndicator(
              color: AllColors.mainColor,
              backgroundColor: Colors.white,
              onRefresh: _onRefresh,
              child: FutureBuilder<NoticeList>(
                future: notices,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    if (snapshot.data.notices.length > 0) {
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ListView.builder(
                          itemCount: snapshot.data.notices.length,
                          itemBuilder: (context, index) {
                            return NoticRowLayout(
                              notice: snapshot.data.notices[index],
                              schoolId: _schoolId,
                              token: _token,
                              refresh: refresh,
                              refreshNotice: initState,
                              noticeFrom:
                                  role_id == '9' ? 'principal' : 'teacher',
                            );
                          },
                        ),
                      );
                    } else {
                      return Container();
                    }
                  } else {
                    return Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 5,
                        color: AllColors.mainColor,
                      ),
                    );
                  }
                },
              ),
            ),
            showLoader == true
                ? Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 5,
                      color: AllColors.mainColor,
                    ),
                  )
                : Container(),
          ],
        ),
      ),
    );
  }

  Future<NoticeList> getNotices(dynamic id, String schoolId) async {
    print(InfixApi.myNotice(id, schoolId));
    final response = await http.get(Uri.parse(InfixApi.myNotice(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return NoticeList.fromJson(jsonData['data']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
