class AppConstants {
  // Breakpoints
  static const double mobileBreakpoint = 768;
  static const double tabletBreakpoint = 1024;
  static const double desktopBreakpoint = 1440;
  
  // Spacing
  static const double spacingXS = 4;
  static const double spacingS = 8;
  static const double spacingM = 16;
  static const double spacingL = 24;
  static const double spacingXL = 32;
  
  // API
  static const String baseUrl = 'https://api.honoris.com';
  static const Duration timeoutDuration = Duration(seconds: 30);
  
  // Pagination
  static const int defaultPageSize = 10;
  static const List<int> pageSizeOptions = [10, 25, 50, 100];
  
  // File Upload
  static const List<String> allowedFileExtensions = ['xlsx', 'xls'];
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB
  
  // Animation
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  
  // Border Radius
  static const double borderRadiusS = 4;
  static const double borderRadiusM = 8;
  static const double borderRadiusL = 16;
}
