// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:infixedu/utils/model/TeacherSubject.dart';

// ignore: must_be_immutable
class TeacherSubjectRowLayout extends StatelessWidget {
  TeacherSubject subject;

  TeacherSubjectRowLayout(this.subject);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(subject.subjectName!,
                    style: Theme.of(context).textTheme.headlineMedium),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 2.0, right: 2.0),
                  child: Text(
                      subject.className != null ? subject.className! : "",
                      style: Theme.of(context).textTheme.headlineMedium),
                ),
              ),
              Expanded(
                child: Text(
                    subject.sectionName != null ? subject.sectionName! : "",
                    style: Theme.of(context).textTheme.headlineMedium),
              ),
              Expanded(
                child: Text(subject.subjectType == 'T' ? 'Theory' : 'Lab',
                    style: Theme.of(context).textTheme.headlineMedium),
              ),
            ],
          ),
        ),
        Container(
          height: 0.5,
          margin: EdgeInsets.only(top: 5.0, bottom: 5.0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [Colors.purple, Colors.deepPurple]),
          ),
        ),
      ],
    );
  }
}
