/// Centralized backend API endpoint paths preserving existing server contracts.
abstract final class ApiEndpoints {
  // Auth
  static const String login = '/api/auth/login';
  static const String signup = '/api/auth/signup';
  static const String googleLogin = '/api/auth/google/login';
  static const String dashboard = '/api/auth/dashboard';
  static const String forgotPassword = '/api/auth/forgot-password';
  static const String resetPassword = '/api/auth/reset-password';
  static const String refreshToken = '/api/auth/refresh-token';

  // Attendance
  static const String attendanceMembers = '/api/attendance';
  static const String attendanceAll = '/api/attendance/all';
  static const String attendanceMark = '/api/attendance/mark';
  static const String attendanceUpdateById =
      '/api/attendance/updateattendancebyid';
  static const String attendanceDeleteUser =
      '/api/attendance/deleteuserattendance';
  static const String attendanceUpdateDetails =
      '/api/attendance/updateattendancedetails';
  static const String attendanceDeleteRecord =
      '/api/attendance/deleteattendancerecord';
  static const String userAttendanceById =
      '/api/attendance/getusrattendancebyid';

  // Members
  static const String pendingMembers = '/api/members/pending';
  static const String allMembers = '/api/members/all';
  static const String updateMemberStatus = '/api/members/update-status';
  static const String updateMemberDesignation =
      '/api/members/update-designation';
  static String deleteMember(String userId) => '/api/members/$userId';

  // Minutes of Meeting (MoM)
  static const String momList = '/api/mom';
  static const String momUpload = '/api/mom/upload';
  static String momEdit(String id) => '/api/mom/edit/$id';
  static String momDelete(String id) => '/api/mom/$id';

  // Notices
  static const String noticeView = '/api/notice/view';
  static const String noticeUpload = '/api/notice/upload';
  static String noticeEdit(String id) => '/api/notice/edit/$id';
  static String noticeDelete(String id) => '/api/notice/$id';

  // Notifications
  static const String sendBroadcast = '/api/notifications/send-broadcast';
}
