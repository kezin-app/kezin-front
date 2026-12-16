// Service worker of staff web push (BRQ-13 A2, R7). The server sends a data
// message with the alert title, `object_type` and `object_id` only: no
// personal data beyond what the alert list shows. A click focuses the admin
// tab or opens one on the linked case, case group or the alerts list; a
// signed-out session goes through sign-in first.
importScripts('https://www.gstatic.com/firebasejs/10.14.1/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.14.1/firebase-messaging-compat.js');
importScripts('firebase-config.js');

// The title of a notification that carries none. Written by `make config` from
// BRAND_APP_NAME of the brand file; never edit it by hand.
var DEFAULT_TITLE = "Kezin";

var ALERTS_PATH = '/home/moderation/alerts';

function linkFor(data) {
  var id = data && data.object_id ? encodeURIComponent(data.object_id) : null;
  if (id && data.object_type === 'case') return '/home/moderation/cases/' + id;
  if (id && data.object_type === 'case_group') return '/home/moderation/groups/' + id;
  return ALERTS_PATH;
}

if (globalThis.staffFirebaseConfig && globalThis.staffFirebaseConfig.apiKey) {
  firebase.initializeApp(globalThis.staffFirebaseConfig);
  firebase.messaging().onBackgroundMessage(function (payload) {
    var data = payload.data || {};
    if (payload.notification) return; // Already shown by the browser.
    return self.registration.showNotification(data.title || DEFAULT_TITLE, {
      body: data.body || '',
      tag: data.alert_id || data.object_id || 'staff-alert',
      icon: 'icons/Icon-192.png',
      data: { path: linkFor(data) },
    });
  });
}

self.addEventListener('notificationclick', function (event) {
  event.notification.close();
  var path = (event.notification.data && event.notification.data.path) || ALERTS_PATH;
  var target = new URL('#' + path, self.registration.scope).href;
  event.waitUntil(
    self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then(function (windows) {
      for (var i = 0; i < windows.length; i++) {
        var client = windows[i];
        if (client.url.indexOf(self.registration.scope) === 0 && 'focus' in client) {
          return client.focus().then(function (focused) {
            return 'navigate' in focused ? focused.navigate(target) : focused;
          });
        }
      }
      return self.clients.openWindow(target);
    })
  );
});
