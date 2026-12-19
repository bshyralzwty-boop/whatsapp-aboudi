import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: const FirebaseOptions(apiKey: 'AIzaSyBs0Z5gHlxNWIV5D74exFR1TLeoDLa4uGA', appId: '1:846061878034:android:ba20853cbae7058404d1cb', messagingSenderId: '846061878034', projectId: 'whatsapp-aboudi', storageBucket: 'whatsapp-aboudi.firebasestorage.app'));
  try { await FirebaseAuth.instance.signInAnonymously(); } catch (_) {}
  await loadLang();
  await loadCurrent();
  runApp(const AboudiApp());
}
const green = Color(0xFF25D366);
const waDarkGreen = Color(0xFF075E54);
const waTeal = Color(0xFF128C7E);
const gold = Color(0xFFFFD700);
const panel = Color(0xFF202C33);
const waBg = Color(0xFF0B141A);
const waBubbleMe = Color(0xFF005C4B);
const waBubbleOther = Color(0xFF202C33);
String curUid = ''; String curName = ''; String curPhoto = ''; String curLang = 'ar';
Future<void> loadLang() async { final p=await SharedPreferences.getInstance(); curLang=p.getString('lang') ?? 'ar'; }
Future<void> toggleLang() async { final p=await SharedPreferences.getInstance(); curLang=curLang=='ar' ? 'en' : 'ar'; await p.setString('lang', curLang); }
Map<String, Map<String, String>> trMap = {
  'ar': {'app':'واتساب عبودي 👑', 'engineer':'المهندس عبد الفتاح الزوطي', 'chats':'الدردشات', 'groups':'المجموعات', 'community':'المجتمع', 'status':'الحالات', 'search':'بحث عن مستخدم 🔍', 'noUsers':'لا يوجد مستخدمين بعد 👋', 'sendFirst':'ارسل أول رسالة 👋', 'write':'اكتب رسالتك...', 'profile':'بروفايلي 👤', 'privacy':'الخصوصية 👻', 'security':'الأمان 🔒', 'newGroup':'مجموعة جديدة 👥', 'newPost':'منشور جديد ✍️', 'newStatus':'حالة جديدة 📸', 'save':'حفظ', 'cancel':'إلغاء', 'login':'دخول 🚀', 'enterName':'اكتب اسمك .. عبودي', 'online':'متصل الآن 🟢', 'typing':'يكتب الآن... ✍️', 'blocked':'محظور 🚫', 'ghost':'وضع الشبح 👻', 'ghostSub':'اسمك وصورتك ما تظهر عند أي أحد', 'hideOnline':'إخفاء متصل الآن', 'hideOnlineSub':'ما أحد يشوفك متصل', 'hideLast':'إخفاء آخر ظهور', 'hideLastSub':'ما أحد يشوف آخر ظهور لك', 'hideBlue':'إخفاء الصح الزرقاء ✓✓', 'hideBlueSub':'ما أحد يعرف إنك قريت رسالته', 'ghostNote':'👻 وضع الشبح = كل الخصوصية شغالة مع بعض، انت تشوف الكل بس ما أحد يشوفك', 'locked':'التطبيق مقفل 🔒', 'pinHint':'الرقم السري', 'open':'فتح', 'wrongPin':'الرقم السري غلط ❌', 'bioHint':'نبذة عنك...', 'saveBio':'حفظ النبذة', 'changePhoto':'تغيير الصورة 🖼️', 'photoUpdated':'تم تحديث صورتك ✅', 'bioSaved':'تم حفظ النبذة ✅', 'wallet':'محفظتي', 'points':'نقطة', 'switchAcc':'تبديل الحساب / إضافة حساب', 'myAcc':'حساباتي في نفس الجوال 👥', 'currentAcc':'الحساب الحالي ✅', 'tapSwitch':'اضغط للتبديل', 'addAcc':'إضافة حساب جديد +', 'newAcc':'حساب جديد', 'newAccHint':'اسم الحساب الجديد', 'add':'إضافة', 'groupNameHint':'اسم المجموعة', 'create':'إنشاء', 'noGroups':'لا توجد مجموعات، أنشئ أول مجموعة 👥', 'createdBy':'أنشأها', 'emptyCommunity':'المجتمع فاضي 👋', 'noStatus':'لا توجد حالات بعد 📸 - الحالات تختفي بعد 24 ساعة', 'statusHint':'اكتب حالتك', 'publish':'نشر', 'reply':'رد', 'copy':'نسخ', 'star':'تثبيت بالنجمة ⭐', 'unstar':'إلغاء النجمة', 'share':'مشاركة', 'edit':'تعديل الرسالة ✏️', 'deleteAll':'حذف عند الجميع', 'editTitle':'تعديل الرسالة ✏️', 'saveEdit':'حفظ التعديل', 'copied':'تم النسخ للمشاركة ✅', 'replyTo':'الرد على:', 'image':'📸 صورة', 'imageErr':'تعذر تحميل الصورة', 'photo':'صورة 🖼️', 'videoCall':'مكالمة فيديو 📹', 'voiceCall':'مكالمة صوتية 📞', 'callLink':'رابط المكالمة: meet.google.com/new', 'copyLink':'نسخ الرابط', 'pinTitle':'حط رقم سري يقفل التطبيق، واتركه فاضي للإلغاء', 'pinExample':'مثال: 1234', 'pinOn':'تم تفعيل القفل 🔒', 'pinOff':'تم إلغاء القفل', 'err':'خطأ: ', 'lastSeen':'آخر ظهور', 'myProfile':'بروفايلي', 'blockedMsg':'تم حظر', 'unblockedMsg':'تم فك حظر'},
  'en': {'app':'Aboudi WhatsApp 👑', 'engineer':'Engineer Abdul Fattah Al-Zouti', 'chats':'Chats', 'groups':'Groups', 'community':'Community', 'status':'Status', 'search':'Search user 🔍', 'noUsers':'No users yet 👋', 'sendFirst':'Send first message 👋', 'write':'Type a message...', 'profile':'My Profile 👤', 'privacy':'Privacy 👻', 'security':'Security 🔒', 'newGroup':'New Group 👥', 'newPost':'New Post ✍️', 'newStatus':'New Status 📸', 'save':'Save', 'cancel':'Cancel', 'login':'Login 🚀', 'enterName':'Type your name .. Aboudi', 'online':'Online 🟢', 'typing':'Typing... ✍️', 'blocked':'Blocked 🚫', 'ghost':'Ghost Mode 👻', 'ghostSub':'Your name and photo are hidden from everyone', 'hideOnline':'Hide Online', 'hideOnlineSub':'Nobody sees you online', 'hideLast':'Hide Last Seen', 'hideLastSub':'Nobody sees your last seen', 'hideBlue':'Hide Blue Ticks ✓✓', 'hideBlueSub':'Nobody knows you read their message', 'ghostNote':'👻 Ghost Mode = all privacy ON, you see everyone but nobody sees you', 'locked':'App is Locked 🔒', 'pinHint':'PIN Code', 'open':'Open', 'wrongPin':'Wrong PIN ❌', 'bioHint':'Bio about you...', 'saveBio':'Save Bio', 'changePhoto':'Change Photo 🖼️', 'photoUpdated':'Photo updated ✅', 'bioSaved':'Bio saved ✅', 'wallet':'My Wallet', 'points':'points', 'switchAcc':'Switch Account / Add Account', 'myAcc':'My Accounts on Same Phone 👥', 'currentAcc':'Current Account ✅', 'tapSwitch':'Tap to switch', 'addAcc':'Add New Account +', 'newAcc':'New Account', 'newAccHint':'New account name', 'add':'Add', 'groupNameHint':'Group name', 'create':'Create', 'noGroups':'No groups, create first group 👥', 'createdBy':'Created by', 'emptyCommunity':'Community is empty 👋', 'noStatus':'No status yet 📸 - Status disappears after 24h', 'statusHint':'Write your status', 'publish':'Publish', 'reply':'Reply', 'copy':'Copy', 'star':'Star ⭐', 'unstar':'Unstar', 'share':'Share', 'edit':'Edit Message ✏️', 'deleteAll':'Delete for Everyone', 'editTitle':'Edit Message ✏️', 'saveEdit':'Save Edit', 'copied':'Copied for sharing ✅', 'replyTo':'Reply to:', 'image':'📸 Photo', 'imageErr':'Failed to load image', 'photo':'Photo 🖼️', 'videoCall':'Video Call 📹', 'voiceCall':'Voice Call 📞', 'callLink':'Call link: meet.google.com/new', 'copyLink':'Copy Link', 'pinTitle':'Set a PIN to lock the app, leave empty to remove', 'pinExample':'Example: 1234', 'pinOn':'Lock enabled 🔒', 'pinOff':'Lock removed', 'err':'Error: ', 'lastSeen':'Last seen', 'myProfile':'My Profile', 'blockedMsg':'Blocked', 'unblockedMsg':'Unblocked'},
};
String tr(String k)=>trMap[curLang]?[k] ?? trMap['ar']?[k] ?? k;
String fmtTime(dynamic t){ try{ if(t is Timestamp){ final d=t.toDate(); return '${d.day}/${d.month}/${d.year}  ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}'; } }catch(_){} return curLang=='ar' ? 'جاري الإرسال...' : 'Sending...'; }
Widget avatar(String name, dynamic photo, {double r=22}){ final url=(photo??'').toString().trim(); final fb=CircleAvatar(radius:r, backgroundColor:green, child:Text(name.isNotEmpty?name[0].toUpperCase():'?', style:const TextStyle(color:Colors.white, fontWeight:FontWeight.bold))); if(url.isEmpty||!url.startsWith('http')) return fb; return ClipOval(child: Image.network(url, width:r*2, height:r*2, fit:BoxFit.cover, errorBuilder:(_,__,___)=>fb)); }
Future<String> uploadFile(String path, String folder, String name) async { try{ final uri=Uri.parse('https://catbox.moe/user/api.php'); final req=http.MultipartRequest('POST', uri)..fields['reqtype']='fileupload'..files.add(await http.MultipartFile.fromPath('fileToUpload', path)); final res=await req.send(); final url=(await res.stream.bytesToString()).trim(); if(url.startsWith('https://')) return url; }catch(_){} final uri2=Uri.parse('https://0x0.st'); final req2=http.MultipartRequest('POST', uri2)..files.add(await http.MultipartFile.fromPath('file', path)); final res2=await req2.send(); return (await res2.stream.bytesToString()).trim(); }
Future<List<Map<String, dynamic>>> getAccounts() async { final p=await SharedPreferences.getInstance(); final s=p.getString('accounts') ?? '[]'; try{ final l=jsonDecode(s) as List; return l.map<Map<String, dynamic>>((e)=>Map<String, dynamic>.from(e)).toList(); }catch(_){ return []; } }
Future<void> saveAccounts(List<Map<String, dynamic>> l) async { final p=await SharedPreferences.getInstance(); await p.setString('accounts', jsonEncode(l)); }
Future<void> loadCurrent() async { final p=await SharedPreferences.getInstance(); curName=p.getString('name') ?? ''; curPhoto=p.getString('photoUrl') ?? ''; curUid=p.getString('currentUid') ?? ''; if(curUid.isEmpty){ curUid=FirebaseAuth.instance.currentUser?.uid ?? ''; if(curUid.isNotEmpty) await p.setString('currentUid', curUid); } if(curName.isNotEmpty && curUid.isNotEmpty){ final accs=await getAccounts(); if(accs.isEmpty){ accs.add({'uid':curUid, 'name':curName, 'photoUrl':curPhoto, 'bio':p.getString('bio') ?? ''}); await saveAccounts(accs); } } }
Future<void> switchAccount(Map<String, dynamic> a) async { final p=await SharedPreferences.getInstance(); curUid=a['uid'].toString(); curName=a['name'].toString(); curPhoto=(a['photoUrl'] ?? '').toString(); await p.setString('currentUid', curUid); await p.setString('name', curName); await p.setString('photoUrl', curPhoto); await p.setString('bio', (a['bio'] ?? '').toString()); }
Future<void> addNewAccount(String name) async { final uid='user_${DateTime.now().millisecondsSinceEpoch}'; final acc={'uid':uid, 'name':name, 'photoUrl':'', 'bio':''}; final l=await getAccounts(); l.add(acc); await saveAccounts(l); await switchAccount(acc); await FirebaseFirestore.instance.collection('users').doc(uid).set({'name':name, 'nameLower':name.toLowerCase(), 'online':true, 'ghost':false, 'hideOnline':false, 'hideBlueTick':false, 'hideLastSeen':false, 'photoUrl':'', 'bio':'', 'wallet':100, 'time':FieldValue.serverTimestamp()}, SetOptions(merge:true)); }
Future<void> setOnline(bool online) async { try{ if(curUid.isEmpty) return; final p=await SharedPreferences.getInstance(); final ghost=p.getBool('ghost') ?? false; final hide=p.getBool('hideOnline') ?? false; if(ghost) return; await FirebaseFirestore.instance.collection('users').doc(curUid).set({'online': online && !hide, 'time':FieldValue.serverTimestamp()}, SetOptions(merge:true)); }catch(_){} }
Future<void> showAccountsSheet(BuildContext context) async {
  final accs = await getAccounts();
  if (!context.mounted) return;
  showModalBottomSheet(
    context: context,
    backgroundColor: panel,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) {
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(title: Text(tr('myAcc'))),
              for (final a in accs)
                ListTile(
                  leading: avatar(a['name'].toString(), a['photoUrl']),
                  title: Text(a['name'].toString()),
                  subtitle: Text(a['uid'] == curUid ? tr('currentAcc') : tr('tapSwitch')),
                  onTap: () async {
                    await switchAccount(a);
                    if (context.mounted) {
                      Navigator.pop(context);
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Home(name: curName)));
                    }
                  },
                ),
              ListTile(
                leading: const Icon(Icons.person_add, color: green),
                title: Text(tr('addAcc')),
                onTap: () async {
                  Navigator.pop(context);
                  final c = TextEditingController();
                  final t = await showDialog<String>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(tr('newAcc')),
                      content: TextField(controller: c, decoration: InputDecoration(hintText: tr('newAccHint'))),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('cancel'))),
                        ElevatedButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: Text(tr('add'))),
                      ],
                    ),
                  );
                  if (t != null && t.isNotEmpty) {
                    await addNewAccount(t);
                    if (context.mounted) {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Home(name: curName)));
                    }
                  }
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}
class AboudiApp extends StatelessWidget{ const AboudiApp({super.key}); @override Widget build(BuildContext context){ return MaterialApp(debugShowCheckedModeBanner:false, title:tr('app'), theme:ThemeData(brightness:Brightness.dark, primaryColor: waDarkGreen, scaffoldBackgroundColor: waBg, colorScheme: const ColorScheme.dark(primary: green, secondary: waTeal), appBarTheme:const AppBarTheme(backgroundColor: waDarkGreen, foregroundColor: Colors.white, elevation: 0, titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)), floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: green, foregroundColor: Colors.white), elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(backgroundColor: green, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)))), tabBarTheme: const TabBarTheme(labelColor: Colors.white, unselectedLabelColor: Colors.white70, indicatorColor: Colors.white, indicatorSize: TabBarIndicatorSize.tab)), home:const BootScreen()); } }
class BootScreen extends StatefulWidget{ const BootScreen({super.key}); @override State<BootScreen> createState()=>_BootScreenState(); }
class _BootScreenState extends State<BootScreen>{ @override void initState(){ super.initState(); _boot(); } Future<void> _boot() async { final p=await SharedPreferences.getInstance(); final name=p.getString('name') ?? ''; final pin=p.getString('pin') ?? ''; await Future.delayed(const Duration(milliseconds:1200)); if(!mounted) return; if(pin.isNotEmpty && name.isNotEmpty){ Navigator.pushReplacement(context, MaterialPageRoute(builder:(_)=>LockScreen(name:name))); } else if(name.isNotEmpty){ Navigator.pushReplacement(context, MaterialPageRoute(builder:(_)=>Home(name:name))); } else { Navigator.pushReplacement(context, MaterialPageRoute(builder:(_)=>const Login())); } } @override Widget build(BuildContext context)=>Scaffold(backgroundColor: waDarkGreen, body:Center(child:Column(mainAxisAlignment:MainAxisAlignment.center, children:[Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle), child: const Icon(Icons.chat, size:90, color:Colors.white)), const SizedBox(height:15), Text(tr('app'), style:const TextStyle(fontSize:32, fontWeight:FontWeight.bold, color: Colors.white)), const SizedBox(height:10), Text(tr('engineer'), textAlign:TextAlign.center, style:const TextStyle(fontSize:22, color:gold, fontWeight:FontWeight.bold)), const SizedBox(height:20), const CircularProgressIndicator(color:Colors.white)]))); }
class LockScreen extends StatefulWidget{ final String name; const LockScreen({super.key, required this.name}); @override State<LockScreen> createState()=>_LockScreenState(); }
class _LockScreenState extends State<LockScreen>{ final _pin=TextEditingController(); Future<void> _open() async { final p=await SharedPreferences.getInstance(); if(_pin.text==(p.getString('pin') ?? '')){ if(!mounted) return; Navigator.pushReplacement(context, MaterialPageRoute(builder:(_)=>Home(name:widget.name))); } else if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr('wrongPin')))); } @override Widget build(BuildContext context)=>Scaffold(body:Padding(padding:const EdgeInsets.all(24), child:Column(mainAxisAlignment:MainAxisAlignment.center, children:[const Icon(Icons.lock, size:80, color:green), const SizedBox(height:16), Text(tr('locked'), style:const TextStyle(fontSize:24, fontWeight:FontWeight.bold)), const SizedBox(height:20), TextField(controller:_pin, obscureText:true, keyboardType:TextInputType.number, textAlign:TextAlign.center, decoration:InputDecoration(hintText:tr('pinHint'), filled:true, fillColor:panel)), const SizedBox(height:16), ElevatedButton(onPressed:_open, style:ElevatedButton.styleFrom(backgroundColor:green), child:Text(tr('open')))]))); }
class Login extends StatefulWidget{ const Login({super.key}); @override State<Login> createState()=>_LoginState(); }
class _LoginState extends State<Login>{ final _name=TextEditingController(); bool _loading=false; Future<void> _login() async { if(_name.text.trim().isEmpty) return; setState(()=>_loading=true); try{ final uid=FirebaseAuth.instance.currentUser?.uid ?? 'user_${DateTime.now().millisecondsSinceEpoch}'; final p=await SharedPreferences.getInstance(); final ghost=p.getBool('ghost') ?? false; await FirebaseFirestore.instance.collection('users').doc(uid).set({'name':_name.text.trim(), 'nameLower':_name.text.trim().toLowerCase(), 'online':!ghost, 'ghost':ghost, 'hideOnline':false, 'hideBlueTick':false, 'hideLastSeen':false, 'photoUrl':'', 'bio':'', 'wallet':100, 'time':FieldValue.serverTimestamp()}, SetOptions(merge:true)); curUid=uid; curName=_name.text.trim(); curPhoto=''; await p.setString('name', curName); await p.setString('currentUid', curUid); await p.setString('photoUrl', ''); final accs=await getAccounts(); if(!accs.any((e)=>e['uid']==uid)){ accs.add({'uid':uid, 'name':curName, 'photoUrl':'', 'bio':''}); await saveAccounts(accs); } if(!mounted) return; Navigator.pushReplacement(context, MaterialPageRoute(builder:(_)=>Home(name:curName))); }catch(e){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('${tr('err')}$e'))); } if(mounted) setState(()=>_loading=false); } @override Widget build(BuildContext context)=>Scaffold(backgroundColor: waDarkGreen, body:SafeArea(child:Padding(padding:const EdgeInsets.all(20), child:Column(mainAxisAlignment:MainAxisAlignment.center, children:[Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle), child: const Icon(Icons.chat, size:80, color:Colors.white)), const SizedBox(height:15), Text(tr('app'), style:const TextStyle(fontSize:28, fontWeight:FontWeight.bold, color: Colors.white)), const SizedBox(height:8), Text(tr('engineer'), textAlign:TextAlign.center, style:const TextStyle(fontSize:18, color:gold, fontWeight:FontWeight.bold)), const SizedBox(height:25), TextField(controller:_name, textAlign:TextAlign.center, style: const TextStyle(color: Colors.white), decoration:InputDecoration(hintText:tr('enterName'), hintStyle: const TextStyle(color: Colors.white70), filled:true, fillColor: Colors.black26, border:OutlineInputBorder(borderRadius:BorderRadius.circular(25), borderSide:BorderSide.none))), const SizedBox(height:15), SizedBox(width:double.infinity, height:50, child:ElevatedButton(onPressed:_loading ? null : _login, style:ElevatedButton.styleFrom(backgroundColor:green), child:_loading ? const CircularProgressIndicator(color:Colors.white) : Text(tr('login'), style:const TextStyle(fontSize:18))))])))); }
class Home extends StatefulWidget{ final String name; const Home({super.key, required this.name}); @override State<Home> createState()=>_HomeState(); }
class _HomeState extends State<Home> with WidgetsBindingObserver{ @override void initState(){ super.initState(); WidgetsBinding.instance.addObserver(this); setOnline(true); } @override void dispose(){ WidgetsBinding.instance.removeObserver(this); super.dispose(); } @override void didChangeAppLifecycleState(AppLifecycleState s){ setOnline(s==AppLifecycleState.resumed); } @override Widget build(BuildContext context)=>DefaultTabController(length:4, child:Scaffold(appBar:AppBar(backgroundColor: waDarkGreen, title:Row(children:[const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.chat, color: waDarkGreen)), const SizedBox(width:10), Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start, children:[Text(tr('app'), style: const TextStyle(fontSize: 19)), Text(widget.name, style: const TextStyle(fontSize: 12, color: Colors.white70))]))]), actions:[IconButton(icon:Text(curLang=='ar' ? 'EN' : 'عربي', style:const TextStyle(fontWeight:FontWeight.bold)), onPressed:() async { await toggleLang(); if(context.mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder:(_)=>Home(name:widget.name))); }), IconButton(icon:const Icon(Icons.switch_account), onPressed:()=>showAccountsSheet(context)), IconButton(icon:const Icon(Icons.account_circle), onPressed:()=>Navigator.push(context, MaterialPageRoute(builder:(_)=>ProfilePage(name:widget.name)))), IconButton(icon:const Icon(Icons.privacy_tip), onPressed:()=>Navigator.push(context, MaterialPageRoute(builder:(_)=>const PrivacyPage()))), IconButton(icon:const Icon(Icons.lock), onPressed:()=>Navigator.push(context, MaterialPageRoute(builder:(_)=>const SecurityPage())))], bottom:TabBar(indicatorColor:Colors.white, indicatorWeight: 3, labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), tabs:[Tab(text:tr('chats')), Tab(text:tr('groups')), Tab(text:tr('community')), Tab(text:tr('status'))])), body:TabBarView(children:[ChatsTab(myName:widget.name), GroupsPage(myName:widget.name), CommunityPage(myName:widget.name), StatusPage(myName:widget.name)]))); }
class ProfilePage extends StatefulWidget{ final String name; const ProfilePage({super.key, required this.name}); @override State<ProfilePage> createState()=>_ProfilePageState(); }
class _ProfilePageState extends State<ProfilePage>{ String photoUrl=''; bool loading=false; final _bio=TextEditingController(); int wallet=100; @override void initState(){ super.initState(); _load(); } Future<void> _load() async { photoUrl=curPhoto; final p=await SharedPreferences.getInstance(); _bio.text=p.getString('bio') ?? ''; int w=100; if(curUid.isNotEmpty){ final d=await FirebaseFirestore.instance.collection('users').doc(curUid).get(); if(d.exists) w=(d.data()?['wallet'] ?? 100) as int; } if(!mounted) return; setState((){ wallet=w; }); } Future<void> _pick() async { if(curUid.isEmpty) return; final picked=await ImagePicker().pickImage(source:ImageSource.gallery, imageQuality:70); if(picked==null) return; setState(()=>loading=true); try{ final url=await uploadFile(picked.path, 'profile_photos', '$curUid.jpg'); await FirebaseFirestore.instance.collection('users').doc(curUid).set({'photoUrl':url}, SetOptions(merge:true)); final p=await SharedPreferences.getInstance(); await p.setString('photoUrl', url); curPhoto=url; final accs=await getAccounts(); for(final a in accs){ if(a['uid']==curUid) a['photoUrl']=url; } await saveAccounts(accs); if(!mounted) return; setState(()=>photoUrl=url); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr('photoUpdated')))); }catch(e){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('${tr('err')}$e'))); } if(mounted) setState(()=>loading=false); } Future<void> _saveBio() async { if(curUid.isEmpty) return; final p=await SharedPreferences.getInstance(); await p.setString('bio', _bio.text.trim()); await FirebaseFirestore.instance.collection('users').doc(curUid).set({'bio':_bio.text.trim()}, SetOptions(merge:true)); final accs=await getAccounts(); for(final a in accs){ if(a['uid']==curUid) a['bio']=_bio.text.trim(); } await saveAccounts(accs); if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr('bioSaved')))); } @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(tr('profile'))), body:SingleChildScrollView(padding:const EdgeInsets.all(24), child:Column(children:[GestureDetector(onTap:_pick, child:avatar(widget.name, photoUrl, r:70)), const SizedBox(height:12), Text(widget.name, style:const TextStyle(fontSize:24, fontWeight:FontWeight.bold)), const SizedBox(height:6), Container(padding:const EdgeInsets.symmetric(horizontal:14, vertical:8), decoration:BoxDecoration(color:panel, borderRadius:BorderRadius.circular(20)), child:Text('💰 ${tr('wallet')}: $wallet ${tr('points')}', style:const TextStyle(color:gold, fontWeight:FontWeight.bold))), const SizedBox(height:6), ElevatedButton.icon(icon:const Icon(Icons.switch_account), onPressed:()=>showAccountsSheet(context), label:Text(tr('switchAcc'))), const SizedBox(height:16), TextField(controller:_bio, decoration:InputDecoration(hintText:tr('bioHint'), filled:true, fillColor:panel)), const SizedBox(height:12), SizedBox(width:double.infinity, height:50, child:ElevatedButton(onPressed:_saveBio, style:ElevatedButton.styleFrom(backgroundColor:green), child:Text(tr('saveBio')))), const SizedBox(height:12), SizedBox(width:double.infinity, height:50, child:ElevatedButton(onPressed:loading ? null : _pick, style:ElevatedButton.styleFrom(backgroundColor:gold), child:loading ? const CircularProgressIndicator(color:Colors.black) : Text(tr('changePhoto'), style:const TextStyle(color:Colors.black))))]))); }
class PrivacyPage extends StatefulWidget{ const PrivacyPage({super.key}); @override State<PrivacyPage> createState()=>_PrivacyPageState(); }
class _PrivacyPageState extends State<PrivacyPage>{ bool ghost=false, hideOnline=false, hideBlue=false, hideLast=false; @override void initState(){ super.initState(); _load(); } Future<void> _load() async { final p=await SharedPreferences.getInstance(); if(!mounted) return; setState((){ ghost=p.getBool('ghost') ?? false; hideOnline=p.getBool('hideOnline') ?? false; hideBlue=p.getBool('hideBlueTick') ?? false; hideLast=p.getBool('hideLastSeen') ?? false; }); } Future<void> _save() async { final p=await SharedPreferences.getInstance(); await p.setBool('ghost', ghost); await p.setBool('hideOnline', hideOnline); await p.setBool('hideBlueTick', hideBlue); await p.setBool('hideLastSeen', hideLast); if(curUid.isNotEmpty) await FirebaseFirestore.instance.collection('users').doc(curUid).set({'ghost':ghost, 'hideOnline':hideOnline, 'hideBlueTick':hideBlue, 'hideLastSeen':hideLast, 'online':!ghost && !hideOnline}, SetOptions(merge:true)); } Widget _tile(String t, String s, bool v, Function(bool) f)=>SwitchListTile(title:Text(t), subtitle:Text(s), value:v, activeColor:green, onChanged:(x){ setState(()=>f(x)); _save(); }); @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(tr('privacy'))), body:ListView(children:[_tile(tr('ghost'), tr('ghostSub'), ghost, (v)=>ghost=v), _tile(tr('hideOnline'), tr('hideOnlineSub'), hideOnline, (v)=>hideOnline=v), _tile(tr('hideLast'), tr('hideLastSub'), hideLast, (v)=>hideLast=v), _tile(tr('hideBlue'), tr('hideBlueSub'), hideBlue, (v)=>hideBlue=v), Padding(padding:const EdgeInsets.all(16), child:Text(tr('ghostNote'), style:const TextStyle(color:gold)))])); }
class SecurityPage extends StatefulWidget{ const SecurityPage({super.key}); @override State<SecurityPage> createState()=>_SecurityPageState(); }
class _SecurityPageState extends State<SecurityPage>{ final _pin=TextEditingController(); Future<void> _setPin() async { final p=await SharedPreferences.getInstance(); await p.setString('pin', _pin.text.trim()); if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(_pin.text.trim().isEmpty ? tr('pinOff') : tr('pinOn')))); } @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(tr('security'))), body:Padding(padding:const EdgeInsets.all(20), child:Column(children:[Text(tr('pinTitle')), const SizedBox(height:16), TextField(controller:_pin, obscureText:true, keyboardType:TextInputType.number, textAlign:TextAlign.center, decoration:InputDecoration(hintText:tr('pinExample'), filled:true, fillColor:panel)), const SizedBox(height:16), ElevatedButton(onPressed:_setPin, style:ElevatedButton.styleFrom(backgroundColor:green), child:Text(tr('save')))]))); }
class ChatsTab extends StatefulWidget{ final String myName; const ChatsTab({super.key, required this.myName}); @override State<ChatsTab> createState()=>_ChatsTabState(); }
class _ChatsTabState extends State<ChatsTab>{ String search=''; Set<String> blocked={}; @override void initState(){ super.initState(); _loadBlocked(); } Future<void> _loadBlocked() async { final p=await SharedPreferences.getInstance(); if(!mounted) return; setState(()=>blocked=(p.getStringList('blocked') ?? []).toSet()); } Future<void> _toggleBlock(String uid, String name) async { final p=await SharedPreferences.getInstance(); setState((){ if(blocked.contains(uid)){ blocked.remove(uid); } else { blocked.add(uid); } }); await p.setStringList('blocked', blocked.toList()); if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(blocked.contains(uid) ? '${tr('blockedMsg')} $name 🚫' : '${tr('unblockedMsg')} $name ✅'))); } @override Widget build(BuildContext context)=>Column(children:[Padding(padding:const EdgeInsets.all(10), child:TextField(onChanged:(v)=>setState(()=>search=v.trim().toLowerCase()), decoration:InputDecoration(hintText:tr('search'), filled:true, fillColor:panel, prefixIcon: const Icon(Icons.search, color: Colors.white54), border:OutlineInputBorder(borderRadius:BorderRadius.circular(25), borderSide:BorderSide.none)))), Expanded(child:StreamBuilder<QuerySnapshot>(stream:FirebaseFirestore.instance.collection('users').limit(100).snapshots(), builder:(context, snap){ if(!snap.hasData) return const Center(child:CircularProgressIndicator()); final myUid=curUid; final list=snap.data!.docs.where((d){ final u=d.data() as Map<String, dynamic>; final n=(u['name'] ?? '').toString().toLowerCase(); return d.id!=myUid && u['ghost']!=true && (search.isEmpty || n.contains(search)); }).toList(); if(list.isEmpty) return Center(child:Text(tr('noUsers'))); return ListView.separated(separatorBuilder: (_,__)=> const Divider(height: 1, color: Color(0xFF222D34), indent: 75), itemCount:list.length, itemBuilder:(context, i){ final u=list[i].data() as Map<String, dynamic>; final name=(u['name'] ?? 'مستخدم').toString(); final online=u['online']==true && u['hideOnline']!=true; final isBlocked=blocked.contains(list[i].id); final hideLast=u['hideLastSeen']==true; return ListTile(leading:avatar(name, u['photoUrl']), title:Text(name, style:const TextStyle(fontWeight:FontWeight.bold)), subtitle:Text(isBlocked ? tr('blocked') : online ? tr('online') : hideLast ? '' : '${tr('lastSeen')} ${fmtTime(u['time'])}'), trailing:IconButton(icon:Icon(isBlocked ? Icons.block : Icons.chat, color:isBlocked ? Colors.red : green), onPressed:()=>_toggleBlock(list[i].id, name)), onTap:(){ if(isBlocked) return; final ids=[myUid, list[i].id]..sort(); Navigator.push(context, MaterialPageRoute(builder:(_)=>ChatPage(chatId:'private_${ids[0]}_${ids[1]}', chatName:name, myName:widget.myName, chatPhoto:(u['photoUrl'] ?? '').toString()))); }, onLongPress:()=>_toggleBlock(list[i].id, name)); }); }))]); }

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
              title: Text(tr('newGroup')),
              content: TextField(controller: c, decoration: InputDecoration(hintText: tr('groupNameHint'))),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('cancel'))),
                ElevatedButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: Text(tr('create'))),
              ],
            ),
          );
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
          if (docs.isEmpty) return Center(child: Text(tr('noGroups')));
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final g = docs[i].data() as Map<String, dynamic>;
              final name = (g['name'] ?? 'مجموعة').toString();
              return ListTile(
                leading: const CircleAvatar(backgroundColor: green, child: Icon(Icons.group, color: Colors.white)),
                title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${tr('createdBy')} ${(g['owner'] ?? '').toString()}\n${fmtTime(g['time'])}'),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatPage(chatId: 'group_${docs[i].id}', chatName: name, myName: myName, chatPhoto: ''))),
              );
            },
          );
        },
      ),
    );
  }
}

class ChatPage extends StatefulWidget{ final String chatId, chatName, myName, chatPhoto; const ChatPage({super.key, required this.chatId, required this.chatName, required this.myName, this.chatPhoto=''}); @override State<ChatPage> createState()=>_ChatPageState(); }
class _ChatPageState extends State<ChatPage> {
  final _ctrl = TextEditingController();
  String replyTo = '';
  Future<void> _markRead() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (p.getBool('hideBlueTick') ?? false) return;
      final q = await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').where('fromUid', isNotEqualTo: curUid).where('read', isEqualTo: false).get();
      for (final d in q.docs) { await d.reference.update({'read': true}); }
    } catch (_) {}
  }
  Future<void> _setTyping(bool v) async {
    try { await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).set({'typing': v ? widget.myName : '', 'typingUid': v ? curUid : ''}, SetOptions(merge: true)); } catch (_) {}
  }
  Future<void> _sendMsg(Map<String, dynamic> extra) async {
    await _setTyping(false);
    await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').add({'from': widget.myName, 'fromUid': curUid, 'photoUrl': curPhoto, 'reply': replyTo, 'edited': false, 'read': false, 'reactions': {}, 'starred': false, 'type': 'text', 'time': FieldValue.serverTimestamp(), ...extra});
    if (mounted) setState(() => replyTo = '');
  }
  Future<void> _sendText() async { if (_ctrl.text.trim().isEmpty) return; final t = _ctrl.text.trim(); _ctrl.clear(); await _sendMsg({'text': t}); }
  Future<void> _sendImage() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (picked == null) return;
      final url = await uploadFile(picked.path, 'chat_images', '${DateTime.now().millisecondsSinceEpoch}.jpg');
      await _sendMsg({'type': 'image', 'mediaUrl': url, 'text': tr('image')});
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${tr('err')}$e'))); }
  }
  Future<void> _editMsg(QueryDocumentSnapshot doc, Map<String, dynamic> m) async {
    final c = TextEditingController(text: (m['text'] ?? '').toString());
    final t = await showDialog<String>(context: context, builder: (_) => AlertDialog(title: Text(tr('editTitle')), content: TextField(controller: c, autofocus: true), actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('cancel'))), ElevatedButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: Text(tr('saveEdit')))]));
    if (t != null && t.isNotEmpty) await doc.reference.update({'text': t, 'edited': true});
  }
  void _options(QueryDocumentSnapshot doc, Map<String, dynamic> m, bool isMe) {
    showModalBottomSheet(
      context: context,
      backgroundColor: panel,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(children: [for (final e in ['❤️', '😂', '👍', '🔥']) IconButton(icon: Text(e, style: const TextStyle(fontSize: 26)), onPressed: () async { final reacts = Map<String, dynamic>.from(m['reactions'] is Map ? m['reactions'] : {}); reacts[curUid] = e; await doc.reference.update({'reactions': reacts}); if (context.mounted) Navigator.pop(context); })]),
            ListTile(leading: const Icon(Icons.reply), title: Text(tr('reply')), onTap: () { Navigator.pop(context); setState(() => replyTo = (m['text'] ?? '').toString()); }),
            ListTile(leading: const Icon(Icons.copy), title: Text(tr('copy')), onTap: () { Clipboard.setData(ClipboardData(text: (m['text'] ?? '').toString())); Navigator.pop(context); }),
            ListTile(leading: const Icon(Icons.star), title: Text((m['starred'] == true) ? tr('unstar') : tr('star')), onTap: () { doc.reference.update({'starred': !(m['starred'] == true)}); Navigator.pop(context); }),
            ListTile(leading: const Icon(Icons.share), title: Text(tr('share')), onTap: () { Clipboard.setData(ClipboardData(text: (m['text'] ?? '').toString())); Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('copied')))); }),
            if (isMe) ListTile(leading: const Icon(Icons.edit), title: Text(tr('edit')), onTap: () { Navigator.pop(context); _editMsg(doc, m); }),
            if (isMe) ListTile(leading: const Icon(Icons.delete, color: Colors.red), title: Text(tr('deleteAll')), onTap: () { doc.reference.delete(); Navigator.pop(context); }),
          ],
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final myUid = curUid;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: waDarkGreen,
        title: Row(children: [avatar(widget.chatName, widget.chatPhoto, r: 18), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.chatName), StreamBuilder<DocumentSnapshot>(stream: FirebaseFirestore.instance.collection('chats').doc(widget.chatId).snapshots(), builder: (context, s) { final d = s.data?.data() as Map<String, dynamic>?; final typing = (d?['typing'] ?? '').toString(); if (typing.isNotEmpty && d?['typingUid'] != myUid) return Text('$typing ${tr('typing')}', style: const TextStyle(fontSize: 12, color: green)); return const Text('', style: TextStyle(fontSize: 12)); })]))]),
        actions: [
          IconButton(icon: const Icon(Icons.videocam), onPressed: () { showDialog(context: context, builder: (_) => AlertDialog(title: Text(tr('videoCall')), content: Text(tr('callLink')), actions: [TextButton(onPressed: () { Clipboard.setData(const ClipboardData(text: 'https://meet.google.com/new')); Navigator.pop(context); }, child: Text(tr('copyLink')))])); }),
          IconButton(icon: const Icon(Icons.call), onPressed: () { showDialog(context: context, builder: (_) => AlertDialog(title: Text(tr('voiceCall')), content: Text(tr('callLink')), actions: [TextButton(onPressed: () { Clipboard.setData(const ClipboardData(text: 'https://meet.google.com/new')); Navigator.pop(context); }, child: Text(tr('copyLink')))])); }),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').orderBy('time').limitToLast(100).snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snap.data!.docs;
                if (docs.isEmpty) return Center(child: Text(tr('sendFirst')));
                _markRead();
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final m = docs[i].data() as Map<String, dynamic>;
                    final isMe = m['fromUid'] == myUid;
                    final reply = (m['reply'] ?? '').toString();
                    final type = (m['type'] ?? 'text').toString();
                    final reacts = Map<String, dynamic>.from(m['reactions'] is Map ? m['reactions'] : {});
                    final read = m['read'] == true;
                    return Align(
                      alignment: isMe ? Alignment.centerLeft : Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => setState(() => replyTo = (m['text'] ?? '').toString()),
                        onLongPress: () => _options(docs[i], m, isMe),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(color: isMe ? waBubbleMe : waBubbleOther, borderRadius: BorderRadius.only(topLeft: const Radius.circular(12), topRight: const Radius.circular(12), bottomLeft: Radius.circular(isMe ? 12 : 2), bottomRight: Radius.circular(isMe ? 2 : 12))),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [avatar((m['from'] ?? '').toString(), m['photoUrl'], r: 11), const SizedBox(width: 6), Text((m['from'] ?? '').toString(), style: const TextStyle(fontSize: 11, color: gold, fontWeight: FontWeight.bold)), if (m['starred'] == true) const Text(' ⭐', style: TextStyle(fontSize: 11))]),
                              if (reply.isNotEmpty) Text('↩️ $reply', style: const TextStyle(fontSize: 12, color: Colors.white70)),
                              if (type == 'image' && (m['mediaUrl'] ?? '').toString().isNotEmpty) ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network((m['mediaUrl'] ?? '').toString(), width: 220, height: 160, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Text(tr('imageErr')))),
                              if (type == 'text') Text((m['text'] ?? '').toString()),
                              if (reacts.isNotEmpty) Text(reacts.values.toSet().join(' '), style: const TextStyle(fontSize: 14)),
                              Text('${fmtTime(m['time'])}${m['edited'] == true ? ' • ${tr('edit')}' : ''}${isMe ? (read ? '  ✓✓' : '  ✓') : ''}', style: const TextStyle(fontSize: 10, color: Colors.white60)),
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
          if (replyTo.isNotEmpty) Container(color: panel, padding: const EdgeInsets.all(8), child: Row(children: [Expanded(child: Text('${tr('replyTo')} $replyTo')), IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => replyTo = ''))])),
          SizedBox(height: 40, child: ListView(scrollDirection: Axis.horizontal, children: [for (final e in ['😂', '❤️', '👍', '🔥', '👑', '😍', '🙏', '😢', '🎉', '👻']) IconButton(icon: Text(e, style: const TextStyle(fontSize: 20)), onPressed: () { _ctrl.text += e; })])),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                IconButton(icon: const Icon(Icons.attach_file), onPressed: () { _sendImage(); }),
                Expanded(child: TextField(controller: _ctrl, onChanged: (v) => _setTyping(v.isNotEmpty), decoration: InputDecoration(hintText: tr('write'), filled: true, fillColor: const Color(0xFF2A3942), border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none)))),
                Container(decoration: const BoxDecoration(color: green, shape: BoxShape.circle), child: IconButton(icon: const Icon(Icons.send, color: Colors.white), onPressed: _sendText)),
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
              title: Text(tr('newPost')),
              content: TextField(controller: c, maxLines: 3),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('cancel'))),
                ElevatedButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: Text(tr('publish'))),
              ],
            ),
          );
          if (t != null && t.isNotEmpty) {
            await FirebaseFirestore.instance.collection('community').add({
              'from': myName,
              'photoUrl': curPhoto,
              'text': t,
              'mediaUrl': '',
              'likes': 0,
              'time': FieldValue.serverTimestamp(),
            });
          }
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('community').orderBy('time', descending: true).limit(30).snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) return Center(child: Text(tr('emptyCommunity')));
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final n = docs[i].data() as Map<String, dynamic>;
              return Card(
                color: panel,
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: avatar((n['from'] ?? '').toString(), n['photoUrl']),
                  title: Text((n['from'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text((n['text'] ?? '').toString(), style: const TextStyle(color: Colors.white70)),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.favorite, color: Colors.red, size: 18),
                            onPressed: () => docs[i].reference.update({'likes': ((n['likes'] ?? 0) as int) + 1}),
                          ),
                          Text('${n['likes'] ?? 0}'),
                          const SizedBox(width: 8),
                          Text(fmtTime(n['time']), style: const TextStyle(fontSize: 11, color: Colors.white54)),
                        ],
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
            final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
            String media = '';
            if (picked != null) media = await uploadFile(picked.path, 'status_images', '${DateTime.now().millisecondsSinceEpoch}.jpg');
            final c = TextEditingController();
            final t = await showDialog<String>(
              context: context,
              builder: (_) => AlertDialog(
                title: Text(tr('newStatus')),
                content: TextField(controller: c, maxLines: 2, decoration: InputDecoration(hintText: tr('statusHint'))),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('cancel'))),
                  ElevatedButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: Text(tr('publish'))),
                ],
              ),
            );
            if (t != null && (t.isNotEmpty || media.isNotEmpty)) {
              await FirebaseFirestore.instance.collection('statuses').add({
                'from': myName,
                'photoUrl': curPhoto,
                'text': t,
                'mediaUrl': media,
                'time': FieldValue.serverTimestamp(),
              });
            }
          } catch (e) {
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${tr('err')}$e')));
          }
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('statuses').orderBy('time', descending: true).limit(30).snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final now = DateTime.now();
          final docs = snap.data!.docs.where((d) {
            final n = d.data() as Map<String, dynamic>;
            final t = n['time'];
            if (t is Timestamp) return now.difference(t.toDate()).inHours < 24;
            return true;
          }).toList();
          if (docs.isEmpty) return Center(child: Text(tr('noStatus')));
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final n = docs[i].data() as Map<String, dynamic>;
              final from = (n['from'] ?? '').toString();
              return ListTile(
                leading: avatar(from, n['photoUrl']),
                title: Text(from, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text((n['text'] ?? '').toString()),
                    if ((n['mediaUrl'] ?? '').toString().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network((n['mediaUrl'] ?? '').toString(), height: 140, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox()),
                        ),
                      ),
                    Text(fmtTime(n['time']), style: const TextStyle(fontSize: 11, color: Colors.white54)),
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
