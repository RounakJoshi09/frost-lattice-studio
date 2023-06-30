// Dart imports:
import 'dart:async';
import 'dart:convert';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/InfixMap.dart';

class About {
  List<InfixMap> infixMap = [];
  // static String _token;

  Future<List<InfixMap>> fetchAboutServices(
      String? token, String? schoolId) async {
    infixMap.clear();
    print(Uri.parse(InfixApi.generalSetting(schoolId)));
    final response = await http.get(
        Uri.parse(InfixApi.generalSetting(schoolId)),
        headers: Utils.setHeader(token.toString()));
    print(response.statusCode);
    var jsonData = json.decode(response.body);
    print(jsonData);
    var data = jsonData["data"];

    infixMap.add(InfixMap('Id', data["id"].toString()));
    infixMap.add(InfixMap('SchoolName', data["school_name"]));
    infixMap.add(InfixMap('SchoolTitle', data["site_title"]));
    infixMap.add(InfixMap('SchoolCode', data["school_code"]));
    infixMap.add(InfixMap('Address', data["address"]));
    infixMap.add(InfixMap('Phone', data["phone"]));
    infixMap.add(InfixMap('Email', data["email"]));
    infixMap.add(InfixMap('Logo', data["logo"]));
    infixMap.add(InfixMap('Favicon', data["favicon"]));
    infixMap.add(InfixMap('SessionYear', data["session_year"]));
    infixMap.add(InfixMap('CopyrightText', data["copyright_text"]));
    infixMap.add(InfixMap('WebsiteUrl', data["website_url"]));
    infixMap.add(InfixMap('SessionId', data["session_id"].toString()));
    infixMap.add(InfixMap('SchoolId', data["school_id"].toString()));
    infixMap.add(InfixMap('AffiliationCode', data["affiliation_code"]));

    return infixMap;
  }

  static Future<int?> phonePermission(token) async {
    final response = await http.get(Uri.parse(InfixApi.currentPermission),
        headers: Utils.setHeader(token.toString()));
    var jsonData = json.decode(response.body);
    int? no = jsonData['data']['phone_number_privacy'];
    return no;
  }
}
