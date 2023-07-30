// Flutter imports:
import 'package:flutter/material.dart';

// ignore: must_be_immutable
class StudentRoutineRowDesign extends StatelessWidget {
  String? period;
  String time;
  String? subject;
  String? room;
  String? teacherName;

  StudentRoutineRowDesign(this.period,this.time, this.subject, this.teacherName, this.room);

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Padding(
        padding: const EdgeInsets.only(top: 10.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Text(period ?? "", style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 16,fontWeight: FontWeight.w600), textAlign: TextAlign.center,),
            ),
            Expanded(
              child: Text(time, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 16,fontWeight: FontWeight.w600), textAlign: TextAlign.center,),
            ),
            Expanded(
              child: Text(
                subject!,
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: Text(teacherName!,
                  style: Theme.of(context).textTheme.headlineMedium),
            ),
            // Expanded(
            //   child: Text(
            //     room!,
            //     style: Theme.of(context).textTheme.headlineMedium,
            //     textAlign: TextAlign.center,
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
