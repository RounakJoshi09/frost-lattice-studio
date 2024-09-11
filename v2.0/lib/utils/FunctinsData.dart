// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:infixedu/screens/AboutScreen.dart';
import 'package:infixedu/screens/Home.dart';
import 'package:infixedu/screens/Notifications.dart';
import 'package:infixedu/screens/SettingsScreen.dart';
import 'package:infixedu/screens/admin/AdminAttendanceScreen.dart';
import 'package:infixedu/screens/admin/dormitoryAndRoom/AdminAddDormitory.dart';
import 'package:infixedu/screens/admin/dormitoryAndRoom/AdminAddRoom.dart';
import 'package:infixedu/screens/admin/dormitoryAndRoom/AdminDormitoryScreen.dart';
import 'package:infixedu/screens/admin/fees/AddFeeType.dart';
import 'package:infixedu/screens/admin/fees/AdminFeeList.dart';
import 'package:infixedu/screens/admin/fees/AdminFeesHome.dart';
import 'package:infixedu/screens/admin/leave/AdminLeaveHomeScreen.dart';
import 'package:infixedu/screens/admin/library/AddLibraryBook.dart';
import 'package:infixedu/screens/admin/library/AdminAddMember.dart';
import 'package:infixedu/screens/admin/library/AdminLibraryScreen.dart';
import 'package:infixedu/screens/admin/staff/AdminStaffList.dart';
import 'package:infixedu/screens/admin/transport/AddRouteScreen.dart';
import 'package:infixedu/screens/admin/transport/AdminAddVehicle.dart';
import 'package:infixedu/screens/admin/transport/AdminTransportScreen.dart';
import 'package:infixedu/screens/admin/transport/AssignVehicle.dart';
import 'package:infixedu/screens/parent/ChildListScreen.dart';
import 'package:infixedu/screens/principal/AttendanceReportHome.dart';
import 'package:infixedu/screens/principal/noticeBoard/AddNoticeScreen.dart';
import 'package:infixedu/screens/principal/noticeBoard/ClassNoticeHome.dart';
import 'package:infixedu/screens/principal/noticeBoard/NoticeBoardHomePrincipal.dart';
import 'package:infixedu/screens/principal/noticeBoard/MyNoticeScreen.dart';
import 'package:infixedu/screens/principal/noticeBoard/TeacherNoticeHome.dart';
import 'package:infixedu/screens/principal/noticeBoard/ViewNoticeScreen.dart';
import 'package:infixedu/screens/principal/staffAttendanceReport/DailyAttendanceReport.dart';
import 'package:infixedu/screens/principal/studentAttendanceReport/StudentAttendanceReport.dart';
import 'package:infixedu/screens/receptionist/admission_enquiry/AddAdmissionQuery.dart';
import 'package:infixedu/screens/receptionist/admission_enquiry/AdmissionEnquiryList.dart';
import 'package:infixedu/screens/receptionist/admission_enquiry/AdmissionEnquiryScreen.dart';
import 'package:infixedu/screens/receptionist/gate_pass/GatePassHome.dart';
import 'package:infixedu/screens/receptionist/gate_pass/GatePassListScreen.dart';
import 'package:infixedu/screens/receptionist/gate_pass/SearchStudentScreen.dart';
import 'package:infixedu/screens/receptionist/visitors_book/AddVisitorScreen.dart';
import 'package:infixedu/screens/receptionist/visitors_book/VisitorsBookScreen.dart';
import 'package:infixedu/screens/receptionist/visitors_book/VisitorsListScreen.dart';
import 'package:infixedu/screens/student/Dormitory.dart';
import 'package:infixedu/screens/student/Fees.dart';
import 'package:infixedu/screens/student/Profile.dart';
import 'package:infixedu/screens/student/Routine.dart';
import 'package:infixedu/screens/student/StudentAttendance.dart';
import 'package:infixedu/screens/student/StudentTeacher.dart';
import 'package:infixedu/screens/student/SubjectScreen.dart';
import 'package:infixedu/screens/student/TimeLineScreen.dart';
import 'package:infixedu/screens/student/TransportScreen.dart';
import 'package:infixedu/screens/student/examination/ClassExamResult.dart';
import 'package:infixedu/screens/student/examination/ExaminationScreen.dart';
import 'package:infixedu/screens/student/examination/ScheduleScreen.dart';
import 'package:infixedu/screens/student/homework/StudentHomework.dart';
import 'package:infixedu/screens/student/leave/LeaveListStudent.dart';
import 'package:infixedu/screens/student/leave/LeaveStudentApply.dart';
import 'package:infixedu/screens/student/leave/LeaveStudentHome.dart';
import 'package:infixedu/screens/student/library/BookIssuedScreen.dart';
import 'package:infixedu/screens/student/library/BookListScreen.dart';
import 'package:infixedu/screens/student/library/LibraryScreen.dart';
import 'package:infixedu/screens/student/notice/NoticeScreen.dart';
import 'package:infixedu/screens/student/onlineExam/ActiveOnlineExamScreen.dart';
import 'package:infixedu/screens/student/onlineExam/OnlineExamResultScreen.dart';
import 'package:infixedu/screens/student/studyMaterials/StudentAssignment.dart';
import 'package:infixedu/screens/student/studyMaterials/StudentOtherDownloads.dart';
import 'package:infixedu/screens/student/studyMaterials/StudentSyllabus.dart';
import 'package:infixedu/screens/student/studyMaterials/StudyMaterialScreen.dart';
import 'package:infixedu/screens/teacher/ClassAttendanceHome.dart';
import 'package:infixedu/screens/teacher/TeacherMyAttendance.dart';
import 'package:infixedu/screens/teacher/TeacherProfile.dart';
import 'package:infixedu/screens/teacher/academic/AcademicsScreen.dart';
import 'package:infixedu/screens/teacher/academic/MySubjectScreen.dart';
import 'package:infixedu/screens/teacher/academic/SearchClassRoutine.dart';
import 'package:infixedu/screens/teacher/academic/TeacherRoutineScreen.dart';
import 'package:infixedu/screens/teacher/attendance/AttendanceScreen.dart';
import 'package:infixedu/screens/teacher/attendance/WorkingDayHome.dart';
import 'package:infixedu/screens/teacher/content/AddContentScreen.dart';
import 'package:infixedu/screens/teacher/content/ContentListScreen.dart';
import 'package:infixedu/screens/teacher/content/ContentScreen.dart';
import 'package:infixedu/screens/teacher/examination/ExaminationScreen.dart';
import 'package:infixedu/screens/teacher/examination/StudentExamAttendanceHome.dart';
import 'package:infixedu/screens/teacher/examination/StudentExamMarksHome.dart';
import 'package:infixedu/screens/teacher/homework/AddHomeworkScreen.dart';
import 'package:infixedu/screens/teacher/homework/HomeworkScreen.dart';
import 'package:infixedu/screens/teacher/homework/TeacherHomeworkListScreen.dart';
import 'package:infixedu/screens/teacher/leave/ApplyLeaveScreen.dart';
import 'package:infixedu/screens/teacher/leave/LeaveListScreen.dart';
import 'package:infixedu/screens/teacher/leave/LeaveScreen.dart';
import 'package:infixedu/screens/teacher/notice_board/AddTeacherNoticeScreen.dart';
import 'package:infixedu/screens/teacher/notice_board/NoticeBoardHomeTeacher.dart';
import 'package:infixedu/screens/teacher/students/StudentSearch.dart';
import 'package:infixedu/screens/zoom/virtual_class.dart';
import 'package:infixedu/screens/zoom/virtual_meeting.dart';
import 'package:infixedu/screens/Calender.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

import '../screens/principal/profileInformation/ProfileDashboard.dart';
import '../screens/principal/profileInformation/StaffProfileSearch.dart';
import '../screens/principal/profileInformation/StudentProfile.dart';
import '../screens/student/onlineExam/OnlineExamResultScreenNew.dart';
import '../screens/student/onlineExam/OnlineExamScreen.dart';

class AppFunction {
  static var students = [
    'Profile',
    'Fees',
    'Routine',
    // 'Assignment',
    'Study Materials',
    // 'Timeline',
    'Attendance',
    'Examination',
    'Online Exam',
    // 'Leave',
    'Notice',
    'Subjects',
    'Calendar',
    'Teacher',
    'Library',
    'Transport',
    // 'Dormitory',
    'Zoom',
    'Notifications',
    'Settings',
  ];
  static var studentIcons = [
    'assets/images/profile.png',
    'assets/images/fees_icon.png',
    'assets/images/routine.png',
    // 'assets/images/homework.png',
    'assets/images/downloads.png',
    // 'assets/images/timeline.png',
    'assets/images/attendance.png',
    'assets/images/examination.png',
    'assets/images/onlineexam.png',
    // 'assets/images/leave.png',
    'assets/images/notice.png',
    'assets/images/subjects.png',
    'assets/images/classattendane.png',
    'assets/images/teacher.png',
    'assets/images/library.png',
    'assets/images/transport.png',
    //  'assets/images/dormitory.png',
    'assets/images/zoom.png',
    'assets/images/classroutine1.png',
    'assets/images/addhw.png',
  ];
  static var students2 = [
    'Profile',
    'Fees',
    'Routine',
    // 'Assignment',
    'Study Materials',
    // 'Timeline',
    'Attendance',
    'Examination',
    'Online Exam',
    // 'Leave',
    'Notice',
    'Subjects',
    'Calendar',
    'Teacher',
    'Library',
    'Transport',
    'Dormitory',
    'Notifications',
    'Settings',
  ];
  static var studentIcons2 = [
    'assets/images/profile.png',
    'assets/images/fees_icon.png',
    'assets/images/routine.png',
    // 'assets/images/homework.png',
    'assets/images/downloads.png',
    // 'assets/images/timeline.png',
    'assets/images/attendance.png',
    'assets/images/examination.png',
    'assets/images/onlineexam.png',
    // 'assets/images/leave.png',
    'assets/images/notice.png',
    'assets/images/subjects.png',
    'assets/images/classattendane.png',
    'assets/images/teacher.png',
    'assets/images/library.png',
    'assets/images/transport.png',
    'assets/images/dormitory.png',
    'assets/images/classroutine1.png',
    'assets/images/addhw.png',
  ];

  static var teachers = [
    'Profile',
    'Students',
    'Academic',
    'Attendance',
    'Examination',
    // 'Leave',
    'Contents',
    'Notice',
    'Calendar',
    'Library',
    'Assignment',
    'Zoom',
    'About',
    'Notifications',
    'Settings',
  ];

  static var teachersIcons = [
    'assets/images/profile.png',
    'assets/images/students.png',
    'assets/images/academics.png',
    'assets/images/attendance.png',
    'assets/images/examination.png',
    // 'assets/images/leave.png',
    'assets/images/contents.png',
    'assets/images/notice.png',
    'assets/images/classattendane.png',
    'assets/images/library.png',
    'assets/images/homework.png',
    'assets/images/zoom.png',
    'assets/images/about.png',
    'assets/images/classroutine1.png',
    'assets/images/addhw.png',
  ];

  static var teachers2 = [
    'Profile',
    'Students',
    'Academic',
    'Attendance',
    'Examination'
        // 'Leave',
        'Contents',
    'Notice',
    'Calendar',
    'Library',
    'Assignment',
    'About',
    'Notifications',
    'Settings',
  ];

  static var teachersIcons2 = [
    'assets/images/profile.png',
    'assets/images/students.png',
    'assets/images/academics.png',
    'assets/images/attendance.png',
    'assets/images/examination.png',
    // 'assets/images/leave.png',
    'assets/images/contents.png',
    'assets/images/notice.png',
    'assets/images/classattendane.png',
    'assets/images/library.png',
    'assets/images/homework.png',
    'assets/images/about.png',
    'assets/images/classroutine1.png',
    'assets/images/addhw.png',
  ];
  static var receptionist = [
    'Visitors Book',
    'Admission Enquiry',
    'Gate Pass',
    'Calendar',
    'Notice Board',
  ];
  static var receptionistIcons = [
    'assets/images/profile.png',
    'assets/images/students.png',
    'assets/images/academics.png',
    'assets/images/classattendane.png',
    'assets/images/notice.png',
  ];
  static var principal = [
    'Profile',
    'Attendance Report',
    'Notice Board',
    'Notifications',
    'Calendar',
  ];
  static var principalIcons = [
    'assets/images/profile.png',
    'assets/images/attendance.png',
    'assets/images/notice.png',
    'assets/images/classroutine1.png',
    'assets/images/classattendane.png',
  ];

  static var admins = [
    'Students',
    // 'Leave',
    'Staff',
    'Dormitory',
    'Attendance',
    'Fees',
    'Contents',
    'Library',
    'Transport',
    'Zoom',
    'Settings',
  ];
  static var adminIcons = [
    'assets/images/students.png',
    // 'assets/images/leave.png',
    'assets/images/staff.png',
    'assets/images/dormitory.png',
    'assets/images/attendance.png',
    'assets/images/fees_icon.png',
    'assets/images/contents.png',
    'assets/images/library.png',
    'assets/images/transport.png',
    'assets/images/zoom.png',
    'assets/images/addhw.png',
  ];

  static var admins2 = [
    'Students',
    // 'Leave',
    'Staff',
    'Dormitory',
    'Attendance',
    'Fees',
    'Contents',
    'Library',
    'Transport',
    'Settings',
  ];
  static var adminIcons2 = [
    'assets/images/students.png',
    // 'assets/images/leave.png',
    'assets/images/staff.png',
    'assets/images/dormitory.png',
    'assets/images/attendance.png',
    'assets/images/fees_icon.png',
    'assets/images/contents.png',
    'assets/images/library.png',
    'assets/images/transport.png',
    'assets/images/addhw.png',
  ];

  static var parent = [
    'Child',
    'About',
    'Zoom',
    'Settings',
  ];
  static var parentIcons = [
    'assets/images/child.png',
    'assets/images/about.png',
    'assets/images/zoom.png',
    'assets/images/addhw.png',
  ];

  static var parent2 = [
    'Child',
    'About',
    'Settings',
  ];

  static var parentIcons2 = [
    'assets/images/child.png',
    'assets/images/about.png',
    'assets/images/addhw.png',
  ];

  static var adminTransport = [
    'Route',
    'Vehicle',
    'Assign Vehicle',
    'Transport',
  ];
  static var adminTransportIcons = [
    'assets/images/transport.png',
    'assets/images/transport.png',
    'assets/images/addhw.png',
    'assets/images/transport.png',
  ];

  static var adminDormitory = [
    'Add Dormitory',
    'Add Room',
    'Room List',
  ];
  static var adminDormitoryIcons = [
    'assets/images/addhw.png',
    'assets/images/addhw.png',
    'assets/images/dormitory.png',
  ];
  static var teacherExamination = [
    'Exam Atten',
    'Marks Register',
    'Term Atten'
  ];
  static var teacherExaminationIcons = [
    'assets/images/classattendance.png',
    'assets/images/examresult.png',
    'assets/images/addhw.png',
  ];
  static var librarys = [
    'Book List',
    'Books Issued',
  ];
  static var libraryIcons = [
    'assets/images/list.png',
    'assets/images/syllabus.png',
  ];
  static var examinations = [
    'Schedule',
    //'Result',
  ];
  static var examinationIcons = [
    'assets/images/schedule.png',
    //'assets/images/examresult.png',
  ];

  static var onlineExaminations = [
    'Active Exam',
    'Exam Result',
  ];
  static var onlineExaminationIcons = [
    'assets/images/activeexam.png',
    'assets/images/examresult.png',
  ];

  static var homework = [
    'Add Assignment',
    'List',
  ];
  static var homeworkIcons = [
    'assets/images/addhw.png',
    'assets/images/hwlist.png',
  ];

  static var zoomMeeting = [
    'Virtual Class',
    'meeting',
  ];
  static var zoomMeetingIcons = [
    'assets/images/zoom.png',
    'assets/images/hwlist.png',
  ];

  static var contents = [
    'Add Content',
    'Content List',
  ];
  static var contentsIcons = [
    'assets/images/addhw.png',
    'assets/images/hwlist.png',
  ];

  static var leaves = [
    'Apply Leave',
    'Leave List',
  ];
  static var leavesIcons = [
    'assets/images/addhw.png',
    'assets/images/hwlist.png',
  ];

  static var adminFees = [
    'Add Fee',
    'Fee List',
  ];
  static var adminFeeIcons = [
    'assets/images/fees_icon.png',
    'assets/images/hwlist.png',
  ];

  static var adminLibrary = [
    'Add Book',
    'Book List',
    'Add Member',
  ];
  static var adminLibraryIcons = [
    'assets/images/addhw.png',
    'assets/images/hwlist.png',
    'assets/images/addhw.png',
  ];

  static var academics = [
    'My Routine',
    'Class Routine',
    'Subjects',
  ];
  static var academicsIcons = [
    'assets/images/teacherroutine.png',
    'assets/images/classroutine.png',
    'assets/images/subjects.png',
  ];

  static var attendance = ['Class Atten', 'Search Atten', 'My Atten'];
  static var attendanceIcons = [
    'assets/images/classattendance.png',
    'assets/images/searchattendance.png',
    'assets/images/teacherroutine.png',

    //'assets/images/classattendance.png',
  ];

  static var downloadLists = ['Homework', 'Syllabus', 'Notes', 'Assignment'];
  static var downloadListIcons = [
    'assets/images/assignment.png',
    'assets/images/syllabus.png',
    'assets/images/downloads.png',
    'assets/images/homework.png'
  ];

  static var studentLeaves = [
    'Apply Leave',
    'Leave List',
  ];

  static var studentLeavesIcons = [
    'assets/images/addhw.png',
    'assets/images/hwlist.png',
  ];

  static var noticeBoardPrincipal = ['Add Notice', 'My Notice', 'View Notice'];

  static var noticeBoardPrincipalIcons = [
    'assets/images/addhw.png',
    'assets/images/hwlist.png',
    'assets/images/downloads.png',
  ];

  static var noticeBoardPrincipal2 = [
    'Add Notice',
    'My Notice',
    'View Notice',
    'Class Notice',
    'Teacher Notice'
  ];

  static var noticeBoardPrincipalIcons2 = [
    'assets/images/addhw.png',
    'assets/images/hwlist.png',
    'assets/images/downloads.png',
    'assets/images/students.png',
    'assets/images/staff.png',
  ];

  static var visitorsBook = ['Add Visitor', 'Visitors List'];

  static var visitorsBookIcons = [
    'assets/images/addhw.png',
    'assets/images/hwlist.png',
  ];

  static var admissionEnquiry = ['Add Enquiry', 'Enquiry List'];
  static var admissionEnquiryIcons = [
    'assets/images/addhw.png',
    'assets/images/hwlist.png',
  ];
  static var gatePassHome = ['Add Gate Pass', 'Gate Pass List'];
  static var gatePassHomeIcons = [
    'assets/images/addhw.png',
    'assets/images/hwlist.png',
  ];
  static var attendanceReport = [
    'Class',
    'Staff',
  ];
  static var attendanceReportIcons = [
    'assets/images/students.png',
    'assets/images/classattendance.png',
  ];
  static var principalProfile = [
    'Student',
    'Staff',
  ];
  static var principalProfileIcons = [
    'assets/images/students.png',
    'assets/images/classattendance.png',
  ];

  static var staffAttendanceReport = [
    'Daily',
  ];
  static var staffAttendanceReportIcons = [
    'assets/images/schedule.png',
  ];
  static void getFunctions(BuildContext context, String? rule, String? zoom,
      Map<String, bool?> showFunctions) {
    Route route;

    switch (rule) {
      case '1':
        if (zoom == '1') {
          route = MaterialPageRoute(
              builder: (context) => Home(admins, adminIcons, showFunctions));
          Navigator.pushReplacement(context, route);
        } else {
          route = MaterialPageRoute(
              builder: (context) => Home(admins2, adminIcons2, showFunctions));
          Navigator.pushReplacement(context, route);
        }
        break;
      case '2':
        if (zoom == '1') {
          route = MaterialPageRoute(
              builder: (context) =>
                  Home(students, studentIcons, showFunctions));
          Navigator.pushReplacement(context, route);
        } else {
          route = MaterialPageRoute(
              builder: (context) =>
                  Home(students2, studentIcons2, showFunctions));
          Navigator.pushReplacement(context, route);
        }
        break;
      case '3':
        if (zoom == '1') {
          route = MaterialPageRoute(
              builder: (context) => Home(parent, parentIcons, showFunctions));
          Navigator.pushReplacement(context, route);
        } else {
          route = MaterialPageRoute(
              builder: (context) => Home(parent2, parentIcons2, showFunctions));
          Navigator.pushReplacement(context, route);
        }
        break;
      case '4':
        if (zoom == '1') {
          route = MaterialPageRoute(
              builder: (context) =>
                  Home(teachers, teachersIcons, showFunctions));
          Navigator.pushReplacement(context, route);
        } else {
          route = MaterialPageRoute(
              builder: (context) =>
                  Home(teachers2, teachersIcons2, showFunctions));
          Navigator.pushReplacement(context, route);
        }
        break;
      case '5':
        route = MaterialPageRoute(
            builder: (context) => Home(students, studentIcons, showFunctions));
        Navigator.pushReplacement(context, route);

        break;
      case '7':
        route = MaterialPageRoute(
            builder: (context) =>
                Home(receptionist, receptionistIcons, showFunctions));
        Navigator.pushReplacement(context, route);

        break;
      case '9':
        route = MaterialPageRoute(
            builder: (context) =>
                Home(principal, principalIcons, showFunctions));
        Navigator.pushReplacement(context, route);

        break;
    }
  }

  static void getDashboardPage(BuildContext context, String? title,
      {var id, String? image, int? zoom, String? token, String? schoolId}) {
    switch (title) {
      case 'Profile':
        print("getDashobored $schoolId");
        Navigator.push(
            context,
            ScaleRoute(
                page: Profile(
              id: id,
              image: image,
              schoolId: schoolId,
            )));
        break;
      case 'Fees':
        Navigator.push(
            context,
            ScaleRoute(
                page: FeeScreen(id: id, schoolId: schoolId, token: token)));
        break;
      case 'Routine':
        Navigator.push(context, ScaleRoute(page: Routine(id: id)));
        break;
      case 'Assignment':
        Navigator.push(context, ScaleRoute(page: StudentHomework(id: id)));
        break;
      case 'Study Materials':
        Navigator.push(
            context,
            ScaleRoute(
                page: DownloadsHome(downloadLists, downloadListIcons, id: id)));
        break;
      case 'Leave':
        Navigator.push(
            context,
            ScaleRoute(
                page: LeaveStudentHome(
              studentLeaves,
              studentLeavesIcons,
              id: id,
              schoolId: schoolId,
            )));
        break;
      case 'Dormitory':
        Navigator.push(context, ScaleRoute(page: DormitoryScreen()));
        break;
      case 'Transport':
        Navigator.push(context, ScaleRoute(page: TransportScreen()));
        break;
      case 'Subjects':
        Navigator.push(
            context,
            ScaleRoute(
                page: SubjectScreen(
              id: id,
            )));
        break;
      case 'Teacher':
        Navigator.push(
            context,
            ScaleRoute(
                page: StudentTeacher(
              id: id,
              token: token,
            )));
        break;
      case 'Library':
        Navigator.push(
            context,
            ScaleRoute(
                page: LibraryHome(
              librarys,
              libraryIcons,
              id: id,
            )));
        break;
      case 'Zoom':
        Navigator.push(
            context,
            ScaleRoute(
                page: VirtualClassScreen(
              uid: id,
            )));
        break;
      case 'Notice':
        Navigator.push(context, ScaleRoute(page: StudentViewNoticeScreen(id)));
        break;
      case 'Timeline':
        Navigator.push(context, ScaleRoute(page: TimelineScreen(id: id)));
        break;
      case 'Examination':
        Navigator.push(
            context,
            ScaleRoute(
                page: ExaminationHome(
              examinations,
              examinationIcons,
              id: id,
              schoolId: schoolId,
            )));
        break;
      case 'Online Exam':
        Navigator.push(
            context,
            ScaleRoute(
                page: OnlineExaminationHome(
                    onlineExaminations, onlineExaminationIcons,
                    id: id, schoolId: schoolId)));
        break;
      case 'Calendar':
        Navigator.push(
            context,
            ScaleRoute(
                page: Calendar(
              id: id,
              token: token,
              schoolId: schoolId,
            )));
        break;
      case 'Attendance':
        Navigator.push(
            context,
            ScaleRoute(
                page: StudentAttendanceScreen(
              id: id,
              token: token,
              schoolId: schoolId,
            )));
        break;
      case 'Notifications':
        Navigator.push(
            context,
            ScaleRoute(
                page: NotificationsScreen(
              id: id,
            )));
        break;
      case 'Settings':
        Navigator.push(context, ScaleRoute(page: SettingScreen()));
        break;
    }
  }

  static void getReceptionistDashboard(
      BuildContext context, String? title, String? uid) {
    switch (title) {
      case 'Visitors Book':
        Navigator.push(
            context,
            ScaleRoute(
                page: VisitorsBookScreen(visitorsBook, visitorsBookIcons,
                    id: uid)));
        break;
      case 'Admission Enquiry':
        Navigator.push(
            context,
            ScaleRoute(
                page: AdmissionEnquiryScreen(
                    admissionEnquiry, admissionEnquiryIcons,
                    id: uid)));
        break;
      case 'Gate Pass':
        Navigator.push(context,
            ScaleRoute(page: GatePassHome(gatePassHome, gatePassHomeIcons)));
        break;
      case 'Calendar':
        Navigator.push(
            context,
            ScaleRoute(
                page: Calendar(
              id: uid,
            )));
        break;
      case 'Notice Board':
        Navigator.push(
            context,
            ScaleRoute(
                page: NoticeBoardHomePrincipal(
                    noticeBoardPrincipal, noticeBoardPrincipalIcons)));
        break;
    }
  }

  static void getVisitorsDashboard(BuildContext context, String? title,
      {var id}) {
    switch (title) {
      case 'Add Visitor':
        Navigator.push(context, ScaleRoute(page: AddVisitorsScreen()));
        break;
      case 'Visitors List':
        Navigator.push(context, ScaleRoute(page: VisitorsList()));
        break;
    }
  }

  static void getAdmissionEnquiryDashboard(BuildContext context, String? title,
      {var id}) {
    switch (title) {
      case 'Add Enquiry':
        Navigator.push(context, ScaleRoute(page: AddAdmissionQueryScreen()));
        break;
      case 'Enquiry List':
        Navigator.push(context, ScaleRoute(page: AdmissionEnquiryListScreen()));
        break;
    }
  }

  static void getGatePassDashboard(BuildContext context, String? title,
      {var id}) {
    switch (title) {
      case 'Add Gate Pass':
        Navigator.push(context,
            ScaleRoute(page: SearchStudentScreen(status: "gate_pass")));
        break;
      case 'Gate Pass List':
        Navigator.push(context, ScaleRoute(page: GatePassListScreen()));
        break;
    }
  }

  static void getAdminDashboardPage(
      BuildContext context, String? title, String? uid) {
    switch (title) {
      case 'Students':
        Navigator.push(context, ScaleRoute(page: StudentSearch()));
        break;
      case 'Fees':
        Navigator.push(
            context, ScaleRoute(page: AdminFeesHome(adminFees, adminFeeIcons)));
        break;
      case 'Library':
        Navigator.push(
            context,
            ScaleRoute(
                page: AdminLibraryHome(adminLibrary, adminLibraryIcons)));
        break;
      case 'Attendance':
        Navigator.push(
            context,
            ScaleRoute(
                page: AdminAttendanceHomeScreen(attendance, attendanceIcons)));
        break;
      case 'Transport':
        Navigator.push(
            context,
            ScaleRoute(
                page: AdminTransportHome(adminTransport, adminTransportIcons)));
        break;
      case 'Staff':
        Navigator.push(context, ScaleRoute(page: AdminStaffList()));
        break;
      case 'Contents':
        Navigator.push(context,
            ScaleRoute(page: ContentHomeScreen(contents, contentsIcons)));
        break;
      case 'Dormitory':
        Navigator.push(
            context,
            ScaleRoute(
                page: AdminDormitoryHome(adminDormitory, adminDormitoryIcons)));
        break;
      case 'Leave':
        Navigator.push(context, ScaleRoute(page: LeaveAdminHomeScreen()));
        break;
      case 'Settings':
        Navigator.push(context, ScaleRoute(page: SettingScreen()));
        break;
      case 'Zoom':
        Navigator.push(
            context,
            ScaleRoute(
                page: VirtualMeetingScreen(
              uid: uid,
            )));
        break;
    }
  }

  static void getSaasAdminDashboardPage(
      BuildContext context, String? title, String? uid) {
    switch (title) {
      case 'Students':
        Navigator.push(context, ScaleRoute(page: StudentSearch()));
        break;
      case 'Fees':
        Navigator.push(
            context, ScaleRoute(page: AdminFeesHome(adminFees, adminFeeIcons)));
        break;
      case 'Library':
        Navigator.push(
            context,
            ScaleRoute(
                page: AdminLibraryHome(adminLibrary, adminLibraryIcons)));
        break;
      case 'Attendance':
        Navigator.push(
            context,
            ScaleRoute(
                page: AttendanceHomeScreen(attendance, attendanceIcons)));
        break;
      case 'Contents':
        Navigator.push(context,
            ScaleRoute(page: ContentHomeScreen(contents, contentsIcons)));
        break;
      case 'Transport':
        Navigator.push(
            context,
            ScaleRoute(
                page: AdminTransportHome(adminTransport, adminTransportIcons)));
        break;
      case 'Staff':
        Navigator.push(context, ScaleRoute(page: AdminStaffList()));
        break;
      case 'Dormitory':
        Navigator.push(
            context,
            ScaleRoute(
                page: AdminDormitoryHome(adminDormitory, adminDormitoryIcons)));
        break;
      case 'Leave':
        Navigator.push(context, ScaleRoute(page: LeaveAdminHomeScreen()));
        break;
      case 'Settings':
        Navigator.push(context, ScaleRoute(page: SettingScreen()));
        break;
      case 'Zoom':
        Navigator.push(
            context,
            ScaleRoute(
                page: VirtualMeetingScreen(
              uid: uid,
            )));
        break;
    }
  }

  static void getAdminFeePage(BuildContext context, String? title) {
    switch (title) {
      case 'Add Fee':
        Navigator.push(context, ScaleRoute(page: AddFeeType()));
        break;
      case 'Fee List':
        Navigator.push(context, ScaleRoute(page: AdminFeeListView()));
        break;
    }
  }

  static void getAdminLibraryPage(BuildContext context, String? title) {
    switch (title) {
      case 'Add Book':
        Navigator.push(context, ScaleRoute(page: AddAdminBook()));
        break;
      case 'Add Member':
        Navigator.push(context, ScaleRoute(page: AddMember()));
        break;
      case 'Book List':
        Navigator.push(context, ScaleRoute(page: BookListScreen()));
        break;
    }
  }

  static void getAdminDormitoryPage(BuildContext context, String? title) {
    switch (title) {
      case 'Room List':
        Navigator.push(context, ScaleRoute(page: DormitoryScreen()));
        break;
      case 'Add Room':
        Navigator.push(context, ScaleRoute(page: AddRoom()));
        break;
      case 'Add Dormitory':
        Navigator.push(context, ScaleRoute(page: AddDormitory()));
        break;
    }
  }

  static void getAdminTransportPage(BuildContext context, String? title) {
    switch (title) {
      case 'Route':
        Navigator.push(context, ScaleRoute(page: AddRoute()));
        break;
      case 'Vehicle':
        Navigator.push(context, ScaleRoute(page: AddVehicle()));
        break;
      case 'Assign Vehicle':
        Navigator.push(context, ScaleRoute(page: AssignVehicle()));
        break;
      case 'Transport':
        Navigator.push(context, ScaleRoute(page: TransportScreen()));
        break;
    }
  }

  static void getTeacherDashboardPage(
      BuildContext context, String? title, String? uid, String? schoolId) {
    switch (title) {
      case 'Profile':
        Navigator.push(context, ScaleRoute(page: TeacherProfile()));
        break;
      case 'Students':
        Navigator.push(context, ScaleRoute(page: StudentSearch()));
        break;
      case 'Academic':
        Navigator.push(context,
            ScaleRoute(page: AcademicHomeScreen(academics, academicsIcons)));
        break;
      case 'Attendance':
        Navigator.push(
            context,
            ScaleRoute(
                page: AttendanceHomeScreen(attendance, attendanceIcons)));
        break;
      case 'Examination':
        Navigator.push(
            context,
            ScaleRoute(
                page: ExaminationHomeScreen(
                    teacherExamination, teacherExaminationIcons)));

        break;
      case 'Assignment':
        Navigator.push(context,
            ScaleRoute(page: HomeworkHomeScreen(homework, homeworkIcons)));
        break;
      case 'Calendar':
        Navigator.push(
            context,
            ScaleRoute(
                page: Calendar(
              id: uid,
              schoolId: schoolId,
            )));
        break;
      case 'Contents':
        Navigator.push(context,
            ScaleRoute(page: ContentHomeScreen(contents, contentsIcons)));
        break;
      // case 'Leave':
      //   Navigator.push(context,
      //       ScaleRoute(page: LeaveHomeScreen(leaves, leavesIcons, schoolId)));
      //   break;
      case 'Library':
        Navigator.push(context, ScaleRoute(page: BookListScreen()));
        break;
      case 'Notice':
        Navigator.push(
            context,
            ScaleRoute(
                page: NoticeBoardHomeTeacher(
                    noticeBoardPrincipal, noticeBoardPrincipalIcons)));
        break;
      case 'About':
        Navigator.push(context, ScaleRoute(page: AboutScreen()));
        break;
      case 'Notifications':
        Navigator.push(
            context,
            ScaleRoute(
                page: NotificationsScreen(
              id: uid,
            )));
        break;
      case 'Settings':
        Navigator.push(context, ScaleRoute(page: SettingScreen()));
        break;
      case 'Zoom':
        Navigator.push(
            context,
            ScaleRoute(
                page: VirtualMeetingScreen(
              uid: uid,
            )));
        break;
    }
  }

  static void getParentDashboardPage(
      BuildContext context, String? title, String? uid) {
    switch (title) {
      case 'Child':
        Navigator.push(context, ScaleRoute(page: ChildListScreen(id: uid)));
        break;
      case 'About':
        Navigator.push(context, ScaleRoute(page: AboutScreen()));
        break;
      case 'Settings':
        Navigator.push(context, ScaleRoute(page: SettingScreen()));
        break;
      case 'Calendar':
        Navigator.push(
            context,
            ScaleRoute(
                page: Calendar(
              id: uid,
            )));
        break;
      case 'Zoom':
        Navigator.push(
            context,
            ScaleRoute(
                page: VirtualMeetingScreen(
              uid: uid,
            )));
        break;
    }
  }

  static void getPrincipalDashboardPage(
      BuildContext context, String? title, String? uid, String? schoolId) {
    switch (title) {
      case 'Attendance Report':
        Navigator.push(
            context,
            ScaleRoute(
                page: AttendanceReportHome(
                    attendanceReport, attendanceReportIcons)));
        break;
      case 'Profile':
        Navigator.push(
            context,
            ScaleRoute(
                page:
                    ProfileDashboard(principalProfile, principalProfileIcons)));
        break;
      case 'Notice Board':
        Navigator.push(
            context,
            ScaleRoute(
                page: NoticeBoardHomePrincipal(
                    noticeBoardPrincipal2, noticeBoardPrincipalIcons2)));
        break;
      case 'Notifications':
        Navigator.push(
            context,
            ScaleRoute(
                page: NotificationsScreen(
              id: uid,
            )));
        break;
      case 'Calendar':
        Navigator.push(
            context,
            ScaleRoute(
                page: Calendar(
              id: uid,
              schoolId: schoolId,
            )));
        break;
      case 'Settings':
        Navigator.push(context, ScaleRoute(page: SettingScreen()));
        break;
    }
  }

  static void getTeacherNoticeBoardDashboard(
      BuildContext context, String? title) {
    switch (title) {
      case 'Add Notice':
        Navigator.push(context, ScaleRoute(page: AddTeacherNoticeScreen()));
        break;
      case 'My Notice':
        Navigator.push(context, ScaleRoute(page: MyNoticeScreen()));
        break;
      case 'View Notice':
        Navigator.push(context, ScaleRoute(page: ViewNoticeScreen()));
        break;
    }
  }

  static void getTeacherExaminationDashboardPage(
      BuildContext context, String? title) {
    switch (title) {
      case 'Exam Atten':
        Navigator.push(context, ScaleRoute(page: StudentExamAttendanceHome()));
        break;
      case 'Marks Register':
        Navigator.push(context, ScaleRoute(page: StudentExamMarksHome()));
        break;
      case 'Term Atten':
        Navigator.push(context, ScaleRoute(page: WorkingDayHome()));
        break;
      // case 'Sub Atten':
      //   Navigator.push(context, ScaleRoute(page: SubAttendanceHome()));
      //   break;
    }
  }

  static void getAttendanceReportDashboard(
      BuildContext context, String? title) {
    switch (title) {
      case 'Class':
        Navigator.push(context, ScaleRoute(page: StudentAttendanceReport()));
        break;
      case 'Staff':
        Navigator.push(context, ScaleRoute(page: DailyAttendanceReport()));
        break;
    }
  }

  static void getPrincipalNoticeBoardDashboard(
      BuildContext context, String? title) {
    switch (title) {
      case 'Add Notice':
        Navigator.push(context, ScaleRoute(page: AddNoticeScreen()));
        break;
      case 'My Notice':
        Navigator.push(context, ScaleRoute(page: MyNoticeScreen()));
        break;
      case 'View Notice':
        Navigator.push(context, ScaleRoute(page: ViewNoticeScreen()));
        break;
      case 'Class Notice':
        Navigator.push(context, ScaleRoute(page: ClassNoticeHome()));
        break;
      case 'Teacher Notice':
        Navigator.push(context, ScaleRoute(page: TeacherNoticeHome()));
        break;
    }
  }

  static void getPrincipalProfileDashboard(
      BuildContext context, String? title) {
    switch (title) {
      case 'Student':
        Navigator.push(
            context, ScaleRoute(page: StudentProfileSearch(status: 'search')));
        break;
      case 'Staff':
        Navigator.push(context, ScaleRoute(page: StaffProfileSearch()));
        break;
    }
  }

  static void getStaffAttendanceDashboard(BuildContext context, String? title) {
    switch (title) {
      case 'Daily':
        Navigator.push(context, ScaleRoute(page: DailyAttendanceReport()));
        break;
      case 'Monthly':
        Navigator.push(context, ScaleRoute(page: StudentExamMarksHome()));
        break;
    }
  }

  static void getAttendanceDashboardPage(BuildContext context, String? title) {
    switch (title) {
      case 'Class Atten':
        Navigator.push(context, ScaleRoute(page: StudentAttendanceHome()));
        break;
      case 'Search Atten':
        Navigator.push(
            context,
            ScaleRoute(
                page: StudentSearch(
              status: 'attendance',
            )));
        break;
      case 'My Atten':
        Navigator.push(context, ScaleRoute(page: TeacherAttendanceScreen()));
        break;

      // case 'Sub Atten':
      //   Navigator.push(context, ScaleRoute(page: SubAttendanceHome()));
      //   break;
    }
  }

  static void getAdminAttendanceDashboardPage(
      BuildContext context, String? title) {
    switch (title) {
      case 'Class Atten':
        Navigator.push(context, ScaleRoute(page: StudentAttendanceHome()));
        break;
      case 'Search Atten':
        Navigator.push(
            context,
            ScaleRoute(
                page: StudentSearch(
              status: 'attendance',
            )));
        break;
    }
  }

  static void getAcademicDashboardPage(BuildContext context, String? title) {
    switch (title) {
      case 'Subjects':
        Navigator.push(context, ScaleRoute(page: MySubjectScreen()));
        break;
      case 'Class Routine':
        Navigator.push(context, ScaleRoute(page: SearchRoutineScreen()));
        break;
      case 'My Routine':
        Navigator.push(context, ScaleRoute(page: TeacherMyRoutineScreen()));
        break;
    }
  }

  static void getLibraryDashboardPage(BuildContext context, String? title,
      {var id}) {
    switch (title) {
      case 'Book List':
        Navigator.push(context, ScaleRoute(page: BookListScreen()));
        break;
      case 'Books Issued':
        Navigator.push(
            context,
            ScaleRoute(
                page: BookIssuedScreen(
              id: id,
            )));
        break;
    }
  }

  static void getHomeworkDashboardPage(BuildContext context, String? title) {
    switch (title) {
      case 'List':
        Navigator.push(context, ScaleRoute(page: TeacherHomework()));
        break;
      case 'Add Assignment':
        Navigator.push(context, ScaleRoute(page: AddHomeworkScrren()));
        break;
    }
  }

  static void getContentDashboardPage(BuildContext context, String? title) {
    switch (title) {
      case 'Content List':
        Navigator.push(context, ScaleRoute(page: ContentListScreen()));
        break;
      case 'Add Content':
        Navigator.push(context, ScaleRoute(page: AddContentScreeen()));
        break;
    }
  }

  static void getLeaveDashboardPage(
      BuildContext context, String? title, String? schoolId) {
    switch (title) {
      case 'Leave List':
        Navigator.push(context, ScaleRoute(page: LeaveListScreen()));
        break;
      case 'Apply Leave':
        Navigator.push(
            context, ScaleRoute(page: ApplyLeaveScreen(schoolId: schoolId)));
        break;
    }
  }

  static void getExaminationDashboardPage(BuildContext context, String? title,
      {var id, String? schoolId}) {
    switch (title) {
      case 'Schedule':
        Navigator.push(
            context,
            ScaleRoute(
                page: ScheduleScreen(
              id: id,
              schoolId: schoolId,
            )));
        break;
      case 'Result':
        Navigator.push(
            context,
            ScaleRoute(
                page: ClassExamResultScreen(
              id: id,
              schoolId: schoolId,
            )));
        break;
    }
  }

  static void getDownloadsDashboardPage(BuildContext context, String? title,
      {var id}) {
    switch (title) {
      case 'Homework':
        Navigator.push(
            context,
            ScaleRoute(
                page: StudentAssignment(
              id: id,
            )));
        break;
      case 'Syllabus':
        Navigator.push(
            context,
            ScaleRoute(
                page: StudentSyllabus(
              id: id,
            )));
        break;
      case 'Notes':
        Navigator.push(
            context,
            ScaleRoute(
                page: StudentOtherDownloads(
              id: id,
            )));
        break;
      case 'Assignment':
        Navigator.push(context, ScaleRoute(page: StudentHomework(id: id)));
        break;
    }
  }

  static void getStudentLeaveDashboardPage(BuildContext context, String? title,
      {var id, var schoolId}) {
    print("getStudentLeaveDashboardPage $schoolId");
    switch (title) {
      case 'Apply Leave':
        Navigator.push(
            context, ScaleRoute(page: LeaveStudentApply(id, schoolId)));
        break;
      case 'Leave List':
        Navigator.push(context,
            ScaleRoute(page: LeaveListStudent(id: id, schoolId: schoolId)));
        break;
    }
  }

  static void getOnlineExaminationDashboardPage(
      BuildContext context, String? title,
      {var id, var schoolId}) {
    switch (title) {
      case 'Active Exam':
        Navigator.push(
            context,
            ScaleRoute(
                page: ActiveOnlineExamScreen(id: id, schoolId: schoolId)));
        break;
      case 'Exam Result':
        Navigator.push(
            context,
            ScaleRoute(
                page: OnlineExamResultScreenNew(id: id, schoolId: schoolId)));
        break;
    }
  }

  static String getContentType(String ctype) {
    String type = '';
    switch (ctype) {
      case 'as':
        type = 'assignment';
        break;
      case 'st':
        type = 'study material';
        break;
      case 'sy':
        type = 'syllabus';
        break;
      case 'ot':
        type = 'others download';
        break;
      case 'cn':
        type = 'class notes';
        break;
    }
    return type;
  }

  static var weeks = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    // 'Sunday',
  ];

  //formet time
  static String getAmPm(String time) {
    var parts = time.split(":");
    String part1 = parts[0];
    String part2 = parts[1];

    int hr = int.parse(part1);
    int min = int.parse(part2);

    if (hr <= 12) {
      if (hr == 10 || hr == 11 || hr == 12) {
        return "$hr:$min" + "am";
      }
      return "0$hr:$min" + "am";
    } else {
      hr = hr - 12;
      return "0$hr:$min" + "pm";
    }
  }

  static String getExtention(String url) {
    var parts = url.split("/");
    return parts[parts.length - 1];
  }

  //return day of month
  static String getDay(String date) {
    var parts = date.split("-");
    return parts[parts.length - 1];
  }
}
