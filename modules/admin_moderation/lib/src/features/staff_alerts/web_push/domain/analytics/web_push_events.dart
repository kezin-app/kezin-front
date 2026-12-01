import 'package:core/core.dart';

/// Analytics of the web push use cases. Anonymous and aggregated: no staff
/// identifier and no token (project rule 3).
final class WebPushUseCaseEvent extends AnalyticsEvent {
  const WebPushUseCaseEvent({required super.name, super.properties});

  factory WebPushUseCaseEvent.status(String useCase, String status) =>
      WebPushUseCaseEvent(
        name: 'admin_web_push_${useCase}_usecase_success',
        properties: {'status': status},
      );
}
