class InfixApi {
  // static String root = "http://192.168.59.18:8000" + '/';
  static String root = "https://eduwhiz.in" + '/';

  static String baseApi = root + 'api/';

  // static String uploadHomework = baseApi + "add-homework";

  static String studentDormitoryList = baseApi + "student-dormitory";

  //static String bookList = baseApi + "book-list";
  static String adminFeeList = baseApi + "fees-group";

  // static String uploadContent = baseApi + "teacher-upload-content";
  static String currentPermission = baseApi + "privacy-permission-status";
  static String createVirtualClass = "zoom/create-virtual-class";
  static String createVirtualClassUrl = "zoom-class-room";
  static String zoomMakeMeeting = "zoom-make-meeting";
  static String service = baseApi + 'service/check';
  static String zoomMakeMeetingUrl = "zoom-meeting-room";
  static String updateHomework(String? schoolId) {
    return baseApi + 'update-homework';
  }

  static String bookList(String? schoolId) {
    return baseApi + 'school/$schoolId/book-list';
  }

  static String uploadHomework(String? schoolId) {
    return baseApi + 'school/$schoolId/add-homework';
  }

  static String uploadContent(String? schoolId) {
    return baseApi + 'school/$schoolId/save-upload-content';
  }

  static String login(String email, String password) {
    return baseApi + 'login?email=' + email + '&password=' + password;
  }

  static String teacherInfo(dynamic userId) {
    return baseApi + 'teacher-info/$userId';
  }

  static String generalSetting(dynamic schoolId) {
    return baseApi + 'general-settings/$schoolId';
  }

  static String getAcademicYear(dynamic schoolId) {
    return baseApi + 'academic-year/school/$schoolId';
  }

  static String getFeesUrl(dynamic id) {
    return baseApi + 'fees-collect-student-wise/$id';
  }

  static String getChildFees(dynamic id, dynamic schoolId) {
    return baseApi + 'school/$schoolId/child-fees/$id';
  }

  static String getRoutineUrl(dynamic id, dynamic schoolId) {
    return baseApi + "student-routine-view/$id";
  }

  static String getStudenthomeWorksUrl(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/student-homework/$id";
  }

  static String driverList = baseApi + "driver-list";
  static String studentTransportList = baseApi + "student-transport-report";

  static String getSubjectsUrl(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/studentSubject/$id";
  }

  static String getStudentTeacherUrl(dynamic id, String? schoolId) {
    return baseApi + "school/$schoolId/studentTeacher/$id";
  }

  static String getTeacherPhonePermission(dynamic mPerm) {
    return baseApi + "privacy-permission/$mPerm";
  }

  static String getStudentIssuedBook(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/student-library/$id";
  }

  static String getNoticeUrl(dynamic id, String schoolId) {
    return baseApi + "school/$schoolId/student-noticeboard/$id";
  }

  static String getStudentTimeline(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/student-timeline/$id";
  }

  static String getStudentClassExamName(var id, String? schoolId) {
    return baseApi + "school/$schoolId/exam-list/$id";
  }

  static String getStudentClsExamShedule(
      var id, dynamic code, String? schoolId) {
    return baseApi + "school/$schoolId/exam-schedule/$id/$code";
  }

  static String getTeacherAttendence(
      dynamic id, dynamic month, dynamic year, dynamic schoolId) {
    return baseApi + "my-attendance/$id?month=$month&year=$year";
  }

  static String getStudentAttendence(
      var id, dynamic schoolId, dynamic month, dynamic year) {
    return baseApi +
        "school/$schoolId/student-my-attendance/$id?month=$month&year=$year";
  }

  static String getStudentOnlineResult(dynamic id, dynamic examId) {
    return baseApi + "online-exam-result/$id/$examId";
  }

  static String getStudentClassExamResult(
      var id, dynamic examId, String? schoolId) {
    return baseApi + "school/$schoolId/exam-result/$id/$examId";
  }

  static String getStudentByClass(dynamic mClass, String schoolId) {
    return baseApi + "school/$schoolId/search-student?class=$mClass";
  }

  static String getStudentByName(String name, String? schoolId) {
    return baseApi + "school/$schoolId/search-student?name=$name";
  }

  static String getStudentByRoll(String roll, String? schoolId) {
    return baseApi + "school/$schoolId/search-student?roll_no=$roll";
  }

  static String getStudentByAdmission(String admission, String? schoolId) {
    return baseApi + "school/$schoolId/search-student?admission_no=$admission";
  }

  static String getStudentByClassAndSection(
      dynamic mClass, dynamic mSection, String? schoolId) {
    return baseApi +
        "school/$schoolId/search-student?section=$mSection&class=$mClass";
  }

  static String getAllStaff(dynamic id) {
    return baseApi + "staff-list/$id";
  }

  static String getSectionById(dynamic id, dynamic classId, dynamic schoolId) {
    return baseApi +
        "school/$schoolId/teacher-section-list?id=$id&class=$classId";
  }

  static String getClassSectionById(
      dynamic id, dynamic classId, dynamic schoolId) {
    return baseApi + "school/$schoolId/section-list?class=$classId";
  }

  static String getExamType(int? classId, String? schoolId) {
    return baseApi + "school/$schoolId/classExamList/$classId";
  }

  static String getClassById(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/teacher-class-list/$id";
  }

  static String getClassAndSubjectClassById(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/teacher-class-subject-class-list/$id";
  }

  static String getAllPaymentMethod(dynamic id) {
    return baseApi + "paymentgatewaysettings/student/$id";
  }

  static String getSubjectClassesById(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/teacher-subject-class-list/$id";
  }

  static String getChildren(String? id, String? schoolId) {
    return baseApi + "school/$schoolId/child-info/$id";
  }

  static String getStudent(String id, String schoolId) {
    return baseApi + "school/$schoolId/childInfo/$id";
  }

  static String getTeacherSubject(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/subject/$id";
  }

  static String getTeacherMyRoutine(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/my-routine/$id";
  }

  static String getRoutineByClassAndSection(
      dynamic id, dynamic mClass, dynamic mSection, dynamic schoolId) {
    return baseApi + "school/$schoolId/section-routine/$id/$mClass/$mSection";
  }

  static String getAllContent(dynamic schoolId, String? id) {
    return baseApi + "content-list/$id";
  }

  static String deleteContent(dynamic id) {
    return baseApi + "delete-content/$id";
  }

  //Working
  static String attendanceStore(String schoolId, String? date) {
    return baseApi +
        "school/$schoolId/set-student-attendance?attendance_date=$date";
  }

  static String attendanceDataSend(String id, String atten, String date,
      dynamic mClass, dynamic mSection, dynamic schoolId) {
    return baseApi +
        "school/$schoolId/student-attendance-store-second?id=$id&attendance=$atten&date=$date&class=$mClass&section=$mSection";
  }

  static String attendanceDefaultSent(
      String date, String mClass, String mSection, dynamic schoolId) {
    return baseApi +
        "schoolId/$schoolId/" +
        "student-attendance-store-first?date=" +
        date +
        "&class=" +
        mClass +
        "&section=" +
        mSection;
  }

  static String examAttendanceSearch(String? schoolId, int? classId,
      int? sectionId, int? examId, int? subjectId) {
    return baseApi +
        "school/$schoolId/examAttendanceSearch?exam=$examId&subject=$subjectId&class=$classId&section=$sectionId";
  }

  static String workingDayStudentSearch(
      String schoolId, dynamic masterId, dynamic sectionId) {
    return baseApi +
        "school/$schoolId/working-days-student-list/$masterId/$sectionId";
  }

  static String marksRegisterSearch(String? schoolId, int? classId,
      int? sectionId, int? examId, int? subjectId) {
    return baseApi +
        "school/$schoolId/marksRegisterSearch?exam=$examId&subject=$subjectId&class=$classId&section=$sectionId";
  }

  // static String attendanceCheck(
  //     String date, dynamic mClass, dynamic mSection, dynamic schoolId) {
  //   return baseApi +
  //       "student-attendance-check?date=$date&class=$mClass&section=$mSection";
  // }
  static String studentAttendanceSearch(
      String? date, dynamic mClass, dynamic mSection, dynamic schoolId) {
    return baseApi +
        "school/$schoolId/student-attendance-search?class_id=$mClass&section_id=$mSection&attendance_date=$date";
  }

  static String subAttendanceCheck(String? date, dynamic mClass,
      dynamic mSection, dynamic mSubject, dynamic schoolId) {
    return baseApi +
        "student-attendance-check?date=$date&class=$mClass&section=$mSection&subject=$mSubject";
  }

  static String studentFeePayment(String? stuId, dynamic feesType,
      String amount, String? paidBy, String paymentMethod) {
    return baseApi +
        "student-fees-payment?student_id=$stuId&fees_type_id=$feesType&amount=$amount&paid_by=$paidBy&payment_mode=C";
  }

  static String about = baseApi + "parent-about";

  static String getHomeWorkListUrl(dynamic id, String? schoolId) {
    return baseApi + "school/$schoolId/homework-list/$id";
  }

  static String getLeaveList(dynamic id) {
    return baseApi + "staff-apply-list/$id";
  }

  static String getMasterWorkingDayList(dynamic schoolId, dynamic classId) {
    return baseApi + "school/$schoolId/working-days/$classId";
  }

  static String getParentChildList(String? id, dynamic schoolId) {
    return baseApi + "school/$schoolId/child-list/$id";
  }

  static String getStudentOnlineActiveExam(var id, String? schoolId) {
    return baseApi + "school/$schoolId/student-online-exam/$id";
  }

  static String getOnlineExamQuestions(var exam_id, String? schoolId) {
    return baseApi + "school/$schoolId/student-online-exam-question/$exam_id";
  }

  static String getOnlineExamResponse(
      var exam_id, String? schoolId, String userId) {
    return baseApi +
        "school/$schoolId/student-test-response?user_id=${userId}&online_exam_id=${exam_id}";
  }

  static String getOnlineExamMarking(
      var exam_id, String? schoolId, String userId) {
    return baseApi +
        "school/$schoolId/student-test-marking?user_id=${userId}&online_exam_id=${exam_id}";
  }

  static String startOnlineExam(String schoolId) {
    return baseApi + "school/$schoolId/student-start-exam";
  }

  static String submitAnswerOnline(String schoolId) {
    return baseApi + "school/$schoolId/submit-answer-online-exam";
  }

  static String getStudentOnlineActiveExamName(var id, var schoolId) {
    return baseApi + "schoolId/$schoolId/choose-exam/$id";
  }

  static String getStudentOnlineExamResultList(var id, var schoolId) {
    return baseApi + "school/$schoolId/student-result-list/$id";
  }

  static String getStudentOnlineActiveExamResult(
      var id, var examId, var schoolId) {
    return baseApi + "school/$schoolId/online-exam-result/$id/$examId";
  }

  static String getMeeting({uid, param}) {
    return baseApi + "$param/user_id/$uid";
  }

  static String getMeetingUrl({mid, uid, param}) {
    return baseApi + "$param/meeting_id/$mid/user_id/$uid";
  }

  static String getJoinMeetingUrlApp({mid}) {
    // return 'https://zoom.us/wc/$mid/start';
    // return 'https://zoom.us/wc/$mid/join?prefer=1'; // web
    return 'zoomus://zoom.us/join?confno=$mid'; // android
  }

  static String getJoinMeetingUrlWeb({mid}) {
    // return 'https://zoom.us/wc/$mid/start';
    return 'https://zoom.us/wc/$mid/join?prefer=1';
  }

  static String feesDataSend(String name, String description) {
    return baseApi +
        "fees-group-store?name=" +
        name +
        "&description=" +
        description;
  }

  static String feesDataUpdate(String name, String description, dynamic id) {
    return baseApi +
        "fees-group-update?name=" +
        name +
        "&description=" +
        description +
        "&id=$id";
  }

  static String addBook(
      String title,
      String categoryId,
      String bookNo,
      String isbn,
      String publisherName,
      String authorName,
      String subjectId,
      String reckNo,
      String quantity,
      String price,
      String details,
      String date,
      String? userId,
      String? schoolId) {
    return baseApi +
        "save-book-data?book_title=" +
        title +
        "&book_category_id=" +
        categoryId +
        "&book_number=" +
        bookNo +
        "&isbn_no=" +
        isbn +
        "&publisher_name=" +
        publisherName +
        "&author_name=" +
        authorName +
        "&subject_id=" +
        subjectId +
        "&rack_number=" +
        reckNo +
        "&quantity=" +
        quantity +
        "&book_price=" +
        price +
        "&details=" +
        details +
        "&post_date=" +
        date +
        "&user_id=$userId&school_id=$schoolId";
  }

  static String adminAddBook = baseApi + "save-book-data";

  static String addLibraryMember(
      String memberType,
      String memberUdId,
      String clsId,
      String secId,
      String studentId,
      String stuffId,
      String? createdBy) {
    return baseApi +
        "add-library-member?member_type=" +
        memberType +
        "&member_ud_id=" +
        memberUdId +
        "&class=" +
        clsId +
        "&section=" +
        secId +
        "&student=" +
        studentId +
        "&staff=" +
        stuffId +
        "&created_by=$createdBy";
  }

  static String addRoute(String title, String fare, String uid) {
    return baseApi +
        "transport-route?title=" +
        title +
        "&far=" +
        fare +
        "&user_id=" +
        uid;
  }

  static String transportRoute = baseApi + 'transport-route';

  static String addVehicle(String vehicleNo, String model, String driverId,
      String note, String year) {
    return baseApi +
        "vehicle?vehicle_number=" +
        vehicleNo +
        "&vehicle_model=" +
        model +
        "&driver_id=" +
        driverId +
        "&note=" +
        note +
        "&year_made=$year";
  }

  static String vehicles = baseApi + "vehicle";

  static String addDormitory(String name, String type, String dynamicake,
      String address, String description) {
    return baseApi +
        "add-dormitory?dormitory_name=" +
        name +
        "&type=" +
        type +
        "&dynamicake=" +
        dynamicake +
        "&address=" +
        address +
        "&description=" +
        description;
  }

  static String adminAddDormitory = baseApi + "add-dormitory";

  static String setToken(String? id, String? token) {
    return baseApi + "set-fcm-token?id=$id&token=$token";
  }

  static String getNotifiactions(dynamic id) {
    return baseApi + "userNotification/$id";
  }

  static String sentNotificationForAll(
      dynamic role, String title, String body) {
    return baseApi + "flutter-group-token?id=$role&body=$body&title=$title";
  }

  static String sentNotificationByToken(String title, String body, String id) {
    return baseApi + "flutter-notification-api?id=$id&body=$body&title=$title";
  }

  static String sentNotificationToSection(String title, String body,
      String classId, String sectionId, dynamic schoolId) {
    return baseApi +
        "school/$schoolId/homework-notification-api?body=$body&title=$title&class_id=$classId&section_id=$sectionId";
  }

  static String sendLeaveData(
      String applyDate,
      String leaveType,
      String leaveForm,
      String leaveTo,
      String? id,
      String reason,
      String path) {
    return baseApi +
        "staff-apply-leave?teacher_id=$id&reason=$reason&leave_type=$leaveType&leave_from=$leaveForm&leave_to=$leaveTo&apply_date=$applyDate&attach_file=$path";
  }

  static String setLeaveStatus(dynamic id, String status) {
    return baseApi + "update-leave?id=$id&status=$status";
  }

  static String bookCategory = baseApi + "book-category";
  static String subjectList = baseApi + "subject";
  static String leaveType = baseApi + "staff-leave-type";
  static String applyLeave = baseApi + "staff-apply-leave";
  static String getEmail = baseApi + "user-demo";
  static String getLibraryMemberCategory = baseApi + "library-member-role";
  static String getStuffCategory = baseApi + "staff-roles";

  // static String DRIVER_LIST = baseApi+"driver-list";
  static String dormitoryRoomList = baseApi + "room-list";
  static String dormitoryList = baseApi + "dormitory-list";
  static String roomTypeList = baseApi + "room-type-list";
  static String pendingLeave = baseApi + "pending-leave";
  static String approvedLeave = baseApi + "approved-leave";
  static String rejectedLeave = baseApi + "reject-leave";

  //NEW APIs

  static String getStudentAssignment(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/studentAssignment/$id";
  }

  static String getStudentSyllabus(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/studentSyllabus/$id";
  }

  static String getStudentOtherDownloads(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/studentOtherDownloads/$id";
  }

  static String getStudentClassNotes(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/studentClassNotes/$id";
  }

  static String getStudentAllContent(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/studentAllContent/$id";
  }

  static String classContent(dynamic classId, dynamic schoolId) {
    return baseApi + "school/$schoolId/classContent/$classId";
  }

  static String getMyNotifications(dynamic id) {
    return baseApi + "myNotification/$id";
  }

  static String readMyNotifications(dynamic userID, notificationID) {
    return baseApi + "viewNotification/$userID/$notificationID";
  }

  static String readAllNotification(dynamic userID) {
    return baseApi + "viewAllNotification/$userID";
  }

  static String getNoticeCount(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/read-notice-count/$id";
  }

  static String readNotice(
    dynamic userId,
    dynamic noticeId,
    dynamic schoolId,
  ) {
    return baseApi +
        "school/$schoolId/read-notice?user_id=$userId&notice_id=$noticeId";
  }

  static String changePassword(String currentPassword, String newPassword,
      String confirmPassword, String? userID) {
    return baseApi +
        "change-password?current_password=$currentPassword&new_password=$newPassword&confirm_password=$confirmPassword&id=$userID";
  }

  static String childFeeBankPayment(
      String amount,
      dynamic classID,
      dynamic sectionID,
      String userID,
      dynamic feeTypeID,
      String paymentMode,
      String? paymentDate,
      dynamic bankID) {
    return baseApi +
        "child-bank-slip-store?amount=$amount&class_id=$classID&section_id=$sectionID&user_id=$userID&fees_type_id=$feeTypeID&payment_mode=$paymentMode&date=$paymentDate&bank_id=$bankID";
  }

  static String childFeeChequePayment(
    String amount,
    dynamic classID,
    dynamic sectionID,
    String userID,
    dynamic feeTypeID,
    String paymentMode,
    String? paymentDate,
  ) {
    return baseApi +
        "child-bank-slip-store?amount=$amount&class_id=$classID&section_id=$sectionID&user_id=$userID&fees_type_id=$feeTypeID&payment_mode=$paymentMode&date=$paymentDate";
  }

  static String logout() {
    return baseApi + "auth/logout";
  }

  static String bankList = baseApi + "banks";

  static String userLeaveType(id, schoolId) {
    return baseApi + "school/$schoolId/my-leave-type/$id";
  }

  static String studentUploadHomework = baseApi + 'student-upload-homework';

  static String userApplyLeaveStore = baseApi + 'student-apply-leave-store';

  static String studentApplyLeave(id, schoolId) {
    return baseApi + "school/$schoolId/student-apply-leave/$id";
  }

  static String approvedLeaves(id, schoolId) {
    return baseApi + "school/$schoolId/approve-leave/$id";
  }

  static String pendingLeaves(id, schoolId) {
    return baseApi + "school/$schoolId/pending-leave/$id";
  }

  static String rejectedLeaves(id, schoolId) {
    return baseApi + "school/$schoolId/reject-leave/$id";
  }

  static String homeworkEvaluationList(
      classId, sectionId, homeworkId, schoolId) {
    return baseApi +
        "school/$schoolId/evaluation-homework/$classId/$sectionId/$homeworkId";
  }

  static String evaluateHomework(dynamic schoolId) {
    return baseApi + "evaluate-homework";
  }

  static String examAttendanceStore(dynamic schoolId) {
    return baseApi + "school/$schoolId/examAttendanceStore";
  }

  static String examMarksStore(dynamic schoolId) {
    return baseApi + "school/$schoolId/marksRegisterStore";
  }

  static String workingDayStore(dynamic schoolId, dynamic masterId) {
    return baseApi + "school/$schoolId/working-day-store/$masterId";
  }

  static String evaluateStudentHomework() {
    return baseApi + "evaluate-homework";
  }

  static String assignVehicle = baseApi + "assign-vehicle";

/////////////////////Visitors API/////////////////////////

  static String addVisitor() {
    return baseApi + 'saas-visitor-store';
  }

  static String getVisitorList(
      dynamic schoolId, String? startDate, String? endDate) {
    return baseApi +
        "school/$schoolId/visitor-list?start_date=$startDate&end_date=$endDate";
  }

  static String getAdmissionEnquiryList(dynamic schoolId) {
    return baseApi + "school/$schoolId/get-admission-query";
  }

  static String getAdmissionEnquiryListByDate(
      dynamic schoolId, String startDate, String endDate) {
    return baseApi +
        "school/$schoolId/get-admission-query-date?start_date=$startDate&end_date=$endDate";
  }

  static String getGatePassListByDate(
      dynamic schoolId, String startDate, String endDate) {
    return baseApi +
        "school/$schoolId/gate-pass?start_date=$startDate&end_date=$endDate";
  }

  static String getGatePass(dynamic schoolId) {
    return baseApi + "school/$schoolId/gate-pass";
  }

  static String getFollowup(dynamic schoolId, dynamic admissionQueryId) {
    return baseApi +
        "school/$schoolId/get-admission-followups/$admissionQueryId";
  }

  static String getAdmissionQueryById(
      dynamic schoolId, dynamic admissionQueryId) {
    return baseApi + "school/$schoolId/get-admission-query/$admissionQueryId";
  }

  static String addFollowup() {
    return baseApi + 'post-admission-followup';
  }

  static String getAdminSetup(dynamic schoolId) {
    return baseApi + "school/$schoolId/setup-admin";
  }

  static String getAllClasses(dynamic schoolId) {
    return baseApi + "school/$schoolId/class";
  }

  static String postAdmissionQuery() {
    return baseApi + "post-admission-query";
  }
  // static String getAdmissionEnquiryListByDate(
  //     dynamic schoolId, String startDate, String endDate) {
  //   return baseApi +
  //       "school/$schoolId/get-admission-query-date?start_date=$startDate&end_date=$endDate";
  // }

  static String getDailyAttendanceReport(
      dynamic schoolId, String? attendanceDate) {
    return baseApi +
        'school/$schoolId/staff-daily-attendance-report?attendance_date=$attendanceDate';
  }

  static String getStaffInfoApi(dynamic schoolId, String userId) {
    return baseApi + 'school/$schoolId/staff-info/$userId';
  }

  static String getMonthlyStaffAttendance(
      var id, dynamic schoolId, dynamic month, dynamic year) {
    return baseApi +
        "school/$schoolId/staff-monthly-attendance/$id?month=$month&year=$year";
  }

  static String uploadNotice(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/add-notice/$id";
  }

  static String uploadTeacherNotice(dynamic id, dynamic schoolId) {
    return baseApi + "school/$schoolId/add-teacher-notice/$id";
  }

  static String updateNotice(dynamic noticeId, dynamic schoolId) {
    return baseApi + "school/$schoolId/update-my-notice/$noticeId";
  }

  static String myNotice(dynamic userId, dynamic schoolId) {
    return baseApi + "school/$schoolId/my-notice/$userId";
  }

  static String deleteNotice(dynamic noticeId, dynamic schoolId) {
    return baseApi + "school/$schoolId/delete-my-notice/$noticeId";
  }

  static String noticeById(dynamic noticeId, dynamic schoolId) {
    return baseApi + "school/$schoolId/notice-by-id/$noticeId";
  }

  static String principalNotice(dynamic schoolId) {
    return baseApi + "school/$schoolId/principal-notice";
  }

  static String noticeByRoleId(dynamic schoolId, dynamic roleId) {
    return baseApi + "school/$schoolId/notice-by-roleid/$roleId";
  }

  static String updateTeacherNotice(dynamic noticeId, dynamic schoolId) {
    return baseApi + "school/$schoolId/update-teacher-notice/$noticeId";
  }

  static String noticeofStudent(dynamic schoolId, dynamic id) {
    return baseApi + "school/$schoolId/student-noticeboard/$id";
  }

  static String classNotice(dynamic schoolId, dynamic classId) {
    return baseApi + "school/$schoolId/class-notice?class_id=$classId";
  }

  static String teacherNotice(dynamic schoolId, dynamic userId) {
    return baseApi + "school/$schoolId/teacher-notice/$userId";
  }

  static String uploadImage() {
    return baseApi + "upload-notice-image";
  }

  static String getClasses(dynamic schoolId, String? className) {
    return baseApi + "school/$schoolId/class";
  }

  static String getClassDetailsReport(
      String? attendancedate, dynamic schoolId, dynamic classId) {
    if (classId == null) {
      return baseApi +
          "school/$schoolId/student-attendance-report?attendance_date=$attendancedate";
    }
    return baseApi +
        "school/$schoolId/student-attendance-report?attendance_date=$attendancedate&class=$classId";
  }

  static String getAllEvents(var id, dynamic schoolId) {
    return baseApi + "school/$schoolId/holiday-event/$id";
  }

  static String getAllStaffAPI(dynamic schoolId) {
    return baseApi + "school/$schoolId/staff-directory";
  }
}
