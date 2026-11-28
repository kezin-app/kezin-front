import 'package:admin_api/src/network/browser_credentials_vm.dart'
    if (dart.library.js_interop) 'package:admin_api/src/network/browser_credentials_web.dart'
    as platform;
import 'package:dio/dio.dart';

/// Sends requests with browser credentials on the web, so the browser
/// attaches and stores the httpOnly `kezin_staff_refresh` cookie itself
/// (Decision D-8). Outside the browser the adapter is left unchanged.
void useBrowserCredentials(Dio dio) => platform.useBrowserCredentials(dio);
