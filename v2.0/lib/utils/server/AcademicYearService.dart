// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:developer';

// Package imports:
import 'package:flutter/src/material/dropdown.dart';
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/Fee.dart';
import '../Utils.dart';
import '../model/AcademicYear.dart';

class AcademicService {
  int _id;
  String token;
  String schoolId;

  AcademicService({this.schoolId, this.token});
  List<AcademicYearElement> acadMap = [];
  // List<double> totalMap = [];

  bool isNullOrEmpty(Object o) => o == null || "" == o;
  @override
  Future<List<AcademicYearElement>> fetchAcademicYear(
      String _schoolId, String _token, int cnt) async {
    try {
      acadMap.clear();
      print("Token");
      print(_token);
      print("SchoolId");
      print(_schoolId);
      //Utils.showToast(InfixApi.getFeesUrl(_id));
      print(InfixApi.getAcademicYear(_schoolId));
      final response = await http.get(
          Uri.parse(InfixApi.getAcademicYear(_schoolId)),
          headers: Utils.setHeader(_token.toString()));

      var jsonData = json.decode(response.body);
      print(jsonData);
      bool isSuccess = jsonData['success'];
      var data = acadFromJson(response.body);
      if (isSuccess == true && response.statusCode == 200) {
        for (var acad in data.data.acad) {
          acadMap.add(AcademicYearElement(
            title: acad.title,
            id: acad.id,
            active_status: acad.active_status,
            copyWithAcademicYearElement: acad.copyWithAcademicYearElement,
            created_at: acad.created_at,
            created_by: acad.created_by,
            endingDate: acad.endingDate,
            school_id: acad.school_id,
            startingDate: acad.startingDate,
            updated_at: acad.updated_at,
            updated_by: acad.updated_by,
            year: acad.year,
          ));

          // for (var a in data.academicYear) {
          //   acadMap.add(AcademicYear(
          //     id: a.id,
          //     year: a.year,
          //     title: a.title,
          //   ));
          //   return acadMap;
          //   // Future.value(
          //     data.map((i) => new AcademicYear.fromJson(i)).toFutureList());
          // return (jsonData['data'] as List<dynamic>)
          //     .map((AcademicYear) => AcademicYear);

          // for (var a in data.academicYear) {
          //   acadMap.add(AcademicYear(
          //     id: a.id,
          //     year: a.year,
          //     title: a.title,
          //   ));
          // }
        }

        print("AcadMap");
        print(acadMap);
        return acadMap;
      }
    } catch (e) {
      print(e);
    }
  }
}
