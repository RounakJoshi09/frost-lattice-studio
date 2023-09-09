// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/BookIssued.dart';
import 'package:infixedu/utils/widget/BookIssuedRow.dart';

// ignore: must_be_immutable
class BookIssuedScreen extends StatefulWidget {
  var id;

  BookIssuedScreen({this.id});

  @override
  _BookIssuedScreenState createState() => _BookIssuedScreenState();
}

class _BookIssuedScreenState extends State<BookIssuedScreen> {
  Future<BookIssuedList>? bookList;

  String? _token;
  String? _schoolId;
  @override
  void initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;
    });
    Utils.getStringValue('schoolId').then((value) {
      _schoolId = value;
    });
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Utils.getStringValue('id').then((value) {
      setState(() {
        bookList = getIssuedBooks(
            widget.id != null ? int.parse(widget.id) : int.parse(value!),
            _schoolId);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
   SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Color.fromARGB(
          255, 255, 190, 0), //or set color with: Color(0xFF0000FF)
    ));
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    systemNavigationBarColor: Color.fromARGB(255, 255, 213, 88),
  ));

    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(title: 'Book Issued'),
        backgroundColor: Colors.white,
        body: FutureBuilder<BookIssuedList>(
          future: bookList,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              if (snapshot.data!.bookIssues.length > 0) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ListView.builder(
                    itemCount: snapshot.data!.bookIssues.length,
                    itemBuilder: (context, index) {
                      return BookListRow(snapshot.data!.bookIssues[index]);
                    },
                  ),
                );
              } else {
                return Utils.noDataWidget();
              }
            } else {
              return Center(child: CupertinoActivityIndicator());
            }
          },
        ),
      ),
    );
  }

  Future<BookIssuedList> getIssuedBooks(int id, String? schoolId) async {
    print(InfixApi.getStudentIssuedBook(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getStudentIssuedBook(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));

    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      return BookIssuedList.fromJson(jsonData['data']['issueBooks']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
