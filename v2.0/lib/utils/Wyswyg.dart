import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:html_editor_enhanced/html_editor.dart';

class Wyswyg extends StatefulWidget {
  @override
  State<Wyswyg> createState() => _WyswygState();
}

class _WyswygState extends State<Wyswyg> {
  HtmlEditorController controller = HtmlEditorController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text("HTML Editor in Flutter"),
          backgroundColor: Colors.redAccent,
        ),
        body: ListView(children: [
          Container(
              padding: EdgeInsets.only(top: 20, left: 20, right: 20),
              child: Column(
                children: [
                  HtmlEditor(
                    controller: controller, //required
                    htmlEditorOptions: HtmlEditorOptions(
                      autoAdjustHeight: true,
                      adjustHeightForKeyboard: true,
                      hint: "Type you Text here",
                    ),
                    htmlToolbarOptions: HtmlToolbarOptions(
                      toolbarType: ToolbarType.nativeGrid,
                    ),
                    otherOptions: OtherOptions(
                      height: 900,
                    ),
                  ),
                  ElevatedButton(
                      onPressed: () async {
                        String data = await controller.getText();
                        //controller.toggleCodeView();
                        debugPrint(data, wrapWidth: 1024);
                      },
                      child: Text("Get HTML Text"))
                ],
              )),
        ]));
  }
}
