// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:

// Project imports:
import 'package:infixedu/utils/apis/Apis.dart';

import 'package:infixedu/utils/model/WorkindDayStudent.dart';

// ignore: must_be_immutable
class StudentWorkingDayRow extends StatefulWidget {
  WorkingDayStudent? workingDayStudent;
  dynamic totalWorkingDays;
  final studentWorkingDayData;
  StudentWorkingDayRow(
      {this.workingDayStudent,
      this.totalWorkingDays,
      this.studentWorkingDayData});

  @override
  _StudentWorkingDayRowState createState() => _StudentWorkingDayRowState();
}

class _StudentWorkingDayRowState extends State<StudentWorkingDayRow> {
  _StudentWorkingDayRowState();

  @override
  Widget build(BuildContext context) {
    String image = widget.workingDayStudent!.photo == '' || widget.workingDayStudent!.photo == null
        ? 'http://saskolhmg.com/images/studentprofile.png'
        : InfixApi.root + widget.workingDayStudent!.photo!;

    return Padding(
      padding: const EdgeInsets.only(top: 4.0, bottom: 4.0),
      child: InkWell(
        splashColor: Colors.purple.shade200,
        child: Column(
          children: <Widget>[
            ListTile(
              contentPadding: EdgeInsets.only(left: 8.0),
              leading: CircleAvatar(
                radius: 25.0,
                backgroundImage: NetworkImage(image),
                backgroundColor: Colors.grey,
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.workingDayStudent!.name!,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge!
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              subtitle: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(1.0),
                    child: Text(
                        'Class : ${widget.workingDayStudent!.class_name == 'null' ? 'NA' : widget.workingDayStudent!.class_name} | Section : ${widget.workingDayStudent!.sectionName == 'null' ? 'NA' : widget.workingDayStudent!.sectionName}',
                        style: Theme.of(context).textTheme.headlineMedium),
                  ),
                  Text(
                      'Admission No: ${widget.workingDayStudent!.admissionNo ?? 'NA'} | Roll No :${widget.workingDayStudent!.rollNo ?? 'NA'}',
                      style: Theme.of(context).textTheme.headlineMedium),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(4.0),
              // Constrain height.
              child: ListTile(
                subtitle: TextFormField(
                  initialValue: widget.studentWorkingDayData[
                              widget.workingDayStudent!.student_id.toString()] ==
                          null
                      ? widget.workingDayStudent!.workingDays.toString() ==
                              'null'
                          ? ""
                          : widget.workingDayStudent!.workingDays.toString()
                      : widget.studentWorkingDayData[
                          widget.workingDayStudent!.student_id.toString()],
                  onChanged: (String days) {
                    widget.studentWorkingDayData[
                            widget.workingDayStudent!.student_id.toString()] =
                        days != null ? days : 0;

                    // widget.marksStore["${widget.examStudent.id}"]
                  },
                  // controller: marksController[index],
                  keyboardType: TextInputType.numberWithOptions(signed: true),
                  style: Theme.of(context).textTheme.titleLarge,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (String? value) {
                    RegExp regExp = new RegExp(r'^[0-9]+$');

                    if (value!.isEmpty) {
                      return 'Please enter a valid day';
                    }
                    if (!regExp.hasMatch(value)) {
                      return 'Please enter a number';
                    }
                    if (int.tryParse(value)! >
                        int.parse(widget.totalWorkingDays)) {
                      return 'Working Days must not be greater than total days';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: "Set Days out of ${widget.totalWorkingDays}",
                    labelText: "Set Days out of ${widget.totalWorkingDays}",
                    labelStyle: Theme.of(context).textTheme.headlineMedium,
                    errorStyle:
                        TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                    errorMaxLines: 3,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                ),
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
    );
  }
}
