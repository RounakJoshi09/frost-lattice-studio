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
import 'package:infixedu/utils/model/UploadedContent.dart';
import 'package:infixedu/utils/model/ViewNotice.dart';
import 'package:infixedu/utils/widget/ViewNoticeRow.dart';

class ClassNoticeScreen extends StatefulWidget {
  @override
  String classId;
  String className;
  ClassNoticeScreen({required this.classId, required this.className});
  _ClassNoticeScreenState createState() => _ClassNoticeScreenState();
}

class _ClassNoticeScreenState extends State<ClassNoticeScreen> {
  Future<ViewNoticeList>? notices;
  Future<UploadedContentList>? uploadContentList;
  String? _token;
  String? _schoolId;
  String? _role_id;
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

  Future<void> _onRefresh() {
    setState(() {
      notices = getClassNotices(_schoolId, widget.classId);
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
        appBar: CustomAppBarWidget(title: '${widget.className} Notices'),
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
                  )
                : Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 5,
                      color: AllColors.mainColor,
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

  Future<ViewNoticeList> getClassNotices(
      dynamic schoolId, dynamic classId) async {
    print(InfixApi.classNotice(schoolId, classId));
    final response = await http.get(
        Uri.parse(InfixApi.classNotice(schoolId, classId)),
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

  Future<UploadedContentList> fetchClassContent(dynamic classId) async {
    try {
      print(InfixApi.classContent(classId, _schoolId));
      final response = await http.get(
          Uri.parse(InfixApi.classContent(classId, _schoolId)),
          headers: Utils.setHeader(_token.toString()));

      if (response.statusCode == 200) {
        var jsonData = jsonDecode(response.body);
        print(jsonData);
        return UploadedContentList.fromJson(jsonData['data']['uploadContents']);
      } else {
        throw Exception('failed to load');
      }
    } catch (e) {
      print(e);
      return new UploadedContentList([]);
    }
  }

  Future<ViewNoticeList> fetchNoticesAndContents() {
    return fetchClassContent(widget.classId).then((contentList) {
      return getClassNotices(_schoolId, widget.classId).then((value) {
        List<ViewNotice> noticeList = value.notices;
        contentList.uploadedContents.forEach((element) {
          noticeList.add(ViewNotice(
            createdAt: element.createdAt,
            createdBy: element.createdBy,
            fullName: element.createdBy,
            noticeDate: element.uploadDate,
            noticeMessage: element.description,
            noticeTitle: element.contentTitle,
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
  }
}
