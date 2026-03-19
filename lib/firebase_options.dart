import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }

    throw UnsupportedError('Plataforma nao suportada para Firebase neste projeto.');
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBQlqRXE5OFnTOuDIJ9zyCtiTB3i3WhNRI',
    appId: '1:381233071074:android:60fb41710334e933752fbb',
    messagingSenderId: '381233071074',
    projectId: 'gestao-simples-juliano-2-57117',
    storageBucket: 'gestao-simples-juliano-2-57117.firebasestorage.app',
  );
}
