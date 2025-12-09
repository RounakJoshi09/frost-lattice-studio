// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Project imports:
import 'package:infixedu/utils/model/TeacherMyRoutine.dart';
import 'RoutineRowWidget.dart';

class TeacherRoutineRow extends StatelessWidget {
  final String? title;
  final TeacherMyRoutineList routineData;

  const TeacherRoutineRow({
    Key? key,
    required this.title,
    required this.routineData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final filteredSchedules = routineData.schedules
        .where((schedule) => schedule.day == title)
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            title!,
            style: Theme.of(context)
                .textTheme
                .titleLarge!
                .copyWith(fontSize: ScreenUtil().setSp(20)),
          ),
        ),
        if (filteredSchedules.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 10.0, right: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(bottom: 5.0),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Time',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall!
                              .copyWith(),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Class',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall!
                              .copyWith(),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Section',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall!
                              .copyWith(),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Subject',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall!
                              .copyWith(),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Room',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall!
                              .copyWith(),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
                ListView.builder(
                  itemCount: filteredSchedules.length,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    return RoutineRowDesign(
                      filteredSchedules[index].startTime! +
                          ' - ' +
                          filteredSchedules[index].endTime!,
                      filteredSchedules[index].mClass,
                      filteredSchedules[index].mSection,
                      filteredSchedules[index].subject,
                      filteredSchedules[index].room,
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Container(
                    height: 0.5,
                    decoration: BoxDecoration(
                      color: Color(0xFF415094),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
