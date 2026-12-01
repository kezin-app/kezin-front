import 'package:client_feed/src/common/config/di/client_feed_di.module.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@InjectableInit.microPackage(
  ignoreUnregisteredTypes: [CatalogRepository, GuestChoicesStore],
)
Future<void> configureClientFeedDependencies() async =>
    ClientFeedPackageModule().init(GetItHelper(GetIt.instance));
