// Flutter imports:
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:infixedu/screens/principal/noticeBoard/UpdateNotice.dart';

// Project imports:
import 'package:infixedu/screens/student/notice/NoticeDetails.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/AllColors.dart';
import 'package:infixedu/utils/model/Notice.dart';
import 'package:infixedu/utils/model/ViewNotice.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

// ignore: must_be_immutable
class ViewNoticRowLayout extends StatefulWidget {
  ViewNotice notice;
  String token;
  String schoolId;

  ViewNoticRowLayout({
    this.notice,
    this.token,
    this.schoolId,
  });

  @override
  _ViewNoticRowLayoutState createState() => _ViewNoticRowLayoutState(notice);
}

class _ViewNoticRowLayoutState extends State<ViewNoticRowLayout> {
  ViewNotice notice;

  _ViewNoticRowLayoutState(this.notice);
  List<String> noticeDate;
  String userId;

  getUserId() async {
    userId = await Utils.getStringValue('id');
  }

  DateTime noticeTime;
  String time;
  @override
  void initState() {
    // TODO: implement initState
    getUserId();
    noticeDate = notice.noticeDate.split('-');
    noticeTime = DateTime.parse(notice.createdAt);
    time = DateFormat('hh:mm a').format(noticeTime);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 0.0),
        child: Card(
          color: Color.fromARGB(255, 247, 241, 241),
          clipBehavior: Clip.antiAlias,
          elevation: 10.0,
          shadowColor: Colors.grey,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
          margin: EdgeInsets.all(6.0),
          child: Padding(
              padding: EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(notice.noticeTitle,
                            style:
                                Theme.of(context).textTheme.headline4.copyWith(
                                      fontSize: ScreenUtil().setSp(18),
                                      fontWeight: FontWeight.w700,
                                      color: Colors.lightBlue,
                                    )),
                      ),
                    ],
                  ),
                  Text(notice.fullName == null ? "N/A" : ":-${notice.fullName}",
                      style: Theme.of(context).textTheme.headline4.copyWith(
                            fontSize: ScreenUtil().setSp(14),
                            fontWeight: FontWeight.w600,
                            color: Colors.deepPurple,
                          )),
                  SizedBox(
                    height: 5.0,
                  ),
                  Row(
                    children: [
                      Text(
                          "${getProperDate(int.parse(noticeDate[2]))}-${getProperDate(int.parse(noticeDate[1]))}-${int.parse(noticeDate[0])}",
                          style: Theme.of(context).textTheme.headline4.copyWith(
                                fontSize: ScreenUtil().setSp(14),
                                fontWeight: FontWeight.w600,
                                color: Colors.grey,
                              )),
                      SizedBox(
                        width: 10.0,
                      ),
                      Text(time,
                          style: Theme.of(context).textTheme.headline4.copyWith(
                                fontSize: ScreenUtil().setSp(14),
                                fontWeight: FontWeight.w600,
                                color: Colors.grey,
                              )),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Container(
                      child: HtmlWidget(
                        //to show HTML as widget.
                        notice.noticeMessage,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      String res = await markAsRead();
                      Utils.showToast(res);
                    },
                    child: Text(
                      "Mark as Readed",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all<Color>(
                          Color.fromARGB(255, 255, 190, 0)),
                    ),
                  )
                ],
              )),
        ));
  }

  Future<dynamic> markAsRead() async {
    try {
      var response = await http.get(
          Uri.parse(InfixApi.readNotice(userId, notice.id, widget.schoolId)),
          headers: Utils.setHeader(widget.token.toString()));
      print(InfixApi.readNotice(userId, notice.id, widget.schoolId));

      if (response.statusCode == 200) {
        print(response.body);
        var data = jsonDecode(response.body);
        return data['message'];
      } else {
        print('Error retrieving from api');
        return "Something Went Wrong";
      }
    } catch (e) {
      print(e);
      return "Something Went Wrong";
    }
  }

  String getProperDate(int date) {
    if (date < 9) {
      return "0$date";
    }
    return date.toString();
  }
}
