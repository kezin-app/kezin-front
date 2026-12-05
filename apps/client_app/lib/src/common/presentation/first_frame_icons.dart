import 'package:design_system/design_system.dart';

/// Icons shown on the first screen of the client app: the bottom navigation
/// (each tab outline and filled, and ⊕), the app bar leading buttons and the
/// city chip of the mobile header. `main` precaches them before `runApp`, so
/// they appear in the first frame (UX-DR12).
const clientFirstFrameIcons = <KezinIcons>[
  KezinIcons.feedOutline,
  KezinIcons.feedFilled,
  KezinIcons.plansOutline,
  KezinIcons.plansFilled,
  KezinIcons.add,
  KezinIcons.bell,
  KezinIcons.profileOutline,
  KezinIcons.profileFilled,
  KezinIcons.arrowBack,
  KezinIcons.close,
  KezinIcons.menu,
  KezinIcons.mapPin,
];
