abstract final class ClientAppNavigationPaths {
  static const auth = '/auth';
  static const register = '/register';
  static const blocked = '/blocked';
  static const deletionRequested = '/deletion-requested';

  /// The main shell; its initial tab is the Feed (BRQ-01 R18).
  static const home = '/home';
  static const feed = home;
  static const myEvents = '$home/my-events';
  static const notifications = '$home/notifications';
  static const profile = '$home/profile';
  static const profileEdit = '$profile/edit';
  static const profileNotifications = '$profile/notifications';
  static const profileAppearance = '$profile/appearance';
  static const profileLanguage = '$profile/locale';
  static const profileDevices = '$profile/devices';
}
