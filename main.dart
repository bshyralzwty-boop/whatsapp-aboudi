import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  runApp(const AboudiApp());
}

const green = Color(0xFF25D366);
const gold = Color(0xFFFFD700);
const panel = Color(0xFF202C33);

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
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('name') ?? '';
    final pin = prefs.getString('pin') ?? '';
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;
    if (pin.isNotEmpty && name.isNotEmpty) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LockScreen(name: name)));
    } else if (name.isNotEmpty) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Home(name: name)));
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Login()));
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
            Text('واتساب عبودي 👑', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text('المهندس عبد الفتاح\nالملقب بـ بيرم', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, color: gold, fontWeight: FontWeight.bold, height: 1.5)),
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
    final prefs = await SharedPreferences.getInstance();
    if (_pin.text == (prefs.getString('pin') ?? '')) {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Home(name: widget.name)));
    } else {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الرقم السري غلط ❌')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.lock, size: 80, color: green),
          const SizedBox(height: 16),
          const Text('التطبيق مقفل 🔒', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          TextField(controller: _pin, obscureText: true, keyboardType: TextInputType.number, textAlign: TextAlign.center, decoration: const InputDecoration(hintText: 'الرقم السري', filled: true, fillColor: panel)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _open, style: ElevatedButton.styleFrom(backgroundColor: green), child: const Text('فتح')),
        ]),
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
      final prefs = await SharedPreferences.getInstance();
      final ghost = prefs.getBool('ghost') ?? false;
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'name': _name.text.trim(),
        'nameLower': _name.text.trim().toLowerCase(),
        'online': !ghost,
        'ghost': ghost,
        'hideOnline': false,
        'wallet': 100,
        'time': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await prefs.setString('name', _name.text.trim());
      await prefs.setString('uid', uid);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Home(name: _name.text.trim())));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.chat, size: 80, color: green),
            const SizedBox(height: 15),
            const Text('واتساب عبودي 👑', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('المهندس عبد الفتاح الملقب بـ بيرم', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: gold, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('🎁 هدية: 100 نقطة مجاناً', style: TextStyle(color: gold)),
            const SizedBox(height: 25),
            TextField(controller: _name, textAlign: TextAlign.center, decoration: InputDecoration(hintText: 'اكتب اسمك .. عبودي', filled: true, fillColor: panel, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))),
            const SizedBox(height: 15),
            SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _loading ? null : _login, style: ElevatedButton.styleFrom(backgroundColor: green), child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('دخول 🚀', style: TextStyle(fontSize: 18)))),
          ]),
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
            IconButton(icon: const Icon(Icons.privacy_tip), tooltip: 'الخصوصية والشبح', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPage()))),
            IconButton(icon: const Icon(Icons.lock), tooltip: 'الأمان', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SecurityPage()))),
          ],
          bottom: const TabBar(indicatorColor: green, isScrollable: true, tabs: [Tab(text: 'الدردشات'), Tab(text: 'المجموعات'), Tab(text: 'المجتمع'), Tab(text: 'الحالات')]),
        ),
        body: TabBarView(children: [ChatsTab(myName: name), GroupsPage(myName: name), CommunityPage(myName: name), StatusPage(myName: name)]),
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
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      ghost = prefs.getBool('ghost') ?? false;
      hideOnline = prefs.getBool('hideOnline') ?? false;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ghost', ghost);
    await prefs.setBool('hideOnline', hideOnline);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({'ghost': ghost, 'hideOnline': hideOnline, 'online': !ghost && !hideOnline}, SetOptions(merge: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الخصوصية 👻')),
      body: ListView(children: [
        SwitchListTile(title: const Text('وضع الشبح 👻'), subtitle: const Text('اسمك ما يظهر عند أي أحد، وتشوف الكل'), value: ghost, activeColor: green, onChanged: (v) { setState(() => ghost = v); _save(); }),
        SwitchListTile(title: const Text('إخفاء متصل الآن'), subtitle: const Text('تظهر غير متصل وانت داخل'), value: hideOnline, activeColor: green, onChanged: (v) { setState(() => hideOnline = v); _save(); }),
        const ListTile(leading: Icon(Icons.info, color: gold), title: Text('الشبح يخفيك من قائمة الدردشات عند الكل')),
      ]),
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
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pin', _pin.text.trim());
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_pin.text.trim().isEmpty ? 'تم إلغاء القفل' : 'تم تفعيل القفل 🔒')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأمان 🔒')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          const Text('حط رقم سري يقفل التطبيق كل ما تفتحه، واتركه فاضي للإلغاء'),
          const SizedBox(height: 16),
          TextField(controller: _pin, obscureText: true, keyboardType: TextInputType.number, textAlign: TextAlign.center, decoration: const InputDecoration(hintText: 'مثال: 1234', filled: true, fillColor: panel)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _setPin, style: ElevatedButton.styleFrom(backgroundColor: green), child: const Text('حفظ')),
        ]),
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
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(padding: const EdgeInsets.all(10), child: TextField(onChanged: (v) => setState(() => search = v.trim().toLowerCase()), decoration: InputDecoration(hintText: 'بحث عن مستخدم 🔍', filled: true, fillColor: panel, border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none)))),
      Expanded(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('users').limit(100).snapshots(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final myUid = FirebaseAuth.instance.currentUser?.uid ?? '';
            final list = snap.data!.docs.where((d) {
              final u = d.data() as Map<String, dynamic>;
              final n = (u['name'] ?? '').toString().toLowerCase();
              return d.id != myUid && u['ghost'] != true && (search.isEmpty || n.contains(search));
            }).toList();
            if (list.isEmpty) return const Center(child: Text('لا يوجد مستخدمين بعد 👋'));
            return ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final u = list[i].data() as Map<String, dynamic>;
                final name = (u['name'] ?? 'مستخدم').toString();
                final online = u['online'] == true && u['hideOnline'] != true;
                return ListTile(
                  leading: CircleAvatar(backgroundColor: green, child: Text(name.isNotEmpty ? name[0] : '?')),
                  title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(online ? 'متصل الآن 🟢' : 'غير متصل'),
                  trailing: const Icon(Icons.chat, color: green),
                  onTap: () {
                    final ids = [myUid, list[i].id]..sort();
                    Navigator.push(context, MaterialPageRoute(builder: (_) => ChatPage(chatId: 'private_${ids[0]}_${ids[1]}', chatName: name, myName: widget.myName)));
                  },
                );
              },
            );
          },
        ),
      ),
    ]);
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
          final t = await showDialog<String>(context: context, builder: (_) => AlertDialog(title: const Text('مجموعة جديدة 👥'), content: TextField(controller: c, decoration: const InputDecoration(hintText: 'اسم المجموعة')), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')), ElevatedButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('إنشاء'))]));
          if (t != null && t.isNotEmpty) {
            await FirebaseFirestore.instance.collection('groups').add({'name': t, 'owner': myName, 'time': FieldValue.serverTimestamp()});
          }
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('groups').orderBy('time', descending: true).limit(30).snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('لا توجد مجموعات، أنشئ أول مجموعة 👥'));
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final g = docs[i].data() as Map<String, dynamic>;
              final name = (g['name'] ?? 'مجموعة').toString();
              return ListTile(
                leading: const CircleAvatar(backgroundColor: green, child: Icon(Icons.group, color: Colors.white)),
                title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('أنشأها ${(g['owner'] ?? '').toString()}'),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatPage(chatId: 'group_${docs[i].id}', chatName: name, myName: myName))),
              );
            },
          );
        },
      ),
    );
  }
}

class ChatPage extends StatefulWidget {
  final String chatId, chatName, myName;
  const ChatPage({super.key, required this.chatId, required this.chatName, required this.myName});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _ctrl = TextEditingController();
  String replyTo = '';

  Future<void> _send() async {
    if (_ctrl.text.trim().isEmpty) return;
    final text = _ctrl.text.trim();
    final reply = replyTo;
    _ctrl.clear();
    setState(() => replyTo = '');
    await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').add({
      'from': widget.myName,
      'fromUid': FirebaseAuth.instance.currentUser?.uid ?? '',
      'text': text,
      'reply': reply,
      'time': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(widget.chatName)),
      body: Column(children: [
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').orderBy('time').limitToLast(50).snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final docs = snap.data!.docs;
              if (docs.isEmpty) return const Center(child: Text('ارسل أول رسالة 👋'));
              return ListView.builder(
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final m = docs[i].data() as Map<String, dynamic>;
                  final isMe = m['fromUid'] == myUid;
                  final reply = (m['reply'] ?? '').toString();
                  return Align(
                    alignment: isMe ? Alignment.centerLeft : Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () => setState(() => replyTo = (m['text'] ?? '').toString()),
                      onLongPress: isMe ? () => docs[i].reference.delete() : null,
                      child: Container(
                        margin: const EdgeInsets.all(6),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: isMe ? const Color(0xFF005C4B) : panel, borderRadius: BorderRadius.circular(10)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text((m['from'] ?? '').toString(), style: const TextStyle(fontSize: 11, color: gold, fontWeight: FontWeight.bold)),
                          if (reply.isNotEmpty) Text('↩️ $reply', style: const TextStyle(fontSize: 12, color: Colors.white70)),
                          Text((m['text'] ?? '').toString()),
                          if (isMe) const Text('✓✓', style: TextStyle(fontSize: 10, color: Colors.lightBlueAccent)),
                        ]),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        if (replyTo.isNotEmpty)
          Container(color: panel, padding: const EdgeInsets.all(8), child: Row(children: [Expanded(child: Text('الرد على: $replyTo')), IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => replyTo = ''))])),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(children: [
            Expanded(child: TextField(controller: _ctrl, decoration: InputDecoration(hintText: 'اكتب رسالتك... اضغط رسالة للرد، واضغط مطولاً لحذف رسالتك', filled: true, fillColor: const Color(0xFF2A3942), border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none)))),
            IconButton(icon: const Icon(Icons.send, color: green), onPressed: _send),
          ]),
        ),
      ]),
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
          final t = await showDialog<String>(context: context, builder: (_) => AlertDialog(title: const Text('منشور جديد ✍️'), content: TextField(controller: c, maxLines: 3), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')), ElevatedButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('نشر'))]));
          if (t != null && t.isNotEmpty) {
            await FirebaseFirestore.instance.collection('community').add({'from': myName, 'text': t, 'time': FieldValue.serverTimestamp()});
          }
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('community').orderBy('time', descending: true).limit(30).snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('المجتمع فاضي 👋'));
          return ListView.builder(itemCount: docs.length, itemBuilder: (context, i) {
            final n = docs[i].data() as Map<String, dynamic>;
            return Card(color: panel, margin: const EdgeInsets.all(10), child: ListTile(title: Text((n['from'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text((n['text'] ?? '').toString())));
          });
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
          final c = TextEditingController();
          final t = await showDialog<String>(context: context, builder: (_) => AlertDialog(title: const Text('حالة جديدة 📸'), content: TextField(controller: c, maxLines: 2, decoration: const InputDecoration(hintText: 'اكتب حالتك')), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')), ElevatedButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('نشر'))]));
          if (t != null && t.isNotEmpty) {
            await FirebaseFirestore.instance.collection('statuses').add({'from': myName, 'text': t, 'time': FieldValue.serverTimestamp()});
          }
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('statuses').orderBy('time', descending: true).limit(30).snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('لا توجد حالات بعد 📸'));
          return ListView.builder(itemCount: docs.length, itemBuilder: (context, i) {
            final n = docs[i].data() as Map<String, dynamic>;
            final from = (n['from'] ?? '').toString();
            return ListTile(leading: CircleAvatar(backgroundColor: green, child: Text(from.isNotEmpty ? from[0] : '?')), title: Text(from, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text((n['text'] ?? '').toString()));
          });
        },
      ),
    );
  }
}
