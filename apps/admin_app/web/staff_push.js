// Browser side of staff web push (BRQ-13 A2): the notification permission,
// this browser's FCM token and whether the explanation was already shown.
// The Dart side (`BrowserPushBridge`) is the only caller. Nothing here reads
// or stores the staff session; the token goes to the server through the
// admin API, never through this file.
(function () {
  var PROMPTED_KEY = 'admin_push_prompted';
  // The flag browsers stored before the key was renamed: read, so staff who
  // already saw the explanation are not asked again.
  var LEGACY_PROMPTED_KEY = 'kezin_admin_push_prompted';

  function configured() {
    var config = globalThis.staffFirebaseConfig;
    return !!(config && config.apiKey && config.messagingSenderId &&
      config.appId && config.vapidKey);
  }

  function supported() {
    return 'Notification' in window && 'serviceWorker' in navigator &&
      'PushManager' in window && typeof firebase !== 'undefined' &&
      configured();
  }

  function permissionName(value) {
    if (value === 'granted') return 'granted';
    if (value === 'denied') return 'denied';
    return 'not_asked';
  }

  var messaging;
  function messagingOf() {
    if (!messaging) {
      if (!firebase.apps.length) firebase.initializeApp(globalThis.staffFirebaseConfig);
      messaging = firebase.messaging();
    }
    return messaging;
  }

  globalThis.staffPush = {
    permission: function () {
      return supported() ? permissionName(Notification.permission) : 'unsupported';
    },

    requestPermission: function () {
      if (!supported()) return Promise.resolve('unsupported');
      return Promise.resolve(Notification.requestPermission()).then(permissionName);
    },

    token: function () {
      if (!supported() || Notification.permission !== 'granted') {
        return Promise.resolve(null);
      }
      return navigator.serviceWorker
        .register('firebase-messaging-sw.js')
        .then(function (registration) {
          return messagingOf().getToken({
            vapidKey: globalThis.staffFirebaseConfig.vapidKey,
            serviceWorkerRegistration: registration,
          });
        })
        .then(function (token) { return token || null; });
    },

    deleteToken: function () {
      if (!supported()) return Promise.resolve(null);
      return messagingOf().deleteToken().then(function () { return null; });
    },

    promptShown: function () {
      try {
        return localStorage.getItem(PROMPTED_KEY) === '1' ||
          localStorage.getItem(LEGACY_PROMPTED_KEY) === '1';
      } catch (_) {
        // Storage blocked: ask again next time rather than never.
        return false;
      }
    },

    markPromptShown: function () {
      try {
        localStorage.setItem(PROMPTED_KEY, '1');
      } catch (_) {}
    },
  };
})();
