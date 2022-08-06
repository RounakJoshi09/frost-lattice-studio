import 'Config/app_config.dart';

class InfixApi{
  static String root = AppConfig.domainName + '/';

  static String baseApi = root + 'api/';

  static String login(String email, String password) {
    return baseApi + 'login?email=' + email + '&password=' + password;
  }

  static String setToken(String id, String token) {
    return baseApi + "set-fcm-token?id=$id&token=$token";
  }

}