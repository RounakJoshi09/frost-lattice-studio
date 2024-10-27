// Dart imports:

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:

// Project imports:
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/ExamStudent.dart';
import 'package:infixedu/utils/model/GlobalClass.dart';
import 'package:infixedu/utils/model/MarksEntry.dart';

// ignore: must_be_immutable
class StudentExamMarksRow extends StatefulWidget {
  // Student student;
  ExamStudent? examStudent;
  final attendanceId;
  final attendanceStatus;
  dynamic mClass, mSection;
  dynamic mSubject, mExam;
  String? className;
  String? sectionName;
  String? examName;
  String? subjectName;
  String? token;
  dynamic schoolId;
  Function? changeAttenStatus;
  List<MarksEntry>? marksEntryList;
  final marksStore;
  final remarksStore;
  bool? timeWindow;

  StudentExamMarksRow(
      {this.examStudent,
      this.mClass,
      this.mSection,
      this.mExam,
      this.mSubject,
      this.token,
      this.schoolId,
      this.className,
      this.examName,
      this.sectionName,
      this.subjectName,
      this.changeAttenStatus,
      this.attendanceId,
      this.attendanceStatus,
      this.marksEntryList,
      this.marksStore,
      this.remarksStore,
      this.timeWindow});

  @override
  _StudentExamMarksRowState createState() => _StudentExamMarksRowState(
        examStudent,
        mClass,
        mSection,
        mSubject,
        mExam,
        token,
        schoolId,
        className,
        sectionName,
        examName,
        subjectName,
        changeAttenStatus,
      );
}

class _StudentExamMarksRowState extends State<StudentExamMarksRow> {
  ExamStudent? examStudent;
  Function? changeAttenStatus;
  int? marksFormLength;
  List<TextEditingController>? marksController;
  TextEditingController? remarkController;
  bool isSelected = false;
  dynamic mClass, mSection, mSubject, mExam;
  String atten = 'P';
  var function = GlobalDatae();
  Future<bool>? isChecked;
  String? token;
  dynamic schoolId;
  Future? getAttend;
  String? className;
  String? sectionName;
  String? examName;
  String? subjectName;
  _StudentExamMarksRowState(
    this.examStudent,
    this.mClass,
    this.mSection,
    this.mSubject,
    this.mExam,
    this.token,
    this.schoolId,
    this.className,
    this.sectionName,
    this.examName,
    this.subjectName,
    this.changeAttenStatus,
  );
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    setState(() {
      marksController = List.generate(
          widget.marksEntryList!.length, (i) => TextEditingController());
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // isChecked = checkAttendance();
    // isChecked.then((value){
    //   if(value){
    //     setDefaultAttendance();
    //   }
    // });
    // getAttend = getAttendance();
  }

  @override
  Widget build(BuildContext context) {
    String image =
        examStudent!.studentPhoto == '' || examStudent!.studentPhoto == null
            ? 'http://saskolhmg.com/images/studentprofile.png'
            : InfixApi.root + examStudent!.studentPhoto!;
    //String image = 'http://saskolhmg.com/images/studentprofile.png';
    return InkWell(
      // onTap: () {
      //   // Navigator.push(context, ScaleRoute(page: AddMarksScreen()));
      // },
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
                    examStudent!.fullName!,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                examStudent!.attendanceType == "P"
                    ? ElevatedButton(
                        onPressed: () => {},
                        child: Text("Present"),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green),
                      )
                    : examStudent!.attendanceType == "A"
                        ? ElevatedButton(
                            onPressed: () => {},
                            child: Text("Absent"),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red))
                        : examStudent!.attendanceType == "M"
                            ? ElevatedButton(
                                onPressed: () => {},
                                child: Text("Medical"),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.yellow[700]))
                            : ElevatedButton(
                                onPressed: () => {},
                                child: Text("N/A"),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue))
              ],
            ),
            subtitle: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Class : $className | Section : $sectionName',
                    style: Theme.of(context).textTheme.headlineMedium),
                Text(
                    'Admission No: ${examStudent!.admissionNo} | Roll No :${examStudent!.rollNo}',
                    style: Theme.of(context).textTheme.headlineMedium),
              ],
            ),
          ),
          (widget.examStudent!.attendanceType == "A" ||
                      widget.examStudent!.attendanceType == "M") ==
                  false
              ? SizedBox(
                  height: (widget.marksEntryList!.length *
                      100.0), // Constrain height.
                  child: ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.marksEntryList!.length,
                    itemBuilder: ((context, index) => ListTile(
                          title: Text(
                              "${widget.marksEntryList![index].examTitle}",
                              style:
                                  Theme.of(context).textTheme.headlineMedium),
                          subtitle: TextFormField(
                            readOnly: widget.timeWindow == false ? true : false,
                            initialValue: widget.marksStore[
                                                "${widget.examStudent!.id}"][
                                                "${widget.marksEntryList![index].id}"]
                                            .toString() ==
                                        "null" ||
                                    widget.marksStore[
                                                "${widget.examStudent!.id}"][
                                                "${widget.marksEntryList![index].id}"]
                                            .toString() ==
                                        "0"
                                ? ""
                                : widget.marksStore["${widget.examStudent!.id}"]
                                        ["${widget.marksEntryList![index].id}"]
                                    .toString(),
                            onChanged: (String marks) {
                              widget.marksStore["${widget.examStudent!.id}"]
                                      ["${widget.marksEntryList![index].id}"] =
                                  marks != null ? double.parse(marks) : 0;

                              // widget.marksStore["${widget.examStudent.id}"]
                            },
                            // controller: marksController[index],
                            keyboardType: TextInputType.numberWithOptions(
                                decimal: true, signed: true),
                            style: Theme.of(context).textTheme.titleLarge,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (String? value) {
                              RegExp regExp =
                                  new RegExp(r'^(\d)*(\.)?([0-9]{1})?$');

                              if (value!.isEmpty) {
                                return 'Please enter a valid mark';
                              }
                              if (!regExp.hasMatch(value)) {
                                return 'Please enter a number';
                              }
                              if (double.tryParse(value)! >
                                  (widget.marksEntryList![index].examMarks)) {
                                return 'Marks must not be greater than total marks';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText:
                                  "Set Marks out of ${widget.marksEntryList![index].examMarks}",
                              labelText:
                                  "Set Marks out of ${widget.marksEntryList![index].examMarks}",
                              labelStyle:
                                  Theme.of(context).textTheme.headlineMedium,
                              errorStyle: TextStyle(
                                  color: Colors.pinkAccent, fontSize: 15.0),
                              errorMaxLines: 3,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide: BorderSide(
                                    color: Theme.of(context).primaryColor,
                                    width: 2.0),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.0),
                                borderSide:
                                    BorderSide(color: Colors.grey, width: 1.0),
                              ),
                              filled: true,
                              fillColor: Colors.grey[200],
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: 12.0, horizontal: 16.0),
                            ),
                          ),
                        )),
                  ))
              : Container(),
          // (widget.examStudent!.attendanceType == "A" ||
          //             widget.examStudent!.attendanceType == "M") ==
          //         false
          //     ? Padding(
          //         padding: const EdgeInsets.only(top: 0, left: 16.0),
          //         child: TextFormField(
          //           initialValue:
          //               widget.remarksStore["${widget.examStudent!.id}"]
          //                   ["${widget.mSubject}"],
          //           onChanged: (String remark) {
          //             widget.remarksStore.addAll(<String, Map<String, String>>{
          //               widget.examStudent!.id.toString(): <String, String>{
          //                 widget.mSubject.toString(): remark
          //               },
          //               // widget.remarksStore[widget.examStudent.id.toString()][widget.mSubject.toString()]=remark;
          //             });
          //           },
          //           //  controller: remarkController,
          //           keyboardType: TextInputType.text,
          //           style: Theme.of(context).textTheme.titleLarge,
          //           decoration: InputDecoration(
          //             hintText: "Remarks",
          //             labelText: "Remarks",
          //             labelStyle: Theme.of(context).textTheme.headlineMedium,
          //             errorStyle:
          //                 TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
          //             errorMaxLines: 3,
          //             border: OutlineInputBorder(
          //               borderRadius: BorderRadius.circular(5.0),
          //             ),
          //           ),
          //         ),
          //       )
          //     : Container(),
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
    );
  }
}
