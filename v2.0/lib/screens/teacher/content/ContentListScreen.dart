// Dart imports:
import 'dart:convert';
// Flutter imports:
import 'package:flutter/widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/Content.dart';
import 'package:infixedu/utils/widget/Content_row.dart';

class ContentListScreen extends StatefulWidget {
  @override
  _ContentListScreenState createState() => _ContentListScreenState();
}

class _ContentListScreenState extends State<ContentListScreen> {
  Future<ContentList>? contents;
  String? filterTerm;
  final GlobalKey<AnimatedListState> _listKey = GlobalKey();
  List<Content>? filteredList;
  List<Content>? contentList;
  String? _token;
  String? _school_id;
  int? filteredListLength;

  @override
  void initState() {
    super.initState();
    Utils.getStringValue('schoolId').then((value) {
      _school_id = value;
    });
    Utils.getStringValue('token').then((value) {
      _token = value;
      Utils.getStringValue('id').then((value) {
        contents = fetchContent(value);
        contents?.then((value) {
          setState(() {
            contentList = value.contentLists;
            filteredList = contentList;
            filteredListLength = filteredList!.length;
          });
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
          appBar: CustomAppBarWidget(
            title: 'Contents',
          ),
          backgroundColor: Colors.white,
          body: contentList != null && filteredList != null
              ? Column(
                  children: [
                    DropdownButton<String>(
                      hint: Text("FILTER BY SUBJECT"),
                      value: filterTerm,
                      onChanged: (String? newValue) {
                        setState(() {
                          filterTerm = newValue;
                        });
                        List<Content> filteredListTmp = contentList!;
                        if (filterTerm != null &&
                            filterTerm!.isNotEmpty &&
                            filterTerm != 'SHOW ALL') {
                          filteredListTmp = contentList!
                              .where((content) =>
                                  content.subjectName == filterTerm)
                              .toList();
                          setState(() {
                            filteredList = filteredListTmp;
                            filteredListLength = filteredList!.length;
                          });
                        } else {
                          setState(() {
                            filteredList = contentList;
                            filteredListLength = filteredList!.length;
                          });
                        }
                      },
                      items: ['SHOW ALL', ...getUniqueSubjects(contentList!)]
                          .map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                    ),
                    Expanded(
                      child: AnimatedList(
                        key: _listKey,
                        initialItemCount: filteredList!.length,
                        itemBuilder: (context, index, animation) {
                          return index < filteredList!.length
                              ? ContentRow(
                                  filteredList![index],
                                  animation,
                                  onPressed: () async {
                                    //snapshot.data.contents.removeAt(index);
                                    Utils.showToast(
                                        '${filteredList![index].title} deleted');
                                    _removeItem(index, filteredList!);
                                  },
                                  token: _token,
                                )
                              : Container();
                        },
                      ),
                    ),
                  ],
                )
              : Center(
                  child: CupertinoActivityIndicator(),
                )),
    );
  }

  void _removeItem(int index, List<Content> cList) {
    int removeIndex = index;
    Content removeItem = cList.removeAt(removeIndex);
    setState(() {
      filteredList = cList;
    });
    // AnimatedListRemovedItemBuilder builder = (context, animation) {
    //   return ContentRow(removeItem, animation, index: index);
    // };
    // _listKey.currentState!.removeItem(removeIndex, builder);
  }

  Future<ContentList> fetchContent(String? id) async {
    print(InfixApi.getAllContent(_school_id, id));
    final response = await http.get(
        Uri.parse(InfixApi.getAllContent(_school_id, id)),
        headers: Utils.setHeader(_token));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return ContentList.fromJson(jsonData["data"]["uploadContents"]);
    } else {
      throw Exception('failed to load');
    }
  }

  List<String> getUniqueSubjects(List<Content> contentLists) {
    return contentLists.map((content) => content.subjectName!).toSet().toList();
  }
}
