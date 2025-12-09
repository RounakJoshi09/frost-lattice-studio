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

class ViewNoticeScreen extends StatefulWidget {
  @override
  String? roleId;
  ViewNoticeScreen({this.roleId});
  _ViewNoticeScreenState createState() => _ViewNoticeScreenState();
}

class _ViewNoticeScreenState extends State<ViewNoticeScreen> {
  Future<ViewNoticeList>? notices;

  String? _token;
  String? _schoolId;
  String? _role_id;
  bool showLoader = false;
  @override
  initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;
    });
    Utils.getStringValue('schoolId').then((value1) {
      _schoolId = value1;
      if (widget.roleId == null) {
        Utils.getStringValue('rule').then((value) {
          setState(() {
            _role_id = value;
            notices = getNotices(_schoolId, _role_id);
          });
        });
      } else {
        setState(() {
          _role_id = widget.roleId;
        });
      }
    });
    super.initState();
  }

  Future<void> _onRefresh() {
    setState(() {
      notices = getNotices(_schoolId, _role_id);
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
      notices!.then((value) {
        value.notices.removeWhere((element) => element.id == noticeId);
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
                    return Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          'No Notice added',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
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

  Future<ViewNoticeList> getNotices(dynamic schoolId, dynamic roleId) async {
    print(InfixApi.noticeByRoleId(schoolId, roleId));
    final response = await http.get(
        Uri.parse(InfixApi.noticeByRoleId(schoolId, roleId)),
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
