import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infixedu/config/app_config.dart';
import 'package:infixedu/utils/Utils.dart';

import '../model/ActiveOnlineExam.dart';

class ExamAppBar extends StatefulWidget implements PreferredSizeWidget {
  String title;
  ActiveOnlineExam activeOnlineExam;
  Function submitExamFunction;
  ExamAppBar({required this.title, required this.activeOnlineExam,required this.submitExamFunction});

  Size get preferredSize => Size.fromHeight(60);
  @override
  State<ExamAppBar> createState() => _ExamAppBarState();
}

class _ExamAppBarState extends State<ExamAppBar> {
  late DateTime _currentTime;

  @override
  void initState() {
    super.initState();
    _updateTime();
  }
  @override
  void didChangeDependencies (){
    super.didChangeDependencies();
    
  }
  void _updateTime() {
    if (mounted) {
      setState(() {
        _currentTime = DateTime.now();
        if(_currentTime.compareTo(widget.activeOnlineExam.endDateTime) >= 0 )
        {
          widget.submitExamFunction();
        }
      });
      Future.delayed(Duration(seconds: 1), _updateTime);
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  void navigateToPreviousPage(BuildContext context) {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    int timeRemainingSeconds =
        widget.activeOnlineExam.endDateTime.difference(_currentTime).inSeconds;
    int hoursRemaining = timeRemainingSeconds ~/ 3600;
    String hours = hoursRemaining.toString().padLeft(2,'0');
    int minutesRemaining = (timeRemainingSeconds % 3600) ~/ 60;
    String minutes = minutesRemaining.toString().padLeft(2,'0');
    
    int secondsRemaining = timeRemainingSeconds % 60;
    String second = secondsRemaining.toString().padLeft(2,'0');

    // print(timeRemainingSeconds);

    return PreferredSize(
      preferredSize: Size.fromHeight(60.h),
      child: AppBar(
        centerTitle: false,
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
            height: 60.h,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(AppConfig.appToolbarBackground),
                //fit: BoxFit.fill,
                opacity: 0.05,
              ),
              color: Color.fromARGB(255, 255, 190, 0),
            ),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.start, children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  //mainAxisSize: MainAxisSize.max,
                  children: <Widget>[
                    Material(
                      color: Colors.transparent,
                      child: Container(
                        height: 70.h,
                        width: 70.w,
                        child: IconButton(
                            tooltip: 'Back',
                            icon: Icon(
                              Icons.arrow_back,
                              size: ScreenUtil().setSp(20),
                            ),
                            onPressed: () async {
                              await Utils.showExitAlertDialog(context,widget.submitExamFunction);
                            }),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 0.0),
                        child: Text(
                          widget.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium!
                              .copyWith(
                                  fontSize: ScreenUtil().setSp(20),
                                  color: Colors.black),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 10.0),
                      child: Text(
                        '$hours:$minutes:$second',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium!
                            .copyWith(
                              fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            ])),
        backgroundColor: Colors.transparent,
        elevation: 0.0,
      ),
    );
  }
}
