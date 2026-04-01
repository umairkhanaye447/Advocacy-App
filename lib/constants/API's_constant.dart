class APIConstants {
  static const String baseUrl = "https://test.shopzone.com.au/";
  static const String loginEndpoint = "${baseUrl}user/login";
  static const String registerEndpoint = "${baseUrl}user/create";
  static const String sendOTP = "${baseUrl}user/send-otp";
  static const String verifyOTP = "${baseUrl}user/otp-verify";
  static const String personalDetails = "${baseUrl}user/update";
  static const String uploadDocuments = "${baseUrl}user/update";
  static const String governmentServicesEndpoint = "${baseUrl}service/getAll";
  static const String userDetailsEndpoint = "${baseUrl}user/get";
  static const String serviceDetailsEndpoint = "${baseUrl}service/get";
  static const String subscriptionEndpoint = "${baseUrl}subscription/getAll";
}
