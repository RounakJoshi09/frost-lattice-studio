// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// Project imports:
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/HomeworkEvaluation.dart';
import 'package:infixedu/utils/DownloadService.dart';
import '../Utils.dart';

class HomeWorkEvaluationDetailsRow extends StatefulWidget {
  HomeWorkEvaluationDetailsRow(this.studentHomeworkEvaluation);

  final StudentHomeworkEvaluation? studentHomeworkEvaluation;

  @override
  _HomeWorkEvaluationDetailsRowState createState() =>
      _HomeWorkEvaluationDetailsRowState();
}

class _HomeWorkEvaluationDetailsRowState
    extends State<HomeWorkEvaluationDetailsRow> {
  
  String _getFileName(String? url) {
    if (url == null || url.isEmpty) return 'homework_file';
    
    final fileName = url.split('/').last;
    if (fileName.contains('.')) {
      return fileName;
    }
    
    return 'homework_${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.studentHomeworkEvaluation!.subjectName!,
                maxLines: 1,
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: ScreenUtil().setSp(14)),
              ),
              Container(
                child: InkWell(
                  onTap: () {
                    final fileUrl = widget.studentHomeworkEvaluation!.file;
                    if (fileUrl == null || fileUrl.isEmpty) {
                      Utils.showToast('No file available');
                      return;
                    }
                    
                    final fileName = _getFileName(fileUrl);
                    final fullUrl = InfixApi.root + fileUrl;
                    
                    DownloadService.showDownloadDialog(
                      context: context,
                      url: fullUrl,
                      fileName: fileName,
                      onDownloadComplete: (filePath) {
                        debugPrint('File downloaded to: $filePath');
                      },
                    );
                  },
                  child: Icon(
                    FontAwesomeIcons.download,
                    size: 15,
                    color: Colors.deepPurpleAccent,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
            height: 5,
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Created',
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
                      widget.studentHomeworkEvaluation!.homeworkDate == null
                          ? 'not assigned'
                          : widget.studentHomeworkEvaluation!.homeworkDate!,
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
                      'Submission',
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
                      widget.studentHomeworkEvaluation!.submissionDate == null
                          ? 'not assigned'
                          : widget.studentHomeworkEvaluation!.submissionDate!,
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
                      'Evaluation',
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
                      widget.studentHomeworkEvaluation!.evaluationDate == null
                          ? 'N/A'
                          : widget.studentHomeworkEvaluation!.evaluationDate!,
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
                      'Marks',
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
                      widget.studentHomeworkEvaluation!.marks == null
                          ? 'not assigned'
                          : widget.studentHomeworkEvaluation!.marks.toString(),
                      maxLines: 1,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
