import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return const FirebaseOptions(
      apiKey: 'AIzaSyBs0Z5gHlxNWIV5D74exFR1TLeoDLa4uGA',
      appId: '1:846061878034:android:ba20853cbae7058404d1cb',
      messagingSenderId: '846061878034',
      projectId: 'whatsapp-aboudi',
      storageBucket: 'whatsapp-aboudi.firebasestorage.app',
    );
  }
}