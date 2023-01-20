// Flutter imports:
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:infixedu/screens/principal/noticeBoard/UpdateNotice.dart';

// Project imports:
import 'package:infixedu/screens/student/notice/NoticeDetails.dart';
import 'package:infixedu/screens/teacher/notice_board/UpdateTeacherNoticeScreen.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/AllColors.dart';
import 'package:infixedu/utils/model/Notice.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

// ignore: must_be_immutable
class NoticRowLayout extends StatefulWidget {
  Notice notice;
  String token;
  String schoolId;
  Function refresh;
  Function refreshNotice;
  String noticeFrom;
  NoticRowLayout(
      {this.notice,
      this.token,
      this.schoolId,
      this.refresh,
      this.refreshNotice,
      this.noticeFrom});

  @override
  _NoticRowLayoutState createState() => _NoticRowLayoutState(notice);
}

class _NoticRowLayoutState extends State<NoticRowLayout> {
  Notice notice;

  _NoticRowLayoutState(this.notice);
  List<String> noticeDate;
  DateTime noticeTime;
  String time;
  @override
  void initState() {
    // TODO: implement initState

    noticeDate = notice.noticeDate.split('-');
    noticeTime = new DateFormat("yyyy-MM-dd hh:mm:ss").parse(notice.createdAt);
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
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0),
                        child: InkWell(
                          onTap: () {
                            //  widget.changeLoader();
                            deleteNotice(notice.id);
                            //  widget.changeLoader();
                          },
                          child: Icon(
                            Icons.delete_forever,
                            color: Colors.red,
                            size: 25,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 4.0, horizontal: 4.0),
                        child: InkWell(
                          onTap: () {
                            widget.noticeFrom == 'principal'
                                ? Navigator.push(
                                    context,
                                    ScaleRoute(
                                        page: UpdateNoticeScreen(notice.id)))
                                : widget.noticeFrom == 'teacher'
                                    ? Navigator.push(
                                        context,
                                        ScaleRoute(
                                            page: UpdateTeacherNoticeScreen(
                                                notice.id)))
                                    : {};
                          },
                          child: Icon(
                            Icons.edit,
                            color: Colors.blue,
                            size: 25,
                          ),
                        ),
                      )
                    ],
                  ),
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
                  )
                ],
              )),
        ));
  }

  void deleteNotice(String noticeId) async {
    print(InfixApi.deleteNotice(noticeId, widget.schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.deleteNotice(noticeId, widget.schoolId)),
        headers: Utils.setHeader(widget.token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      widget.refresh(noticeId);
      print(jsonData);
      Utils.showToast(jsonData['message']);
    } else {
      Utils.showToast('Something Went Wrong');
    }
  }

  String getProperDate(int date) {
    if (date < 9) {
      return "0$date";
    }
    return date.toString();
  }
}
