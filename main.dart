import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

final FlutterLocalNotificationsPlugin notif = FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyBs0Z5gHlxNWIV5D74exFR1TLeoDLa4uGA',
      appId: '1:846061878034:android:ba20853cbae7058404d1cb',
      messagingSenderId: '846061878034',
      projectId: 'whatsapp-aboudi',
      storageBucket: 'whatsapp-aboudi.firebasestorage.app',
    ),
  );
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  try {
    await FirebaseMessaging.instance.requestPermission();
    await notif.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    FirebaseMessaging.onMessage.listen((m) {
      notif.show(
        0,
        m.notification?.title ?? 'واتساب عبودي',
        m.notification?.body ?? '',
        const NotificationDetails(
          android: AndroidNotificationDetails('chat', 'chat'),
        ),
      );
    });
  } catch (_) {}
  runApp(const AboudiApp());
}

const green = Color(0xFF25D366);
const gold = Color(0xFFFFD700);
const panel = Color(0xFF202C33);

String fmtTime(dynamic t) {
  try {
    if (t is Timestamp) {
      final d = t.toDate();
      return '${d.day}/${d.month}/${d.year}  ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    }
    if (t is String && t.isNotEmpty) return t;
  } catch (_) {}
  return 'جاري الإرسال...';
}

Widget avatar(String name, dynamic photo, {double r = 22}) {
  final url = (photo ?? '').toString().trim();
  final fallback = CircleAvatar(
    radius: r,
    backgroundColor: green,
    child: Text(
      name.isNotEmpty ? name[0].toUpperCase() : '?',
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
  );
  if (url.isEmpty || !url.startsWith('http')) return fallback;
  return ClipOval(
    child: Image.network(
      url,
      width: r * 2,
      height: r * 2,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback,
      loadingBuilder: (c, child, p) => p == null ? child : fallback,
    ),
  );
}

Future<String> uploadFile(String path, String folder, String name) async {
  final ref = FirebaseStorage.instance.ref().child('$folder/$name');
  await ref.putFile(File(path));
  return await ref.getDownloadURL();
}

Future<String> myPhoto() async {
  try {
    return (await SharedPreferences.getInstance()).getString('photoUrl') ?? '';
  } catch (_) {
    return '';
  }
}

class AboudiApp extends StatelessWidget {
  const AboudiApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'واتساب عبودي',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B141A),
        appBarTheme: const AppBarTheme(backgroundColor: panel),
      ),
      home: const BootScreen(),
    );
  }
}

class BootScreen extends StatefulWidget {
  const BootScreen({super.key});
  @override
  State<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends State<BootScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final p = await SharedPreferences.getInstance();
    final name = p.getString('name') ?? '';
    final pin = p.getString('pin') ?? '';
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    if (pin.isNotEmpty && name.isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LockScreen(name: name)),
      );
    } else if (name.isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => Home(name: name)),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Login()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat, size: 90, color: green),
            SizedBox(height: 15),
            Text(
              'واتساب عبودي 👑',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'المهندس عبد الفتاح\nالملقب بـ بيرم',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                color: gold,
                fontWeight: FontWeight.bold,
                height: 1.5,
              ),
            ),
            SizedBox(height: 20),
            CircularProgressIndicator(color: green),
          ],
        ),
      ),
    );
  }
}

class LockScreen extends StatefulWidget {
  final String name;
  const LockScreen({super.key, required this.name});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _pin = TextEditingController();
  Future<void> _open() async {
    final p = await SharedPreferences.getInstance();
    if (_pin.text == (p.getString('pin') ?? '')) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => Home(name: widget.name)),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرقم السري غلط ❌')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 80, color: green),
            const SizedBox(height: 16),
            const Text(
              'التطبيق مقفل 🔒',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _pin,
              obscureText: true,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                hintText: 'الرقم السري',
                filled: true,
                fillColor: panel,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _open,
              style: ElevatedButton.styleFrom(backgroundColor: green),
              child: const Text('فتح'),
            ),
          ],
        ),
      ),
    );
  }
}

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _name = TextEditingController();
  bool _loading = false;

  Future<void> _login() async {
    if (_name.text.trim().isEmpty) return;
    setState(() => _loading = true);
    try {
      final cred = await FirebaseAuth.instance.signInAnonymously();
      final uid = cred.user!.uid;
      final p = await SharedPreferences.getInstance();
      final ghost = p.getBool('ghost') ?? false;
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'name': _name.text.trim(),
        'nameLower': _name.text.trim().toLowerCase(),
        'online': !ghost,
        'ghost': ghost,
        'hideOnline': false,
        'photoUrl': '',
        'wallet': 100,
        'time': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await p.setString('name', _name.text.trim());
      await p.setString('uid', uid);
      await p.setString('photoUrl', '');
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => Home(name: _name.text.trim())),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.chat, size: 80, color: green),
              const SizedBox(height: 15),
              const Text(
                'واتساب عبودي 👑',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'المهندس عبد الفتاح الملقب بـ بيرم',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: gold,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                '🎁 هدية: 100 نقطة مجاناً',
                style: TextStyle(color: gold),
              ),
              const SizedBox(height: 25),
              TextField(
                controller: _name,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: 'اكتب اسمك .. عبودي',
                  filled: true,
                  fillColor: panel,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _loading ? null : _login,
                  style: ElevatedButton.styleFrom(backgroundColor: green),
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('دخول 🚀', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Home extends StatelessWidget {
  final String name;
  const Home({super.key, required this.name});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text('واتساب عبودي - $name 👑'),
          actions: [
            IconButton(
              icon: const Icon(Icons.account_circle),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfilePage(name: name)),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.privacy_tip),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PrivacyPage()),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.lock),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SecurityPage()),
              ),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: green,
            isScrollable: true,
            tabs: [
              Tab(text: 'الدردشات'),
              Tab(text: 'المجموعات'),
              Tab(text: 'المجتمع'),
              Tab(text: 'الحالات'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ChatsTab(myName: name),
            GroupsPage(myName: name),
            CommunityPage(myName: name),
            StatusPage(myName: name),
          ],
        ),
      ),
    );
  }
}

class ProfilePage extends StatefulWidget {
  final String name;
  const ProfilePage({super.key, required this.name});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String photoUrl = '';
  bool loading = false;
  final _bio = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      photoUrl = p.getString('photoUrl') ?? '';
      _bio.text = p.getString('bio') ?? '';
    });
  }

  Future<void> _pick() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (picked == null) return;
    setState(() => loading = true);
    try {
      final url = await uploadFile(picked.path, 'profile_photos', '$uid.jpg');
      await FirebaseFirestore.instance.collection('users').doc(uid).set(
        {'photoUrl': url},
        SetOptions(merge: true),
      );
      final p = await SharedPreferences.getInstance();
      await p.setString('photoUrl', url);
      if (!mounted) return;
      setState(() => photoUrl = url);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحديث صورتك ✅')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _saveBio() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final p = await SharedPreferences.getInstance();
    await p.setString('bio', _bio.text.trim());
    await FirebaseFirestore.instance.collection('users').doc(uid).set(
      {'bio': _bio.text.trim()},
      SetOptions(merge: true),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حفظ النبذة ✅')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('بروفايلي 👤')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pick,
              child: avatar(widget.name, photoUrl, r: 70),
            ),
            const SizedBox(height: 12),
            Text(
              widget.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _bio,
              decoration: const InputDecoration(
                hintText: 'نبذة عنك...',
                filled: true,
                fillColor: panel,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveBio,
                style: ElevatedButton.styleFrom(backgroundColor: green),
                child: const Text('حفظ النبذة'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: loading ? null : _pick,
                style: ElevatedButton.styleFrom(backgroundColor: gold),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.black)
                    : const Text(
                        'تغيير الصورة 🖼️',
                        style: TextStyle(color: Colors.black),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PrivacyPage extends StatefulWidget {
  const PrivacyPage({super.key});
  @override
  State<PrivacyPage> createState() => _PrivacyPageState();
}

class _PrivacyPageState extends State<PrivacyPage> {
  bool ghost = false;
  bool hideOnline = false;
  bool hideRead = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      ghost = p.getBool('ghost') ?? false;
      hideOnline = p.getBool('hideOnline') ?? false;
      hideRead = p.getBool('hideRead') ?? false;
    });
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('ghost', ghost);
    await p.setBool('hideOnline', hideOnline);
    await p.setBool('hideRead', hideRead);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await FirebaseFirestore.instance.collection('users').doc(uid).set(
        {
          'ghost': ghost,
          'hideOnline': hideOnline,
          'hideRead': hideRead,
          'online': !ghost && !hideOnline,
        },
        SetOptions(merge: true),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الخصوصية 👻')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('وضع الشبح 👻'),
            subtitle: const Text('اسمك ما يظهر عند أي أحد'),
            value: ghost,
            activeColor: green,
            onChanged: (v) {
              setState(() => ghost = v);
              _save();
            },
          ),
          SwitchListTile(
            title: const Text('إخفاء متصل الآن'),
            value: hideOnline,
            activeColor: green,
            onChanged: (v) {
              setState(() => hideOnline = v);
              _save();
            },
          ),
          SwitchListTile(
            title: const Text('إخفاء علامة القراءة الزرقاء'),
            value: hideRead,
            activeColor: green,
            onChanged: (v) {
              setState(() => hideRead = v);
              _save();
            },
          ),
        ],
      ),
    );
  }
}

class SecurityPage extends StatefulWidget {
  const SecurityPage({super.key});
  @override
  State<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends State<SecurityPage> {
  final _pin = TextEditingController();

  Future<void> _setPin() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('pin', _pin.text.trim());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _pin.text.trim().isEmpty ? 'تم إلغاء القفل' : 'تم تفعيل القفل 🔒',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأمان 🔒')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('حط رقم سري يقفل التطبيق، واتركه فاضي للإلغاء'),
            const SizedBox(height: 16),
            TextField(
              controller: _pin,
              obscureText: true,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                hintText: 'مثال: 1234',
                filled: true,
                fillColor: panel,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _setPin,
              style: ElevatedButton.styleFrom(backgroundColor: green),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatsTab extends StatefulWidget {
  final String myName;
  const ChatsTab({super.key, required this.myName});
  @override
  State<ChatsTab> createState() => _ChatsTabState();
}

class _ChatsTabState extends State<ChatsTab> {
  String search = '';
  Set<String> blocked = {};

  @override
  void initState() {
    super.initState();
    _loadBlocked();
  }

  Future<void> _loadBlocked() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => blocked = (p.getStringList('blocked') ?? []).toSet());
  }

  Future<void> _toggleBlock(String uid, String name) async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      if (blocked.contains(uid)) {
        blocked.remove(uid);
      } else {
        blocked.add(uid);
      }
    });
    await p.setStringList('blocked', blocked.toList());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            blocked.contains(uid) ? 'تم حظر $name 🚫' : 'تم فك حظر $name ✅',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(10),
          child: TextField(
            onChanged: (v) => setState(() => search = v.trim().toLowerCase()),
            decoration: InputDecoration(
              hintText: 'بحث عن مستخدم 🔍',
              filled: true,
              fillColor: panel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .limit(100)
                .snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final myUid = FirebaseAuth.instance.currentUser?.uid ?? '';
              final list = snap.data!.docs.where((d) {
                final u = d.data() as Map<String, dynamic>;
                final n = (u['name'] ?? '').toString().toLowerCase();
                return d.id != myUid &&
                    u['ghost'] != true &&
                    (search.isEmpty || n.contains(search));
              }).toList();
              if (list.isEmpty) {
                return const Center(child: Text('لا يوجد مستخدمين بعد 👋'));
              }
              return ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final u = list[i].data() as Map<String, dynamic>;
                  final name = (u['name'] ?? 'مستخدم').toString();
                  final online = u['online'] == true && u['hideOnline'] != true;
                  final isBlocked = blocked.contains(list[i].id);
                  return ListTile(
                    leading: avatar(name, u['photoUrl']),
                    title: Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      isBlocked
                          ? 'محظور 🚫'
                          : online
                              ? 'متصل الآن 🟢'
                              : 'آخر ظهور ${fmtTime(u['time'])}${(u['bio'] ?? '').toString().isNotEmpty ? '\n${u['bio']}' : ''}',
                    ),
                    trailing: IconButton(
                      icon: Icon(
                        isBlocked ? Icons.block : Icons.chat,
                        color: isBlocked ? Colors.red : green,
                      ),
                      onPressed: () => _toggleBlock(list[i].id, name),
                    ),
                    onTap: () {
                      if (isBlocked) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('فك الحظر أولاً'),
                          ),
                        );
                        return;
                      }
                      final ids = [myUid, list[i].id]..sort();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatPage(
                            chatId: 'private_${ids[0]}_${ids[1]}',
                            chatName: name,
                            myName: widget.myName,
                            chatPhoto: (u['photoUrl'] ?? '').toString(),
                          ),
                        ),
                      );
                    },
                    onLongPress: () => _toggleBlock(list[i].id, name),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class GroupsPage extends StatelessWidget {
  final String myName;
  const GroupsPage({super.key, required this.myName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: green,
        child: const Icon(Icons.group_add),
        onPressed: () async {
          final c = TextEditingController();
          final t = await showDialog<String>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('مجموعة جديدة 👥'),
              content: TextField(
                controller: c,
                decoration: const InputDecoration(hintText: 'اسم المجموعة'),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, c.text.trim()),
                  child: const Text('إنشاء'),
                ),
              ],
            ),
          );
          if (t != null && t.isNotEmpty) {
            await FirebaseFirestore.instance.collection('groups').add({
              'name': t,
              'owner': myName,
              'time': FieldValue.serverTimestamp(),
            });
          }
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('groups')
            .orderBy('time', descending: true)
            .limit(30)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data!.docs;
          if (docs.isEmpty) {
            return const Center(
              child: Text('لا توجد مجموعات، أنشئ أول مجموعة 👥'),
            );
          }
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final g = docs[i].data() as Map<String, dynamic>;
              final name = (g['name'] ?? 'مجموعة').toString();
              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: green,
                  child: Icon(Icons.group, color: Colors.white),
                ),
                title: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'أنشأها ${(g['owner'] ?? '').toString()}\n${fmtTime(g['time'])}',
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatPage(
                      chatId: 'group_${docs[i].id}',
                      chatName: name,
                      myName: myName,
                      chatPhoto: '',
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class ChatPage extends StatefulWidget {
  final String chatId;
  final String chatName;
  final String myName;
  final String chatPhoto;
  const ChatPage({
    super.key,
    required this.chatId,
    required this.chatName,
    required this.myName,
    this.chatPhoto = '',
  });
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _ctrl = TextEditingController();
  String replyTo = '';
  final _recorder = AudioRecorder();
  bool _recording = false;
  final _player = AudioPlayer();
  String _playing = '';
  String _searchInChat = '';
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    _markRead();
  }

  Future<void> _markRead() async {
    try {
      final myUid = FirebaseAuth.instance.currentUser?.uid ?? '';
      final q = await FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.chatId)
          .collection('messages')
          .get();
      for (final d in q.docs) {
        final data = d.data();
        if ((data['fromUid'] ?? '') != myUid && data['read'] != true) {
          await d.reference.update({'read': true});
        }
      }
    } catch (_) {}
  }

  Future<void> _sendMsg(Map<String, dynamic> extra) async {
    final p = await SharedPreferences.getInstance();
    await FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.chatId)
        .collection('messages')
        .add({
      'from': widget.myName,
      'fromUid': FirebaseAuth.instance.currentUser?.uid ?? '',
      'photoUrl': p.getString('photoUrl') ?? '',
      'reply': replyTo,
      'edited': false,
      'read': false,
      'reactions': {},
      'starred': false,
      'type': 'text',
      'time': FieldValue.serverTimestamp(),
      ...extra,
    });
    if (mounted) setState(() => replyTo = '');
    await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).set(
      {'typing': ''},
      SetOptions(merge: true),
    );
  }

  Future<void> _sendText() async {
    if (_ctrl.text.trim().isEmpty) return;
    final t = _ctrl.text.trim();
    _ctrl.clear();
    await _sendMsg({'text': t});
  }

  Future<void> _sendImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );
      if (picked == null) return;
      final url = await uploadFile(
        picked.path,
        'chat_images',
        '${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await _sendMsg({'type': 'image', 'mediaUrl': url, 'text': '📸 صورة'});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  Future<void> _sendFile() async {
    try {
      final r = await FilePicker.platform.pickFiles();
      if (r == null || r.files.single.path == null) return;
      final f = r.files.single;
      final url = await uploadFile(
        f.path!,
        'chat_files',
        '${DateTime.now().millisecondsSinceEpoch}_${f.name}',
      );
      await _sendMsg({
        'type': 'file',
        'mediaUrl': url,
        'fileName': f.name,
        'text': '📄 ${f.name}',
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  Future<void> _sendLocation() async {
    await _sendMsg({
      'type': 'location',
      'text': '📍 موقعي - إب، اليمن',
      'lat': 13.9667,
      'lng': 44.1667,
    });
  }

  Future<void> _sendPoll() async {
    final c1 = TextEditingController();
    final c2 = TextEditingController();
    final q = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('استطلاع 📊'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: c1,
              decoration: const InputDecoration(hintText: 'السؤال'),
            ),
            TextField(
              controller: c2,
              decoration: const InputDecoration(
                hintText: 'الخيارات مفصولة بفاصلة',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, '${c1.text}|||${c2.text}'),
            child: const Text('نشر'),
          ),
        ],
      ),
    );
    if (q == null || !q.contains('|||')) return;
    final parts = q.split('|||');
    await _sendMsg({
      'type': 'poll',
      'text': parts[0],
      'options': parts[1].split(','),
      'votes': {},
    });
  }

  Future<void> _toggleRecord() async {
    try {
      if (_recording) {
        final path = await _recorder.stop();
        setState(() => _recording = false);
        if (path != null) {
          final url = await uploadFile(
            path,
            'chat_voice',
            '${DateTime.now().millisecondsSinceEpoch}.m4a',
          );
          await _sendMsg({
            'type': 'voice',
            'mediaUrl': url,
            'text': '🎤 رسالة صوتية',
          });
        }
      } else {
        if (await _recorder.hasPermission()) {
          final dir = await getTemporaryDirectory();
          await _recorder.start(
            const RecordConfig(encoder: AudioEncoder.aacLc),
            path:
                '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
          );
          setState(() => _recording = true);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ التسجيل: $e')),
        );
      }
    }
  }

  Future<void> _togglePlay(String url) async {
    try {
      if (_playing == url) {
        await _player.stop();
        setState(() => _playing = '');
      } else {
        await _player.play(UrlSource(url));
        setState(() => _playing = url);
      }
    } catch (_) {}
  }

  Future<void> _editMsg(
    QueryDocumentSnapshot doc,
    Map<String, dynamic> m,
  ) async {
    final c = TextEditingController(text: (m['text'] ?? '').toString());
    final t = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تعديل الرسالة ✏️'),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, c.text.trim()),
            child: const Text('حفظ التعديل'),
          ),
        ],
      ),
    );
    if (t != null && t.isNotEmpty) {
      await doc.reference.update({
        'text': t,
        'edited': true,
        'editedTime': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تعديل الرسالة ✅')),
        );
      }
    }
  }

  void _options(
    QueryDocumentSnapshot doc,
    Map<String, dynamic> m,
    bool isMe,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              children: ['❤️', '😂', '👍', '🔥', '😮', '😢'].map((e) {
                return IconButton(
                  icon: Text(e, style: const TextStyle(fontSize: 26)),
                  onPressed: () async {
                    final uid =
                        FirebaseAuth.instance.currentUser?.uid ?? '';
                    final reacts = Map<String, dynamic>.from(
                      m['reactions'] is Map ? m['reactions'] : {},
                    );
                    reacts[uid] = e;
                    await doc.reference.update({'reactions': reacts});
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                );
              }).toList(),
            ),
            ListTile(
              leading: const Icon(Icons.reply),
              title: const Text('رد'),
              onTap: () {
                Navigator.pop(context);
                setState(() => replyTo = (m['text'] ?? '').toString());
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('نسخ'),
              onTap: () {
                Clipboard.setData(
                  ClipboardData(text: (m['text'] ?? '').toString()),
                );
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.star),
              title: Text(
                (m['starred'] == true)
                    ? 'إلغاء النجمة'
                    : 'تثبيت بالنجمة ⭐',
              ),
              onTap: () {
                doc.reference.update(
                  {'starred': !(m['starred'] == true)},
                );
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('مشاركة خارج التطبيق'),
              onTap: () {
                Share.share((m['text'] ?? '').toString());
                Navigator.pop(context);
              },
            ),
            if (isMe)
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('تعديل الرسالة ✏️'),
                onTap: () {
                  Navigator.pop(context);
                  _editMsg(doc, m);
                },
              ),
            if (isMe)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('حذف عند الجميع'),
                onTap: () {
                  doc.reference.delete();
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            avatar(widget.chatName, widget.chatPhoto, r: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.chatName),
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('chats')
                        .doc(widget.chatId)
                        .snapshots(),
                    builder: (c, s) {
                      final t =
                          (s.data?.data() as Map<String, dynamic>?)?['typing'] ??
                              '';
                      return Text(
                        t.toString().isEmpty
                            ? 'اضغط مطولاً للتعديل والخيارات'
                            : t.toString(),
                        style: const TextStyle(fontSize: 11, color: green),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => setState(() => _showSearch = !_showSearch),
          ),
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () async {
              await launchUrl(Uri.parse('tel:'));
            },
          ),
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: () async {
              await launchUrl(Uri.parse('https://meet.google.com/new'));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showSearch)
            Padding(
              padding: const EdgeInsets.all(8),
              child: TextField(
                onChanged: (v) =>
                    setState(() => _searchInChat = v.toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'بحث داخل الدردشة...',
                  filled: true,
                  fillColor: panel,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .doc(widget.chatId)
                  .collection('messages')
                  .orderBy('time')
                  .limitToLast(100)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                var docs = snap.data!.docs;
                if (_searchInChat.isNotEmpty) {
                  docs = docs.where((d) {
                    final txt = ((d.data() as Map<String, dynamic>)['text'] ?? '')
                        .toString()
                        .toLowerCase();
                    return txt.contains(_searchInChat);
                  }).toList();
                }
                if (docs.isEmpty) {
                  return const Center(child: Text('ارسل أول رسالة 👋'));
                }
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final m = docs[i].data() as Map<String, dynamic>;
                    final isMe = m['fromUid'] == myUid;
                    final reply = (m['reply'] ?? '').toString();
                    final type = (m['type'] ?? 'text').toString();
                    final reacts = Map<String, dynamic>.from(
                      m['reactions'] is Map ? m['reactions'] : {},
                    );
                    final isRead = m['read'] == true;
                    final options = (m['options'] is List)
                        ? (m['options'] as List)
                        : <dynamic>[];
                    return Align(
                      alignment:
                          isMe ? Alignment.centerLeft : Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => setState(
                          () => replyTo = (m['text'] ?? '').toString(),
                        ),
                        onLongPress: () => _options(docs[i], m, isMe),
                        child: Container(
                          margin: const EdgeInsets.all(6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isMe ? const Color(0xFF005C4B) : panel,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  avatar(
                                    (m['from'] ?? '').toString(),
                                    m['photoUrl'],
                                    r: 11,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    (m['from'] ?? '').toString(),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: gold,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (m['starred'] == true)
                                    const Text(
                                      ' ⭐',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                ],
                              ),
                              if (reply.isNotEmpty)
                                Text(
                                  '↩️ $reply',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white70,
                                  ),
                                ),
                              if (type == 'image' &&
                                  (m['mediaUrl'] ?? '').toString().isNotEmpty)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    (m['mediaUrl'] ?? '').toString(),
                                    width: 220,
                                    height: 160,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Text(
                                      'تعذر تحميل الصورة',
                                    ),
                                  ),
                                ),
                              if (type == 'voice')
                                Row(
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        _playing == (m['mediaUrl'] ?? '')
                                            ? Icons.pause
                                            : Icons.play_arrow,
                                        color: gold,
                                      ),
                                      onPressed: () => _togglePlay(
                                        (m['mediaUrl'] ?? '').toString(),
                                      ),
                                    ),
                                    const Text('رسالة صوتية 🎤'),
                                  ],
                                ),
                              if (type == 'file')
                                ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(
                                    Icons.insert_drive_file,
                                    color: gold,
                                  ),
                                  title: Text(
                                    (m['fileName'] ?? 'ملف').toString(),
                                  ),
                                  onTap: () async {
                                    final u =
                                        (m['mediaUrl'] ?? '').toString();
                                    if (u.isNotEmpty) {
                                      await launchUrl(
                                        Uri.parse(u),
                                        mode: LaunchMode.externalApplication,
                                      );
                                    }
                                  },
                                ),
                              if (type == 'location')
                                ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(
                                    Icons.location_on,
                                    color: Colors.red,
                                  ),
                                  title: Text((m['text'] ?? '').toString()),
                                  onTap: () async {
                                    await launchUrl(
                                      Uri.parse(
                                        'https://www.google.com/maps/search/?api=1&query=${m['lat']},${m['lng']}',
                                      ),
                                      mode: LaunchMode.externalApplication,
                                    );
                                  },
                                ),
                              if (type == 'poll')
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '📊 ${(m['text'] ?? '').toString()}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    for (final o in options)
                                      ListTile(
                                        dense: true,
                                        contentPadding: EdgeInsets.zero,
                                        title: Text(
                                          '$o  (${(m['votes'] is Map ? m['votes'] as Map : {}).values.where((v) => v == o).length} صوت)',
                                        ),
                                        onTap: () async {
                                          final v2 = Map<String, dynamic>.from(
                                            m['votes'] is Map ? m['votes'] : {},
                                          );
                                          v2[myUid] = o;
                                          await docs[i].reference.update(
                                            {'votes': v2},
                                          );
                                        },
                                      ),
                                  ],
                                ),
                              if (type == 'text')
                                Text((m['text'] ?? '').toString()),
                              if (reacts.isNotEmpty)
                                Text(
                                  reacts.values.toSet().join(' '),
                                  style: const TextStyle(fontSize: 14),
                                ),
                              Text(
                                '${fmtTime(m['time'])}${m['edited'] == true ? ' • معدلة ✏️' : ''}${isMe ? (isRead ? '  ✓✓' : '  ✓') : ''}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white60,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          if (replyTo.isNotEmpty)
            Container(
              color: panel,
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(child: Text('الرد على: $replyTo')),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => replyTo = ''),
                  ),
                ],
              ),
            ),
          if (_recording)
            Container(
              color: Colors.red.withOpacity(0.2),
              padding: const EdgeInsets.all(8),
              child: const Row(
                children: [
                  Icon(Icons.mic, color: Colors.red),
                  SizedBox(width: 8),
                  Text('جارٍ التسجيل... اضغط الميكروفون للإيقاف والإرسال'),
                ],
              ),
            ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: ['😂', '❤️', '👍', '🔥', '👑', '😍', '🙏', '😢', '🎉', '👻']
                  .map(
                    (e) => IconButton(
                      icon: Text(e, style: const TextStyle(fontSize: 20)),
                      onPressed: () => _ctrl.text += e,
                    ),
                  )
                  .toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.attach_file),
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    builder: (_) => SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.photo),
                            title: const Text('صورة حقيقية 🖼️'),
                            onTap: () {
                              Navigator.pop(context);
                              _sendImage();
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.insert_drive_file),
                            title: const Text('ملف حقيقي 📄'),
                            onTap: () {
                              Navigator.pop(context);
                              _sendFile();
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.location_on),
                            title: const Text('موقعي 📍'),
                            onTap: () {
                              Navigator.pop(context);
                              _sendLocation();
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.poll),
                            title: const Text('استطلاع 📊'),
                            onTap: () {
                              Navigator.pop(context);
                              _sendPoll();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    onChanged: (v) async {
                      try {
                        await FirebaseFirestore.instance
                            .collection('chats')
                            .doc(widget.chatId)
                            .set(
                          {
                            'typing': v.isEmpty
                                ? ''
                                : '${widget.myName} يكتب الآن... ✍️',
                          },
                          SetOptions(merge: true),
                        );
                      } catch (_) {}
                    },
                    decoration: InputDecoration(
                      hintText: 'اكتب رسالتك... اضغط مطولاً للتعديل',
                      filled: true,
                      fillColor: const Color(0xFF2A3942),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _recording ? Icons.stop : Icons.mic,
                    color: _recording ? Colors.red : green,
                  ),
                  onPressed: _toggleRecord,
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: green),
                  onPressed: _sendText,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CommunityPage extends StatelessWidget {
  final String myName;
  const CommunityPage({super.key, required this.myName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: green,
        child: const Icon(Icons.edit),
        onPressed: () async {
          final c = TextEditingController();
          final t = await showDialog<String>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('منشور جديد ✍️'),
              content: TextField(controller: c, maxLines: 3),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, c.text.trim()),
                  child: const Text('نشر'),
                ),
              ],
            ),
          );
          if (t != null && t.isNotEmpty) {
            final photo = await myPhoto();
            await FirebaseFirestore.instance.collection('community').add({
              'from': myName,
              'photoUrl': photo,
              'text': t,
              'mediaUrl': '',
              'time': FieldValue.serverTimestamp(),
            });
          }
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('community')
            .orderBy('time', descending: true)
            .limit(30)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('المجتمع فاضي 👋'));
          }
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final n = docs[i].data() as Map<String, dynamic>;
              return Card(
                color: panel,
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: avatar(
                    (n['from'] ?? '').toString(),
                    n['photoUrl'],
                  ),
                  title: Text(
                    (n['from'] ?? '').toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (n['text'] ?? '').toString(),
                        style: const TextStyle(color: Colors.white70),
                      ),
                      if ((n['mediaUrl'] ?? '').toString().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              (n['mediaUrl'] ?? '').toString(),
                              height: 180,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const SizedBox(),
                            ),
                          ),
                        ),
                      Text(
                        fmtTime(n['time']),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class StatusPage extends StatelessWidget {
  final String myName;
  const StatusPage({super.key, required this.myName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: green,
        child: const Icon(Icons.add_a_photo),
        onPressed: () async {
          try {
            final picked = await ImagePicker().pickImage(
              source: ImageSource.gallery,
              imageQuality: 70,
            );
            String media = '';
            if (picked != null) {
              media = await uploadFile(
                picked.path,
                'status_images',
                '${DateTime.now().millisecondsSinceEpoch}.jpg',
              );
            }
            final c = TextEditingController();
            final t = await showDialog<String>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('حالة جديدة 📸'),
                content: TextField(
                  controller: c,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'اكتب حالتك',
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('إلغاء'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, c.text.trim()),
                    child: const Text('نشر'),
                  ),
                ],
              ),
            );
            if (t != null && (t.isNotEmpty || media.isNotEmpty)) {
              final photo = await myPhoto();
              await FirebaseFirestore.instance.collection('statuses').add({
                'from': myName,
                'photoUrl': photo,
                'text': t,
                'mediaUrl': media,
                'time': FieldValue.serverTimestamp(),
              });
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('خطأ: $e')),
              );
            }
          }
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('statuses')
            .orderBy('time', descending: true)
            .limit(30)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('لا توجد حالات بعد 📸'));
          }
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final n = docs[i].data() as Map<String, dynamic>;
              final from = (n['from'] ?? '').toString();
              return ListTile(
                leading: avatar(from, n['photoUrl']),
                title: Text(
                  from,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text((n['text'] ?? '').toString()),
                    if ((n['mediaUrl'] ?? '').toString().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            (n['mediaUrl'] ?? '').toString(),
                            height: 140,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox(),
                          ),
                        ),
                      ),
                    Text(
                      fmtTime(n['time']),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
