import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens "Download my data" (BRQ-02 S6): request a copy of the personal data
/// and download it. The profile module owns the screen; the client app
/// registers the opener.
class DataExportRouteContract extends ClientRouteContract {
  const DataExportRouteContract();
}
