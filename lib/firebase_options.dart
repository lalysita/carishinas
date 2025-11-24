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
    apiKey: 'AIzaSyDQR_rinmUmqhb_n51Hl2Nsfb5L1abfMPk',
    appId: '1:478840876778:web:2f5df9cda216a2e8603193',
    messagingSenderId: '478840876778',
    projectId: 'carishinas-e6c1f',
    authDomain: 'carishinas-e6c1f.firebaseapp.com',
    storageBucket: 'carishinas-e6c1f.firebasestorage.app',
    measurementId: 'G-HLBNL4R5TZ',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBM6VvEtlXqo66pilXlLiVIy7EfTWMMdLI',
    appId: '1:478840876778:android:f0c8119a83776404603193',
    messagingSenderId: '478840876778',
    projectId: 'carishinas-e6c1f',
    storageBucket: 'carishinas-e6c1f.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCGKP4u0RWfjlWOunY1uNd5B4dxHb9Hq64',
    appId: '1:478840876778:ios:7957d2b6b90093ee603193',
    messagingSenderId: '478840876778',
    projectId: 'carishinas-e6c1f',
    storageBucket: 'carishinas-e6c1f.firebasestorage.app',
    iosClientId: '478840876778-3hq22tnfb12egd6e1ee1ts227an6r7vq.apps.googleusercontent.com',
    iosBundleId: 'com.example.carishinas',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCGKP4u0RWfjlWOunY1uNd5B4dxHb9Hq64',
    appId: '1:478840876778:ios:7957d2b6b90093ee603193',
    messagingSenderId: '478840876778',
    projectId: 'carishinas-e6c1f',
    storageBucket: 'carishinas-e6c1f.firebasestorage.app',
    iosClientId: '478840876778-3hq22tnfb12egd6e1ee1ts227an6r7vq.apps.googleusercontent.com',
    iosBundleId: 'com.example.carishinas',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDQR_rinmUmqhb_n51Hl2Nsfb5L1abfMPk',
    appId: '1:478840876778:web:12e49392c7471a76603193',
    messagingSenderId: '478840876778',
    projectId: 'carishinas-e6c1f',
    authDomain: 'carishinas-e6c1f.firebaseapp.com',
    storageBucket: 'carishinas-e6c1f.firebasestorage.app',
    measurementId: 'G-HRC3G8BVXG',
  );
}