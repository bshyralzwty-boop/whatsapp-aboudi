import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AboudiApp());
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
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF202C33)),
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
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;
    if (name.isNotEmpty) {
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
            Icon(Icons.chat, size: 90, color: Color(0xFF25D366)),
            SizedBox(height: 15),
            Text('واتساب عبودي 👑', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text(
              'المهندس عبد الفتاح\nالملقب بـ بيرم',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, color: Color(0xFFFFD700), fontWeight: FontWeight.bold, height: 1.5),
            ),
            SizedBox(height: 20),
            CircularProgressIndicator(color: Color(0xFF25D366)),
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
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'name': _name.text.trim(),
        'nameLower': _name.text.trim().toLowerCase(),
        'online': true,
        'wallet': 100,
        'time': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('name', _name.text.trim());
      await prefs.setString('uid', uid);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Home(name: _name.text.trim())));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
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
              const Icon(Icons.chat, size: 80, color: Color(0xFF25D366)),
              const SizedBox(height: 15),
              const Text('واتساب عبودي 👑', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                'المهندس عبد الفتاح الملقب بـ بيرم',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Color(0xFFFFD700), fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text('🎁 هدية: 100 نقطة مجاناً', style: TextStyle(color: Color(0xFFFFD700))),
              const SizedBox(height: 25),
              TextField(
                controller: _name,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: 'اكتب اسمك .. عبودي',
                  filled: true,
                  fillColor: const Color(0xFF202C33),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _loading ? null : _login,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)),
                  child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('دخول 🚀', style: TextStyle(fontSize: 18)),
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
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('واتساب عبودي - $name 👑'),
          bottom: const TabBar(
            indicatorColor: Color(0xFF25D366),
            tabs: [Tab(text: 'الدردشات'), Tab(text: 'المجتمع'), Tab(text: 'الحالات')],
          ),
        ),
        body: TabBarView(
          children: [
            ChatsTab(myName: name),
            CommunityPage(myName: name),
            const Center(child: Text('الحالات 📸 قريباً')),
          ],
        ),
      ),
    );
  }
}

class ChatsTab extends StatelessWidget {
  final String myName;
  const ChatsTab({super.key, required this.myName});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final myUid = FirebaseAuth.instance.currentUser?.uid ?? '';
        final list = snap.data!.docs.where((d) => d.id != myUid).toList();
        if (list.isEmpty) return const Center(child: Text('لا يوجد مستخدمين بعد 👋'));
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (context, i) {
            final u = list[i].data() as Map<String, dynamic>;
            final name = (u['name'] ?? 'مستخدم').toString();
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFF25D366),
                child: Text(name.isNotEmpty ? name[0] : '?'),
              ),
              title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('متصل الآن'),
              trailing: const Icon(Icons.chat, color: Color(0xFF25D366)),
              onTap: () {
                final ids = [myUid, list[i].id]..sort();
                Navigator.push(context, MaterialPageRoute(builder: (_) => ChatPage(chatId: 'private_${ids[0]}_${ids[1]}', chatName: name, myName: myName)));
              },
            );
          },
        );
      },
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
  Future<void> _send() async {
    if (_ctrl.text.trim().isEmpty) return;
    final text = _ctrl.text.trim();
    _ctrl.clear();
    await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').add({
      'from': widget.myName,
      'fromUid': FirebaseAuth.instance.currentUser?.uid ?? '',
      'text': text,
      'time': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.chatName)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').orderBy('time').snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snap.data!.docs;
                if (docs.isEmpty) return const Center(child: Text('ارسل أول رسالة 👋'));
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final m = docs[i].data() as Map<String, dynamic>;
                    final isMe = m['from'] == widget.myName;
                    return Align(
                      alignment: isMe ? Alignment.centerLeft : Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.all(6),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isMe ? const Color(0xFF005C4B) : const Color(0xFF202C33),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text((m['text'] ?? '').toString()),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    decoration: InputDecoration(
                      hintText: 'اكتب رسالتك...',
                      filled: true,
                      fillColor: const Color(0xFF2A3942),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                IconButton(icon: const Icon(Icons.send, color: Color(0xFF25D366)), onPressed: _send),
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
        backgroundColor: const Color(0xFF25D366),
        child: const Icon(Icons.edit),
        onPressed: () async {
          final c = TextEditingController();
          final t = await showDialog<String>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('منشور جديد ✍️'),
              content: TextField(controller: c, maxLines: 3),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
                ElevatedButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('نشر')),
              ],
            ),
          );
          if (t != null && t.isNotEmpty) {
            await FirebaseFirestore.instance.collection('community').add({
              'from': myName,
              'text': t,
              'time': FieldValue.serverTimestamp(),
            });
          }
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('community').orderBy('time', descending: true).snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('المجتمع فاضي 👋'));
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final n = docs[i].data() as Map<String, dynamic>;
              return Card(
                color: const Color(0xFF202C33),
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text((n['from'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text((n['text'] ?? '').toString()),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
