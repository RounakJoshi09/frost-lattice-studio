// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/AllColors.dart';
import 'package:infixedu/utils/model/ViewNotice.dart';
import 'package:infixedu/utils/widget/ViewNoticeRow.dart';

class StudentViewNoticeScreen extends StatefulWidget {
  String? id;
  StudentViewNoticeScreen(this.id);
  @override
  _StudentViewNoticeScreenState createState() =>
      _StudentViewNoticeScreenState();
}

class _StudentViewNoticeScreenState extends State<StudentViewNoticeScreen> {
  Future<ViewNoticeList>? notices;

  String? _token;
  String? _schoolId;
  bool showLoader = false;
  @override
  initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;
    });
    Utils.getStringValue('schoolId').then((value1) {
      _schoolId = value1;
      setState(() {
        notices = getStudentNotices(_schoolId, widget.id);
      });
    });
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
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
        appBar: CustomAppBarWidget(title: 'Notices'),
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
            FutureBuilder<ViewNoticeList>(
              future: notices,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  if (snapshot.data!.notices.length > 0) {
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ListView.builder(
                        itemCount: snapshot.data!.notices.length,
                        itemBuilder: (context, index) {
                          return ViewNoticRowLayout(
                            notice: snapshot.data!.notices[index],
                            schoolId: _schoolId,
                            token: _token,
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
          ],
        ),
      ),
    );
  }

  Future<ViewNoticeList> getStudentNotices(dynamic schoolId, dynamic id) async {
    print(InfixApi.noticeofStudent(schoolId, id));
    final response = await http.get(
        Uri.parse(InfixApi.noticeofStudent(schoolId, id)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return ViewNoticeList.fromJson(jsonData['data']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
