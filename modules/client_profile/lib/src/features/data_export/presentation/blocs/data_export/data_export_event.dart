part of 'data_export_bloc.dart';

@freezed
sealed class DataExportEvent with _$DataExportEvent {
  /// The screen opened, Retry or Refresh was tapped.
  const factory DataExportEvent.started() = _Started;

  /// "Request a copy" (or "Request a new copy").
  const factory DataExportEvent.requested() = _Requested;

  /// "Download".
  const factory DataExportEvent.downloadRequested() = _DownloadRequested;
}
