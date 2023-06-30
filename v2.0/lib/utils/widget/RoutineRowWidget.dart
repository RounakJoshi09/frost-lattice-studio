// Flutter imports:
import 'package:flutter/material.dart';

// ignore: must_be_immutable
class RoutineRowDesign extends StatelessWidget {
  String time;
  String? subject;
  String? room;
  String? className;
  String? sectionName;

  RoutineRowDesign(
      this.time, this.className, this.sectionName, this.subject, this.room);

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
              child: Text(time, style: Theme.of(context).textTheme.headlineMedium),
            ),
            Expanded(
              child: Text(
                className!,
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: Text(sectionName!,
                  style: Theme.of(context).textTheme.headlineMedium),
            ),
            Expanded(
              child:
                  Text(subject!, style: Theme.of(context).textTheme.headlineMedium),
            ),
            Expanded(
              child: Text(room!,
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}
