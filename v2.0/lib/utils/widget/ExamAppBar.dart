import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infixedu/config/app_config.dart';

class ExamAppBar extends StatelessWidget  implements PreferredSizeWidget {
  String title;
  ExamAppBar({required this.title});
  @override
  Size get preferredSize => Size.fromHeight(100);
void navigateToPreviousPage(BuildContext context) {
    Navigator.pop(context);
  }
  @override
  Widget build(BuildContext context) {
    return PreferredSize(
            preferredSize: Size.fromHeight(80.h),
            child: AppBar(
              centerTitle: false,
              automaticallyImplyLeading: false,
              flexibleSpace: Container(
                height: 80.h,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(AppConfig.appToolbarBackground),
                    //fit: BoxFit.fill,
                    opacity: 0.05,
                  ),
                  color: Color.fromARGB(255, 255, 190, 0),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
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
                                        onPressed: () {
                                      navigateToPreviousPage(context);
                                        }),
                                  ),
                                ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 0.0),
                              child: Text(
                                title,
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
              ),]
              )
              ),
              backgroundColor: Colors.transparent,
              elevation: 0.0,
            ),
          );
  }
}