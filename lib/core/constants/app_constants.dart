/// Shared business constants across features.
abstract final class AppConstants {
  static const List<String> domains = [
    'Embedded',
    'Machine Learning',
    'App Development',
    'Web Development',
    'Operations',
    'Marketing',
    'Content',
    'Graphic Designing',
    'Video Editing',
    'Photography',
  ];

  static const List<String> branches = [
    'CSE',
    'CSSE',
    'CSCE',
    'IT',
    'ETC',
    'EEE',
    'ECS',
    'E&I',
    'Electrical',
    'Civil',
    'Mechanical',
    'Mechatronics',
    'Aerospace',
    'Mass Comms',
    'Medical Sciences',
    'Dental Sciences',
    'Nursing Sciences',
  ];

  static const List<String> years = ['1st', '2nd', '3rd', '4th'];

  static const List<String> designations = [
    'Member',
    'ASCO',
    'Coordinator',
    'Lead',
    'Admin',
  ];

  static const List<String> adminDesignations = [
    'Admin',
    'Lead',
    'Coordinator',
    'ASCO',
  ];

  static const List<String> superUserDesignations = ['Coordinator', 'ASCO'];

  static const List<String> privilegedAdminDesignations = [
    'ASCO',
    'Coordinator',
    'Lead',
  ];

  static const List<String> memberStatuses = ['active', 'inactive'];

  static const List<String> meetingTypes = [
    'Leads-only',
    'Domain-Specific',
    'Inter-Domain',
    'Scrum',
  ];

  static const List<String> attendanceCategoryTypes = ['General', 'Domain'];

  static const List<String> attendanceStatuses = [
    'Present',
    'Absent',
    'Absent with reason',
    'Present Online',
  ];

  static const int defaultNoticeLimit = 6;
  static const int maxNoticeDescriptionLength = 1000;
  static const int maxNotificationTitleLength = 50;
  static const int maxNotificationBodyLength = 200;
}
