// Firebase web configuration for staff browser notifications (BRQ-13 A2).
// Loaded by the page and by the service worker. These values are public
// client settings, not secrets; the deployment replaces this file with the
// ones of the project's Firebase web app.
//
// TODO(config): every value below is a MOCK so the app builds and runs. With
// them the browser cannot get a real token, so registration ends as "failed"
// and the alerts list and badge keep working. Real values and who provides
// them: _bmad-output/implementation-artifacts/config-todos.md (section
// Admin, "Firebase web app config and VAPID key").
globalThis.staffFirebaseConfig = {
  apiKey: 'MOCK_FIREBASE_API_KEY',
  authDomain: 'mock-project.firebaseapp.com',
  projectId: 'mock-project',
  messagingSenderId: '000000000000',
  appId: '1:000000000000:web:mockmockmockmock',
  vapidKey: 'MOCK_FIREBASE_VAPID_KEY',
};
