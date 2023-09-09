// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/model/InfixMap.dart';
import 'package:infixedu/utils/server/About.dart';
import 'package:infixedu/utils/widget/ProfileListRow.dart';

// ignore: must_be_immutable
class AboutScreen extends StatefulWidget {
  @override
  _AboutScreenState createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  About about = About();

  String? _token;
  String? _schoolId;
  @override
  void initState() {
    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
      });
    });
    Utils.getStringValue('schoolId').then((value) {
      setState(() {
        _schoolId = value;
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
        appBar: CustomAppBarWidget(
          title: 'About',
        ),
        backgroundColor: Colors.white,
        body: getAboutList(context),
      ),
    );
  }

  Widget getAboutList(BuildContext context) {
    return FutureBuilder<List<InfixMap>>(
      future: about.fetchAboutServices(_token, _schoolId),
      builder: (context, snapshot) {
        print("XYZ  ${snapshot.data}");
        if (snapshot.hasData) {
          print("XYZ ${snapshot.data}");
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    '${snapshot.data![1].value}',
                    style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        fontSize: ScreenUtil().setSp(15),
                        color: Colors.deepPurple),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: snapshot.data!.length - 1,
                    itemBuilder: (context, index) {
                      if (snapshot.data![index + 1].key != "SchoolId" &&
                          snapshot.data![index + 1].key != "SessionId" &&
                          snapshot.data![index + 1].key != "Logo" &&
                          snapshot.data![index + 1].key != "CopyrightText") {
                        return ProfileRowList(snapshot.data![index + 1].key,
                            snapshot.data![index + 1].value);
                      }
                      return Container();
                    },
                  ),
                ),
              ],
            ),
          );
        } else {
          return Center(
            child: CupertinoActivityIndicator(),
          );
        }
      },
    );
  }
}
