import 'package:client_chats/src/common/config/di/client_chats_di.module.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit.microPackage()
Future<void> configureClientChatsDependencies() async =>
    ClientChatsPackageModule().init(GetItHelper(GetIt.instance));
