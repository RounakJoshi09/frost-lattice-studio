// Dart imports:
import 'dart:async';
import 'dart:convert';

// Package imports:
import 'package:age/age.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

// Project imports:
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/InfixMap.dart';

class ProfileService {
  String email;
  String password;
  String id;
  String schoolId;
  String token;

  ProfileService(
      {this.email, this.password, this.id, this.schoolId, this.token});

  List<InfixMap> infixMap = [];

  Future<List<InfixMap>> fetchPersonalServices(
      int index, String schoolId) async {
    infixMap.clear();
    print("SchoolID");
    print(schoolId);

    print(InfixApi.getChildren(id, schoolId));
    String uri = null;

    final response = await http.get(
        Uri.parse(id == null
            ? InfixApi.login(email, password)
            : InfixApi.getChildren(id, schoolId)),
        headers: id == null ? null : Utils.setHeader(token.toString()));

    print("ProfileService");
    print(response.statusCode);
    print(response.body);
    var jsonData = json.decode(response.body);
    print(jsonData);
    var details = jsonData['data']['userDetails'];
    print(details);
    var religion = jsonData['data']['religion'];
    var blood = jsonData['data']['blood_group'];
    var transport = jsonData['data']['transport'];
    String dob = details['date_of_birth'];
    String replaced = dob.replaceAll('-', '/');
    var formatted = DateFormat('y/M/d').parse(replaced);
    DateTime birthday =
        DateTime(formatted.year, formatted.month, formatted.day);
    DateTime today = DateTime.now();
    AgeDuration age;
    age = Age.dateDifference(
        fromDate: birthday, toDate: today, includeToDate: false);
    // print(age.years);
    switch (index) {
      case 0:
        infixMap.add(
            InfixMap('Date of birth', details['date_of_birth'].toString()));
        infixMap.add(InfixMap('Age', '${age.years.toString()} years'));
        infixMap.add(InfixMap(
            'Date Of Admission',
            details['admission_date'] != null
                ? details['admission_date']
                : null));
        infixMap.add(InfixMap('Phone number', details['mobile'].toString()));
        infixMap.add(InfixMap('Email address',
            details['email'] != null ? details['email'].toString() : "NA"));
        infixMap.add(
            InfixMap('Present address', details['current_address'].toString()));
        infixMap.add(InfixMap(
            'Permanent address', details['permanent_address'].toString()));
        infixMap.add(InfixMap('Caste', details['caste']));
        // infixMap
        //     .add(InfixMap('Blood group', blood != null ? blood['name'] : null));
        infixMap.add(InfixMap(
            'Category',
            details['student_category_id'] == 1
                ? "OBC"
                : details['student_category_id'] == 2
                    ? "GENERAL"
                    : details['student_category_id'] == 3
                        ? "SC"
                        : details['student_category_id'] == 4
                            ? "ST"
                            : details['student_category_id'] == 5
                                ? "SC"
                                : "NA"));
        break;
      case 1:
        details['fathers_photo'] != null
            ? infixMap
                .add(InfixMap('Fathers\'s Photo', details['fathers_photo']))
            : infixMap.add(InfixMap(
                'Fathers\'s Photo', "https://i.imgur.com/7PqjiH7.jpg"));
        infixMap.add(InfixMap('Father\'s name', details['fathers_name']));
        infixMap.add(InfixMap('Father\'s phone', details['fathers_mobile']));
        infixMap.add(
            InfixMap('Father\'s occupation', details['fathers_occupation']));
        details['mothers_photo'] != null
            ? infixMap
                .add(InfixMap('Mothers\'s Photo', details['mothers_photo']))
            : infixMap.add(InfixMap(
                'Mothers\'s Photo', "https://i.imgur.com/7PqjiH7.jpg"));
        infixMap.add(InfixMap('Mother\'s name', details['mothers_name']));
        infixMap.add(InfixMap('Mother\'s phone', details['mothers_mobile']));
        infixMap.add(
            InfixMap('Mother\'s occupation', details['mothers_occupation']));
        details['guardians_photo'] != null
            ? infixMap
                .add(InfixMap('Guardians\'s Photo', details['guardians_photo']))
            : infixMap.add(InfixMap(
                'Guardians\'s Photo', "https://i.imgur.com/7PqjiH7.jpg"));
        infixMap.add(InfixMap('Guardian\'s name', details['guardians_name']));
        infixMap.add(InfixMap('Guardian\'s email', details['guardians_email']));
        infixMap.add(InfixMap(
            'Guardian\'s occupation', details['guardians_occupation']));
        infixMap
            .add(InfixMap('Guardian\'s phone', details['guardians_mobile']));
        infixMap.add(
            InfixMap('Guardian\'s relation', details['guardians_relation']));
        break;
      case 2:
        if (transport != null) {
          infixMap.add(InfixMap('Driver\'s name', transport['driver_name']));
          infixMap.add(InfixMap('Car no', transport['vehicle_no']));
          infixMap.add(InfixMap('Car model', transport['vehicle_model']));
          infixMap.add(InfixMap('Car info', transport['note']));
        }
        break;
      case 3:
        infixMap.add(InfixMap('Height', details['height'] + '(inch)'));
        infixMap.add(InfixMap('Weight', details['weight'] + '(kg)'));

        infixMap.add(InfixMap('National ID', details['national_id_no']));
        infixMap.add(InfixMap('Local ID', details['local_id_no']));
        infixMap.add(InfixMap('Bank Name', details['bank_name']));
        infixMap.add(InfixMap('Bank Account ', details['bank_account_no']));
        break;
      case 4:
        infixMap.add(InfixMap('name', details['full_name']));
        infixMap.add(InfixMap('section_name', details['section_name']));
        infixMap.add(InfixMap('class_name', details['class_name']));
        infixMap.add(InfixMap('roll_no', details['roll_no'].toString()));
        infixMap.add(InfixMap('adm', details['admission_no'].toString()));
        break;
      case 5:
        infixMap.add(InfixMap('first_name', details['first_name']));
        infixMap.add(InfixMap('last_name', details['last_name']));
        infixMap.add(InfixMap('full_name', details['full_name']));
        infixMap.add(InfixMap('contact_number', details['mobile'].toString()));
        infixMap.add(InfixMap('email',
            details['email'] != null ? details['email'].toString() : "NA"));
        infixMap
            .add(InfixMap('address', details['permanent_address'].toString()));
        break;
    }

    //Utils.showToast(infixMap[0].key+' '+infixMap[0].value);

    return infixMap;
  }
}
