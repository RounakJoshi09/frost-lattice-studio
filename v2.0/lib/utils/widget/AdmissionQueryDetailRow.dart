// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:dio/dio.dart';
import 'package:file_utils/file_utils.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:infixedu/utils/model/AdmissionEnquiry.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permissions_plugin/permissions_plugin.dart';

// Project imports:
import 'package:infixedu/screens/student/studyMaterials/StudyMaterialViewer.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/HomeworkEvaluation.dart';
import '../FunctinsData.dart';
import '../Utils.dart';
import 'ScaleRoute.dart';

class AdmissionQueryDetailRow extends StatefulWidget {
  AdmissionQueryDetailRow(this.admissionEnquiry);

  final AdmissionEnquiry admissionEnquiry;

  @override
  _AdmissionQueryDetailRowState createState() =>
      _AdmissionQueryDetailRowState();
}

class _AdmissionQueryDetailRowState extends State<AdmissionQueryDetailRow> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Created By',
                      maxLines: 1,
                      style: Theme.of(context)
                          .textTheme
                          .headline4
                          .copyWith(fontSize: 17, fontWeight: FontWeight.w500),
                    ),
                    SizedBox(
                      height: 3.0,
                    ),
                    Text(
                      widget.admissionEnquiry.created_by_name == null
                          ? 'N/A'
                          : widget.admissionEnquiry.created_by_name,
                      style: Theme.of(context)
                          .textTheme
                          .headline6
                          .copyWith(fontSize: 15),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Assigned',
                      maxLines: 1,
                      style: Theme.of(context)
                          .textTheme
                          .headline4
                          .copyWith(fontSize: 17, fontWeight: FontWeight.w500),
                    ),
                    SizedBox(
                      height: 3.0,
                    ),
                    Text(
                      widget.admissionEnquiry.assigned == null
                          ? 'N/A'
                          : widget.admissionEnquiry.assigned,
                      style: Theme.of(context)
                          .textTheme
                          .headline6
                          .copyWith(fontSize: 15),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(
            height: 5.0,
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Source',
                      maxLines: 1,
                      style: Theme.of(context)
                          .textTheme
                          .headline4
                          .copyWith(fontSize: 17, fontWeight: FontWeight.w500),
                    ),
                    SizedBox(
                      height: 3.0,
                    ),
                    Text(
                      widget.admissionEnquiry.source == null
                          ? 'N/A'
                          : widget.admissionEnquiry.source,
                      style: Theme.of(context)
                          .textTheme
                          .headline6
                          .copyWith(fontSize: 15),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Reference',
                      maxLines: 1,
                      style: Theme.of(context)
                          .textTheme
                          .headline4
                          .copyWith(fontSize: 17, fontWeight: FontWeight.w500),
                    ),
                    SizedBox(
                      height: 3.0,
                    ),
                    Text(
                      widget.admissionEnquiry.reference == null
                          ? 'N/A'
                          : widget.admissionEnquiry.reference,
                      style: Theme.of(context)
                          .textTheme
                          .headline6
                          .copyWith(fontSize: 15),
                    ),
                  ],
                ),
              )
            ],
          ),
          SizedBox(
            height: 5.0,
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Class',
                      maxLines: 1,
                      style: Theme.of(context)
                          .textTheme
                          .headline4
                          .copyWith(fontSize: 17, fontWeight: FontWeight.w500),
                    ),
                    SizedBox(
                      height: 3.0,
                    ),
                    Text(
                      widget.admissionEnquiry.class_name == null
                          ? 'N/A'
                          : widget.admissionEnquiry.class_name,
                      style: Theme.of(context)
                          .textTheme
                          .headline6
                          .copyWith(fontSize: 15),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'No Of Child',
                      maxLines: 1,
                      style: Theme.of(context)
                          .textTheme
                          .headline4
                          .copyWith(fontSize: 17, fontWeight: FontWeight.w500),
                    ),
                    SizedBox(
                      height: 3.0,
                    ),
                    Text(
                      widget.admissionEnquiry.no_of_child.toString() == null
                          ? 'N/A'
                          : widget.admissionEnquiry.no_of_child.toString(),
                      style: Theme.of(context)
                          .textTheme
                          .headline6
                          .copyWith(fontSize: 15),
                    ),
                  ],
                ),
              )
            ],
          ),
          SizedBox(
            height: 5.0,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Email :',
                maxLines: 1,
                style: Theme.of(context)
                    .textTheme
                    .headline4
                    .copyWith(fontSize: 17, fontWeight: FontWeight.w500),
              ),
              SizedBox(
                width: 5.0,
              ),
              Expanded(
                child: Text(
                  widget.admissionEnquiry.email == null
                      ? 'N/A'
                      : widget.admissionEnquiry.email,
                  style: Theme.of(context)
                      .textTheme
                      .headline6
                      .copyWith(fontSize: 15),
                ),
              ),
            ],
          ),
          SizedBox(
            height: 5.0,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Phone :',
                maxLines: 1,
                style: Theme.of(context)
                    .textTheme
                    .headline4
                    .copyWith(fontSize: 17, fontWeight: FontWeight.w500),
              ),
              SizedBox(
                width: 5.0,
              ),
              Expanded(
                child: Text(
                  widget.admissionEnquiry.phone == null ||
                          widget.admissionEnquiry.phone == ''
                      ? 'N/A'
                      : widget.admissionEnquiry.phone,
                  style: Theme.of(context)
                      .textTheme
                      .headline6
                      .copyWith(fontSize: 15),
                ),
              ),
            ],
          ),
          SizedBox(
            height: 5.0,
          ),
          Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Description',
                  style: Theme.of(context)
                      .textTheme
                      .headline4
                      .copyWith(fontSize: 17, fontWeight: FontWeight.w500),
                ),
                Text(
                  widget.admissionEnquiry.description == null ||
                          widget.admissionEnquiry.description == ''
                      ? 'N/A'
                      : "${widget.admissionEnquiry.description}",
                  style: Theme.of(context)
                      .textTheme
                      .headline6
                      .copyWith(fontSize: 15),
                  softWrap: true,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 5.0,
          ),
          Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Address',
                  style: Theme.of(context)
                      .textTheme
                      .headline4
                      .copyWith(fontSize: 17, fontWeight: FontWeight.w500),
                ),
                Text(
                  widget.admissionEnquiry.description == null ||
                          widget.admissionEnquiry.description == ''
                      ? 'N/A'
                      : "${widget.admissionEnquiry.address}",
                  style: Theme.of(context)
                      .textTheme
                      .headline6
                      .copyWith(fontSize: 15),
                  softWrap: true,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 5.0,
          ),
        ],
      ),
    );
  }
}
