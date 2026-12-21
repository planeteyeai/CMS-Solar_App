import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD5rkzhz1uIBrNMqM_Ve1QQdcpDFZO-S8E',
    appId: '1:497926973820:android:c1d3a65281451fdccb1cf9',
    messagingSenderId: '497926973820',
    projectId: 'solarops-b03a4',
    storageBucket: 'solarops-b03a4.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD5rkzhz1uIBrNMqM_Ve1QQdcpDFZO-S8E',
    appId: '1:497926973820:ios:YOUR_IOS_APP_ID',
    messagingSenderId: '497926973820',
    projectId: 'solarops-b03a4',
    storageBucket: 'solarops-b03a4.firebasestorage.app',
    iosBundleId: 'com.cms.sitemanager',
  );
}
