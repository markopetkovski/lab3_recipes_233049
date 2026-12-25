self.addEventListener('activate', (event) => {
  event.waitUntil(self.clients.claim());
});

self.addEventListener('notificationclick', (event) => {
  event.stopImmediatePropagation();
  event.notification.close();
  event.waitUntil(openRandomRecipe());
});

async function openRandomRecipe() {
  const url = `${self.location.origin}/#/random`;
  const tabs = await self.clients.matchAll({ type: 'window' });

  if (tabs.length === 0) {
    return self.clients.openWindow(url);
  }

  await tabs[0].focus();
  return tabs[0].navigate(url);
}

importScripts('https://www.gstatic.com/firebasejs/13.4.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/13.4.0/firebase-messaging-compat.js');

firebase.initializeApp(
  Object.fromEntries(new URL(self.location.href).searchParams)
);
firebase.messaging();
