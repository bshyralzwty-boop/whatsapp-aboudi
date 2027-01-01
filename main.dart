import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://qdtacudfqihrntesbmux.supabase.co';
const supabaseAnonKey = 'PUT_ANON_KEY_HERE';
bool get serverReady => !supabaseAnonKey.contains('PUT_');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (serverReady) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }
  runApp(const AboudiApp());
}

class AboudiApp extends StatelessWidget {
  const AboudiApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'واتساب عبودي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFECE5DD),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF075E54),
          foregroundColor: Colors.white,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF25D366),
          foregroundColor: Colors.white,
        ),
      ),
      home: const SplashPage(),
    );
  }
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _go();
  }

  Future<void> _go() async {
    await Future.delayed(const Duration(seconds: 5));
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('user_name') ?? '';
    final time = prefs.getInt('login_time') ?? 0;
    final days = DateTime.now()
        .difference(DateTime.fromMillisecondsSinceEpoch(time))
        .inDays;
    if (!mounted) return;
    if (name.isNotEmpty && days < 90) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomePage(user: name)),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF075E54),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 52,
              backgroundColor: Color(0xFF25D366),
              child: Icon(Icons.chat, size: 56, color: Colors.white),
            ),
            SizedBox(height: 20),
            Text(
              'واتساب عبودي',
              style: TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'م/ عبد الفتاح محمد الزوطي',
              style: TextStyle(color: Colors.white70, fontSize: 20),
            ),
          ],
        ),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final fullName = TextEditingController();
  final username = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  String error = '';

  String? validate() {
    if (fullName.text.trim().split(RegExp(r'\s+')).length < 4) {
      return 'اكتب اسمك الرباعي كامل';
    }
    if (username.text.trim().length < 3) {
      return 'اكتب اسم مستخدم فريد مثل aboudi';
    }
    final p = pass.text;
    if (p.length < 8 ||
        !RegExp(r'[0-9]').hasMatch(p) ||
        !RegExp(r'[^A-Za-z0-9]').hasMatch(p)) {
      return 'كلمة السر 8 خانات على الأقل، فيها أرقام ورمز';
    }
    return null;
  }

  Future<void> login(bool signUp) async {
    final problem = validate();
    if (problem != null) {
      setState(() => error = problem);
      return;
    }
    if (serverReady) {
      try {
        final auth = Supabase.instance.client.auth;
        if (signUp) {
          await auth.signUp(
            email: email.text.trim(),
            password: pass.text,
            data: {
              'username': username.text.trim(),
              'display_name': fullName.text.trim(),
            },
          );
        } else {
          await auth.signInWithPassword(
            email: email.text.trim(),
            password: pass.text,
          );
        }
      } catch (e) {
        setState(() => error = 'خطأ في الدخول، تأكد من بياناتك');
        return;
      }
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', fullName.text.trim());
    await prefs.setInt(
      'login_time',
      DateTime.now().millisecondsSinceEpoch,
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomePage(user: fullName.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 60),
            const CircleAvatar(
              radius: 44,
              backgroundColor: Color(0xFF25D366),
              child: Icon(Icons.chat, size: 48, color: Colors.white),
            ),
            const SizedBox(height: 16),
            const Text(
              'واتساب عبودي',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            Text(serverReady ? 'متصل بالسيرفر' : 'وضع تجريبي'),
            const SizedBox(height: 24),
            TextField(
              controller: fullName,
              decoration: const InputDecoration(labelText: 'الاسم الرباعي'),
            ),
            TextField(
              controller: username,
              decoration: const InputDecoration(
                labelText: 'اسم مستخدم فريد',
                prefixText: '@',
              ),
            ),
            TextField(
              controller: email,
              decoration: const InputDecoration(
                labelText: 'البريد لاسترجاع كلمة السر',
              ),
            ),
            TextField(
              controller: pass,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'كلمة السر: أرقام ورموز',
              ),
            ),
            if (error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  error,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => login(false),
              child: const Text('دخول'),
            ),
            TextButton(
              onPressed: () => login(true),
              child: const Text('حساب جديد'),
            ),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final String user;
  const HomePage({super.key, required this.user});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const ChatsPage(),
      const StatusPage(),
      const ChannelsPage(),
      const SettingsPage(),
    ];
    return Scaffold(
      appBar: AppBar(title: Text('واتساب عبودي - ${widget.user}')),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat), label: 'الدردشات'),
          NavigationDestination(
            icon: Icon(Icons.circle_outlined),
            label: 'الحالات',
          ),
          NavigationDestination(icon: Icon(Icons.campaign), label: 'القنوات'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'الإعدادات'),
        ],
      ),
    );
  }
}

class ChatsPage extends StatelessWidget {
  const ChatsPage({super.key});
  static const chats = [
    ['نور', 'مساعد دعم', 'هلا بك في واتساب عبودي'],
    ['سارة', 'مساعد دعم', 'أقدر أساعدك وأعلمك'],
    ['أحمد', 'متصل', 'اضغط لبدء المحادثة'],
    ['مجموعة الأصدقاء', 'مجموعة', 'أهلاً بالجميع'],
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: chats.length,
      itemBuilder: (_, i) => ListTile(
        leading: CircleAvatar(child: Text(chats[i][0][0])),
        title: Text(chats[i][0]),
        subtitle: Text('${chats[i][1]} - ${chats[i][2]}'),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ChatPage(friend: chats[i][0])),
        ),
      ),
    );
  }
}

class StatusPage extends StatelessWidget {
  const StatusPage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      children: const [
        ListTile(
          leading: CircleAvatar(child: Icon(Icons.add)),
          title: Text('حالتي'),
          subtitle: Text('اضغط لإضافة صورة أو نص'),
        ),
        ListTile(
          leading: CircleAvatar(child: Text('أ')),
          title: Text('أحمد'),
          subtitle: Text('قبل 10 دقائق'),
        ),
      ],
    );
  }
}

class ChannelsPage extends StatelessWidget {
  const ChannelsPage({super.key});
  static const channels = [
    ['قناة الأخبار', 'يشوفها الكل'],
    ['قناة التقييمات', 'يشوفها الكل'],
    ['اتحاد المبرمجين', 'قناة المبرمجين'],
    ['منصة تنافس الشعراء', 'الدخول بموافقة الدعم وتعبئة رصيد'],
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: channels.length,
      itemBuilder: (_, i) => ListTile(
        leading: const CircleAvatar(child: Icon(Icons.campaign)),
        title: Text(channels[i][0]),
        subtitle: Text(channels[i][1]),
        trailing: i == 3 ? const Icon(Icons.lock) : null,
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool ghost = false;
  bool hideOnline = false;
  bool weakNet = false;
  bool appLock = false;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const ListTile(
          leading: Icon(Icons.language),
          title: Text('اللغة'),
          subtitle: Text('العربية'),
        ),
        SwitchListTile(
          title: const Text('قفل التطبيق'),
          value: appLock,
          onChanged: (v) => setState(() => appLock = v),
        ),
        SwitchListTile(
          title: const Text('وضع الشبح'),
          value: ghost,
          onChanged: (v) => setState(() => ghost = v),
        ),
        SwitchListTile(
          title: const Text('إخفاء متصل الآن'),
          value: hideOnline,
          onChanged: (v) => setState(() => hideOnline = v),
        ),
        SwitchListTile(
          title: const Text('وضع النت الضعيف'),
          subtitle: const Text('الصور ما تنزل إلا بضغطة تنزيل'),
          value: weakNet,
          onChanged: (v) => setState(() => weakNet = v),
        ),
      ],
    );
  }
}

class ChatPage extends StatefulWidget {
  final String friend;
  const ChatPage({super.key, required this.friend});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final input = TextEditingController();
  final messages = <Map<String, dynamic>>[
    {'me': false, 'text': 'هلا وغلا، نورت واتساب عبودي'},
  ];

  void send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      messages.add({'me': true, 'text': text});
      input.clear();
    });
    if (widget.friend == 'نور' || widget.friend == 'سارة') {
      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;
        setState(() {
          messages.add({
            'me': false,
            'text':
                'حياك الله، أقدر أشرح لك CV المالك وقوانين تنافس الشعراء، أو أساعدك في التطبيق',
          });
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.friend),
        actions: [
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.block),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (_, i) {
                final me = messages[i]['me'] as bool;
                return Align(
                  alignment:
                      me ? Alignment.centerRight : Alignment.centerLeft,
                  child: GestureDetector(
                    onLongPress: () => Clipboard.setData(
                      ClipboardData(text: messages[i]['text'] as String),
                    ),
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: me
                            ? const Color(0xFFDCF8C6)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        me
                            ? '${messages[i]['text']}  ✓✓'
                            : messages[i]['text'] as String,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.attach_file),
                  onPressed: () {},
                ),
                Expanded(
                  child: TextField(
                    controller: input,
                    decoration: const InputDecoration(
                      hintText: 'اكتب رسالة',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => send(),
                  ),
                ),
                IconButton(
                  onPressed: send,
                  icon: const Icon(
                    Icons.send,
                    color: Color(0xFF075E54),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
