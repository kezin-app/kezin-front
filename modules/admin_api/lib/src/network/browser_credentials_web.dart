import 'package:dio/browser.dart';
import 'package:dio/dio.dart';

void useBrowserCredentials(Dio dio) {
  dio.httpClientAdapter = BrowserHttpClientAdapter(withCredentials: true);
}
