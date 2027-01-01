import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://qdtacudfqihrntesbmux.supabase.co';
const supabaseAnonKey = 'sb_publishable_rlL7IsoAAMiolhztwEF2CA_7zvzNiYF';
const ownerUsername = 'aboudi';
const green = Color(0xFF075E54);
const lightGreen = Color(0xFF25D366);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  runApp(const AboudiApp());
}

class AboudiApp extends StatelessWidget {
  const AboudiApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'واتساب عبودي',
      debugShowCheckedModeBanner: false,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      ),
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: green,
          foregroundColor: Colors.white,
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: green),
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
    final username = prefs.getString('username') ?? '';
    final time = prefs.getInt('login_time') ?? 0;
    final days = DateTime.now()
        .difference(DateTime.fromMillisecondsSinceEpoch(time))
        .inDays;
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => name.isNotEmpty && days < 90
            ? HomePage(user: name, username: username)
            : const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: green,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 52,
              backgroundColor: lightGreen,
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
  bool loading = false;

  Future<void> login(bool signUp) async {
    if (fullName.text.trim().split(RegExp(r'\s+')).length < 4) {
      setState(() => error = 'اكتب اسمك الرباعي كامل');
      return;
    }
    if (username.text.trim().length < 3) {
      setState(() => error = 'اكتب اسم مستخدم فريد');
      return;
    }
    final p = pass.text;
    if (p.length < 8 ||
        !RegExp(r'[0-9]').hasMatch(p) ||
        !RegExp(r'[^A-Za-z0-9]').hasMatch(p)) {
      setState(() => error = 'كلمة السر 8 خانات، فيها أرقام ورمز');
      return;
    }
    setState(() {
      loading = true;
      error = '';
    });
    try {
      final auth = Supabase.instance.client.auth;
      if (signUp) {
        await auth.signUp(
          email: email.text.trim(),
          password: p,
          data: {
            'username': username.text.trim().toLowerCase(),
            'display_name': fullName.text.trim(),
          },
        );
      } else {
        await auth.signInWithPassword(
          email: email.text.trim(),
          password: p,
        );
      }
    } catch (e) {
      setState(() {
        loading = false;
        error = 'خطأ في الدخول: تأكد من البريد وكلمة السر، أو أنشئ حساب جديد';
      });
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', fullName.text.trim());
    await prefs.setString('username', username.text.trim().toLowerCase());
    await prefs.setInt('login_time', DateTime.now().millisecondsSinceEpoch);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomePage(
          user: fullName.text.trim(),
          username: username.text.trim().toLowerCase(),
        ),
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
            const SizedBox(height: 50),
            const CircleAvatar(
              radius: 44,
              backgroundColor: lightGreen,
              child: Icon(Icons.chat, size: 48, color: Colors.white),
            ),
            const SizedBox(height: 16),
            const Text(
              'واتساب عبودي',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            const Text('متصل بالسيرفر'),
            const SizedBox(height: 20),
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
              decoration: const InputDecoration(labelText: 'البريد'),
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
                child: Text(error, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 20),
            if (loading) const CircularProgressIndicator(color: green),
            FilledButton(
              onPressed: loading ? null : () => login(false),
              child: const Text('دخول'),
            ),
            TextButton(
              onPressed: loading ? null : () => login(true),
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
  final String username;
  const HomePage({super.key, required this.user, required this.username});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  bool ghost = false;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const ChatsPage(),
      const StatusPage(),
      const ChannelsPage(),
      ProfilePage(user: widget.user, username: widget.username),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('واتساب عبودي'),
        actions: [
          IconButton(
            tooltip: 'وضع الشبح',
            icon: Icon(
              ghost ? Icons.visibility_off : Icons.visibility,
              color: ghost ? lightGreen : Colors.white,
            ),
            onPressed: () => setState(() => ghost = !ghost),
          ),
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: pages[tab],
      floatingActionButton: FloatingActionButton(
        backgroundColor: lightGreen,
        foregroundColor: Colors.white,
        onPressed: () {},
        child: const Icon(Icons.chat),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat), label: 'الدردشات'),
          NavigationDestination(icon: Icon(Icons.donut_large), label: 'الحالات'),
          NavigationDestination(icon: Icon(Icons.campaign), label: 'القنوات'),
          NavigationDestination(icon: Icon(Icons.person), label: 'بروفايلي'),
        ],
      ),
    );
  }
}

Widget ringAvatar(String letter, {bool ai = false}) {
  return Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: lightGreen, width: 3),
    ),
    child: CircleAvatar(
      radius: 24,
      backgroundColor: ai ? green : const Color(0xFFDFE5E7),
      child: ai
          ? const Icon(Icons.auto_awesome, color: Colors.white)
          : Text(
              letter.isEmpty ? '؟' : letter,
              style: const TextStyle(color: green, fontSize: 20),
            ),
    ),
  );
}

class ChatsPage extends StatelessWidget {
  const ChatsPage({super.key});
  static const bots = [
    ['Aboudi AI', 'مساعد ذكاء اصطناعي', 'اسألني عن أي شيء'],
    ['نور', 'مساعد دعم', 'هلا بك في واتساب عبودي'],
    ['سارة', 'مساعد دعم', 'أقدر أساعدك وأعلمك'],
  ];

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: Supabase.instance.client
          .from('profiles')
          .select()
          .order('created_at'),
      builder: (context, snapshot) {
        final users = snapshot.data ?? [];
        return ListView.builder(
          itemCount: bots.length + users.length,
          itemBuilder: (_, i) {
            if (i < bots.length) {
              return ListTile(
                leading: ringAvatar(bots[i][0][0], ai: i == 0),
                title: Text(
                  bots[i][0],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('${bots[i][1]} - ${bots[i][2]}'),
                trailing: const Text('الآن', style: TextStyle(color: green)),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatPage(friend: bots[i][0]),
                  ),
                ),
              );
            }
            final u = users[i - bots.length] as Map<String, dynamic>;
            final name = (u['display_name'] ?? 'مستخدم').toString();
            return ListTile(
              leading: ringAvatar(name[0]),
              title: Text(
                name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('@${u['username'] ?? ''}'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ChatPage(friend: name)),
              ),
            );
          },
        );
      },
    );
  }
}

class StatusPage extends StatelessWidget {
  const StatusPage({super.key});
  @override
  Widget build(BuildContext context) {
    final names = ['حالتي', 'أحمد', 'محمد', 'سارة'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'الحالات',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 105,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: names.length,
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                children: [
                  ringAvatar(names[i][0]),
                  const SizedBox(height: 6),
                  Text(names[i]),
                ],
              ),
            ),
          ),
        ),
        const ListTile(
          leading: Icon(Icons.add_a_photo, color: green),
          title: Text('تحديث حالتي'),
          subtitle: Text('صورة أو نص، والحلقة الخضراء تظهر للمتابعين'),
        ),
      ],
    );
  }
}

class ChannelsPage extends StatefulWidget {
  const ChannelsPage({super.key});
  @override
  State<ChannelsPage> createState() => _ChannelsPageState();
}

class _ChannelsPageState extends State<ChannelsPage> {
  final channels = [
    ['قناة الأخبار', 'يشوفها الكل'],
    ['قناة التقييمات', 'يشوفها الكل'],
    ['اتحاد المبرمجين', 'قناة المبرمجين'],
    ['منصة تنافس الشعراء', 'بموافقة الدعم وتعبئة رصيد'],
  ];
  final following = [false, false, false, false];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: channels.length,
      itemBuilder: (_, i) => ListTile(
        leading: const CircleAvatar(
          backgroundColor: green,
          child: Icon(Icons.campaign, color: Colors.white),
        ),
        title: Text(
          channels[i][0],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(channels[i][1]),
        trailing: i == 3
            ? const Icon(Icons.lock, color: green)
            : FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: following[i] ? Colors.grey : lightGreen,
                ),
                onPressed: () => setState(() => following[i] = !following[i]),
                child: Text(following[i] ? 'تتابعها' : 'متابعة'),
              ),
      ),
    );
  }
}

class ProfilePage extends StatefulWidget {
  final String user;
  final String username;
  const ProfilePage({super.key, required this.user, required this.username});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool ghost = false;
  bool hideOnline = false;
  bool weakNet = false;
  bool appLock = false;

  @override
  Widget build(BuildContext context) {
    final isOwner = widget.username == ownerUsername;
    return ListView(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 150,
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [green, lightGreen]),
              ),
            ),
            Positioned(bottom: -45, right: 20, child: ringAvatar(widget.user[0])),
          ],
        ),
        const SizedBox(height: 55),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            widget.user,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text('@${widget.username}'),
        ),
        const SizedBox(height: 16),
        if (isOwner)
          ListTile(
            leading: const Icon(Icons.admin_panel_settings, color: green),
            title: const Text(
              'لوحة تحكم المالك',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text('تظهر لك انت بس'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminPage()),
            ),
          ),
        const ListTile(
          leading: Icon(Icons.language, color: green),
          title: Text('اللغة'),
          subtitle: Text('العربية'),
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
          title: const Text('قفل التطبيق'),
          value: appLock,
          onChanged: (v) => setState(() => appLock = v),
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

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});
  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  Future<List<dynamic>> load() {
    return Supabase.instance.client
        .from('profiles')
        .select()
        .order('created_at');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لوحة تحكم المالك')),
      body: FutureBuilder<List<dynamic>>(
        future: load(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: green));
          }
          final users = snapshot.data!;
          return ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.people, color: green),
                title: Text('عدد المستخدمين: ${users.length}'),
              ),
              const Divider(),
              ...users.map((raw) {
                final u = raw as Map<String, dynamic>;
                final banned = u['is_banned'] == true;
                return ListTile(
                  leading: ringAvatar((u['display_name'] ?? 'م').toString()[0]),
                  title: Text((u['display_name'] ?? 'مستخدم').toString()),
                  subtitle: Text('@${u['username'] ?? ''} - ${u['role'] ?? 'user'}'),
                  trailing: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: banned ? lightGreen : Colors.red,
                    ),
                    onPressed: () async {
                      await Supabase.instance.client
                          .from('profiles')
                          .update({'is_banned': !banned})
                          .eq('id', u['id']);
                      setState(() {});
                    },
                    child: Text(banned ? 'فك حظر' : 'حظر'),
                  ),
                );
              }),
            ],
          );
        },
      ),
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
  final scroll = ScrollController();
  final messages = <Map<String, dynamic>>[
    {'me': false, 'text': 'هلا وغلا، نورت واتساب عبودي'},
  ];
  bool get isBot =>
      widget.friend == 'Aboudi AI' ||
      widget.friend == 'نور' ||
      widget.friend == 'سارة';

  void toBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
    });
  }

  void send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      messages.add({'me': true, 'text': text});
      input.clear();
    });
    toBottom();
    if (isBot) {
      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;
        setState(() {
          messages.add({
            'me': false,
            'text': widget.friend == 'Aboudi AI'
                ? 'حياك، أنا Aboudi AI. أقدر أشرح لك التطبيق وCV المالك وقوانين تنافس الشعراء، وش تبغى؟'
                : 'حياك الله، أقدر أساعدك وأعلمك استخدام التطبيق',
          });
        });
        toBottom();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = TimeOfDay.now().format(context);
    return Scaffold(
      backgroundColor: const Color(0xFFECE5DD),
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            ringAvatar(widget.friend[0], ai: widget.friend == 'Aboudi AI'),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.friend, style: const TextStyle(fontSize: 17)),
                Text(
                  widget.friend == 'Aboudi AI'
                      ? 'مساعد ذكاء اصطناعي'
                      : 'متصل الآن',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.videocam), onPressed: () {}),
          IconButton(icon: const Icon(Icons.call), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scroll,
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (_, i) {
                final me = messages[i]['me'] as bool;
                return Align(
                  alignment: me ? Alignment.centerRight : Alignment.centerLeft,
                  child: GestureDetector(
                    onLongPress: () => Clipboard.setData(
                      ClipboardData(text: messages[i]['text'] as String),
                    ),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 300),
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                      decoration: BoxDecoration(
                        color: me ? const Color(0xFFDCF8C6) : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            messages[i]['text'] as String,
                            style: const TextStyle(fontSize: 16),
                          ),
                          Text(
                            me ? '$now  ✓✓' : now,
                            style: TextStyle(
                              fontSize: 11,
                              color: me ? const Color(0xFF34B7F1) : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.emoji_emotions_outlined),
                          onPressed: () {},
                        ),
                        Expanded(
                          child: TextField(
                            controller: input,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: 'رسالة',
                              border: InputBorder.none,
                            ),
                            onSubmitted: (_) => send(),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.attach_file),
                          onPressed: () {},
                        ),
                        IconButton(
                          icon: const Icon(Icons.camera_alt),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: input.text.trim().isEmpty ? null : send,
                  onLongPress: () {
                    if (input.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('جاري تسجيل الصوت')),
                      );
                    }
                  },
                  child: CircleAvatar(
                    radius: 26,
                    backgroundColor: green,
                    child: Icon(
                      input.text.trim().isEmpty ? Icons.mic : Icons.send,
                      color: Colors.white,
                    ),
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
