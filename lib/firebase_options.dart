import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    return android;
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyBDIfOZSSZrin49Iv2aPMyIZ5kam_a2CJ4",
    appId: "1:1086336359107:android:716080f69c7e5322212076",
    messagingSenderId: "1086336359107",
    projectId: "racikin-995fe",
    storageBucket: "racikin-995fe.firebasestorage.app",
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyCviq3sZhRLk8olPLO8V96fjDq8ZF76FKA",
    authDomain: "racikin-995fe.firebaseapp.com",
    projectId: "racikin-995fe",
    storageBucket: "racikin-995fe.firebasestorage.app",
    messagingSenderId: "1086336359107",
    appId: "1:1086336359107:web:518fb73259373c91212076",
    measurementId: "G-Z6CLM8EM2S",
  );
}
