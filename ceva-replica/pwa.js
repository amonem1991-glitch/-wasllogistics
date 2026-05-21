// =====================================================
// WASL LOGISTICS — PWA INSTALL HANDLER
// =====================================================

let deferredPrompt;
let installButton;

// Register Service Worker
if ('serviceWorker' in navigator) {
  window.addEventListener('load', () => {
    navigator.serviceWorker.register('/service-worker.js')
      .then((registration) => {
        console.log('[PWA] Service Worker registered:', registration.scope);
        checkInstallability();
      })
      .catch((err) => {
        console.log('[PWA] Service Worker registration failed:', err);
      });
  });
}

// Check if app is installable
function checkInstallability() {
  if ('beforeinstallprompt' in window) {
    console.log('[PWA] beforeinstallprompt supported');
  } else {
    console.log('[PWA] beforeinstallprompt NOT supported (iOS Safari?)');
  }
}

// Listen for Install Prompt
window.addEventListener('beforeinstallprompt', (e) => {
  console.log('[PWA] Install prompt triggered!');
  e.preventDefault();
  deferredPrompt = e;
  
  // Show install button
  if (installButton) {
    installButton.style.display = 'block';
    console.log('[PWA] Install button shown');
  } else {
    console.log('[PWA] Install button not found in DOM');
  }
  
  // Also try to find button by class
  const buttons = document.querySelectorAll('#install-pwa-btn, .install-pwa-btn, button[onclick*="triggerPWAInstall"]');
  buttons.forEach(btn => {
    btn.style.display = 'block';
    console.log('[PWA] Found and showed install button:', btn);
  });
});

// Handle Install Button Click
function triggerInstall() {
  console.log('[PWA] Install button clicked');
  
  if (!deferredPrompt) {
    console.log('[PWA] No install prompt available - user may need to use browser menu');
    alert('To install this app:\n\n📱 Android: Tap Menu (⋮) → "Install app"\n🍎 iPhone: Tap Share → "Add to Home Screen"\n💻 Desktop: Look for install icon in address bar');
    return;
  }
  
  deferredPrompt.prompt();
  
  deferredPrompt.userChoice.then((choiceResult) => {
    if (choiceResult.outcome === 'accepted') {
      console.log('[PWA] User accepted install');
    } else {
      console.log('[PWA] User dismissed install');
    }
    deferredPrompt = null;
    if (installButton) {
      installButton.style.display = 'none';
    }
  });
});

// Handle App Installed
window.addEventListener('appinstalled', () => {
  console.log('[PWA] App installed successfully');
  if (installButton) {
    installButton.style.display = 'none';
  }
});

// Check if Already Installed
function isPWA() {
  return window.matchMedia('(display-mode: standalone)').matches ||
         window.navigator.standalone === true;
}

// Request Notification Permission
function requestNotificationPermission() {
  if ('Notification' in window && 'serviceWorker' in navigator) {
    Notification.requestPermission().then((permission) => {
      if (permission === 'granted') {
        console.log('[PWA] Notification permission granted');
      }
    });
  }
}

// Send Test Notification (for testing)
function sendTestNotification(title, body, url) {
  if ('serviceWorker' in navigator && 'PushManager' in window) {
    navigator.serviceWorker.ready.then((registration) => {
      registration.showNotification(title, {
        body: body,
        icon: '/icon-192.png',
        badge: '/icon-192.png',
        data: { url: url || '/' }
      });
    });
  }
}

// Initialize PWA
document.addEventListener('DOMContentLoaded', () => {
  // Find install button
  installButton = document.getElementById('install-pwa-btn');
  
  // Auto-request notification permission after 5 seconds
  setTimeout(requestNotificationPermission, 5000);
  
  // Log PWA status
  console.log('[PWA] Is standalone:', isPWA());
  
  // Force show install button after 3 seconds for testing
  setTimeout(() => {
    if (installButton) {
      installButton.style.display = 'block';
      console.log('[PWA] Force-showed install button for testing');
    }
  }, 3000);
});

// Export functions for global use
window.triggerPWAInstall = triggerInstall;
window.isPWAMode = isPWA;
window.sendPWANotification = sendTestNotification;
window.checkPWAInstallability = checkInstallability;
