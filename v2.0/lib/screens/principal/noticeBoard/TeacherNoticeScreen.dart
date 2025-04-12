// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/AllColors.dart';
import 'package:infixedu/utils/model/Content.dart';
import 'package:infixedu/utils/model/Notice.dart';
import 'package:infixedu/utils/model/UploadedContent.dart';
import 'package:infixedu/utils/model/ViewNotice.dart';
import 'package:infixedu/utils/widget/ViewNoticeRow.dart';

class TeacherNoticeScreen extends StatefulWidget {
  @override
  String teacherUserId;
  String teacherName;
  TeacherNoticeScreen({required this.teacherUserId, required this.teacherName});
  _TeacherNoticeScreenState createState() => _TeacherNoticeScreenState();
}

class _TeacherNoticeScreenState extends State<TeacherNoticeScreen> {
  Future<NoticeList>? notices;
  Future<UploadedContentList>? uploadContentList;
  String? _token;
  String? _schoolId;
  bool showLoader = false;
  bool showNotice = false;
  @override
  initState() {
    Utils.getStringValue('schoolId').then((value1) {
      setState(() {
        _schoolId = value1;
      });
      Utils.getStringValue('token').then((value) {
        setState(() {
          _token = value;
          showNotice = true;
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
        appBar: CustomAppBarWidget(title: widget.teacherName),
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
            showNotice == true
                ? FutureBuilder<ViewNoticeList>(
                    future: fetchNoticesAndContents(),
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
                                  showMarkAsReadButton: false,
                                );
                              },
                            ),
                          );
                        } else {
                          return Center(
                              child: Text('No Notice Found',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium!
                                      .copyWith(
                                          fontSize: ScreenUtil().setSp(18),
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black,
                                          backgroundColor: Colors.white)));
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
                  )
                : Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 5,
                      color: AllColors.mainColor,
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Future<ContentList> fetchContent(String? id) async {
    try {
      print(InfixApi.getAllContent(_schoolId, id));
      final response = await http.get(
          Uri.parse(InfixApi.getAllContent(_schoolId, id)),
          headers: Utils.setHeader(_token));
      print(response.statusCode);
      if (response.statusCode == 200) {
        var jsonData = jsonDecode(response.body);
        print(jsonData);
        return ContentList.fromJson(jsonData["data"]["uploadContents"]);
      } else {
        throw Exception('failed to load');
      }
    } catch (e) {
      print(e);
      return ContentList([]);
    }
  }

  Future<ViewNoticeList> getTeacherNotices(
      dynamic schoolId, dynamic userId) async {
    try {
      print(InfixApi.teacherNotice(schoolId, userId));
      final response = await http.get(
          Uri.parse(InfixApi.teacherNotice(schoolId, userId)),
          headers: Utils.setHeader(_token.toString()));
      print(response.statusCode);
      if (response.statusCode == 200) {
        var jsonData = jsonDecode(response.body);
        print(jsonData);
        return ViewNoticeList.fromJson(jsonData['data']);
      } else {
        throw Exception('Failed to load');
      }
    } catch (e) {
      print(e);
      throw Exception('Failed to load');
    }
  }

  Future<ViewNoticeList> fetchNoticesAndContents() {
    try {
      return fetchContent(widget.teacherUserId).then((contentList) {
        return getTeacherNotices(_schoolId, widget.teacherUserId).then((value) {
          List<ViewNotice> noticeList = value.notices;
          contentList.contentLists.forEach((element) {
            noticeList.add(ViewNotice(
              createdAt: element.createdAt,
              createdBy: element.createdBy,
              fullName: element.createdBy,
              noticeDate: element.uploadDate,
              noticeMessage: element.description,
              noticeTitle: element.title,
              noticeType: 'content ${element.contentType}',
              publishDate: element.uploadDate,
              downloadContentLink: element.uploadFile,
            ));
          });
          noticeList.sort((a, b) {
            DateTime dateA = DateTime.parse(a.createdAt!);
            DateTime dateB = DateTime.parse(b.createdAt!);
            return dateB.compareTo(dateA);
          });
          return ViewNoticeList(noticeList);
        });
      });
    } catch (e) {
      print(e);
      throw 'Error';
    }
  }
}
