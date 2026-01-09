// File: lib/firebase_options.dart
// This is a placeholder. You should run 'flutterfire configure' to generate the actual file for your project.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
    apiKey: 'AIzaSyA2KqzSECBK3ISNqqBRfqE-bOmwNTARMEE',
    appId: '1:941060028839:web:35cc5fa274736253541e82',
    messagingSenderId: '941060028839',
    projectId: 'medovate-32026',
    authDomain: 'medovate-32026.firebaseapp.com',
    storageBucket: 'medovate-32026.firebasestorage.app',
    measurementId: 'G-T5VXBZX9NS',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCyF3xYVbxRJGaTw68OecETlRfGee0jeCU',
    appId: '1:941060028839:ios:0a0a9580bfc122aa541e82',
    messagingSenderId: '941060028839',
    projectId: 'medovate-32026',
    storageBucket: 'medovate-32026.firebasestorage.app',
    iosBundleId: 'com.medovate.medovate',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCyF3xYVbxRJGaTw68OecETlRfGee0jeCU',
    appId: '1:941060028839:ios:0a0a9580bfc122aa541e82',
    messagingSenderId: '941060028839',
    projectId: 'medovate-32026',
    storageBucket: 'medovate-32026.firebasestorage.app',
    iosBundleId: 'com.medovate.medovate',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDY9Y8vSiIWOe8caX9sDZJpgUbPikIXaMw',
    appId: '1:941060028839:android:65420b998b8dad40541e82',
    messagingSenderId: '941060028839',
    projectId: 'medovate-32026',
    storageBucket: 'medovate-32026.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyA2KqzSECBK3ISNqqBRfqE-bOmwNTARMEE',
    appId: '1:941060028839:web:63c776c704c05c04541e82',
    messagingSenderId: '941060028839',
    projectId: 'medovate-32026',
    authDomain: 'medovate-32026.firebaseapp.com',
    storageBucket: 'medovate-32026.firebasestorage.app',
    measurementId: 'G-HXJBSY2NQ5',
  );

}