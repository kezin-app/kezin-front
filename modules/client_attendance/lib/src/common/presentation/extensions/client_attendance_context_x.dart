import 'package:client_attendance/gen/assets.gen.dart';
import 'package:client_attendance/gen/l10n/client_attendance_localizations.dart';
import 'package:flutter/widgets.dart';

extension ClientAttendanceContextX on BuildContext {
  ClientAttendanceLocalizations get l10n =>
      ClientAttendanceLocalizations.of(this);

  $AssetsClientAttendanceGen get assets => Assets.clientAttendance;
}
