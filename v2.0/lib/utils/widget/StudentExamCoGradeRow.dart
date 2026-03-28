// Dart imports:

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infixedu/utils/Utils.dart';

// Project imports:
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/ExamStudent.dart';
import 'package:infixedu/utils/model/GlobalClass.dart';
import 'package:infixedu/utils/model/MarksEntry.dart';
import 'package:infixedu/utils/model/MarksGrade.dart';

// ignore: must_be_immutable
class StudentExamCoGradeRow extends StatefulWidget {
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
  MarksGradeList? marksGradeList;
  final studentGrade;
  bool? timeWindow;
  StudentExamCoGradeRow(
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
      this.marksGradeList,
      this.studentGrade,
      this.timeWindow});

  @override
  _StudentExamCoGradeRowState createState() => _StudentExamCoGradeRowState(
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

class _StudentExamCoGradeRowState extends State<StudentExamCoGradeRow> {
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
  String? _selectedGrade;
  _StudentExamCoGradeRowState(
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
    super.initState();
    print('initState');
    print(widget.timeWindow);
    print(widget.studentGrade);
    setState(() {
      marksController = List.generate(
          widget.marksEntryList!.length, (i) => TextEditingController());
    });

    if (widget.studentGrade["${widget.examStudent!.id}"] == null ||
        widget.studentGrade["${widget.examStudent!.id}"] == 'null') {
      widget.marksStore["${widget.examStudent!.id}"]
          ["${widget.marksEntryList![0].id}"] = null;
      widget.studentGrade.addAll(<String, String>{
        "${widget.examStudent!.id}":
            widget.marksGradeList!.marksGrades[0].id.toString()
      });
      setState(() {
        _selectedGrade = widget.marksGradeList!.marksGrades[0].gradeName;
      });
    } else {
      print('In else');
      String? gradeId = widget.studentGrade["${widget.examStudent!.id}"];
      if (gradeId == '0') {
        widget.marksStore["${widget.examStudent!.id}"]
            ["${widget.marksEntryList![0].id}"] = null;
        widget.studentGrade.addAll(<String, String>{
          "${widget.examStudent!.id}":
              widget.marksGradeList!.marksGrades[0].id.toString()
        });
        setState(() {
          _selectedGrade = widget.marksGradeList!.marksGrades[0].gradeName;
        });
      } else {
        setState(() {
          _selectedGrade =
              getGradeById(widget.marksGradeList!.marksGrades, gradeId);
          print(_selectedGrade);
        });
      }
    }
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
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      )
                    : examStudent!.attendanceType == "A"
                        ? ElevatedButton(
                            onPressed: () => {},
                            child: Text("Absent"),
                            style:
                                ElevatedButton.styleFrom(backgroundColor: Colors.red))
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
              ? getGradeDropdown(widget.marksGradeList!)
              : Container(),
          (widget.examStudent!.attendanceType == "A" ||
                      widget.examStudent!.attendanceType == "M") ==
                  false
              ? Padding(
                  padding: const EdgeInsets.only(top: 0, left: 16.0),
                  child: TextFormField(
                    initialValue:
                        widget.remarksStore["${widget.examStudent!.id}"]
                            ["${widget.mSubject}"],
                    onChanged: (String remark) {
                      widget.remarksStore.addAll(<String, Map<String, String>>{
                        widget.examStudent!.id.toString(): <String, String>{
                          widget.mSubject.toString(): remark
                        },
                        // widget.remarksStore[widget.examStudent.id.toString()][widget.mSubject.toString()]=remark;
                      });
                    },
                    //  controller: remarkController,
                    keyboardType: TextInputType.text,
                    style: Theme.of(context).textTheme.titleLarge,
                    decoration: InputDecoration(
                      hintText: "Remarks",
                      labelText: "Remarks",
                      labelStyle: Theme.of(context).textTheme.headlineMedium,
                      errorStyle:
                          TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                      errorMaxLines: 3,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                    ),
                  ),
                )
              : Container(),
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

  Widget getGradeDropdown(MarksGradeList marksGradeList) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0),
      child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: marksGradeList.marksGrades.map((item) {
          return DropdownMenuItem<String>(
            value: item.gradeName,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(item.gradeName!,
                  style: Theme.of(context).textTheme.headlineMedium),
            ),
          );
        }).toList(),
        style: Theme.of(context)
            .textTheme
            .headlineMedium!
            .copyWith(fontSize: ScreenUtil().setSp(15)),
        onTap: widget.timeWindow == true
            ? null
            : () {
                print('Clicked');
                Utils.showToast("Please set Marks Time Window");
              },
        onChanged: widget.timeWindow == true
            ? (dynamic value) {
//          dynamic marks = getMarks(marksGradeList.marksGrades, value);
                dynamic gradeId = getGradeId(marksGradeList.marksGrades, value);
                widget.marksStore["${widget.examStudent!.id}"]
                    ["${widget.marksEntryList![0].id}"] = null;
                widget.studentGrade.addAll(<String, String>{
                  "${widget.examStudent!.id}": gradeId.toString()
                });
                print(value);
                setState(() {
                  _selectedGrade = value;
                });
              }
            : null,
        value: _selectedGrade,
      ),
    );
  }

  // dynamic getMarks<T>(T t, String grade) {
  //   dynamic marks;
  //   for (var g in t as Iterable<_>) {
  //     if (g.gradeName == grade) {
  //       marks = g.percentUpto;
  //       break;
  //     }
  //   }
  //   return marks;
  // }

  dynamic getGradeId<T>(T t, String? grade) {
    dynamic id;
    for (var g in t as Iterable<MarksGrade>) {
      if (g.gradeName == grade) {
        id = g.id;
        break;
      }
    }
    return id;
  }

  String? getGradeById<T>(T t, String? id) {
    String? grade;
    for (var g in t as Iterable<MarksGrade>) {
      if (g.id.toString() == id) {
        grade = g.gradeName;
        break;
      }
    }
    return grade;
  }
}
