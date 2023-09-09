// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/Book.dart';
import 'package:infixedu/utils/widget/BookRowLayout.dart';

class BookListScreen extends StatefulWidget {
  @override
  _BookListState createState() => _BookListState();
}

class _BookListState extends State<BookListScreen> {
  Future<BookList>? books;
  String? _token;
  String searchText = "";
  TextEditingController _textController = TextEditingController();
  @override
  void initState() {
    super.initState();
    Utils.getStringValue('token').then((value) {
      _token = value;
      Utils.getStringValue('schoolId').then((value) {
        setState(() {
          books = getAllBooks(value);
        });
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
        appBar: CustomAppBarWidget(title: 'Book List'),
        backgroundColor: Colors.white,
        body: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    searchText = value.toLowerCase();
                  });
                },
                decoration: InputDecoration(
                  labelText: 'Search',
                  suffixIcon: Icon(Icons.search),
                ),
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: FutureBuilder<BookList>(
                  future: books,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      if (snapshot.data!.books.length > 0) {
                        int f = 0;
                        return ListView.builder(
                          itemCount: snapshot.data!.books.length,
                          itemBuilder: (context, index) {
                            if (searchText == "" && f == 0) {
                              f = 1;
                              return Center(
                                  child: Text('Type Book Name',
                                      style: TextStyle(
                                        fontFamily: 'poppins',
                                        fontSize: ScreenUtil().setSp(16.0),
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF415094),
                                      )));
                            } else if (f == 0) {
                              if (snapshot.data!.books[index].title!
                                  .toLowerCase()
                                  .contains(searchText)) {
                                return BookListRow(snapshot.data!.books[index]);
                              } else {
                                return Container(
                                  width: 2,
                                );
                              }
                            }
                            return Container();
                          },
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
            ),
          ],
        ),
      ),
    );
  }

  Future<BookList> getAllBooks(String? schoolId) async {
    print(Uri.parse(InfixApi.bookList(schoolId)));
    final response = await http.get(Uri.parse(InfixApi.bookList(schoolId)),
        headers: Utils.setHeader(_token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);

      print(jsonData);
      return BookList.fromJson(jsonData['data']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
