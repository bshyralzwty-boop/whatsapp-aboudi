// واتساب عبودي - النسخة الصخرة v4.0 - حساب ثابت للأبد + قراءة بدون نت + بناء واتساب
// إعداد المهندس عبد الفتاح الملقب بيرم - © جميع الحقوق محفوظة
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

const int appVersion = 4;
const String privacyUrl = 'https://aboudi-app-privacy.web.app';
const String appPackage = 'com.aboudi.whatsapp';

// ===== 🛡️ حماية من التعليق =====
class Guard {
  static Future<T?> withTimeout<T>(Future<T> f, {Duration t = const Duration(seconds: 15)}) async { try { return await f.timeout(t); } catch (e) { debugPrint('Timeout: $e'); return null; } }
  static void safeSetState(State s, VoidCallback fn) { if (s.mounted) s.setState(fn); }
  static Future<T?> safeCall<T>(Future<T> Function() fn) async { try { return await withTimeout(fn()); } catch (e) { debugPrint('SafeCall: $e'); return null; } }
}
class Debouncer { Timer? _t; void call(Duration d, VoidCallback fn) { _t?.cancel(); _t = Timer(d, fn); } void dispose() => _t?.cancel(); }
String waTime(Timestamp? ts) { if (ts == null) return ''; final d = ts.toDate(); final now = DateTime.now(); if (d.day == now.day && d.month == now.month && d.year == now.year) return '${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}'; if (now.difference(d).inDays == 1) return 'أمس'; return '${d.day}/${d.month}/${d.year}'; }

// ===== 🪨 الحساب الثابت + ذاكرة بدون نت =====
class Session {
  static String uid = ''; static String name = ''; static String picUrl = '';
  static bool hideSeen = true, hideTyping = true, ghost = false, dataSaver = false;
  static Set<String> blocked = {}; static Set<String> pinned = {};
  static ValueNotifier<bool> isOnline = ValueNotifier(true);
  static SharedPreferences? prefs;

  // حفظ الحساب للأبد - ما يخرج أبداً
  static Future<void> saveForever() async {
    try {
      prefs ??= await SharedPreferences.getInstance();
      await prefs!.setBool('isLoggedIn', true);
      await prefs!.setString('saved_uid', uid);
      await prefs!.setString('saved_name', name);
      await prefs!.setString('saved_pic', picUrl);
      await prefs!.setBool('saved_hideSeen', hideSeen);
      await prefs!.setBool('saved_hideTyping', hideTyping);
      await prefs!.setBool('saved_ghost', ghost);
      debugPrint('✅ الحساب انحفظ للأبد: $name');
    } catch (e) { debugPrint('SaveForever: $e'); }
  }

  // استرجاع الحساب - حتى لو Firebase خرب
  static Future<bool> restore() async {
    try {
      prefs ??= await SharedPreferences.getInstance();
      final logged = prefs!.getBool('isLoggedIn') ?? false;
      if (!logged) return false;
      uid = prefs!.getString('saved_uid') ?? '';
      name = prefs!.getString('saved_name') ?? '';
      picUrl = prefs!.getString('saved_pic') ?? '';
      hideSeen = prefs!.getBool('saved_hideSeen') ?? true;
      hideTyping = prefs!.getBool('saved_hideTyping') ?? true;
      ghost = prefs!.getBool('saved_ghost') ?? false;
      return uid.isNotEmpty && name.isNotEmpty;
    } catch (e) { return false; }
  }

  // مسح الحساب - بس لو المستخدم حذف حسابه بنفسه
  static Future<void> clearForever() async {
    try { prefs ??= await SharedPreferences.getInstance(); await prefs!.clear(); uid = ''; name = ''; picUrl = ''; } catch (e) { debugPrint('Clear: $e'); }
  }
}

class OfflineCache {
  static SharedPreferences? get _prefs => Session.prefs;
  static Future<void> saveChat(String chatId, List<Map<String, dynamic>> msgs) async { try { final last50 = msgs.length > 50 ? msgs.sublist(msgs.length - 50) : msgs; await _prefs?.setString('chat_$chatId', jsonEncode(last50)); } catch (e) { debugPrint('SaveChat: $e'); } }
  static List<Map<String, dynamic>> loadChat(String chatId) { try { final s = _prefs?.getString('chat_$chatId'); if (s == null) return []; return (jsonDecode(s) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList(); } catch (e) { return []; } }
  static Future<void> saveUsers(List<Map<String, dynamic>> users) async { try { await _prefs?.setString('cached_users', jsonEncode(users)); } catch (e) { debugPrint('SaveUsers: $e'); } }
  static List<Map<String, dynamic>> loadUsers() { try { final s = _prefs?.getString('cached_users'); if (s == null) return []; return (jsonDecode(s) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList(); } catch (e) { return []; } }
  static Future<void> addToOutbox(String chatId, Map<String, dynamic> msg) async { try { final key = 'outbox_$chatId'; final old = _prefs?.getString(key); List list = old != null ? jsonDecode(old) : []; list.add(msg); await _prefs?.setString(key, jsonEncode(list)); } catch (e) { debugPrint('Outbox: $e'); } }
  static List<Map<String, dynamic>> loadOutbox(String chatId) { try { final s = _prefs?.getString('outbox_$chatId'); if (s == null) return []; return (jsonDecode(s) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList(); } catch (e) { return []; } }
  static Future<void> clearOutbox(String chatId) async { try { await _prefs?.remove('outbox_$chatId'); } catch (e) { debugPrint('ClearOutbox: $e'); } }
}

// ===== اللغة =====
class Lang {
  static ValueNotifier<bool> isAr = ValueNotifier(true);
  static const Map<String, Map<String, String>> words = {
    'appName': {'ar': 'واتساب عبودي', 'en': 'WhatsApp Aboudi'},
    'login': {'ar': 'دخول 🚀', 'en': 'Login 🚀'},
    'enterName': {'ar': 'اكتب اسمك .. عبودي', 'en': 'Enter your name .. Aboudi'},
    'noEmail': {'ar': 'دخول باسمك وصورتك - بدون ايميل', 'en': 'Login with name & photo - No email'},
    'welcomeGift': {'ar': '🎁 هدية ترحيبية: 100 نقطة مجاناً', 'en': '🎁 Welcome Gift: 100 Free Points'},
    'privacy': {'ar': '🔒 الخصوصية', 'en': '🔒 Privacy'},
    'ghost': {'ar': '👻 وضع الشبح', 'en': '👻 Ghost Mode'},
    'hideSeen': {'ar': '✔️ إخفاء صحين القراءة', 'en': '✔️ Hide Blue Ticks'},
    'hideTyping': {'ar': '✍️ إخفاء يكتب الآن', 'en': '✍️ Hide Typing...'},
    'hideOnline': {'ar': '🕒 إخفاء آخر ظهور', 'en': '🕒 Hide Last Seen'},
    'chats': {'ar': 'الدردشات', 'en': 'Chats'},
    'community': {'ar': 'المجتمع', 'en': 'Community'},
    'status': {'ar': 'الحالات', 'en': 'Status'},
    'market': {'ar': 'السوق', 'en': 'Market'},
    'news': {'ar': 'الأخبار', 'en': 'News'},
    'wallet': {'ar': 'لوحتي 👑', 'en': 'My Panel 👑'},
    'online': {'ar': 'متصل الآن', 'en': 'Online Now'},
    'hidden': {'ar': 'مخفي 👻', 'en': 'Hidden 👻'},
    'sendMsg': {'ar': 'اكتب رسالتك...', 'en': 'Type your message...'},
    'firstMsg': {'ar': 'ارسل أول رسالة 👋', 'en': 'Send first message 👋'},
    'noUsers': {'ar': 'لا يوجد مستخدمين بعد', 'en': 'No users yet'},
    'searchFriend': {'ar': 'دور على صديقك بالاسم...', 'en': 'Search friend by name...'},
    'search': {'ar': 'بحث...', 'en': 'Search...'},
    'charge': {'ar': 'شحن 💳', 'en': 'Charge 💳'},
    'buy': {'ar': 'شراء', 'en': 'Buy'},
    'sendGift': {'ar': 'ارسل هدية 🎁', 'en': 'Send Gift 🎁'},
    'points': {'ar': 'نقطة', 'en': 'Points'},
    'newGroup': {'ar': 'مجموعة جديدة 👥', 'en': 'New Group 👥'},
    'newPost': {'ar': 'منشور جديد ✍️', 'en': 'New Post ✍️'},
    'recording': {'ar': '🎤 جاري التسجيل...', 'en': '🎤 Recording...'},
    'typing': {'ar': 'يكتب الآن... ✍️', 'en': 'Typing... ✍️'},
    'seen': {'ar': '✔✔', 'en': '✔✔'},
    'delivered': {'ar': '✔', 'en': '✔'},
    'block': {'ar': 'حظر 🚫', 'en': 'Block 🚫'},
    'unblock': {'ar': 'إلغاء الحظر', 'en': 'Unblock'},
    'deleteAccount': {'ar': 'حذف حسابي 🗑️', 'en': 'Delete My Account 🗑️'},
    'requestCharge': {'ar': 'اطلب شحن 💳', 'en': 'Request Charge 💳'},
    'youAreBlocked': {'ar': 'انت محظور 🚫', 'en': 'You are blocked 🚫'},
    'pin': {'ar': 'تثبيت 📌', 'en': 'Pin 📌'},
    'unpin': {'ar': 'إلغاء التثبيت', 'en': 'Unpin'},
    'dataSaver': {'ar': '📉 توفير البيانات', 'en': '📉 Data Saver'},
    'shareApp': {'ar': 'مشاركة التطبيق 📤', 'en': 'Share App 📤'},
    'myStatus': {'ar': 'حالتي', 'en': 'My Status'},
    'recent': {'ar': 'آخر التحديثات', 'en': 'Recent Updates'},
    'offline': {'ar': '⚠️ بدون انترنت - تقدر تقرأ كل شي', 'en': '⚠️ Offline - You can read everything'},
    'retry': {'ar': 'حاول مرة ثانية', 'en': 'Retry'},
    'pending': {'ar': '🕒 معلقة - بتنرسل لما يرجع النت', 'en': '🕒 Pending'},
  };
  static String t(String key) => words[key]![isAr.value ? 'ar' : 'en']!;
}

// ===== Storage =====
class StorageService {
  static Future<String?> uploadFile(File file, String folder, String name) async { return Guard.safeCall(() async { final ref = FirebaseStorage.instance.ref().child('$folder/${DateTime.now().millisecondsSinceEpoch}_$name'); await ref.putFile(file); return await ref.getDownloadURL(); }); }
  static Future<String?> uploadBytes(List<int> bytes, String folder, String name) async { return Guard.safeCall(() async { final ref = FirebaseStorage.instance.ref().child('$folder/${DateTime.now().millisecondsSinceEpoch}_$name'); await ref.putData(bytes); return await ref.getDownloadURL(); }); }
}
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static Future<void> init() async { try { await FirebaseMessaging.instance.requestPermission(alert: true, badge: true, sound: true); final token = await Guard.withTimeout(FirebaseMessaging.instance.getToken()); if (Session.uid.isNotEmpty && token != null) await Guard.safeCall(() => FirebaseFirestore.instance.collection('users').doc(Session.uid).set({'fcmToken': token, 'appVersion': appVersion}, SetOptions(merge: true))); await _plugin.initialize(const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher'), iOS: DarwinInitializationSettings())); FirebaseMessaging.onMessage.listen((msg) => _show(msg.notification?.title ?? 'واتساب عبودي', msg.notification?.body ?? 'رسالة جديدة')); } catch (e) { debugPrint('Notif: $e'); } }
  static Future<void> _show(String title, String body) async { try { await _plugin.show(0, title, body, const NotificationDetails(android: AndroidNotificationDetails('aboudi_chat', 'Aboudi Chat', importance: Importance.max, priority: Priority.high), iOS: DarwinNotificationDetails())); } catch (e) { debugPrint('Show: $e'); } }
}
class VoiceRecorder {
  final AudioRecorder _recorder = AudioRecorder(); final AudioPlayer _player = AudioPlayer(); String? path; bool isRecording = false;
  Future<void> start() async { try { final st = await Permission.microphone.request(); if (!st.isGranted) return; final dir = await getTemporaryDirectory(); path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a'; await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path!); isRecording = true; } catch (e) { debugPrint('Voice: $e'); } }
  Future<String?> stop() async { try { final p = await _recorder.stop(); isRecording = false; return p ?? path; } catch (e) { isRecording = false; return path; } }
  Future<void> playUrl(String url) async { try { await _player.play(UrlSource(url)); } catch (e) { debugPrint('Play: $e'); } }
}
class StatusService {
  static Future<void> addStatus(String myName, File f) async { final url = await StorageService.uploadFile(f, 'status', 'status.jpg'); if (url == null) return; await Guard.safeCall(() => FirebaseFirestore.instance.collection('status').add({'from': myName, 'fromUid': Session.uid, 'imageUrl': url, 'time': FieldValue.serverTimestamp(), 'expireAt': Timestamp.fromDate(DateTime.now().add(const Duration(hours: 24))), 'appVersion': appVersion})); }
}
class PaymentService {
  static const List<Map<String, String>> methods = [
    {'name': 'الكريمي', 'icon': '🏦', 'number': '300123456 - باسم عبودي'},
    {'name': 'أم فلوس', 'icon': '💸', 'number': '777123456 - باسم عبودي'},
    {'name': 'حوالة', 'icon': '💱', 'number': 'تواصل واتساب 777123456'},
    {'name': 'محفظة عبودي', 'icon': '💰', 'number': 'تحويل داخل التطبيق'},
  ];
  static Future<void> requestCharge(String myName, int amount, String method, String receipt) async { await Guard.safeCall(() => FirebaseFirestore.instance.collection('charge_requests').add({'user': myName, 'userUid': Session.uid, 'amount': amount, 'method': method, 'receipt': receipt, 'status': 'pending', 'time': FieldValue.serverTimestamp(), 'appVersion': appVersion})); }
  static Future<void> approveCharge(String id, String userUid, int amount) async { await Guard.safeCall(() async { await FirebaseFirestore.instance.collection('charge_requests').doc(id).update({'status': 'approved'}); await FirebaseFirestore.instance.collection('users').doc(userUid).update({'wallet': FieldValue.increment(amount), 'points': FieldValue.increment(amount)}); }); }
}
class BlockService {
  static Future<void> block(String otherUid) async { await Guard.safeCall(() => FirebaseFirestore.instance.collection('users').doc(Session.uid).collection('blocked').doc(otherUid).set({'uid': otherUid, 'time': FieldValue.serverTimestamp()})); Session.blocked.add(otherUid); }
  static Future<void> unblock(String otherUid) async { await Guard.safeCall(() => FirebaseFirestore.instance.collection('users').doc(Session.uid).collection('blocked').doc(otherUid).delete()); Session.blocked.remove(otherUid); }
  static Future<bool> amIBlockedBy(String otherUid) async { final d = await Guard.withTimeout(FirebaseFirestore.instance.collection('users').doc(otherUid).collection('blocked').doc(Session.uid).get()); return d?.exists ?? false; }
  static Future<void> loadBlocked() async { final s = await Guard.withTimeout(FirebaseFirestore.instance.collection('users').doc(Session.uid).collection('blocked').get()); if (s != null) Session.blocked = s.docs.map((e) => e.id).toSet(); }
}
class AdminSecurity {
  static const String adminPin = '2026'; static const String adminName = 'عبودي';
  static bool isAdminName(String name) => name.trim() == adminName;
  static Future<bool> askPin(BuildContext context) async { final ctrl = TextEditingController(); final ok = await showDialog<bool>(context: context, barrierDismissible: false, builder: (_) => AlertDialog(backgroundColor: const Color(0xFF202C33), title: const Text('🔐 رمز المدير'), content: TextField(controller: ctrl, keyboardType: TextInputType.number, obscureText: true, maxLength: 6, decoration: const InputDecoration(hintText: 'اكتب رمز المدير')), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')), ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('دخول'))])); return ok == true && ctrl.text.trim() == adminPin; }
}
class FileService {
  static Future<void> sendFile(String chatId, String myName) async { try { final r = await FilePicker.platform.pickFiles(type: FileType.any, withData: true); if (r == null) return; final f = r.files.first; String? url; if (f.bytes != null) url = await StorageService.uploadBytes(f.bytes!, 'files', f.name); else if (f.path != null) url = await StorageService.uploadFile(File(f.path!), 'files', f.name); if (url == null) return; await Guard.safeCall(() => FirebaseFirestore.instance.collection('chats').doc(chatId).collection('messages').add({'from': myName, 'fromUid': Session.uid, 'text': '📄 ملف: ${f.name}', 'type': 'file', 'fileName': f.name, 'fileUrl': url, 'time': FieldValue.serverTimestamp(), 'seen': false, 'appVersion': appVersion})); } catch (e) { debugPrint('File: $e'); } }
  static Future<void> backup(String myName) async { await Guard.safeCall(() => FirebaseFirestore.instance.collection('backups').doc(Session.uid).set({'user': myName, 'userUid': Session.uid, 'backupAt': FieldValue.serverTimestamp(), 'appVersion': appVersion})); }
  static Future<void> deleteAccount() async { await Guard.safeCall(() async { await FirebaseFirestore.instance.collection('users').doc(Session.uid).delete(); await Session.clearForever(); await FirebaseAuth.instance.signOut(); }); }
}
Widget userAvatar(String name, String? picUrl, double radius) { if (picUrl != null && picUrl.isNotEmpty && picUrl.startsWith('http')) return CircleAvatar(radius: radius, backgroundImage: CachedNetworkImageProvider(picUrl)); return CircleAvatar(radius: radius, backgroundColor: const Color(0xFF25D366), child: Text(name.isNotEmpty ? name[0] : '?', style: TextStyle(fontSize: radius, fontWeight: FontWeight.bold, color: Colors.white))); }
Future<String> makeUniqueName(String base) async { final q = await Guard.withTimeout(FirebaseFirestore.instance.collection('users').where('nameLower', isEqualTo: base.toLowerCase()).get()); if (q == null || q.docs.isEmpty) return base; return '$base#${DateTime.now().millisecondsSinceEpoch % 10000}'; }
String chatIdFor(String a, String b) { final ids = [a, b]..sort(); return 'private_${ids[0]}_${ids[1]}'; }

// ===== لما يرجع النت - نرسل المعلقة =====
Future<void> flushOutbox() async {
  try {
    if (Session.prefs == null) return;
    final keys = Session.prefs!.getKeys().where((k) => k.startsWith('outbox_')).toList();
    for (final key in keys) {
      final chatId = key.replaceFirst('outbox_', '');
      final msgs = OfflineCache.loadOutbox(chatId);
      for (final m in msgs) { await Guard.safeCall(() => FirebaseFirestore.instance.collection('chats').doc(chatId).collection('messages').add({'from': m['from'], 'fromUid': m['fromUid'], 'text': m['text'], 'type': 'text', 'time': FieldValue.serverTimestamp(), 'seen': false, 'appVersion': appVersion})); }
      await OfflineCache.clearOutbox(chatId);
    }
  } catch (e) { debugPrint('Flush: $e'); }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Session.prefs = await SharedPreferences.getInstance();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    // 📴 تفعيل القراءة بدون نت - Firestore
    FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true, cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED);
    // 🪨 ثبات الحساب - Firebase Auth يحفظ الدخول تلقائياً
    await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
  } catch (e) { debugPrint('Firebase: $e'); }
  Connectivity().onConnectivityChanged.listen((r) { final online = r.first != ConnectivityResult.none; Session.isOnline.value = online; if (online) flushOutbox(); });
  runApp(const AboudiApp());
}

class AboudiApp extends StatelessWidget { const AboudiApp({super.key}); @override Widget build(BuildContext context) => ValueListenableBuilder<bool>(valueListenable: Lang.isAr, builder: (context, isAr, _) => MaterialApp(debugShowCheckedModeBanner: false, title: 'WhatsApp Aboudi', locale: Locale(isAr ? 'ar' : 'en'), builder: (context, child) => Directionality(textDirection: isAr ? TextDirection.rtl : TextDirection.ltr, child: child!), theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: const Color(0xFF0B141A), primaryColor: const Color(0xFF25D366), appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF202C33))), home: const BootScreen())); }

// ===== شاشة البداية - ترجع حسابك تلقائياً، ما تخرجك أبداً =====
class BootScreen extends StatefulWidget { const BootScreen({super.key}); @override State<BootScreen> createState() => _BootScreenState(); }
class _BootScreenState extends State<BootScreen> {
  @override void initState() { super.initState(); _boot(); }
  Future<void> _boot() async {
    await Future.delayed(const Duration(milliseconds: 600));
    try {
      // 1. أول شي: حاول من Firebase Auth (الأقوى)
      final u = FirebaseAuth.instance.currentUser;
      if (u != null) {
        Session.uid = u.uid;
        final d = await Guard.withTimeout(FirebaseFirestore.instance.collection('users').doc(u.uid).get());
        if (d != null && d.exists) {
          final m = d.data() as Map<String, dynamic>; Session.name = m['name'] ?? ''; Session.picUrl = m['picUrl'] ?? '';
          await Session.saveForever(); // جدد الحفظ
          await BlockService.loadBlocked(); await NotificationService.init();
          if (!mounted) return; Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Home(name: Session.name, picUrl: Session.picUrl, ghost: Session.ghost, hideSeen: Session.hideSeen, hideTyping: Session.hideTyping))); return;
        }
      }
      // 2. لو Firebase خرب - ارجع من ذاكرة الجوال (الخطة ب)
      final restored = await Session.restore();
      if (restored) {
        // حاول تسجيل دخول صامت بدون ما يحس المستخدم
        try { if (FirebaseAuth.instance.currentUser == null) await FirebaseAuth.instance.signInAnonymously(); } catch (e) { debugPrint('Silent login: $e'); }
        if (!mounted) return; Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Home(name: Session.name, picUrl: Session.picUrl, ghost: Session.ghost, hideSeen: Session.hideSeen, hideTyping: Session.hideTyping))); return;
      }
    } catch (e) { debugPrint('Boot: $e'); }
    if (!mounted) return; Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Login()));
  }
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: const Color(0xFF111B21), body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.chat, size: 90, color: Color(0xFF25D366)), const SizedBox(height: 15), Text(Lang.t('appName'), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)), const SizedBox(height: 20), const CircularProgressIndicator(color: Color(0xFF25D366)), const SizedBox(height: 15), const Text('إعداد المهندس عبد الفتاح الملقب بيرم', style: TextStyle(color: Colors.grey))]))));
}

class Login extends StatefulWidget { const Login({super.key}); @override State<Login> createState() => _LoginState(); }
class _LoginState extends State<Login> {
  final _name = TextEditingController(); File? _pic; String? _picUrl; bool _ghost = false, _hideSeen = true, _hideTyping = true, _hideOnline = false, _loading = false;
  Future<void> _pickPic() async { final p = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80); if (p == null || !mounted) return; Guard.safeSetState(this, () => _pic = File(p.path)); final url = await StorageService.uploadFile(File(p.path), 'profiles', 'profile.jpg'); if (url != null && mounted) Guard.safeSetState(this, () => _picUrl = url); }
  Future<void> _login() async {
    if (_name.text.trim().isEmpty) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(Lang.t('enterName')))); return; }
    Guard.safeSetState(this, () => _loading = true);
    try {
      final cred = await Guard.withTimeout(FirebaseAuth.instance.signInAnonymously()); if (cred == null || cred.user == null) throw Exception('Auth failed');
      final uid = cred.user!.uid; Session.uid = uid;
      final uniqueName = await makeUniqueName(_name.text.trim());
      final doc = FirebaseFirestore.instance.collection('users').doc(uid); final snap = await Guard.withTimeout(doc.get());
      if (snap == null || !snap.exists) await Guard.safeCall(() => doc.set({'name': uniqueName, 'nameLower': uniqueName.toLowerCase(), 'ghost': _ghost, 'online': !_hideOnline, 'wallet': 100, 'points': 100, 'picUrl': _picUrl ?? '', 'lastSeen': FieldValue.serverTimestamp(), 'appVersion': appVersion, 'createdAt': FieldValue.serverTimestamp()}));
      else await Guard.safeCall(() => doc.update({'ghost': _ghost, 'online': !_hideOnline, 'appVersion': appVersion, if (_picUrl != null) 'picUrl': _picUrl}));
      Session.name = uniqueName; Session.picUrl = _picUrl ?? ''; Session.ghost = _ghost; Session.hideSeen = _hideSeen; Session.hideTyping = _hideTyping;
      // 🪨 حفظ للأبد - هنا السر
      await Session.saveForever();
      await BlockService.loadBlocked(); await NotificationService.init();
      if (!mounted) return; Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Home(name: uniqueName, picUrl: _picUrl, ghost: _ghost, hideSeen: _hideSeen, hideTyping: _hideTyping)));
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تأكد من النت وحاول مرة ثانية'))); } finally { if (mounted) Guard.safeSetState(this, () => _loading = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(actions: [TextButton(onPressed: () => Lang.isAr.value = !Lang.isAr.value, child: const Text('AR / EN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))]), body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(children: [GestureDetector(onTap: _pickPic, child: CircleAvatar(radius: 55, backgroundImage: _pic != null ? FileImage(_pic!) : null, child: _pic == null ? const Icon(Icons.camera_alt, size: 40) : null)), const SizedBox(height: 8), const Text('سجل مرة وحدة - حسابك بينحفظ للأبد 🪨', style: TextStyle(color: Colors.grey, fontSize: 12)), const SizedBox(height: 10), Text(Lang.t('appName'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)), const SizedBox(height: 6), Text(Lang.t('noEmail'), style: const TextStyle(color: Colors.grey)), const SizedBox(height: 10), Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFFFD700).withOpacity(0.15), borderRadius: BorderRadius.circular(12)), child: Text(Lang.t('welcomeGift'), textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFFFD700)))), const SizedBox(height: 15), TextField(controller: _name, textAlign: TextAlign.center, decoration: InputDecoration(hintText: Lang.t('enterName'), filled: true, fillColor: const Color(0xFF202C33), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))), const SizedBox(height: 12), Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFF1A2A33), borderRadius: BorderRadius.circular(12)), child: Column(children: [Text(Lang.t('privacy'), style: const TextStyle(fontWeight: FontWeight.bold)), SwitchListTile(title: Text(Lang.t('ghost')), value: _ghost, onChanged: (v) => Guard.safeSetState(this, () => _ghost = v)), SwitchListTile(title: Text(Lang.t('hideSeen')), value: _hideSeen, onChanged: (v) => Guard.safeSetState(this, () => _hideSeen = v)), SwitchListTile(title: Text(Lang.t('hideTyping')), value: _hideTyping, onChanged: (v) => Guard.safeSetState(this, () => _hideTyping = v)), SwitchListTile(title: Text(Lang.t('hideOnline')), value: _hideOnline, onChanged: (v) => Guard.safeSetState(this, () => _hideOnline = v))])), const SizedBox(height: 15), SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _loading ? null : _login, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)), child: _loading ? const CircularProgressIndicator(color: Colors.white) : Text(Lang.t('login'), style: const TextStyle(fontSize: 18))))]))));
}

// ===== الرئيسية - بناء واتساب =====
class Home extends StatefulWidget { final String name; final String? picUrl; final bool ghost, hideSeen, hideTyping; const Home({super.key, required this.name, this.picUrl, required this.ghost, required this.hideSeen, required this.hideTyping}); @override State<Home> createState() => _HomeState(); }
class _HomeState extends State<Home> with SingleTickerProviderStateMixin {
  late TabController _tab;
  @override void initState() { super.initState(); _tab = TabController(length: 6, vsync: this); }
  @override void dispose() { _tab.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Row(children: [GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MyProfilePage(myName: widget.name))), child: StreamBuilder<DocumentSnapshot>(stream: FirebaseFirestore.instance.collection('users').doc(Session.uid).snapshots(), builder: (context, snap) { String? pic; if (snap.hasData && snap.data!.exists) pic = (snap.data!.data() as Map<String, dynamic>)['picUrl'] as String?; return userAvatar(widget.name, pic ?? widget.picUrl, 20); })), const SizedBox(width: 8), Expanded(child: Text(Lang.t('appName'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)))]), actions: [IconButton(icon: const Icon(Icons.search), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SearchFriendsPage(myName: widget.name)))), IconButton(icon: const Icon(Icons.credit_card), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChargeRequestPage(myName: widget.name)))), PopupMenuButton<String>(onSelected: (v) { if (v == 'profile') Navigator.push(context, MaterialPageRoute(builder: (_) => MyProfilePage(myName: widget.name))); else if (v == 'charge') Navigator.push(context, MaterialPageRoute(builder: (_) => ChargeRequestPage(myName: widget.name))); else if (v == 'share') Share.share('حمل واتساب عبودي 👑\nhttps://play.google.com/store/apps/details?id=$appPackage'); else if (v == 'lang') Lang.isAr.value = !Lang.isAr.value; else if (v == 'privacy') launchUrl(Uri.parse(privacyUrl), mode: LaunchMode.externalApplication); }, itemBuilder: (_) => [const PopupMenuItem(value: 'profile', child: Text('بروفايلي 👤')), const PopupMenuItem(value: 'charge', child: Text('اطلب شحن 💳')), const PopupMenuItem(value: 'share', child: Text('مشاركة التطبيق 📤')), const PopupMenuItem(value: 'lang', child: Text('AR / EN')), const PopupMenuItem(value: 'privacy', child: Text('سياسة الخصوصية 🔒'))])], bottom: TabBar(controller: _tab, isScrollable: true, indicatorColor: const Color(0xFF25D366), labelColor: Colors.white, unselectedLabelColor: Colors.grey, tabs: [Tab(text: Lang.t('chats')), Tab(text: Lang.t('community')), Tab(text: Lang.t('status')), Tab(text: Lang.t('market')), Tab(text: Lang.t('news')), Tab(icon: Icon(AdminSecurity.isAdminName(widget.name) ? Icons.admin_panel_settings : Icons.lock))])),
    body: Column(children: [ValueListenableBuilder<bool>(valueListenable: Session.isOnline, builder: (context, online, _) => online ? const SizedBox.shrink() : Container(width: double.infinity, color: Colors.orange, padding: const EdgeInsets.all(6), child: Text(Lang.t('offline'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.black, fontSize: 12)))), Expanded(child: TabBarView(controller: _tab, children: [ChatsTab(myName: widget.name, hideSeen: widget.hideSeen, hideTyping: widget.hideTyping), CommunityPage(myName: widget.name), StatusPage(myName: widget.name), MarketPage(myName: widget.name), NewsList(myName: widget.name), AdminPage(myName: widget.name)]))]),
    floatingActionButton: FloatingActionButton(backgroundColor: const Color(0xFF25D366), child: const Icon(Icons.chat), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SearchFriendsPage(myName: widget.name)))),
  );
}

// ===== الدردشات - مثل واتساب + بدون نت =====
class ChatsTab extends StatefulWidget { final String myName; final bool hideSeen, hideTyping; const ChatsTab({super.key, required this.myName, required this.hideSeen, required this.hideTyping}); @override State<ChatsTab> createState() => _ChatsTabState(); }
class _ChatsTabState extends State<ChatsTab> {
  String _q = ''; final _deb = Debouncer();
  @override void dispose() { _deb.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Column(children: [
    Padding(padding: const EdgeInsets.all(10), child: TextField(onChanged: (v) => _deb.call(const Duration(milliseconds: 300), () { if (mounted) setState(() => _q = v.trim().toLowerCase()); }), decoration: InputDecoration(hintText: Lang.t('search'), prefixIcon: const Icon(Icons.search), filled: true, fillColor: const Color(0xFF202C33), border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none)))),
    Expanded(child: RefreshIndicator(onRefresh: () async { await Future.delayed(const Duration(milliseconds: 400)); }, child: StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('users').limit(50).snapshots(), builder: (context, snap) {
      List<Map<String, dynamic>> cachedUsers = [];
      if (snap.hasError || (!snap.hasData && !Session.isOnline.value)) {
        cachedUsers = OfflineCache.loadUsers();
        if (cachedUsers.isEmpty) return Center(child: TextButton(onPressed: () => setState(() {}), child: Text(Lang.t('retry'))));
        // عرض من الكاش بدون نت
        return ListView.builder(itemCount: cachedUsers.length, itemBuilder: (context, i) { final u = cachedUsers[i]; return ListTile(leading: userAvatar(u['name'] ?? '', u['picUrl'], 26), title: Text(u['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('📴 محفوظ في الجوال'), trailing: const Icon(Icons.chat, color: Color(0xFF25D366)), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Chat(chatId: chatIdFor(Session.uid, u['uid'] ?? ''), chatName: u['name'] ?? '', chatUid: u['uid'] ?? '', myName: widget.myName, hideSeen: widget.hideSeen, hideTyping: widget.hideTyping)))); });
      }
      if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF25D366)));
      var list = snap.data!.docs.where((d) => d.id != Session.uid).toList();
      // حفظ للقراءة بدون نت
      final toCache = list.map((d) { final m = d.data() as Map<String, dynamic>; return {'uid': d.id, 'name': m['name'], 'nameLower': m['nameLower'], 'picUrl': m['picUrl'], 'ghost': m['ghost']}; }).toList(); if (toCache.isNotEmpty) OfflineCache.saveUsers(toCache);
      if (_q.isNotEmpty) list = list.where((d) { final m = d.data() as Map<String, dynamic>; return (m['nameLower'] ?? '').toString().contains(_q); }).toList();
      list.sort((a, b) => (Session.pinned.contains(a.id) ? 0 : 1).compareTo(Session.pinned.contains(b.id) ? 0 : 1));
      if (list.isEmpty) return Center(child: Text(Lang.t('noUsers')));
      return ListView.separated(itemCount: list.length, separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFF1F2C34)), itemBuilder: (context, i) { final u = list[i].data() as Map<String, dynamic>; final name = u['name'].toString(); final uid = list[i].id; final picUrl = u['picUrl'] as String?; final isGhost = u['ghost'] == true; final pinned = Session.pinned.contains(uid); return ListTile(leading: Stack(children: [userAvatar(name, picUrl, 26), if (!isGhost) Positioned(bottom: 0, right: 0, child: Container(width: 12, height: 12, decoration: BoxDecoration(color: Colors.green, shape: BoxShape.circle, border: Border.all(color: const Color(0xFF0B141A), width: 2))))]), title: Row(children: [if (pinned) const Text('📌 ', style: TextStyle(fontSize: 12)), Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)))]), subtitle: Text(isGhost ? Lang.t('hidden') : Lang.t('online'), style: const TextStyle(color: Colors.grey)), trailing: const Icon(Icons.chat, color: Color(0xFF25D366)), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Chat(chatId: chatIdFor(Session.uid, uid), chatName: name, chatUid: uid, myName: widget.myName, hideSeen: widget.hideSeen, hideTyping: widget.hideTyping))), onLongPress: () => showModalBottomSheet(context: context, builder: (_) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [ListTile(leading: const Icon(Icons.push_pin), title: Text(pinned ? Lang.t('unpin') : Lang.t('pin')), onTap: () { Navigator.pop(context); setState(() { if (pinned) Session.pinned.remove(uid); else Session.pinned.add(uid); }); }), ListTile(leading: const Icon(Icons.block, color: Colors.red), title: Text(Lang.t('block')), onTap: () { Navigator.pop(context); BlockService.block(uid); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم حظر $name 🚫'))); })])))); });
    }))),
  ]);
}

// ===== مجتمع + حالات + سوق + أخبار =====
class CommunityPage extends StatelessWidget { final String myName; const CommunityPage({super.key, required this.myName}); @override Widget build(BuildContext context) => Scaffold(floatingActionButton: FloatingActionButton(backgroundColor: const Color(0xFF00BCD4), child: const Icon(Icons.edit), onPressed: () async { final c = TextEditingController(); final t = await showDialog<String>(context: context, builder: (_) => AlertDialog(backgroundColor: const Color(0xFF202C33), title: Text(Lang.t('newPost')), content: TextField(controller: c, maxLines: 3, decoration: const InputDecoration(hintText: 'وش عندك اليوم؟')), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')), ElevatedButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('نشر'))])); if (t != null && t.isNotEmpty) await Guard.safeCall(() => FirebaseFirestore.instance.collection('community').add({'from': myName, 'fromUid': Session.uid, 'text': t, 'likes': 0, 'comments': 0, 'time': FieldValue.serverTimestamp(), 'appVersion': appVersion})); }), body: StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('community').limit(50).snapshots(), builder: (context, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator()); var docs = List.from(snap.data!.docs); docs.sort((a, b) { final ta = (a.data() as Map<String, dynamic>)['time'] as Timestamp?; final tb = (b.data() as Map<String, dynamic>)['time'] as Timestamp?; if (ta == null || tb == null) return 0; return tb.compareTo(ta); }); if (docs.isEmpty) return const Center(child: Text('المجتمع فاضي - كن أول واحد ينشر 👋')); return ListView.builder(itemCount: docs.length, itemBuilder: (context, i) { final n = docs[i].data() as Map<String, dynamic>; return Card(color: const Color(0xFF202C33), margin: const EdgeInsets.all(10), child: ListTile(title: Text(n['from'].toString(), style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(n['text'].toString()), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.favorite, color: Colors.red), onPressed: () => Guard.safeCall(() => docs[i].reference.update({'likes': FieldValue.increment(1)}))), Text('${n['likes'] ?? 0}')] ))); }); })); }
class StatusPage extends StatelessWidget { final String myName; const StatusPage({super.key, required this.myName}); @override Widget build(BuildContext context) => Scaffold(body: Column(children: [ListTile(leading: Stack(children: [userAvatar(myName, Session.picUrl, 26), const Positioned(bottom: 0, right: 0, child: CircleAvatar(radius: 10, backgroundColor: Color(0xFF25D366), child: Icon(Icons.add, size: 14)))]), title: Text(Lang.t('myStatus')), subtitle: const Text('اضغط لإضافة حالة'), onTap: () async { final p = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: Session.dataSaver ? 40 : 80); if (p != null) { await StatusService.addStatus(myName, File(p.path)); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status posted ✅ 24h'))); } }), const Divider(), Padding(padding: const EdgeInsets.all(10), child: Align(alignment: Alignment.centerLeft, child: Text(Lang.t('recent'), style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)))), Expanded(child: StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('status').limit(50).snapshots(), builder: (context, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator()); var docs = snap.data!.docs.where((d) { final m = d.data() as Map<String, dynamic>; final exp = m['expireAt'] as Timestamp?; return exp == null || exp.toDate().isAfter(DateTime.now()); }).toList(); if (docs.isEmpty) return const Center(child: Text('No status yet 📸')); return ListView.builder(itemCount: docs.length, itemBuilder: (context, i) { final s = docs[i].data() as Map<String, dynamic>; final url = s['imageUrl'] as String?; return ListTile(leading: Container(padding: const EdgeInsets.all(2), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF25D366), width: 2)), child: url != null && url.startsWith('http') ? CircleAvatar(backgroundImage: CachedNetworkImageProvider(url)) : CircleAvatar(child: Text(s['from'].toString()[0]))), title: Text(s['from'].toString()), subtitle: Text(waTime(s['time'] as Timestamp?)), onTap: () { if (url != null) showDialog(context: context, builder: (_) => Dialog(child: CachedNetworkImage(imageUrl: url))); } }); }))) ])); }
class NewsList extends StatelessWidget { final String myName; const NewsList({super.key, required this.myName}); @override Widget build(BuildContext context) => Scaffold(floatingActionButton: FloatingActionButton(backgroundColor: const Color(0xFFF59E0B), child: const Icon(Icons.article), onPressed: () async { final c = TextEditingController(); final t = await showDialog<String>(context: context, builder: (_) => AlertDialog(backgroundColor: const Color(0xFF202C33), title: const Text('خبر جديد 📰'), content: TextField(controller: c, maxLines: 3), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')), ElevatedButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('نشر'))])); if (t != null && t.isNotEmpty) await Guard.safeCall(() => FirebaseFirestore.instance.collection('news').add({'from': myName, 'fromUid': Session.uid, 'text': t, 'likes': 0, 'time': FieldValue.serverTimestamp(), 'appVersion': appVersion})); }), body: StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('news').limit(50).snapshots(), builder: (context, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator()); var docs = List.from(snap.data!.docs); docs.sort((a, b) { final ta = (a.data() as Map<String, dynamic>)['time'] as Timestamp?; final tb = (b.data() as Map<String, dynamic>)['time'] as Timestamp?; if (ta == null || tb == null) return 0; return tb.compareTo(ta); }); return ListView.builder(itemCount: docs.length, itemBuilder: (context, i) { final n = docs[i].data() as Map<String, dynamic>; return Card(color: const Color(0xFF202C33), margin: const EdgeInsets.all(10), child: ListTile(title: Text(n['from'].toString()), subtitle: Text(n['text'].toString()), trailing: IconButton(icon: const Icon(Icons.favorite, color: Colors.red), onPressed: () => Guard.safeCall(() => docs[i].reference.update({'likes': FieldValue.increment(1)}))))); }); })); }
class MarketPage extends StatelessWidget { final String myName; const MarketPage({super.key, required this.myName}); @override Widget build(BuildContext context) => Scaffold(floatingActionButton: FloatingActionButton(backgroundColor: const Color(0xFF7C3AED), child: const Icon(Icons.add), onPressed: () async { final titleC = TextEditingController(); final priceC = TextEditingController(); final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(backgroundColor: const Color(0xFF202C33), title: const Text('اعرض خدمتك 🛒'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: titleC, decoration: const InputDecoration(hintText: 'اسم الخدمة')), const SizedBox(height: 10), TextField(controller: priceC, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'السعر'))]), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')), ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('نشر'))])); if (ok == true && titleC.text.isNotEmpty) await Guard.safeCall(() => FirebaseFirestore.instance.collection('market').add({'title': titleC.text.trim(), 'price': int.tryParse(priceC.text) ?? 0, 'seller': myName, 'sellerUid': Session.uid, 'time': FieldValue.serverTimestamp(), 'appVersion': appVersion})); }), body: StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('market').limit(50).snapshots(), builder: (context, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator()); var docs = List.from(snap.data!.docs); docs.sort((a, b) { final ta = (a.data() as Map<String, dynamic>)['time'] as Timestamp?; final tb = (b.data() as Map<String, dynamic>)['time'] as Timestamp?; if (ta == null || tb == null) return 0; return tb.compareTo(ta); }); if (docs.isEmpty) return const Center(child: Text('السوق فاضي 🛒')); return ListView.builder(itemCount: docs.length, itemBuilder: (context, i) { final m = docs[i].data() as Map<String, dynamic>; return Card(color: const Color(0xFF202C33), margin: const EdgeInsets.all(10), child: ListTile(leading: const CircleAvatar(backgroundColor: Color(0xFF7C3AED), child: Icon(Icons.store)), title: Text(m['title'].toString()), subtitle: Text('البائع: ${m['seller']}'), trailing: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFD700)), onPressed: () async { final myDoc = FirebaseFirestore.instance.collection('users').doc(Session.uid); final s = await Guard.withTimeout(myDoc.get()); if (s == null) return; final w = ((s.data() as Map<String, dynamic>)['wallet'] ?? 0) as int; final price = (m['price'] ?? 0) as int; if (w < price) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('رصيدك ما يكفي'))); return; } await Guard.safeCall(() async { await myDoc.update({'wallet': FieldValue.increment(-price)}); await FirebaseFirestore.instance.collection('users').doc(m['sellerUid'].toString()).update({'wallet': FieldValue.increment(price)}); }); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الشراء ✅'))); }, child: Text('💰 ${m['price']}', style: const TextStyle(color: Colors.black))))); }); })); }

// ===== الدردشة - مثل واتساب + بدون نت + معلقة =====
class Chat extends StatefulWidget { final String chatId, chatName, chatUid, myName; final bool hideSeen, hideTyping; const Chat({super.key, required this.chatId, required this.chatName, required this.chatUid, required this.myName, required this.hideSeen, required this.hideTyping}); @override State<Chat> createState() => _ChatState(); }
class _ChatState extends State<Chat> {
  final _ctrl = TextEditingController(); final VoiceRecorder _voice = VoiceRecorder(); Timer? _typingTimer; bool _seenDone = false; final _deb = Debouncer(); final _scroll = ScrollController();
  Future<void> _setTyping(bool typing) async { if (widget.hideTyping) return; await Guard.safeCall(() => FirebaseFirestore.instance.collection('typing').doc(widget.chatId).set({Session.uid: typing}, SetOptions(merge: true))); }
  void _markSeenOnce(List<QueryDocumentSnapshot> docs) { if (_seenDone || widget.hideSeen) return; _seenDone = true; Future.microtask(() async { for (var d in docs) { final m = d.data() as Map<String, dynamic>; if (m['fromUid'] != Session.uid && m['seen'] != true) await Guard.safeCall(() => d.reference.update({'seen': true})); } }); }
  void _scrollDown() { Future.delayed(const Duration(milliseconds: 200), () { if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut); }); }
  Future<void> _send() async {
    if (_ctrl.text.trim().isEmpty) return;
    final text = _ctrl.text.trim(); _ctrl.clear(); await _setTyping(false);
    // 📴 لو بدون نت - احفظ في الطابور واعرضها كأنها انرسلت
    if (!Session.isOnline.value) {
      await OfflineCache.addToOutbox(widget.chatId, {'from': widget.myName, 'fromUid': Session.uid, 'text': text, 'type': 'text', 'time': DateTime.now().toIso8601String(), 'pending': true});
      if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('📴 بدون نت - بيتم إرسالها أول ما يرجع النت'))); Guard.safeSetState(this, () {}); }
      return;
    }
    final blocked = await BlockService.amIBlockedBy(widget.chatUid); if (blocked && mounted) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(Lang.t('youAreBlocked')))); return; }
    await Guard.safeCall(() => FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').add({'from': widget.myName, 'fromUid': Session.uid, 'text': text, 'type': 'text', 'time': FieldValue.serverTimestamp(), 'seen': false, 'appVersion': appVersion}));
    await Guard.safeCall(() => FirebaseFirestore.instance.collection('users').doc(Session.uid).update({'points': FieldValue.increment(1), 'wallet': FieldValue.increment(1)})); _scrollDown();
  }
  Future<void> _deleteMsg(DocumentReference ref) async { final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(backgroundColor: const Color(0xFF202C33), title: const Text('حذف الرسالة؟'), content: const Text('بيتم حذفها عند الكل'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(context, true), child: const Text('حذف'))])); if (ok == true) await Guard.safeCall(() => ref.delete()); }
  @override void dispose() { _typingTimer?.cancel(); _deb.dispose(); _setTyping(false); _ctrl.dispose(); _scroll.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Row(children: [StreamBuilder<DocumentSnapshot>(stream: FirebaseFirestore.instance.collection('users').doc(widget.chatUid).snapshots(), builder: (context, snap) { String? pic; if (snap.hasData && snap.data!.exists) pic = (snap.data!.data() as Map<String, dynamic>)['picUrl'] as String?; return userAvatar(widget.chatName, pic, 20); }), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.chatName, style: const TextStyle(fontSize: 16)), StreamBuilder<DocumentSnapshot>(stream: FirebaseFirestore.instance.collection('typing').doc(widget.chatId).snapshots(), builder: (context, snap) { bool typing = false; if (snap.hasData && snap.data!.exists) typing = (snap.data!.data() as Map<String, dynamic>)[widget.chatUid] == true; return Text(typing ? Lang.t('typing') : Lang.t('online'), style: TextStyle(fontSize: 11, color: typing ? Colors.green : Colors.grey)); })]))]), actions: [IconButton(icon: const Icon(Icons.visibility), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FriendProfilePage(friendName: widget.chatName, friendUid: widget.chatUid, myName: widget.myName))))]),
    body: Column(children: [
      ValueListenableBuilder<bool>(valueListenable: Session.isOnline, builder: (context, online, _) => online ? const SizedBox.shrink() : Container(width: double.infinity, color: Colors.orange, padding: const EdgeInsets.all(6), child: Text(Lang.t('offline'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.black, fontSize: 12)))),
      Expanded(child: StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').limit(50).snapshots(includeMetadataChanges: true), builder: (context, snap) {
        // 📴 بدون نت - اقرأ من ذاكرة الجوال
        if (snap.hasError || (!snap.hasData && !Session.isOnline.value)) {
          final cached = OfflineCache.loadChat(widget.chatId); final pending = OfflineCache.loadOutbox(widget.chatId);
          final all = [...cached, ...pending];
          if (all.isEmpty) return const Center(child: Text('📴 بدون نت - لا توجد رسائل محفوظة هنا'));
          return _buildList(all, isCached: true);
        }
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        var docs = List.from(snap.data!.docs); docs.sort((a, b) { final ta = (a.data() as Map<String, dynamic>)['time'] as Timestamp?; final tb = (b.data() as Map<String, dynamic>)['time'] as Timestamp?; if (ta == null || tb == null) return 0; return ta.compareTo(tb); });
        if (docs.isNotEmpty) _markSeenOnce(docs.cast<QueryDocumentSnapshot>());
        final maps = docs.map((d) { final m = d.data() as Map<String, dynamic>; return {'from': m['from'], 'fromUid': m['fromUid'], 'text': m['text'], 'type': m['type'], 'fileUrl': m['fileUrl'], 'voiceUrl': m['voiceUrl'], 'seen': m['seen'], 'time': m['time']}; }).toList();
        if (maps.isNotEmpty) OfflineCache.saveChat(widget.chatId, maps);
        final pending = OfflineCache.loadOutbox(widget.chatId);
        final all = [...maps, ...pending];
        if (all.isEmpty) return Center(child: Text(Lang.t('firstMsg')));
        return _buildList(all);
      })),
      SafeArea(child: Padding(padding: const EdgeInsets.all(8), child: Row(children: [Expanded(child: Container(decoration: BoxDecoration(color: const Color(0xFF2A3942), borderRadius: BorderRadius.circular(25)), child: Row(children: [IconButton(icon: const Icon(Icons.emoji_emotions), onPressed: () {}), Expanded(child: TextField(controller: _ctrl, onChanged: (v) => _deb.call(const Duration(milliseconds: 300), () { _setTyping(v.isNotEmpty); _typingTimer?.cancel(); _typingTimer = Timer(const Duration(seconds: 2), () => _setTyping(false)); }), decoration: InputDecoration(hintText: Lang.t('sendMsg'), border: InputBorder.none))), IconButton(icon: const Icon(Icons.attach_file), onPressed: () => FileService.sendFile(widget.chatId, widget.myName)), IconButton(icon: const Icon(Icons.camera_alt), onPressed: () async { final p = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: Session.dataSaver ? 40 : 80); if (p != null) { final url = await StorageService.uploadFile(File(p.path), 'images', 'image.jpg'); if (url != null) await Guard.safeCall(() => FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').add({'from': widget.myName, 'fromUid': Session.uid, 'text': '📸 صورة', 'type': 'image', 'fileUrl': url, 'time': FieldValue.serverTimestamp(), 'seen': false, 'appVersion': appVersion})); } })]))), const SizedBox(width: 6), CircleAvatar(backgroundColor: const Color(0xFF25D366), child: IconButton(icon: Icon(_voice.isRecording ? Icons.stop : Icons.mic, color: Colors.white), onPressed: () async { if (!_voice.isRecording) { await _voice.start(); Guard.safeSetState(this, () {}); if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(Lang.t('recording')))); } else { final p = await _voice.stop(); Guard.safeSetState(this, () {}); if (p != null) { final url = await StorageService.uploadFile(File(p), 'voices', 'voice.m4a'); await Guard.safeCall(() => FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').add({'from': widget.myName, 'fromUid': Session.uid, 'text': '🎤 رسالة صوتية', 'type': 'voice', 'voiceUrl': url ?? '', 'time': FieldValue.serverTimestamp(), 'seen': false, 'appVersion': appVersion})); } } })), IconButton(icon: const Icon(Icons.send, color: Color(0xFF25D366)), onPressed: _send)]))),
    ]),
  );
  Widget _buildList(List<Map<String, dynamic>> list, {bool isCached = false}) {
    return Column(children: [
      if (isCached) Container(width: double.infinity, color: Colors.orange.withOpacity(0.2), padding: const EdgeInsets.all(6), child: const Text('📴 تقرأ من ذاكرة الجوال - بدون نت', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.orange))),
      Expanded(child: ListView.builder(controller: _scroll, itemCount: list.length, itemBuilder: (context, i) { final m = list[i]; final isMe = m['fromUid'] == Session.uid; final isPending = m['pending'] == true; final isVoice = m['type'] == 'voice'; final isFile = m['type'] == 'file'; final isImage = m['type'] == 'image'; return Align(alignment: isMe ? Alignment.centerLeft : Alignment.centerRight, child: Container(margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: isMe ? const Color(0xFF005C4B) : const Color(0xFF202C33), borderRadius: BorderRadius.circular(10)), child: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [if (isImage && m['fileUrl'] != null) CachedNetworkImage(imageUrl: m['fileUrl'], width: 200, height: 150, fit: BoxFit.cover), Row(mainAxisSize: MainAxisSize.min, children: [if (isVoice) const Icon(Icons.play_arrow, color: Colors.white, size: 20), if (isFile) const Icon(Icons.download, color: Colors.white, size: 20), Flexible(child: Text(m['text'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 15)))]), Row(mainAxisSize: MainAxisSize.min, children: [if (isPending) Text(Lang.t('pending'), style: const TextStyle(fontSize: 10, color: Colors.orange)), if (isMe && !isPending) Text(m['seen'] == true ? Lang.t('seen') : Lang.t('delivered'), style: const TextStyle(fontSize: 11, color: Colors.white60))])]))); }); })),
    ]);
  }
}

// ===== بحث + بروفايل + شحن + مدير =====
class SearchFriendsPage extends StatefulWidget { final String myName; const SearchFriendsPage({super.key, required this.myName}); @override State<SearchFriendsPage> createState() => _SearchFriendsPageState(); }
class _SearchFriendsPageState extends State<SearchFriendsPage> { String _q = ''; final _deb = Debouncer(); @override void dispose() { _deb.dispose(); super.dispose(); } @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: TextField(onChanged: (v) => _deb.call(const Duration(milliseconds: 300), () { if (mounted) setState(() => _q = v.trim().toLowerCase()); }), decoration: InputDecoration(hintText: Lang.t('searchFriend'), hintStyle: const TextStyle(color: Colors.grey), prefixIcon: const Icon(Icons.search, color: Colors.white), border: InputBorder.none), style: const TextStyle(color: Colors.white))), body: StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('users').limit(50).snapshots(), builder: (context, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator()); var list = snap.data!.docs.where((d) => d.id != Session.uid).toList(); if (_q.isNotEmpty) list = list.where((d) => (d.data() as Map<String, dynamic>)['nameLower'].toString().contains(_q)).toList(); if (list.isEmpty) return const Center(child: Text('ما لقيت أحد 🔍')); return ListView.builder(itemCount: list.length, itemBuilder: (context, i) { final u = list[i].data() as Map<String, dynamic>; final name = u['name'].toString(); final uid = list[i].id; return ListTile(leading: userAvatar(name, u['picUrl'] as String?, 28), title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(u['ghost'] == true ? Lang.t('hidden') : Lang.t('online')), trailing: const Icon(Icons.chat, color: Color(0xFF25D366)), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Chat(chatId: chatIdFor(Session.uid, uid), chatName: name, chatUid: uid, myName: widget.myName, hideSeen: true, hideTyping: true)))); }); }))); }
class FriendProfilePage extends StatelessWidget { final String friendName, friendUid, myName; const FriendProfilePage({super.key, required this.friendName, required this.friendUid, required this.myName}); @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(friendName), actions: [TextButton(onPressed: () async { if (Session.blocked.contains(friendUid)) await BlockService.unblock(friendUid); else await BlockService.block(friendUid); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(Session.blocked.contains(friendUid) ? 'تم الحظر 🚫' : 'تم إلغاء الحظر'))); }, child: Text(Session.blocked.contains(friendUid) ? Lang.t('unblock') : Lang.t('block'), style: const TextStyle(color: Colors.red)))]), body: StreamBuilder<DocumentSnapshot>(stream: FirebaseFirestore.instance.collection('users').doc(friendUid).snapshots(), builder: (context, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator()); final d = (snap.data!.data() as Map<String, dynamic>?) ?? {}; return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [userAvatar(friendName, d['picUrl'] as String?, 80), const SizedBox(height: 15), Text(friendName, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)), Text('💰 ${d['wallet'] ?? 0} نقطة', style: const TextStyle(color: Color(0xFFFFD700))), const SizedBox(height: 25), ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Chat(chatId: chatIdFor(Session.uid, friendUid), chatName: friendName, chatUid: friendUid, myName: myName, hideSeen: true, hideTyping: true))), icon: const Icon(Icons.chat), label: const Text('ابدأ الدردشة'))])); })); }
class MyProfilePage extends StatefulWidget { final String myName; const MyProfilePage({super.key, required this.myName}); @override State<MyProfilePage> createState() => _MyProfilePageState(); }
class _MyProfilePageState extends State<MyProfilePage> { Future<void> _changePic() async { final p = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80); if (p == null) return; final url = await StorageService.uploadFile(File(p.path), 'profiles', 'profile.jpg'); if (url != null) { await Guard.safeCall(() => FirebaseFirestore.instance.collection('users').doc(Session.uid).update({'picUrl': url})); Session.picUrl = url; await Session.saveForever(); } if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تغيير صورتك ✅'))); } Future<void> _del() async { final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(backgroundColor: const Color(0xFF202C33), title: Text(Lang.t('deleteAccount')), content: const Text('متأكد؟ حذف نهائي - ما بيرجع حسابك'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(context, true), child: const Text('حذف'))])); if (ok != true) return; await FileService.deleteAccount(); if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const Login()), (r) => false); } @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('بروفايلي')), body: StreamBuilder<DocumentSnapshot>(stream: FirebaseFirestore.instance.collection('users').doc(Session.uid).snapshots(), builder: (context, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator()); final d = (snap.data!.data() as Map<String, dynamic>?) ?? {}; return Center(child: SingleChildScrollView(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [GestureDetector(onTap: _changePic, child: Stack(children: [userAvatar(widget.myName, d['picUrl'] as String?, 80), const Positioned(bottom: 0, right: 0, child: CircleAvatar(backgroundColor: Color(0xFF25D366), child: Icon(Icons.camera_alt, color: Colors.white)))]))), const SizedBox(height: 10), const Text('🪨 حسابك محفوظ للأبد - ما بيخرجك', style: TextStyle(color: Colors.green, fontSize: 12)), const SizedBox(height: 15), Text(widget.myName, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)), const SizedBox(height: 20), ElevatedButton(onPressed: _changePic, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)), child: const Text('تغيير صورتي 📸')), const SizedBox(height: 10), SwitchListTile(title: Text(Lang.t('dataSaver')), value: Session.dataSaver, onChanged: (v) => setState(() => Session.dataSaver = v)), ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChargeRequestPage(myName: widget.myName))), child: Text(Lang.t('requestCharge'))), const SizedBox(height: 10), ElevatedButton(onPressed: () => FileService.backup(widget.myName), child: const Text('💾 نسخة احتياطية')), const SizedBox(height: 10), ElevatedButton.icon(onPressed: () => Share.share('حمل واتساب عبودي 👑\nhttps://play.google.com/store/apps/details?id=$appPackage'), icon: const Icon(Icons.share), label: Text(Lang.t('shareApp'))), const SizedBox(height: 10), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: _del, child: Text(Lang.t('deleteAccount')))])))); })); }
class ChargeRequestPage extends StatefulWidget { final String myName; const ChargeRequestPage({super.key, required this.myName}); @override State<ChargeRequestPage> createState() => _ChargeRequestPageState(); }
class _ChargeRequestPageState extends State<ChargeRequestPage> { String _m = 'الكريمي'; final _amt = TextEditingController(); final _rec = TextEditingController(); @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(Lang.t('requestCharge'))), body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [...PaymentService.methods.map((m) => Card(color: _m == m['name'] ? const Color(0xFF25D366).withOpacity(0.2) : const Color(0xFF202C33), child: ListTile(leading: Text(m['icon']!, style: const TextStyle(fontSize: 24)), title: Text(m['name']!), subtitle: Text(m['number']!), onTap: () => setState(() => _m = m['name']!)))), const SizedBox(height: 12), TextField(controller: _amt, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'المبلغ - مثال: 1000', filled: true, fillColor: Color(0xFF202C33), border: OutlineInputBorder(borderSide: BorderSide.none))), const SizedBox(height: 10), TextField(controller: _rec, decoration: const InputDecoration(hintText: 'رقم الحوالة', filled: true, fillColor: Color(0xFF202C33), border: OutlineInputBorder(borderSide: BorderSide.none))), const SizedBox(height: 15), SizedBox(width: double.infinity, height: 50, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)), onPressed: () async { final amt = int.tryParse(_amt.text.trim()) ?? 0; if (amt <= 0 || _rec.text.trim().isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتب المبلغ ورقم الحوالة'))); return; } await PaymentService.requestCharge(widget.myName, amt, _m, _rec.text.trim()); if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال طلب الشحن ✅'))); Navigator.pop(context); } }, child: const Text('إرسال طلب الشحن'))), const SizedBox(height: 15), Expanded(child: StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('charge_requests').limit(50).snapshots(), builder: (context, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator()); final list = snap.data!.docs.where((d) => (d.data() as Map<String, dynamic>)['userUid'] == Session.uid).toList(); if (list.isEmpty) return const Center(child: Text('لا توجد طلبات بعد')); return ListView.builder(itemCount: list.length, itemBuilder: (context, i) { final m = list[i].data() as Map<String, dynamic>; return ListTile(title: Text('${m['amount']} نقطة - ${m['method']}'), subtitle: Text('إيصال: ${m['receipt']}'), trailing: Chip(label: Text(m['status'] == 'pending' ? 'قيد الانتظار ⏳' : m['status'] == 'approved' ? 'تم ✅' : 'مرفوض ❌'))); }); })) ]))); }
class AdminPage extends StatelessWidget { final String myName; const AdminPage({super.key, required this.myName}); @override Widget build(BuildContext context) { if (!AdminSecurity.isAdminName(myName)) return const Scaffold(body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.lock, size: 80, color: Colors.grey), SizedBox(height: 15), Text('غير متاح 🔒', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), Text('للمدير فقط', style: TextStyle(color: Colors.grey))]))); return FutureBuilder<bool>(future: AdminSecurity.askPin(context), builder: (context, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator()); if (snap.data != true) return const Scaffold(body: Center(child: Text('رمز خاطئ ❌'))); return const AdminDashboard(); }); } }
class AdminDashboard extends StatelessWidget { const AdminDashboard({super.key}); @override Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [Container(width: double.infinity, padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: const Color(0xFFFFD700), borderRadius: BorderRadius.circular(20)), child: const Column(children: [Text('👑 لوحة المدير - عبودي', style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold)), Text('انت فقط تشوف هذه الصفحة', style: TextStyle(color: Colors.black54))])), const SizedBox(height: 15), StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('users').limit(100).snapshots(), builder: (context, snap) { if (!snap.hasData) return const CircularProgressIndicator(); int total = 0; for (var d in snap.data!.docs) total += (((d.data() as Map<String, dynamic>)['wallet'] ?? 0) as int); return Row(children: [Expanded(child: _card(Icons.download, '${snap.data!.docs.length}', 'عدد المحملين')), const SizedBox(width: 10), Expanded(child: _card(Icons.account_balance_wallet, '$total', 'إجمالي النقاط'))]); }), const SizedBox(height: 15), const Text('طلبات الشحن', style: TextStyle(fontWeight: FontWeight.bold)), StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('charge_requests').limit(50).snapshots(), builder: (context, snap) { if (!snap.hasData) return const CircularProgressIndicator(); final list = snap.data!.docs.where((d) => (d.data() as Map<String, dynamic>)['status'] == 'pending').toList(); if (list.isEmpty) return const Text('لا توجد طلبات', style: TextStyle(color: Colors.grey)); return Column(children: list.map((d) { final m = d.data() as Map<String, dynamic>; return Card(color: const Color(0xFF202C33), child: ListTile(title: Text('${m['user']} - ${m['amount']} نقطة'), subtitle: Text('${m['method']} - ${m['receipt']}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.check, color: Colors.green), onPressed: () => PaymentService.approveCharge(d.id, m['userUid'].toString(), (m['amount'] ?? 0) as int)), IconButton(icon: const Icon(Icons.close, color: Colors.red), onPressed: () => Guard.safeCall(() => d.reference.update({'status': 'rejected'})))] ))); }).toList()); }), const SizedBox(height: 15), ElevatedButton(onPressed: () => FileService.backup('عبودي'), child: const Text('💾 نسخة احتياطية')), const SizedBox(height: 10), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () async { final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(backgroundColor: const Color(0xFF202C33), title: const Text('طوارئ المدير 🚨'), content: const Text('تفعيل وضع الصيانة؟'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')), ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('تفعيل'))])); if (ok == true) await Guard.safeCall(() => FirebaseFirestore.instance.collection('settings').doc('global').set({'maintenance': true, 'message': 'التطبيق تحت الصيانة 👑', 'time': FieldValue.serverTimestamp()}, SetOptions(merge: true))); }, child: const Text('🚨 وضع الصيانة'))])); Widget _card(IconData icon, String v, String l) => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFF202C33), borderRadius: BorderRadius.circular(15)), child: Column(children: [Icon(icon, color: const Color(0xFF25D366), size: 30), const SizedBox(height: 8), Text(v, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)), Text(l, style: const TextStyle(color: Colors.grey, fontSize: 12))])); }