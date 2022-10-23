// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infixedu/screens/teacher/attendance/WorkingDayStudentListScreen.dart';

// Project imports:
import 'package:infixedu/utils/model/MasterWorkingDay.dart';
import 'package:infixedu/utils/model/WorkindDayStudent.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

// ignore: must_be_immutable
class MasterWorkingDayRow extends StatelessWidget {
  MasterWorkingDay masterWorkingDay;
  dynamic section_id;
  String sectionName;
  MasterWorkingDayRow(this.masterWorkingDay, this.section_id, this.sectionName);

  @override
  Widget build(BuildContext context) {
    return InkWell(
//      highlightColor: Colors.blue,
      //     splashColor: Colors.green,
      onTap: () => {
        Navigator.push(
            context,
            ScaleRoute(
                page: WorkingDayStudentListScreen(
              masterWorkingDay: masterWorkingDay,
              sectionCode: section_id,
              sectionName: sectionName,
            )))
      },
      child: Container(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                masterWorkingDay.examGroupName,
                maxLines: 1,
                style: Theme.of(context)
                    .textTheme
                    .headline5
                    .copyWith(fontSize: ScreenUtil().setSp(18.5)),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Total Working Days',
                            maxLines: 1,
                            style: Theme.of(context)
                                .textTheme
                                .headline6
                                .copyWith(
                                    fontWeight: FontWeight.w500,
                                    fontSize: ScreenUtil().setSp(16.5)),
                          ),
                          SizedBox(
                            height: 10.0,
                          ),
                          Text(
                            masterWorkingDay.totalWorkingDays.toString(),
                            maxLines: 1,
                            style: Theme.of(context)
                                .textTheme
                                .headline4
                                .copyWith(
                                    fontWeight: FontWeight.w500,
                                    fontSize: ScreenUtil().setSp(16.5)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Class Name',
                            maxLines: 1,
                            style: Theme.of(context)
                                .textTheme
                                .headline6
                                .copyWith(fontWeight: FontWeight.w500),
                          ),
                          SizedBox(
                            height: 10.0,
                          ),
                          Text(
                            masterWorkingDay.className,
                            maxLines: 1,
                            style: Theme.of(context)
                                .textTheme
                                .headline4
                                .copyWith(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Group Name',
                            maxLines: 1,
                            style: Theme.of(context)
                                .textTheme
                                .headline6
                                .copyWith(fontWeight: FontWeight.w500),
                          ),
                          SizedBox(
                            height: 10.0,
                          ),
                          Text(
                            masterWorkingDay.examGroupName,
                            maxLines: 1,
                            style: Theme.of(context)
                                .textTheme
                                .headline4
                                .copyWith(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 0.5,
                margin: EdgeInsets.only(top: 10.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: [Colors.purple, Colors.deepPurple]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
