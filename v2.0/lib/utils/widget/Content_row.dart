// Dart imports:
import 'dart:math';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/screens/student/studyMaterials/StudyMaterialViewer.dart';
import 'package:infixedu/utils/DownloadService.dart';
import 'package:infixedu/utils/FunctinsData.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/Content.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

// ignore: must_be_immutable
class ContentRow extends StatefulWidget {
  Content content;
  Animation animation;
  final VoidCallback? onPressed;
  String? token;
  dynamic index;

  ContentRow(this.content, this.animation,
      {this.onPressed, this.token, this.index});

  @override
  _ContentRowState createState() => _ContentRowState(token);
}

class _ContentRowState extends State<ContentRow> {
  var _token;

  _ContentRowState(this._token);

  Random random = Random();

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: widget.animation as Animation<double>,
      child: Container(
        child: InkWell(
          onTap: () {
            showDialog(
                context: context,
                builder: (context) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.all(0),
                        child: Container(
                          height: MediaQuery.of(context).size.height / 2,
                          width: MediaQuery.of(context).size.width,
                          color: Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.only(
                                left: 10.0, top: 20.0, right: 10.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        widget.content.title!,
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineSmall,
                                      ),
                                    ),
                                  ],
                                ),
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: <Widget>[
                                        SizedBox(
                                          height: 10.0,
                                        ),
                                        Text(
                                          widget.content.description == null
                                              ? ''
                                              : widget.content.description!,
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineMedium!
                                              .copyWith(
                                                  fontSize:
                                                      ScreenUtil().setSp(12)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                });
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        widget.content.title == null
                            ? 'NA'
                            : widget.content.title!,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge!
                            .copyWith(fontSize: ScreenUtil().setSp(15)),
                        maxLines: 1,
                      ),
                    ),
                    Container(
                      child: GestureDetector(
                        onTap: () {
                          if (widget.content.uploadFile != null) {
                            DownloadService.showDownloadDialog(
                              context: context,
                              url: InfixApi.root + widget.content.uploadFile!,
                              fileName: widget.content.title ?? 'content',
                              onDownloadComplete: (filePath) {
                                // PDF auto-open commented out - file saved to Downloads folder
                                // if (widget.content.uploadFile!.endsWith('.pdf')) {
                                //   Navigator.push(
                                //     context,
                                //     ScaleRoute(
                                //       page: DownloadViewer(
                                //         title: widget.content.title,
                                //         filePath: filePath,
                                //       ),
                                //     ),
                                //   );
                                // }
                              },
                            );
                          } else {
                            Utils.showToast('No file found');
                          }
                        },
                        child: Icon(
                          FontAwesomeIcons.download,
                          size: ScreenUtil().setSp(15),
                          color: Colors.deepPurpleAccent,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 20,
                    ),
                    Container(
                      child: GestureDetector(
                        onTap: () {
                          showDeleteAlertDialog(context);
                        },
                        child: Icon(
                          FontAwesomeIcons.trash,
                          size: ScreenUtil().setSp(15),
                          color: Colors.redAccent,
                        ),
                        // child: Text(
                        //   'Delete',
                        //   textAlign: TextAlign.end,
                        //   style: Theme.of(context).textTheme.headline6.copyWith(
                        //       color: Colors.deepPurpleAccent,
                        //       decoration: TextDecoration.underline),
                        // ),
                      ),
                    ),
                  ],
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
                              'Type',
                              maxLines: 1,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium!
                                  .copyWith(fontWeight: FontWeight.w500),
                            ),
                            SizedBox(
                              height: 10.0,
                            ),
                            Text(
                              widget.content.type == null
                                  ? 'not assigned'
                                  : widget.content.type == "assignment"
                                      ? "Homework"
                                      : widget.content.type == "syllabus"
                                          ? "Syllabus": 
                                          widget.content.type == "study"
                                          ? "Study Material"
                                          :"Class Notes",
                              // : AppFunction.getContentType(content.type),
                              maxLines: 1,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Date',
                              maxLines: 1,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium!
                                  .copyWith(fontWeight: FontWeight.w500),
                            ),
                            SizedBox(
                              height: 10.0,
                            ),
                            Text(
                              widget.content.uploadDate == null
                                  ? 'N/A'
                                  : widget.content.uploadDate!,
                              maxLines: 1,
                              style: Theme.of(context).textTheme.headlineMedium,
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
                              'Available for',
                              maxLines: 1,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium!
                                  .copyWith(fontWeight: FontWeight.w500),
                            ),
                            SizedBox(
                              height: 10.0,
                            ),
                            Text(
                              (widget.content.availableForAllClasses == null || widget.content.availableForAllClasses== "") 
                                  ? 'N/A'
                                  : widget.content.availableForAllClasses!,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Subject',
                              maxLines: 1,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium!
                                  .copyWith(fontWeight: FontWeight.w500),
                            ),
                            SizedBox(
                              height: 10.0,
                            ),
                            Text(
                              widget.content.subjectName == null || widget.content.subjectName == 'null' 
                                  ? 'N/A'
                                  : widget.content.subjectName!,
                              maxLines: 1,
                              style: Theme.of(context).textTheme.headlineMedium,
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
      ),
    );
  }

  showDeleteAlertDialog(BuildContext context) {
    // set up the buttons
    Widget cancelButton = TextButton(
      child: Text("No"),
      onPressed: () {
        Navigator.of(context, rootNavigator: true).pop('dialog');
      },
    );
    Widget yesButton = TextButton(
      child: Text("Delete"),
      onPressed: () {
        Navigator.of(context, rootNavigator: true).pop('dialog');
        setState(() {
          deleteContent(widget.content.id);
        });
      },
    );

    // set up the AlertDialog
    AlertDialog alert = AlertDialog(
      title: Text(
        "Delete",
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      content: Text("Would you like to delete the file?"),
      actions: [
        cancelButton,
        yesButton,
      ],
    );

    // show the dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  Future<void> deleteContent(dynamic cid) async {
    final response = await http.get(Uri.parse(InfixApi.deleteContent(cid)),
        headers: Utils.setHeader(_token));

    if (response.statusCode == 200) {
      widget.onPressed!();
      Utils.showToast('Content deleted');
    } else {
      throw Exception('failed to load');
    }
  }

}
