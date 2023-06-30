class MarksEntry {
  int? id;
  String? examTitle;
  dynamic examMarks;
  MarksEntry({this.examMarks, this.examTitle, this.id});

  factory MarksEntry.fromJson(Map<String, dynamic> json) {
    return MarksEntry(
      examMarks: json['exam_mark'],
      examTitle: json['exam_title'],
      id: json['id'],
    );
  }
}

class MarksEntryList {
  List<MarksEntry> marksEntries;
  MarksEntryList(this.marksEntries);
  factory MarksEntryList.fromJson(List<dynamic> json) {
    List<MarksEntry> marksEntryList;
    marksEntryList = json.map((e) => MarksEntry.fromJson(e)).toList();
    marksEntryList.sort((a, b) {
      return a.id!.compareTo(b.id!);
    });
    return MarksEntryList(marksEntryList);
  }
}
