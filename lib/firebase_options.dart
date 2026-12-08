
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAiFoK3gzeqY9NcJOGixJBhmP8fIuTsrCs',
    appId: '1:317891043229:web:c890ee5f15e7cc1d10d974',
    messagingSenderId: '317891043229',
    projectId: 'pathfinder-ai-862c0',
    authDomain: 'pathfinder-ai-862c0.firebaseapp.com',
    storageBucket: 'pathfinder-ai-862c0.firebasestorage.app',
    measurementId: 'G-9F4L3207RW',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAeftMB4-7iChD-lrRhHf2m90oQwB3f0io',
    appId: '1:317891043229:android:aa000ae81b752e0210d974',
    messagingSenderId: '317891043229',
    projectId: 'pathfinder-ai-862c0',
    storageBucket: 'pathfinder-ai-862c0.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAnU_ha6A7lEtCbIJwp_Z2sxBVJexUzzf0',
    appId: '1:317891043229:ios:d6baf5aee200b9e410d974',
    messagingSenderId: '317891043229',
    projectId: 'pathfinder-ai-862c0',
    storageBucket: 'pathfinder-ai-862c0.firebasestorage.app',
    iosBundleId: 'com.example.pathfinderAi',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAnU_ha6A7lEtCbIJwp_Z2sxBVJexUzzf0',
    appId: '1:317891043229:ios:d6baf5aee200b9e410d974',
    messagingSenderId: '317891043229',
    projectId: 'pathfinder-ai-862c0',
    storageBucket: 'pathfinder-ai-862c0.firebasestorage.app',
    iosBundleId: 'com.example.pathfinderAi',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAiFoK3gzeqY9NcJOGixJBhmP8fIuTsrCs',
    appId: '1:317891043229:web:a2a22fd5b730287c10d974',
    messagingSenderId: '317891043229',
    projectId: 'pathfinder-ai-862c0',
    authDomain: 'pathfinder-ai-862c0.firebaseapp.com',
    storageBucket: 'pathfinder-ai-862c0.firebasestorage.app',
    measurementId: 'G-29226NNZPZ',
  );
}
