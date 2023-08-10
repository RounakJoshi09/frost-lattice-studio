import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infixedu/config/app_config.dart';
import 'package:infixedu/screens/Home.dart';
import 'package:infixedu/screens/SplashScreen.dart';
import 'package:infixedu/screens/student/onlineExam/OnlineExamResultScreenNew.dart';
import 'package:infixedu/utils/widget/ExamAppBar.dart';

import '../../../utils/Utils.dart';
import '../../../utils/model/Response.dart';

class ExamSubmissionScreen extends StatefulWidget {
  ResponseObject responseObject;
  ExamSubmissionScreen(this.responseObject);
  @override
  _ExamSubmissionScreenState createState() => _ExamSubmissionScreenState();
}

class _ExamSubmissionScreenState extends State<ExamSubmissionScreen> {
  bool _isAnimated = false;

  @override
  void initState() {
    super.initState();
    // Trigger animation after a delay
    Future.delayed(Duration(milliseconds: 500), () {
      setState(() {
        _isAnimated = true;
      });
    });
    Utils.showToast(widget.responseObject.message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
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
                              onPressed: () async {}),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 0.0),
                          child: Text(
                            'Exam Submission',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(
                                    fontSize: ScreenUtil().setSp(20),
                                    color: Colors.black),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ])),
          backgroundColor: Colors.transparent,
          elevation: 0.0,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: Duration(seconds: 1),
              curve: Curves.easeIn,
              height: _isAnimated ? 100 : 0,
              child: Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 100,
              ),
            ),
            SizedBox(height: 20),
            AnimatedOpacity(
              opacity: _isAnimated ? 1.0 : 0.0,
              duration: Duration(seconds: 1),
              child: Text(
                'Exam Submitted Successfully!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 10),
            AnimatedOpacity(
              opacity: _isAnimated ? 1.0 : 0.0,
              duration: Duration(seconds: 1),
              child: Text(
                'Thank you for taking the exam.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
            SizedBox(height: 30),
            AnimatedOpacity(
              opacity: _isAnimated ? 1.0 : 0.0,
              duration: Duration(seconds: 1),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => Splash()),
                          (route) => false, 
                        );
                      },
                      child: Text('Back to Home'),
                    ),
                    // SizedBox(
                    //   width: 10,
                    // ),
                    // ElevatedButton(
                    //   onPressed: () {
                    //   Navigator.pushAndRemoveUntil(
                    //       context,
                    //       MaterialPageRoute(builder: (context) => OnlineExamResultScreenNew()),
                    //       (route) => false, 
                    //     );
                    //   },
                    //   child: Text('Check Results'),
                    // ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
