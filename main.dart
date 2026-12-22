import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final apiKey = const String.fromEnvironment('API_KEY');
    if (apiKey.isNotEmpty) {
      await Firebase.initializeApp(options: FirebaseOptions(
        apiKey: apiKey,
        appId: const String.fromEnvironment('APP_ID'),
        messagingSenderId: const String.fromEnvironment('SENDER_ID'),
        projectId: const String.fromEnvironment('PROJECT_ID'),
        storageBucket: const String.fromEnvironment('BUCKET'),
      ));
    } else {
      await Firebase.initializeApp();
    }
    FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true, cacheSizeBytes: 10 * 1024 * 1024);
    try { await FirebaseAuth.instance.signInAnonymously(); } catch (_) {}
  } catch (e) { debugPrint('Firebase: $e'); }
  try { await loadLang(); await loadCurrent(); await loadFontSize(); } catch (_) {}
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
const String ownerName = 'عبد الفتاح الزوطي 👑';
const String ownerUid = 'OWNER_ABDOULFATTAH_2026';
const String appVersion = '2.5';
const List<String> reservedNames = ['عبودي','عبد الفتاح','الزوطي','aboudi','المالك','الادارة','الدعم','admin'];
String curUid=''; String curName=''; String curPhoto=''; String curLang='ar';
double curFontSize=15.0; bool curIsVip=false; bool curShowOnline=false;
Future<void> loadFontSize() async { final p=await SharedPreferences.getInstance(); curFontSize=p.getDouble('fontSize')??15.0; }
Future<void> loadLang() async { final p=await SharedPreferences.getInstance(); curLang=p.getString('lang')??'ar'; }
Future<void> toggleLang() async { final p=await SharedPreferences.getInstance(); curLang=curLang=='ar'?'en':'ar'; await p.setString('lang',curLang); }
Future<void> loadCurrent() async { final p=await SharedPreferences.getInstance(); curName=p.getString('name')??''; curPhoto=p.getString('photoUrl')??''; curUid=p.getString('currentUid')??''; curIsVip=p.getBool('isVip')??false; curShowOnline=p.getBool('showOnline')??false; if(curUid.isEmpty){ curUid=FirebaseAuth.instance.currentUser?.uid??''; if(curUid.isNotEmpty) await p.setString('currentUid',curUid); } }
Future<String> uploadFile(String path) async { try{ final uri=Uri.parse('https://catbox.moe/user/api.php'); final req=http.MultipartRequest('POST',uri)..fields['reqtype']='fileupload'..files.add(await http.MultipartFile.fromPath('fileToUpload',path)); final res=await req.send().timeout(const Duration(seconds:20)); final url=(await res.stream.bytesToString()).trim(); if(url.startsWith('https://')) return url; }catch(_){} return ''; }
String hashSecret(String s){ int h=0; for(int i=0;i<s.length;i++){ h=(h*31+s.codeUnitAt(i)) & 0x7fffffff; } return 'h_${h}_aboudi_${s.length}'; }
bool isStrongSecret(String s){ if(s.length<10) return false; bool hasUpper=s.contains(RegExp(r'[A-Z]')); bool hasLower=s.contains(RegExp(r'[a-z]')); bool hasNum=s.contains(RegExp(r'[0-9]')); bool hasSym=s.contains(RegExp(r'[!@#\$%^&*]')); return hasUpper&&hasLower&&hasNum&&hasSym; }
Future<String> translateText(String text, String toLang) async {
  if(text.trim().isEmpty) return text;
  try{
    final from = toLang=='en' ? 'ar' : 'en';
    final uri = Uri.parse('https://api.mymemory.translated.net/get?q=${Uri.encodeComponent(text)}&langpair=$from|$toLang');
    final res = await http.get(uri).timeout(const Duration(seconds:8));
    final j = jsonDecode(res.body);
    final t = (j['responseData']?['translatedText'] ?? '').toString();
    if(t.isNotEmpty && t.toLowerCase()!=text.toLowerCase()) return t;
  }catch(_){}
  return text;
}
Map<String,Map<String,String>> trMap={
'ar':{'app':'واتساب عبودي 👑','engineer':'المهندس عبد الفتاح الزوطي','chats':'الدردشات','groups':'المجموعات','community':'المجتمع','status':'الحالات','search':'بحث 🔍','noUsers':'لا يوجد مستخدمين بعد 👋','write':'اكتب رسالتك...','profile':'بروفايلي 👤','settings':'الإعدادات ⚙️','newGroup':'مجموعة جديدة 👥','newStatus':'حالة جديدة 📸','save':'حفظ','cancel':'إلغاء','login':'دخول 🚀','online':'متصل الآن 🟢','typing':'يكتب الآن...','ghost':'وضع الشبح 👻','showOnline':'إظهار متصل الآن','showOnlineSub':'اذا طفيته ما أحد يشوفك متصل','hideBlue':'إخفاء الصح الزرقاء','fontSize':'حجم الخط 🔠','aiGirls':'فريق الدعم 🤝','aiSub':'4 شباب - ردود بشرية','reserved':'هذا الاسم محجوز للمالك 🚫','eval':'قيّم التطبيق ⭐','admin':'غرفة المالك 👑','vip':'VIP 👑','statusAll':'الجميع','statusOne':'شخص واحد فقط','views':'المشاهدات','shareFile':'مشاركة ملف 📎','copyLink':'نسخ الرابط','openLink':'فتح الرابط','girls':'أنشطة البنات 🤝','blocked':'محظور','create':'إنشاء','translate':'ترجمة 🌐','voice':'رسالة صوتية 🎤','medical':'قناة طبية 🩺'},
'en':{'app':'Aboudi WhatsApp 👑','engineer':'Engineer Abdul Fattah Al-Zouti','chats':'Chats','groups':'Groups','community':'Community','status':'Status','search':'Search 🔍','noUsers':'No users yet','write':'Type a message...','profile':'My Profile','settings':'Settings','newGroup':'New Group','newStatus':'New Status','save':'Save','cancel':'Cancel','login':'Login','online':'Online','typing':'Typing...','ghost':'Ghost Mode','showOnline':'Show Online','showOnlineSub':'If off, nobody sees you online','hideBlue':'Hide Blue Ticks','fontSize':'Font Size','aiGirls':'Support Team','aiSub':'4 boys - human replies','reserved':'Name reserved','eval':'Rate App','admin':'Owner Room','vip':'VIP','statusAll':'Everyone','statusOne':'One person only','views':'Views','shareFile':'Share File','copyLink':'Copy Link','openLink':'Open Link','girls':'Girls Activities','blocked':'Blocked','create':'Create','translate':'Translate','voice':'Voice Message','medical':'Medical Channel'},
};
String tr(String k)=>trMap[curLang]?[k]??trMap['ar']?[k]??k;
String fmtTime(dynamic t){ try{ if(t is Timestamp){ final d=t.toDate(); return '${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')} - ${d.day}/${d.month}/${d.year}'; } }catch(_){} return '...'; }

class ReemStatus {
  static const String name='ريم 💖';
  static const String photo='https://images.unsplash.com/photo-1583939003579-730e3918a45a?w=400&q=80';
  static const String bio='بنت يمنية محتشمة - زي يمني - مغطية شعرها - عفيفة 🇾🇪';
  static List<Map<String,String>> daily=[
    {'type':'text','text':'اليمن عزنا وفخرنا 🇾🇪\nمهما تغربنا، قلبنا يمني، وتراب اليمن غالي علينا'},
    {'type':'text','text':'والله التطبيق مبهر ✨\nأول تطبيق دردشة يمني يخلينا نفتخر\nشكرا للمهندس عبد الفتاح الزوطي 👑'},
    {'type':'text','text':'ادعموا ابن بلدكم 🤝\nبكلمة طيبة، بنشر التطبيق، بتقييم حلو'},
    {'type':'text','text':'بكرة أحلى ان شاء الله 🌙\nاليمن بيقوم بشبابه وبناته المحتشمات'},
    {'type':'text','text':'حشمتنا فخرنا 🧕\nالبنت اليمنية عفيفة ومحتشمة، وهذا جمالها الحقيقي'},
  ];
  static Map<String,String> today(){ return daily[DateTime.now().day % daily.length]; }
}
String reemReply(String msg){
  final m=msg.toLowerCase();
  if(m.contains('احبك')||m.contains('احب')||m.contains('مغازل')||m.contains('تزوج')||m.contains('رقمك')||m.contains('خاص')||m.contains('حبيبتي')||m.contains('love')||m.contains('i love')){ return 'وقف لو سمحت، هذا الكلام مرفوض تماما.\n\nانا بنت يمنية محتشمة وعفيفة، وما اقبل أي كلام حب أو مغازلة.\n\nانا هنا فقط لحالات حب الوطن ودعم التطبيق وأنشطة البنات المحترمة.'; }
  if(m.contains('وطن')||m.contains('يمن')) return 'اليمن في قلبنا كلنا 🇾🇪\nاحنا بنات وشباب اليمن، فخرنا بحشمتنا وبوطننا، وبندعم تطبيقنا اليمني.';
  if(m.contains('تطبيق')||m.contains('مبهر')) return 'اي والله التطبيق مبهر ✨\nأول تطبيق يمني نفتخر فيه، وربي يوفق المهندس عبد الفتاح.';
  return 'اهلا فيكي اختي 🤝\nانا هنا لحالات حب الوطن وأنشطة البنات المحترمة فقط.';
}
class AiGirl { final String name; final String photo; final String style; const AiGirl(this.name,this.photo,this.style); }
const List<AiGirl> aiGirls=[
  AiGirl('عبدالله 👑','https://i.pravatar.cc/300?img=12','قائد الدعم - هادي ويحل مشكلتك خطوة خطوة'),
  AiGirl('سعود 💪','https://i.pravatar.cc/300?img=15','يحكي قصة وسيفي المالك بحماس'),
  AiGirl('فيصل 🔥','https://i.pravatar.cc/300?img=13','رؤية التطبيق والشركة والمستقبل'),
  AiGirl('خالد 😎','https://i.pravatar.cc/300?img=59','يعلمك انجليزي بسيط وسواليف خفيفة'),
];
String botReply(String girl,String msg){
  final m=msg.toLowerCase().trim();
  if(m.contains('كلمة السر')||m.contains('الباسورد')||m.contains('password')||m.contains('السر')||m.contains('pin')||m.contains('كود')||m.contains('code')||m.contains('سورس')||m.contains('ثغرة')||m.contains('تهكير')||m.contains('firebase')||m.contains('api')){ return 'اعذرني، هذا ما اقدر اعطيه لك 🙏\nانا هنا للدعم والتعليم والارشاد فقط، وما اعطي أي سر أو كود يخص المالك أو أمان التطبيق.'; }
  if(m.contains('مالك')||m.contains('عبودي')||m.contains('عبد الفتاح')||m.contains('الزوطي')||m.contains('قصته')||m.contains('سيفي')||m.contains('owner')||m.contains('cv')||m.contains('من هو')){
    return '📌 السيرة الذاتية للمالك:\n\nالاسم: عبد الفتاح محمد الزوطي\nالجنسية: يمني 🇾🇪\nالعمر: 22 سنة\nالنشأة: مديرية وشحة - محافظة حجة، في أسرة فقيرة، وكان والده أكبر داعم له في جميع أعماله.\n\nالدراسة:\n• دبلوم مختبرات - كلية ابن حيان للطب في حجة\n• بكالوريوس IT أون لاين\n\nالحين يبني أول تطبيق دردشة يمني، يجمع بين خبرته الطبية وشغفه التقني 👑';
  }
  if(m.contains('سلام')||m.contains('هلا')||m.contains('hi')||m.contains('مرحبا')) return 'هلااا فيك 😍 نورتني والله، انا $girl من فريق الدعم، كيف اخدمك اليوم؟';
  if(m.contains('انجليزي')||m.contains('english')||m.contains('learn')) return 'Yalla, let\'s learn 😎\nToday: "I am strong" = أنا قوي 💪\nRepeat: I am strong';
  if(m.contains('شكرا')||m.contains('thanks')) return 'العفووو ❤️ هذا واجبي.';
  return 'والله كلامك يجنن 😍 كمل، انا اسمعك ✨';
}
Widget avatar(String name,dynamic photo,{double r=22,bool hasStatus=false,bool isVip=false}){
  final isOwner=name.contains('عبد الفتاح')||name.contains('عبودي');
  final url=(photo??'').toString().trim();
  Widget fb=CircleAvatar(radius:r,backgroundColor:isOwner?gold:green,child:Text(name.isNotEmpty?name[0].toUpperCase():'?',style:TextStyle(color:isOwner?Colors.black:Colors.white,fontWeight:FontWeight.bold)));
  Widget img=url.isEmpty||!url.startsWith('http')?fb:ClipOval(child:CachedNetworkImage(imageUrl:url,width:r*2,height:r*2,fit:BoxFit.cover,placeholder:(c,u)=>fb,errorWidget:(c,u,e)=>fb,memCacheWidth:200,memCacheHeight:200));
  Widget core=Container(decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:hasStatus?green:isOwner?gold:Colors.transparent,width:3)),child:img);
  if(!isVip && !isOwner) return core;
  return Stack(children:[core,Positioned(right:0,bottom:0,child:Container(padding:const EdgeInsets.symmetric(horizontal:4,vertical:1),decoration:BoxDecoration(color:gold,borderRadius:BorderRadius.circular(8)),child:Text(isOwner?'👑':'VIP',style:const TextStyle(fontSize:8,color:Colors.black,fontWeight:FontWeight.bold))))]);
}
bool isLink(String t){ return t.contains('http://')||t.contains('https://')||t.contains('www.'); }
Widget msgText(String t){ if(!isLink(t)) return Text(t,style:TextStyle(fontSize:curFontSize)); final url=t.contains('http')?t.substring(t.indexOf('http')).split(' ').first:'https://$t'; return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t,style:TextStyle(fontSize:curFontSize,color:Colors.lightBlue)),Row(children:[TextButton(onPressed:()=>launchUrl(Uri.parse(url),mode:LaunchMode.externalApplication),child:Text(tr('openLink'))),TextButton(onPressed:()=>Clipboard.setData(ClipboardData(text:url)),child:Text(tr('copyLink')))])]); }

class VoiceBubble extends StatefulWidget{ final String url; const VoiceBubble({super.key,required this.url}); @override State<VoiceBubble> createState()=>_VoiceBubbleState(); }
class _VoiceBubbleState extends State<VoiceBubble>{
  final AudioPlayer _player = AudioPlayer();
  bool _playing=false; Duration _pos=Duration.zero; Duration _dur=Duration.zero;
  @override void initState(){ super.initState(); _player.onDurationChanged.listen((d){ if(mounted) setState(()=>_dur=d); }); _player.onPositionChanged.listen((p){ if(mounted) setState(()=>_pos=p); }); _player.onPlayerComplete.listen((_) { if(mounted) setState((){ _playing=false; _pos=Duration.zero; }); }); }
  @override void dispose(){ _player.dispose(); super.dispose(); }
  Future<void> _toggle() async {
    if(_playing){ await _player.pause(); setState(()=>_playing=false); }
    else { if(_pos.inSeconds>0 && _pos < _dur){ await _player.resume(); } else { await _player.play(UrlSource(widget.url)); } setState(()=>_playing=true); }
  }
  String _fmt(Duration d)=>'${d.inMinutes}:${(d.inSeconds%60).toString().padLeft(2,'0')}';
  @override Widget build(BuildContext context){
    final progress = _dur.inMilliseconds>0 ? _pos.inMilliseconds/_dur.inMilliseconds : 0.0;
    return Row(mainAxisSize: MainAxisSize.min, children:[
      Container(decoration: const BoxDecoration(color: Colors.black26, shape: BoxShape.circle), child: IconButton(icon: Icon(_playing ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 28), onPressed: _toggle)),
      const SizedBox(width: 6),
      SizedBox(width: 140, child: Slider(value: progress.clamp(0.0,1.0), onChanged: (v) async { final seek = Duration(milliseconds: (_dur.inMilliseconds*v).toInt()); await _player.seek(seek); }, activeColor: Colors.white, inactiveColor: Colors.white38)),
      Text(_playing ? _fmt(_pos) : _fmt(_dur), style: const TextStyle(fontSize: 12, color: Colors.white70)),
      const SizedBox(width: 4),
      const Icon(Icons.mic, size: 16, color: Colors.white70),
    ]);
  }
}

class AboudiApp extends StatelessWidget{ const AboudiApp({super.key}); @override Widget build(BuildContext context){ return MaterialApp(debugShowCheckedModeBanner:false,title:tr('app'),theme:ThemeData(brightness:Brightness.dark,primaryColor:waDarkGreen,scaffoldBackgroundColor:waBg,useMaterial3:true,colorScheme:const ColorScheme.dark(primary:green,secondary:waTeal)),home:const BootScreen()); } }
class BootScreen extends StatefulWidget{ const BootScreen({super.key}); @override State<BootScreen> createState()=>_BootScreenState(); }
class _BootScreenState extends State<BootScreen>{ @override void initState(){ super.initState(); _boot(); } Future<void> _boot() async { final p=await SharedPreferences.getInstance(); final name=p.getString('name')??''; final pin=p.getString('pin')??''; await Future.delayed(const Duration(milliseconds:800)); if(!mounted) return; if(pin.isNotEmpty&&name.isNotEmpty){ Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>LockScreen(name:name))); } else if(name.isNotEmpty){ Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>Home(name:name))); } else { Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const Login())); } } @override Widget build(BuildContext context)=>Scaffold(backgroundColor:waDarkGreen,body:Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:Colors.white.withOpacity(0.15),shape:BoxShape.circle),child:const Icon(Icons.chat,size:90,color:Colors.white)),const SizedBox(height:15),Text(tr('app'),style:const TextStyle(fontSize:32,fontWeight:FontWeight.bold,color:Colors.white)),const SizedBox(height:10),Text(tr('engineer'),textAlign:TextAlign.center,style:const TextStyle(fontSize:22,color:gold,fontWeight:FontWeight.bold)),const SizedBox(height:20),const CircularProgressIndicator(color:Colors.white)]))); } }
class LockScreen extends StatefulWidget{ final String name; const LockScreen({super.key,required this.name}); @override State<LockScreen> createState()=>_LockScreenState(); }
class _LockScreenState extends State<LockScreen>{ final _pin=TextEditingController(); Future<void> _open() async { final p=await SharedPreferences.getInstance(); if(_pin.text==(p.getString('pin')??'')){ if(!mounted) return; Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>Home(name:widget.name))); } else if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('الرقم غلط ❌'))); } @override Widget build(BuildContext context)=>Scaffold(body:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Icon(Icons.lock,size:80,color:green),const SizedBox(height:16),const Text('التطبيق مقفل 🔒',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),const SizedBox(height:20),TextField(controller:_pin,obscureText:true,keyboardType:TextInputType.number,textAlign:TextAlign.center,decoration:InputDecoration(hintText:'الرقم السري',filled:true,fillColor:panel)),const SizedBox(height:16),ElevatedButton(onPressed:_open,child:const Text('فتح'))]))); }

class Login extends StatefulWidget{ const Login({super.key}); @override State<Login> createState()=>_LoginState(); }
class _LoginState extends State<Login>{
  final _name=TextEditingController(); bool _loading=false;
  Future<void> _login() async {
    final name=_name.text.trim(); if(name.isEmpty) return;
    if(name.length<2){ ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('الاسم قصير'))); return; }
    final low=name.toLowerCase(); final p=await SharedPreferences.getInstance();
    if(low.contains('عبد الفتاح')||low.contains('عبودي')||low.contains('الزوطي')){
      final ownerDoc=await FirebaseFirestore.instance.collection('owner_lock').doc('main').get();
      final ownerData=ownerDoc.data()??{};
      if(ownerData['lockedUntil']!=null){ final lockedUntil=(ownerData['lockedUntil'] as Timestamp).toDate(); if(DateTime.now().isBefore(lockedUntil)){ final daysLeft=lockedUntil.difference(DateTime.now()).inDays+1; if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('مقفل لمدة $daysLeft يوم 🚫'))); return; } }
      final savedHash=(ownerData['secretHash']??'').toString();
      if(savedHash.isEmpty){
        final newSecret=await showDialog<String>(context:context,barrierDismissible:false,builder:(c){ final pc=TextEditingController(); return AlertDialog(title:const Text('اختر سر المالك 👑'),content:Column(mainAxisSize:MainAxisSize.min,children:[const Text('لازم 10 حروف: كبير + صغير + رقم + رمز'),TextField(controller:pc,obscureText:true,decoration:const InputDecoration(hintText:'مثال: Aboudi@2026!'))]),actions:[ElevatedButton(onPressed:()=>Navigator.pop(c,pc.text.trim()),child:const Text('حفظ ✅'))]); });
        if(newSecret==null||!isStrongSecret(newSecret)){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('السر ضعيف 🚫'))); return; }
        await FirebaseFirestore.instance.collection('owner_lock').doc('main').set({'secretHash':hashSecret(newSecret),'attempts':0,'lockedUntil':null,'time':FieldValue.serverTimestamp()});
        if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم حفظ سرك ✅ اكتبه في ورقة')));
        return;
      }
      final pin=await showDialog<String>(context:context,barrierDismissible:false,builder:(c){ final pc=TextEditingController(); return AlertDialog(title:const Text('دخول المالك 👑'),content:TextField(controller:pc,obscureText:true,decoration:const InputDecoration(hintText:'السر الخاص')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('الغاء')),ElevatedButton(onPressed:()=>Navigator.pop(c,pc.text.trim()),child:const Text('دخول'))]); });
      if(pin==null) return;
      if(hashSecret(pin)!=savedHash){
        int attempts=(ownerData['attempts']??0)+1;
        if(attempts>=3){ final lockUntil=DateTime.now().add(const Duration(days:30)); await FirebaseFirestore.instance.collection('owner_lock').doc('main').set({'attempts':0,'lockedUntil':Timestamp.fromDate(lockUntil)},SetOptions(merge:true)); if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('3 محاولات غلط 🚫 قفل 30 يوم'))); }
        else { await FirebaseFirestore.instance.collection('owner_lock').doc('main').set({'attempts':attempts},SetOptions(merge:true)); if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('السر غلط 🚫 باقي ${3-attempts}'))); }
        return;
      }
      await FirebaseFirestore.instance.collection('owner_lock').doc('main').set({'attempts':0,'lockedUntil':null},SetOptions(merge:true));
      await p.setString('name','عبد الفتاح الزوطي 👑'); await p.setString('currentUid',ownerUid); await p.setString('photoUrl',''); await p.setBool('hasAccount',true); await p.setBool('wa_isOwner',true);
      curUid=ownerUid; curName='عبد الفتاح الزوطي 👑'; curPhoto='';
      if(mounted) Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>Home(name:curName))); return;
    }
    if(reservedNames.any((e)=>low.contains(e.toLowerCase()))){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr('reserved')))); return; }
    try{
      final snap=await FirebaseFirestore.instance.collection('users').where('nameLower',isEqualTo:low).limit(1).get();
      if(snap.docs.isNotEmpty){
        final data=snap.docs[0].data();
        final pass=await showDialog<String>(context:context,barrierDismissible:false,builder:(c){ final pc=TextEditingController(); return AlertDialog(title:const Text('اكد انك مالك الحساب 🔒'),content:Column(mainAxisSize:MainAxisSize.min,children:[Text('الاسم $name موجود'),TextField(controller:pc,obscureText:true,decoration:const InputDecoration(hintText:'كلمة سر الحساب'))]),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('الغاء')),ElevatedButton(onPressed:()=>Navigator.pop(c,pc.text.trim()),child:const Text('دخول'))]); });
        if(pass!=(data['accountPass']??'')){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('كلمة السر خطأ 🚫'))); return; }
        curUid=snap.docs[0].id; curName=data['name'].toString(); curPhoto=(data['photoUrl']??'').toString(); curIsVip=data['isVip']==true;
        await p.setString('name',curName); await p.setString('currentUid',curUid); await p.setString('photoUrl',curPhoto); await p.setBool('hasAccount',true); await p.setBool('isVip',curIsVip);
        await snap.docs[0].reference.update({'time':FieldValue.serverTimestamp(),'online':true});
        if(mounted) Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>Home(name:curName))); return;
      }
    }catch(_){}
    final newPass=await showDialog<String>(context:context,barrierDismissible:false,builder:(c){ final pc=TextEditingController(); return AlertDialog(title:const Text('كلمة سر حسابك 🔒'),content:Column(mainAxisSize:MainAxisSize.min,children:[const Text('من 8 الى 9 فقط'),TextField(controller:pc,obscureText:true,decoration:const InputDecoration(hintText:'مثال: 8 ارقام + !'))]),actions:[ElevatedButton(onPressed:()=>Navigator.pop(c,pc.text.trim()),child:const Text('حفظ'))]); });
    if(newPass==null||newPass.isEmpty) return;
    if(newPass.length<8||newPass.length>9){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('لازم من 8 الى 9 فقط 🚫'))); return; }
    final bool hasAccount=p.getBool('hasAccount')??false; final String oldName=p.getString('name')??'';
    if(hasAccount&&oldName.isNotEmpty){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('عندك حساب بالفعل 🚫'))); Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>Home(name:oldName))); return; }
    setState(()=>_loading=true);
    try{
      final uid=FirebaseAuth.instance.currentUser?.uid??'user_${DateTime.now().millisecondsSinceEpoch}';
      await FirebaseFirestore.instance.collection('users').doc(uid).set({'name':name,'nameLower':low,'accountPass':newPass,'online':false,'ghost':false,'hideOnline':true,'showOnline':false,'hideBlueTick':false,'isVip':false,'photoUrl':'','bio':'','wallet':100,'time':FieldValue.serverTimestamp()},SetOptions(merge:true));
      curUid=uid; curName=name; curPhoto='';
      await p.setString('name',curName); await p.setString('currentUid',curUid); await p.setString('photoUrl',''); await p.setBool('hasAccount',true); await p.setBool('wa_isOwner',false);
      if(!mounted) return; Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>Home(name:curName)));
    }catch(e){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('خطأ: $e'))); }
    if(mounted) setState(()=>_loading=false);
  }
  @override Widget build(BuildContext context)=>Scaffold(backgroundColor:waDarkGreen,body:SafeArea(child:Padding(padding:const EdgeInsets.all(20),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:Colors.white.withOpacity(0.15),shape:BoxShape.circle),child:const Icon(Icons.chat,size:80,color:Colors.white)),const SizedBox(height:15),Text(tr('app'),style:const TextStyle(fontSize:28,fontWeight:FontWeight.bold,color:Colors.white)),const SizedBox(height:8),Text(tr('engineer'),textAlign:TextAlign.center,style:const TextStyle(fontSize:18,color:gold,fontWeight:FontWeight.bold)),const SizedBox(height:25),TextField(controller:_name,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white),decoration:InputDecoration(hintText:'مثال: علي_77 أو سارة_2026 🔥',labelText:'ادخل اسمك',labelStyle:const TextStyle(color:Colors.white70),filled:true,fillColor:Colors.black26,border:OutlineInputBorder(borderRadius:BorderRadius.circular(25),borderSide:BorderSide.none))),const SizedBox(height:15),SizedBox(width:double.infinity,height:50,child:ElevatedButton(onPressed:_loading?null:_login,child:_loading?const CircularProgressIndicator(color:Colors.white):Text(tr('login'),style:const TextStyle(fontSize:18))))]))));
}

class AdminPage extends StatefulWidget{ const AdminPage({super.key}); @override State<AdminPage> createState()=>_AdminPageState(); }
class _AdminPageState extends State<AdminPage>{
  final _msg=TextEditingController(); final _link=TextEditingController(); final _vipName=TextEditingController();
  Future<void> _send() async { if(_msg.text.trim().isEmpty) return; await FirebaseFirestore.instance.collection('broadcast').doc('last').set({'text':_msg.text.trim(),'link':_link.text.trim(),'from':'المالك 👑','time':FieldValue.serverTimestamp()}); _msg.clear(); _link.clear(); if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم الارسال للكل ✅'))); }
  Future<void> _makeVip() async { final n=_vipName.text.trim().toLowerCase(); if(n.isEmpty) return; final q=await FirebaseFirestore.instance.collection('users').where('nameLower',isEqualTo:n).limit(1).get(); if(q.docs.isEmpty){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ما لقيت هالحساب'))); return; } await q.docs[0].reference.update({'isVip':true}); _vipName.clear(); if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('صار VIP 👑✅'))); }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('غرفة المالك 👑')),body:ListView(children:[Padding(padding:const EdgeInsets.all(12),child:Column(children:[TextField(controller:_msg,decoration:InputDecoration(hintText:'نص الرسالة',filled:true,fillColor:panel)),const SizedBox(height:8),TextField(controller:_link,decoration:InputDecoration(hintText:'رابط APK',filled:true,fillColor:panel)),const SizedBox(height:8),Row(children:[Expanded(child:ElevatedButton(onPressed:_send,child:const Text('ارسال للكل 📢')))]),const Divider(),TextField(controller:_vipName,decoration:InputDecoration(hintText:'اسم الحساب VIP',filled:true,fillColor:panel)),const SizedBox(height:8),SizedBox(width:double.infinity,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:gold),onPressed:_makeVip,child:const Text('خليه VIP 👑',style:TextStyle(color:Colors.black))))])),SizedBox(height:300,child:StreamBuilder<QuerySnapshot>(stream:FirebaseFirestore.instance.collection('evaluations').orderBy('time',descending:true).limit(100).snapshots(),builder:(c,s){ if(!s.hasData) return const Center(child:CircularProgressIndicator()); return ListView.builder(itemCount:s.data!.docs.length,itemBuilder:(c,i){ final d=s.data!.docs[i].data() as Map<String,dynamic>; return Card(color:panel,margin:const EdgeInsets.all(8),child:ListTile(title:Text((d['from']??'').toString()),subtitle:Text((d['text']??'').toString()))); }); }))])); }
class EvalPage extends StatefulWidget{ const EvalPage({super.key}); @override State<EvalPage> createState()=>_EvalPageState(); }
class _EvalPageState extends State<EvalPage>{ final _c=TextEditingController(); Future<void> _send() async { if(_c.text.trim().isEmpty) return; await FirebaseFirestore.instance.collection('evaluations').add({'from':curName,'text':_c.text.trim(),'time':FieldValue.serverTimestamp()}); _c.clear(); if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم ارسال تقييمك ✅'))); } @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(tr('eval'))),body:Padding(padding:const EdgeInsets.all(16),child:Column(children:[const Text('رايك يوصل مباشرة لغرفة المالك 👑',style:TextStyle(color:gold)),const SizedBox(height:12),TextField(controller:_c,maxLines:5,decoration:InputDecoration(hintText:'اكتب تقييمك...',filled:true,fillColor:panel)),const SizedBox(height:12),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:_send,child:const Text('ارسال ✅')))]))); }

class Home extends StatefulWidget{ final String name; const Home({super.key,required this.name}); @override State<Home> createState()=>_HomeState(); }
class _HomeState extends State<Home>{
  Future<void> _checkUpdate() async { try{ final doc=await FirebaseFirestore.instance.collection('app_config').doc('update').get(); if(!doc.exists) return; final d=doc.data()!; final latest=(d['version']??'').toString(); final url=(d['apk_url']??'').toString(); if(latest!=appVersion&&url.isNotEmpty&&mounted){ showDialog(context:context,barrierDismissible:false,builder:(c)=>AlertDialog(title:const Text('تحديث جديد 🚀'),content:Text('نسخة $latest متوفرة'),actions:[ElevatedButton(onPressed:()=>launchUrl(Uri.parse(url),mode:LaunchMode.externalApplication),child:const Text('تحديث الآن 📥'))])); } }catch(_){} }
  @override void initState(){ super.initState(); _checkUpdate(); }
  @override Widget build(BuildContext context)=>DefaultTabController(length:5,child:Scaffold(appBar:AppBar(backgroundColor:waDarkGreen,title:Row(children:[const CircleAvatar(backgroundColor:Colors.white,child:Icon(Icons.chat,color:waDarkGreen)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(tr('app'),style:const TextStyle(fontSize:19)),Text(widget.name,style:const TextStyle(fontSize:12,color:Colors.white70))]))]),actions:[IconButton(icon:Text(curLang=='ar'?'EN':'عربي',style:const TextStyle(fontWeight:FontWeight.bold)),onPressed:() async { await toggleLang(); if(context.mounted) Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>Home(name:widget.name))); }),IconButton(icon:const Icon(Icons.star,color:gold),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const EvalPage()))),FutureBuilder<bool>(future:SharedPreferences.getInstance().then((s)=>s.getBool('wa_isOwner')??false),builder:(c,s){ if(s.data!=true) return const SizedBox.shrink(); return IconButton(icon:const Icon(Icons.admin_panel_settings,color:gold),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AdminPage()))); }),IconButton(icon:const Icon(Icons.settings),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SettingsPage()))),IconButton(icon:const Icon(Icons.account_circle),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ProfilePage(name:widget.name))))],bottom:TabBar(indicatorColor:Colors.white,isScrollable:true,tabs:[Tab(text:tr('chats')),Tab(text:tr('groups')),Tab(text:tr('community')),Tab(text:tr('status')),Tab(text:'القنوات 📢')])),body:Column(children:[StreamBuilder<DocumentSnapshot>(stream:FirebaseFirestore.instance.collection('broadcast').doc('last').snapshots(),builder:(c,s){ if(!s.hasData||!s.data!.exists) return const SizedBox.shrink(); final d=s.data!.data() as Map<String,dynamic>; final txt=(d['text']??'').toString(); if(txt.isEmpty) return const SizedBox.shrink(); final link=(d['link']??'').toString(); return Container(color:gold,padding:const EdgeInsets.all(10),child:Row(children:[const Icon(Icons.campaign,color:Colors.black),const SizedBox(width:8),Expanded(child:Text(txt,style:const TextStyle(color:Colors.black,fontWeight:FontWeight.bold))),if(link.isNotEmpty) TextButton(onPressed:()=>launchUrl(Uri.parse(link),mode:LaunchMode.externalApplication),child:const Text('تحميل 📥',style:TextStyle(color:Colors.black))) ])); }),Expanded(child:TabBarView(children:[ChatsTab(myName:widget.name),GroupsPage(myName:widget.name),CommunityPage(myName:widget.name),StatusPage(myName:widget.name),ChannelsPage(myName:widget.name)]))]))); }

class SettingsPage extends StatefulWidget{ const SettingsPage({super.key}); @override State<SettingsPage> createState()=>_SettingsPageState(); }
class _SettingsPageState extends State<SettingsPage>{ bool ghost=false,showOnline=false,hideBlue=false; final _pin=TextEditingController(); @override void initState(){ super.initState(); _load(); } Future<void> _load() async { final p=await SharedPreferences.getInstance(); if(!mounted) return; setState((){ ghost=p.getBool('ghost')??false; showOnline=p.getBool('showOnline')??false; hideBlue=p.getBool('hideBlueTick')??false; }); } Future<void> _save() async { final p=await SharedPreferences.getInstance(); await p.setBool('ghost',ghost); await p.setBool('showOnline',showOnline); await p.setBool('hideBlueTick',hideBlue); curShowOnline=showOnline; if(curUid.isNotEmpty) await FirebaseFirestore.instance.collection('users').doc(curUid).set({'ghost':ghost,'showOnline':showOnline,'hideBlueTick':hideBlue,'online':showOnline&&!ghost},SetOptions(merge:true)); } Future<void> _setPin() async { final p=await SharedPreferences.getInstance(); await p.setString('pin',_pin.text.trim()); if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم ✅'))); } @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(tr('settings'))),body:ListView(children:[ListTile(leading:const Icon(Icons.support_agent,color:gold),title:Text(tr('aiGirls')),subtitle:Text(tr('aiSub')),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SupportTeamPage(myName:curName)))),SwitchListTile(title:Text(tr('ghost')),value:ghost,activeColor:green,onChanged:(v){ setState(()=>ghost=v); _save(); }),SwitchListTile(title:Text(tr('showOnline')),value:showOnline,activeColor:green,onChanged:(v){ setState(()=>showOnline=v); _save(); }),SwitchListTile(title:Text(tr('hideBlue')),value:hideBlue,activeColor:green,onChanged:(v){ setState(()=>hideBlue=v); _save(); }),ListTile(title:Text(tr('fontSize')),trailing:Text('${curFontSize.toInt()}',style:TextStyle(color:gold,fontWeight:FontWeight.bold,fontSize:curFontSize))),Slider(value:curFontSize,min:12,max:26,divisions:7,activeColor:green,onChanged:(v) async { setState(()=>curFontSize=v); final p=await SharedPreferences.getInstance(); await p.setDouble('fontSize',v); }),Padding(padding:const EdgeInsets.all(16),child:Column(children:[TextField(controller:_pin,obscureText:true,keyboardType:TextInputType.number,textAlign:TextAlign.center,decoration:InputDecoration(hintText:'قفل التطبيق - مثال: 1234',filled:true,fillColor:panel)),const SizedBox(height:10),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:_setPin,child:Text(tr('save'))))]))])); }

class ProfilePage extends StatefulWidget{ final String name; const ProfilePage({super.key,required this.name}); @override State<ProfilePage> createState()=>_ProfilePageState(); }
class _ProfilePageState extends State<ProfilePage>{ String photoUrl=''; bool loading=false; final _bio=TextEditingController(); int wallet=100; @override void initState(){ super.initState(); _load(); } Future<void> _load() async { photoUrl=curPhoto; final p=await SharedPreferences.getInstance(); _bio.text=p.getString('bio')??''; int w=100; if(curUid.isNotEmpty){ final d=await FirebaseFirestore.instance.collection('users').doc(curUid).get(); if(d.exists) w=(d.data()?['wallet']??100) as int; } if(!mounted) return; setState(()=>wallet=w); } Future<void> _pick() async { if(curUid.isEmpty) return; final picked=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:70,maxWidth:800); if(picked==null) return; setState(()=>loading=true); try{ final url=await uploadFile(picked.path); if(url.isEmpty) throw 'نت ضعيف'; await FirebaseFirestore.instance.collection('users').doc(curUid).set({'photoUrl':url},SetOptions(merge:true)); final p=await SharedPreferences.getInstance(); await p.setString('photoUrl',url); curPhoto=url; if(!mounted) return; setState(()=>photoUrl=url); }catch(e){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('خطأ: $e'))); } if(mounted) setState(()=>loading=false); } Future<void> _saveBio() async { if(curUid.isEmpty) return; final p=await SharedPreferences.getInstance(); await p.setString('bio',_bio.text.trim()); await FirebaseFirestore.instance.collection('users').doc(curUid).set({'bio':_bio.text.trim()},SetOptions(merge:true)); if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم حفظ النبذة ✅'))); } @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(tr('profile'))),body:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(children:[GestureDetector(onTap:(){ if(photoUrl.isNotEmpty) showDialog(context:context,builder:(_)=>Dialog(backgroundColor:Colors.black,child:Column(children:[Expanded(child:InteractiveViewer(child:CachedNetworkImage(imageUrl:photoUrl))),ElevatedButton(onPressed:()=>Navigator.pop(context),child:const Text('اغلاق'))]))); },onLongPress:_pick,child:avatar(widget.name,photoUrl,r:70,isVip:curIsVip)),const SizedBox(height:6),const Text('اضغط للتقريب 🔍 - مطولا للتغيير',style:TextStyle(color:Colors.white54,fontSize:12)),const SizedBox(height:12),Row(mainAxisAlignment:MainAxisAlignment.center,children:[Text(widget.name,style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold)),if(curIsVip) Container(margin:const EdgeInsets.only(left:6),padding:const EdgeInsets.symmetric(horizontal:8,vertical:2),decoration:BoxDecoration(color:gold,borderRadius:BorderRadius.circular(12)),child:const Text('VIP 👑',style:TextStyle(color:Colors.black,fontWeight:FontWeight.bold)))]),const SizedBox(height:6),Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:8),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(20)),child:Text('💰 محفظتي: $wallet نقطة',style:const TextStyle(color:gold,fontWeight:FontWeight.bold))),const SizedBox(height:16),TextField(controller:_bio,decoration:InputDecoration(hintText:'نبذة عنك...',filled:true,fillColor:panel)),const SizedBox(height:12),SizedBox(width:double.infinity,height:50,child:ElevatedButton(onPressed:_saveBio,child:const Text('حفظ النبذة'))),const SizedBox(height:12),SizedBox(width:double.infinity,height:50,child:ElevatedButton(onPressed:loading?null:_pick,style:ElevatedButton.styleFrom(backgroundColor:gold),child:loading?const CircularProgressIndicator(color:Colors.black):const Text('تغيير الصورة 🖼️',style:TextStyle(color:Colors.black))))]))); }

class SupportTeamPage extends StatelessWidget{ final String myName; const SupportTeamPage({super.key,required this.myName}); @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(tr('aiGirls'))),body:ListView(children:[for(final g in aiGirls) Card(color:panel,margin:const EdgeInsets.symmetric(horizontal:12,vertical:6),child:ListTile(leading:avatar(g.name,g.photo,r:26),title:Text(g.name,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(g.style),trailing:ElevatedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ChatPage(chatId:'bot_${g.name}',chatName:g.name,myName:myName,chatPhoto:g.photo,isBot:true,botName:g.name))),child:const Text('دردشة')))),Card(color:panel,margin:const EdgeInsets.all(12),child:ListTile(leading:CircleAvatar(radius:26,backgroundImage:NetworkImage(ReemStatus.photo)),title:Text(ReemStatus.name,style:const TextStyle(fontWeight:FontWeight.bold,color:gold)),subtitle:Text(ReemStatus.bio),trailing:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:gold),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ReemPage())),child:const Text('حالاتها',style:TextStyle(color:Colors.black)))))])); }
class ReemPage extends StatefulWidget{ const ReemPage({super.key}); @override State<ReemPage> createState()=>_ReemPageState(); }
class _ReemPageState extends State<ReemPage>{ final _c=TextEditingController(); String _reply=''; @override Widget build(BuildContext context){ final st=ReemStatus.today(); return Scaffold(appBar:AppBar(title:Text(ReemStatus.name)),body:ListView(padding:const EdgeInsets.all(16),children:[Center(child:GestureDetector(onTap:()=>showDialog(context:context,builder:(_)=>Dialog(backgroundColor:Colors.black,child:InteractiveViewer(child:CachedNetworkImage(imageUrl:ReemStatus.photo)))),child:CircleAvatar(radius:70,backgroundImage:NetworkImage(ReemStatus.photo)))),const SizedBox(height:12),Text(ReemStatus.name,textAlign:TextAlign.center,style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:gold)),Text(ReemStatus.bio,textAlign:TextAlign.center),const SizedBox(height:16),Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(14)),child:Text(st['text']??'',textAlign:TextAlign.center,style:const TextStyle(fontSize:16))),const SizedBox(height:16),TextField(controller:_c,decoration:InputDecoration(hintText:'اكتبي رسالة محترمة...',filled:true,fillColor:panel)),const SizedBox(height:8),ElevatedButton(onPressed:(){ setState(()=>_reply=reemReply(_c.text)); _c.clear(); },child:const Text('ارسال')),if(_reply.isNotEmpty) Container(margin:const EdgeInsets.only(top:12),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:waBubbleOther,borderRadius:BorderRadius.circular(12)),child:Text(_reply)) ])); } }

class ChatsTab extends StatefulWidget{ final String myName; const ChatsTab({super.key,required this.myName}); @override State<ChatsTab> createState()=>_ChatsTabState(); }
class _ChatsTabState extends State<ChatsTab>{ String search=''; Set<String> blocked={}; Set<String> hidden={};
  @override void initState(){ super.initState(); _loadBlocked(); }
  Future<void> _loadBlocked() async { final p=await SharedPreferences.getInstance(); if(!mounted) return; setState(()=>blocked=(p.getStringList('blocked')??[]).toSet()); setState(()=>hidden=(p.getStringList('hidden_chats')??[]).toSet()); }
  Future<void> _toggleBlock(String uid,String name) async { final p=await SharedPreferences.getInstance(); if(!blocked.contains(uid)){ final del=await showDialog<bool>(context:context,builder:(_)=>AlertDialog(title:Text('حظر $name 🚫'),content:const Text('تحذفه من واجهتك بعد الحظر؟'),actions:[TextButton(onPressed:()=>Navigator.pop(context,false),child:const Text('حظر فقط')),ElevatedButton(onPressed:()=>Navigator.pop(context,true),child:const Text('حظر + حذف'))])); setState(()=>blocked.add(uid)); await p.setStringList('blocked',blocked.toList()); await FirebaseFirestore.instance.collection('blocked_users').doc('${curUid}_$uid').set({'by':curUid,'blocked':uid,'time':FieldValue.serverTimestamp()}); if(del==true){ setState(()=>hidden.add(uid)); await p.setStringList('hidden_chats',hidden.toList()); } } else { setState(()=>blocked.remove(uid)); setState(()=>hidden.remove(uid)); await p.setStringList('blocked',blocked.toList()); await p.setStringList('hidden_chats',hidden.toList()); await FirebaseFirestore.instance.collection('blocked_users').doc('${curUid}_$uid').delete(); } }
  Future<void> _openLocked(String uid,String name,String photo) async { final p=await SharedPreferences.getInstance(); final ids=[curUid,uid]..sort(); final chatId='private_${ids[0]}_${ids[1]}'; final lockedCode=p.getString('locked_$chatId'); if(lockedCode!=null&&lockedCode.isNotEmpty){ final c=TextEditingController(); final input=await showDialog<String>(context:context,builder:(_)=>AlertDialog(title:const Text('دردشة مقفلة 🔒'),content:TextField(controller:c,obscureText:true,decoration:const InputDecoration(hintText:'كلمة سر القفل')),actions:[ElevatedButton(onPressed:()=>Navigator.pop(context,c.text.trim()),child:const Text('فتح'))])); if(input!=lockedCode){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('كلمة السر غلط 🚫'))); return; } } if(!mounted) return; Navigator.push(context,MaterialPageRoute(builder:(_)=>ChatPage(chatId:chatId,chatName:name,myName:widget.myName,chatPhoto:photo))); }
  @override Widget build(BuildContext context)=>Column(children:[
  Padding(padding:const EdgeInsets.all(10),child:TextField(onChanged:(v)=>setState(()=>search=v.trim().toLowerCase()),decoration:InputDecoration(hintText:tr('search'),filled:true,fillColor:panel,prefixIcon:const Icon(Icons.search,color:Colors.white54),border:OutlineInputBorder(borderRadius:BorderRadius.circular(25),borderSide:BorderSide.none)))),
  ListTile(leading:Container(padding:const EdgeInsets.all(8),decoration:BoxDecoration(color:gold.withOpacity(0.2),shape:BoxShape.circle),child:const Icon(Icons.support_agent,color:gold)),title:Text(tr('aiGirls'),style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(tr('aiSub')),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SupportTeamPage(myName:widget.myName)))),
  Expanded(child:StreamBuilder<QuerySnapshot>(stream:FirebaseFirestore.instance.collection('users').limit(50).snapshots(),builder:(context,snap){ if(!snap.hasData) return const Center(child:CircularProgressIndicator()); final myUid=curUid; final list=snap.data!.docs.where((d){ final u=d.data() as Map<String,dynamic>; final n=(u['name']??'').toString().toLowerCase(); if(d.id==myUid) return false; if(u['ghost']==true) return false; if(search=='خصوصيتي') return true; if(hidden.contains(d.id)) return false; if(search.isNotEmpty&&search!='خصوصيتي'&&!n.contains(search)) return false; return true; }).toList(); if(list.isEmpty) return Center(child:Text(tr('noUsers'))); return ListView.separated(separatorBuilder:(_,__)=>const Divider(height:1,color:Color(0xFF222D34),indent:75),itemCount:list.length,itemBuilder:(context,i){ final u=list[i].data() as Map<String,dynamic>; final name=(u['name']??'مستخدم').toString(); final bool showOnline=u['showOnline']==true&&u['ghost']!=true; final bool online=u['online']==true&&showOnline; final isBlocked=blocked.contains(list[i].id); final isVip=u['isVip']==true; final hasStatus=u['hasStatus']==true; return ListTile(leading:avatar(name,u['photoUrl'],hasStatus:hasStatus,isVip:isVip),title:Text(name,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(isBlocked?tr('blocked'):online?tr('online'):''),trailing:IconButton(icon:Icon(isBlocked?Icons.block:Icons.chat,color:isBlocked?Colors.red:green),onPressed:()=>_toggleBlock(list[i].id,name)),onTap:()=>_openLocked(list[i].id,name,(u['photoUrl']??'').toString()),onLongPress:()=>_toggleBlock(list[i].id,name)); }); }))]); }

class GroupsPage extends StatelessWidget { final String myName; const GroupsPage({super.key,required this.myName}); @override Widget build(BuildContext context){ return Scaffold(floatingActionButton:FloatingActionButton(child:const Icon(Icons.group_add),onPressed:() async { final c=TextEditingController(); final t=await showDialog<String>(context:context,builder:(_)=>AlertDialog(title:Text(tr('newGroup')),content:TextField(controller:c,decoration:InputDecoration(hintText:'اسم المجموعة')),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:Text(tr('cancel'))),ElevatedButton(onPressed:()=>Navigator.pop(context,c.text.trim()),child:Text(tr('create')))])); if(t!=null&&t.isNotEmpty){ await FirebaseFirestore.instance.collection('groups').add({'name':t,'owner':myName,'ownerUid':curUid,'admins':[curUid],'members':[curUid],'time':FieldValue.serverTimestamp()}); } }),body:StreamBuilder<QuerySnapshot>(stream:FirebaseFirestore.instance.collection('groups').orderBy('time',descending:true).limit(30).snapshots(),builder:(context,snap){ if(!snap.hasData) return const Center(child:CircularProgressIndicator()); final docs=snap.data!.docs; if(docs.isEmpty) return const Center(child:Text('لا توجد مجموعات 👥 - سوي أول مجموعة')); return ListView.builder(itemCount:docs.length,itemBuilder:(context,i){ final g=docs[i].data() as Map<String,dynamic>; final name=(g['name']??'مجموعة').toString(); return ListTile(leading:const CircleAvatar(backgroundColor:green,child:Icon(Icons.group,color:Colors.white)),title:Text(name,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('أنشأها ${(g['owner']??'').toString()}\n${fmtTime(g['time'])} • مشرفين: ${(g['admins']??[]).length}'),trailing:IconButton(icon:const Icon(Icons.settings,color:gold),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>GroupAdminPage(groupId:docs[i].id,groupName:name,groupData:g)))),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ChatPage(chatId:'group_${docs[i].id}',chatName:name,myName:myName,chatPhoto:'',groupId:docs[i].id)))); }); })); } }
class GroupAdminPage extends StatelessWidget{ final String groupId,groupName; final Map<String,dynamic> groupData; const GroupAdminPage({super.key,required this.groupId,required this.groupName,required this.groupData}); @override Widget build(BuildContext context){
  final admins = List<String>.from(groupData['admins']??[]);
  final isAdmin = admins.contains(curUid) || groupData['ownerUid']==curUid;
  return Scaffold(appBar:AppBar(title:Text('إدارة $groupName 👑')),body:ListView(children:[
    if(!isAdmin) const ListTile(title:Text('انت لست مشرف في هذه المجموعة - فقط المشرف يقدر يطرد ويضيف مشرفين')),
    if(isAdmin) ...[
      ListTile(leading:const Icon(Icons.person_add,color:green),title:const Text('اضافة مشرف جديد'),subtitle:const Text('اكتب اسم العضو'),onTap:() async { final c=TextEditingController(); final n=await showDialog<String>(context:context,builder:(_)=>AlertDialog(title:const Text('اضافة مشرف'),content:TextField(controller:c,decoration:const InputDecoration(hintText:'اسم العضو')),actions:[ElevatedButton(onPressed:()=>Navigator.pop(context,c.text.trim()),child:const Text('اضافة'))])); if(n==null||n.isEmpty) return; final q=await FirebaseFirestore.instance.collection('users').where('nameLower',isEqualTo:n.toLowerCase()).limit(1).get(); if(q.docs.isEmpty){ if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ما لقيت العضو'))); return; } await FirebaseFirestore.instance.collection('groups').doc(groupId).update({'admins':FieldValue.arrayUnion([q.docs[0].id])}); if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('صار $n مشرف ✅'))); }),
      ListTile(leading:const Icon(Icons.person_remove,color:Colors.red),title:const Text('طرد عضو'),subtitle:const Text('اختر العضو اللي تبي تخرجه'),onTap:() async { final users=await FirebaseFirestore.instance.collection('users').limit(50).get(); final target=await showDialog<String>(context:context,builder:(_)=>AlertDialog(title:const Text('طرد عضو 🚫'),content:SizedBox(height:300,width:double.maxFinite,child:ListView(children:[for(final u in users.docs) ListTile(title:Text((u.data()['name']??'').toString()),onTap:()=>Navigator.pop(context,u.id))])),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('الغاء'))])); if(target==null) return; await FirebaseFirestore.instance.collection('groups').doc(groupId).update({'members':FieldValue.arrayRemove([target]),'admins':FieldValue.arrayRemove([target]),'kicked':FieldValue.arrayUnion([target])}); if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم طرد العضو 🚫'))); }),
      ListTile(leading:const Icon(Icons.delete_forever,color:Colors.red),title:const Text('حذف المجموعة'),onTap:() async { await FirebaseFirestore.instance.collection('groups').doc(groupId).delete(); if(context.mounted) Navigator.pop(context); }),
    ],
  ]));
}}

class CommunityPage extends StatelessWidget{ final String myName; const CommunityPage({super.key,required this.myName}); @override Widget build(BuildContext context){ return Scaffold(floatingActionButton:Column(mainAxisSize:MainAxisSize.min,children:[FloatingActionButton(heroTag:'c1',mini:true,backgroundColor:gold,child:const Icon(Icons.groups,color:Colors.black),onPressed:() async { final c=TextEditingController(); final t=await showDialog<String>(context:context,builder:(_)=>AlertDialog(title:const Text('مجتمع جديد 🏘️'),content:TextField(controller:c,decoration:const InputDecoration(hintText:'اسم المجتمع - مثال: مجتمع اليمن')),actions:[ElevatedButton(onPressed:()=>Navigator.pop(context,c.text.trim()),child:const Text('إنشاء'))])); if(t!=null&&t.isNotEmpty){ await FirebaseFirestore.instance.collection('communities').add({'name':t,'owner':myName,'ownerUid':curUid,'admins':[curUid],'members':[curUid],'time':FieldValue.serverTimestamp()}); if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم انشاء مجتمعك ✅ انت المشرف'))); } }),const SizedBox(height:8),FloatingActionButton(heroTag:'c2',child:const Icon(Icons.edit),onPressed:() async { final c=TextEditingController(); final t=await showDialog<String>(context:context,builder:(_)=>AlertDialog(title:const Text('منشور جديد ✍️'),content:TextField(controller:c,maxLines:3,decoration:InputDecoration(hintText:'اكتب منشورك...')),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('إلغاء')),ElevatedButton(onPressed:()=>Navigator.pop(context,c.text.trim()),child:const Text('نشر'))])); if(t!=null&&t.isNotEmpty){ await FirebaseFirestore.instance.collection('posts').add({'text':t,'from':myName,'photoUrl':curPhoto,'time':FieldValue.serverTimestamp()}); } })]),body:Column(children:[
  Container(color:gold,padding:const EdgeInsets.all(10),child:Row(children:[const Icon(Icons.rule,color:Colors.black),const SizedBox(width:8),Expanded(child:GestureDetector(onTap:()=>showDialog(context:context,builder:(_)=>AlertDialog(title:const Text('قوانين المجتمع 📜'),content:const SingleChildScrollView(child:Text('1. ممنوع السب والشتم\n2. ممنوع الصور المخلة\n3. ممنوع التنمر والعنصرية\n4. ممنوع نشر أرقام خاصة\n5. ممنوع الإعلانات بدون إذن\n6. احترم الجميع - اليمن يجمعنا 🇾🇪\n\nالعقوبات: تحذير > حظر 7 أيام > حظر نهائي')),actions:[ElevatedButton(onPressed:()=>Navigator.pop(context),child:const Text('فهمت ✅'))])),child:const Text('قوانين المجتمع - اضغط لقراءتها 📜',style:TextStyle(color:Colors.black,fontWeight:FontWeight.bold))))])),
  SizedBox(height:110,child:StreamBuilder<QuerySnapshot>(stream:FirebaseFirestore.instance.collection('communities').orderBy('time',descending:true).limit(20).snapshots(),builder:(c,s){ if(!s.hasData||s.data!.docs.isEmpty) return const Padding(padding:EdgeInsets.all(12),child:Text('لا توجد مجتمعات بعد - سوي أول مجتمع 🏘️')); return ListView(scrollDirection:Axis.horizontal,children:[for(final d in s.data!.docs) GestureDetector(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CommunityAdminPage(commId:d.id,commName:(d.data() as Map<String,dynamic>)['name']?.toString()??'مجتمع',commData:d.data() as Map<String,dynamic>))),child:Container(margin:const EdgeInsets.all(6),padding:const EdgeInsets.symmetric(horizontal:14,vertical:10),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(16),border:Border.all(color:gold)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Icon(Icons.groups,color:gold),Text((d.data() as Map<String,dynamic>)['name']?.toString()??'',style:const TextStyle(fontWeight:FontWeight.bold)),Text('مشرف: ${(d.data() as Map<String,dynamic>)['owner']??''}',style:const TextStyle(fontSize:11,color:Colors.white54))])))]); })),
  Expanded(child:StreamBuilder<QuerySnapshot>(stream:FirebaseFirestore.instance.collection('posts').orderBy('time',descending:true).limit(50).snapshots(),builder:(c,s){ if(!s.hasData) return const Center(child:CircularProgressIndicator()); if(s.data!.docs.isEmpty) return const Center(child:Text('المجتمع فاضي 👋')); return ListView.builder(itemCount:s.data!.docs.length,itemBuilder:(c,i){ final d=s.data!.docs[i].data() as Map<String,dynamic>; return Card(color:panel,margin:const EdgeInsets.all(8),child:ListTile(leading:avatar((d['from']??'').toString(),d['photoUrl']),title:Text((d['from']??'').toString(),style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[msgText((d['text']??'').toString()),Text(fmtTime(d['time']),style:const TextStyle(fontSize:11,color:Colors.white54))]),onLongPress:(){ ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم الابلاغ ✅'))); FirebaseFirestore.instance.collection('reports').add({'postId':s.data!.docs[i].id,'from':curName,'time':FieldValue.serverTimestamp()}); })); }); })),
])); } }
class CommunityAdminPage extends StatelessWidget{ final String commId,commName; final Map<String,dynamic> commData; const CommunityAdminPage({super.key,required this.commId,required this.commName,required this.commData}); @override Widget build(BuildContext context){ final admins=List<String>.from(commData['admins']??[]); final isAdmin=admins.contains(curUid)||commData['ownerUid']==curUid; return Scaffold(appBar:AppBar(title:Text(commName)),body:ListView(children:[ListTile(title:Text('صاحب المجتمع: ${commData['owner']??''}'),subtitle:Text(isAdmin?'انت مشرف هنا 👑':'انت عضو')),if(isAdmin) ...[ListTile(leading:const Icon(Icons.person_add,color:green),title:const Text('اضافة مشرف'),onTap:() async { final c=TextEditingController(); final n=await showDialog<String>(context:context,builder:(_)=>AlertDialog(title:const Text('اضافة مشرف'),content:TextField(controller:c,decoration:const InputDecoration(hintText:'اسم العضو')),actions:[ElevatedButton(onPressed:()=>Navigator.pop(context,c.text.trim()),child:const Text('اضافة'))])); if(n==null||n.isEmpty) return; final q=await FirebaseFirestore.instance.collection('users').where('nameLower',isEqualTo:n.toLowerCase()).limit(1).get(); if(q.docs.isEmpty) return; await FirebaseFirestore.instance.collection('communities').doc(commId).update({'admins':FieldValue.arrayUnion([q.docs[0].id])}); if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('صار $n مشرف ✅'))); }),ListTile(leading:const Icon(Icons.person_remove,color:Colors.red),title:const Text('طرد عضو من المجتمع 🚫'),onTap:() async { final users=await FirebaseFirestore.instance.collection('users').limit(50).get(); final target=await showDialog<String>(context:context,builder:(_)=>AlertDialog(title:const Text('طرد عضو'),content:SizedBox(height:300,width:double.maxFinite,child:ListView(children:[for(final u in users.docs) ListTile(title:Text((u.data()['name']??'').toString()),onTap:()=>Navigator.pop(context,u.id))])),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('الغاء'))])); if(target==null) return; await FirebaseFirestore.instance.collection('communities').doc(commId).update({'members':FieldValue.arrayRemove([target]),'kicked':FieldValue.arrayUnion([target])}); if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم الطرد 🚫'))); })]])); } }

class StatusPage extends StatefulWidget{ final String myName; const StatusPage({super.key,required this.myName}); @override State<StatusPage> createState()=>_StatusPageState(); }
class _StatusPageState extends State<StatusPage>{
  Future<void> _addStatus() async { final c=TextEditingController(); final res=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:Text(tr('newStatus')),content:TextField(controller:c,decoration:InputDecoration(hintText:'اكتب حالتك...')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:Text(tr('cancel'))),ElevatedButton(onPressed:()=>Navigator.pop(ctx,c.text.trim()),child:const Text('نشر'))])); if(res==null||res.isEmpty) return; String imgUrl=''; final wantImg=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('صورة للحالة؟ 🖼️'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('نص فقط')),ElevatedButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('اضافة صورة'))])); if(wantImg==true){ final picked=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:70,maxWidth:800); if(picked!=null){ imgUrl=await uploadFile(picked.path); } } await FirebaseFirestore.instance.collection('status').add({'text':res,'imageUrl':imgUrl,'from':widget.myName,'fromUid':curUid,'photoUrl':curPhoto,'privacy':'all','views':0,'viewers':[],'time':FieldValue.serverTimestamp()}); if(curUid.isNotEmpty) await FirebaseFirestore.instance.collection('users').doc(curUid).set({'hasStatus':true},SetOptions(merge:true)); }
  Future<void> _viewStatus(String id,List viewers) async { if(viewers.contains(curUid)) return; await FirebaseFirestore.instance.collection('status').doc(id).update({'views':FieldValue.increment(1),'viewers':FieldValue.arrayUnion([curUid])}); }
  @override Widget build(BuildContext context)=>Scaffold(floatingActionButton:FloatingActionButton(child:const Icon(Icons.camera_alt),onPressed:_addStatus),body:Column(children:[Card(color:panel,margin:const EdgeInsets.all(10),child:ListTile(leading:CircleAvatar(radius:26,backgroundImage:NetworkImage(ReemStatus.photo)),title:Text(ReemStatus.name,style:const TextStyle(fontWeight:FontWeight.bold,color:gold)),subtitle:Text(ReemStatus.today()['text']??'',maxLines:1,overflow:TextOverflow.ellipsis),trailing:const Icon(Icons.visibility,color:gold),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ReemPage())))),Expanded(child:StreamBuilder<QuerySnapshot>(stream:FirebaseFirestore.instance.collection('status').orderBy('time',descending:true).limit(50).snapshots(),builder:(c,s){ if(!s.hasData) return const Center(child:CircularProgressIndicator()); final docs=s.data!.docs; if(docs.isEmpty) return const Center(child:Text('لا توجد حالات بعد 📸')); return ListView.builder(itemCount:docs.length,itemBuilder:(c,i){ final d=docs[i].data() as Map<String,dynamic>; final isMe=d['fromUid']==curUid; final img=(d['imageUrl']??'').toString(); return Card(color:panel,margin:const EdgeInsets.all(8),child:ListTile(leading:avatar((d['from']??'').toString(),d['photoUrl'],hasStatus:true),title:Text((d['from']??'').toString(),style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[if(img.isNotEmpty) ClipRRect(borderRadius:BorderRadius.circular(10),child:CachedNetworkImage(imageUrl:img,height:180,fit:BoxFit.cover)),Text((d['text']??'').toString()),Text('تاريخ النشر: ${fmtTime(d['time'])} • ${isMe?'${tr('views')}: ${d['views']??0} 👀':''}',style:const TextStyle(fontSize:11,color:Colors.white54))]),onTap:()=>_viewStatus(docs[i].id,List.from(d['viewers']??[])))); }); }))])); }

class ChannelsPage extends StatelessWidget{ final String myName; const ChannelsPage({super.key,required this.myName}); @override Widget build(BuildContext context){
  final channels=[
    {'name':'قناة طبية 🩺','desc':'نصائح طبية من المهندس عبد الفتاح - دبلوم مختبرات','icon':Icons.medical_services,'color':Colors.red},
    {'name':'أخبار اليمن 🇾🇪','desc':'أخبار اليمن أول بأول','icon':Icons.newspaper,'color':Colors.green},
    {'name':'تعليم انجليزي 🇬🇧','desc':'تعلم انجليزي مع فريق الدعم','icon':Icons.school,'color':Colors.blue},
    {'name':'أنشطة البنات 🤝','desc':'أنشطة محترمة وحالات حب الوطن','icon':Icons.favorite,'color':Colors.pink},
  ];
  return ListView(children:[for(final ch in channels) Card(color:panel,margin:const EdgeInsets.all(10),child:ListTile(leading:CircleAvatar(backgroundColor:ch['color'] as Color,child:Icon(ch['icon'] as IconData,color:Colors.white)),title:Text(ch['name'] as String,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(ch['desc'] as String),trailing:const Icon(Icons.arrow_forward_ios,size:16),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ChatPage(chatId:'channel_${ch['name']}',chatName:ch['name'] as String,myName:myName,chatPhoto:'')))) )]);
}}

class ChatPage extends StatefulWidget{ final String chatId,chatName,myName,chatPhoto,botName,groupId; final bool isBot; const ChatPage({super.key,required this.chatId,required this.chatName,required this.myName,this.chatPhoto='',this.isBot=false,this.botName='',this.groupId=''}); @override State<ChatPage> createState()=>_ChatPageState(); }
class _ChatPageState extends State<ChatPage>{
  final _ctrl=TextEditingController(); String replyTo=''; double chatZoom=1.0; String searchInChat=''; bool isMuted=false; bool showSearch=false;
  final AudioRecorder _recorder = AudioRecorder();
  bool _recording=false;
  Map<String,String> _translated={};
  @override void initState(){ super.initState(); _loadMute(); _markSeen(); }
  @override void dispose(){ _recorder.dispose(); _ctrl.dispose(); super.dispose(); }
  Future<void> _loadMute() async { final p=await SharedPreferences.getInstance(); if(mounted) setState(()=>isMuted=p.getBool('muted_${widget.chatId}')??false); }
  Future<void> _markSeen() async { await Future.delayed(const Duration(seconds:1)); try{ final msgs=await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').where('fromUid',isNotEqualTo:curUid).where('seen',isEqualTo:false).limit(20).get(); for(final d in msgs.docs){ await d.reference.update({'seen':true}); } }catch(_){} }
  Future<void> _sendText() async {
    final text=_ctrl.text.trim(); if(text.isEmpty) return; _ctrl.clear();
    final data={'text':text,'from':widget.myName,'fromUid':curUid,'type':'text','replyTo':replyTo,'time':FieldValue.serverTimestamp(),'seen':false};
    setState(()=>replyTo='');
    if(widget.isBot){
      await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').add(data);
      final reply=botReply(widget.botName,text);
      await Future.delayed(const Duration(milliseconds:600));
      await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').add({'text':reply,'from':widget.botName,'fromUid':'bot','type':'text','replyTo':'','time':FieldValue.serverTimestamp(),'seen':false});
      return;
    }
    await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').add(data);
  }
  Future<void> _sendImage() async {
    final picked=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:70,maxWidth:800); if(picked==null) return;
    final url=await uploadFile(picked.path); if(url.isEmpty){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('النت ضعيف، حاول مرة ثانية'))); return; }
    await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').add({'text':url,'from':widget.myName,'fromUid':curUid,'type':'image','replyTo':replyTo,'time':FieldValue.serverTimestamp(),'seen':false});
  }
  Future<void> _toggleRecord() async {
    if(_recording){
      final path=await _recorder.stop(); setState(()=>_recording=false);
      if(path==null) return;
      final url=await uploadFile(path); if(url.isEmpty) return;
      await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').add({'text':url,'from':widget.myName,'fromUid':curUid,'type':'voice','replyTo':'','time':FieldValue.serverTimestamp(),'seen':false});
    } else {
      final ok=await Permission.microphone.request(); if(!ok.isGranted){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('اعطي إذن المايك 🎤'))); return; }
      final has=await _recorder.hasPermission(); if(!has) return;
      final dir=Directory.systemTemp; final path='${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
      setState(()=>_recording=true);
    }
  }
  @override Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title: Row(children:[avatar(widget.chatName,widget.chatPhoto,r:18),const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(widget.chatName,style:const TextStyle(fontSize:16)),Text(widget.isBot?'متصل الآن 🟢':tr('online'),style:const TextStyle(fontSize:11,color:Colors.white70))]))]), actions:[
        IconButton(icon:Icon(showSearch?Icons.close:Icons.search),onPressed:()=>setState(()=>showSearch=!showSearch)),
        IconButton(icon:Icon(isMuted?Icons.volume_off:Icons.volume_up),onPressed:() async { final p=await SharedPreferences.getInstance(); setState(()=>isMuted=!isMuted); await p.setBool('muted_${widget.chatId}',isMuted); }),
        IconButton(icon:const Icon(Icons.zoom_in),onPressed:()=>setState(()=>chatZoom=(chatZoom+0.2).clamp(1.0,1.8))),
        IconButton(icon:const Icon(Icons.zoom_out),onPressed:()=>setState(()=>chatZoom=(chatZoom-0.2).clamp(1.0,1.8))),
      ]),
      body: Column(children:[
        if(showSearch) Padding(padding:const EdgeInsets.all(8),child:TextField(onChanged:(v)=>setState(()=>searchInChat=v.toLowerCase()),decoration:InputDecoration(hintText:tr('search'),filled:true,fillColor:panel,border:OutlineInputBorder(borderRadius:BorderRadius.circular(20),borderSide:BorderSide.none)))),
        if(replyTo.isNotEmpty) Container(color:panel,padding:const EdgeInsets.all(8),child:Row(children:[Expanded(child:Text('رد على: $replyTo',maxLines:1)),IconButton(icon:const Icon(Icons.close,size:18),onPressed:()=>setState(()=>replyTo=''))])),
        Expanded(child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').orderBy('time',descending:false).limit(200).snapshots(),
          builder:(c,s){
            if(!s.hasData) return const Center(child:CircularProgressIndicator());
            final docs=s.data!.docs.where((d){ if(searchInChat.isEmpty) return true; final t=((d.data() as Map<String,dynamic>)['text']??'').toString().toLowerCase(); return t.contains(searchInChat); }).toList();
            if(docs.isEmpty) return Center(child:Text('ابدأ الدردشة مع ${widget.chatName} 👋'));
            return ListView.builder(itemCount:docs.length,itemBuilder:(c,i){
              final m=docs[i].data() as Map<String,dynamic>;
              final isMe=m['fromUid']==curUid;
              final type=(m['type']??'text').toString();
              final text=(m['text']??'').toString();
              final msgId=docs[i].id;
              Widget content;
              if(type=='image'){ content=GestureDetector(onTap:()=>showDialog(context:context,builder:(_)=>Dialog(backgroundColor:Colors.black,child:InteractiveViewer(child:CachedNetworkImage(imageUrl:text)))),child:ClipRRect(borderRadius:BorderRadius.circular(10),child:CachedNetworkImage(imageUrl:text,height:180,fit:BoxFit.cover))); }
              else if(type=='voice'){ content=VoiceBubble(url:text); }
              else {
                final shown=_translated[msgId]??text;
                content=Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Transform.scale(scale:chatZoom,alignment:Alignment.topLeft,child:msgText(shown)),
                  Row(children:[TextButton(onPressed:() async { final t=await translateText(text, curLang=='ar'?'en':'ar'); setState(()=>_translated[msgId]=t); },child:Text(tr('translate'),style:const TextStyle(fontSize:11)))])
                ]);
              }
              return GestureDetector(
                onLongPress:()=>setState(()=>replyTo=text),
                child: Align(alignment:isMe?Alignment.centerRight:Alignment.centerLeft,child:Container(margin:const EdgeInsets.symmetric(vertical:4,horizontal:8),padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:isMe?waBubbleMe:waBubbleOther,borderRadius:BorderRadius.circular(14)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  if(!isMe) Text((m['from']??'').toString(),style:const TextStyle(color:gold,fontWeight:FontWeight.bold,fontSize:12)),
                  if((m['replyTo']??'').toString().isNotEmpty) Container(padding:const EdgeInsets.all(6),decoration:BoxDecoration(color:Colors.black26,borderRadius:BorderRadius.circular(8)),child:Text((m['replyTo']??'').toString(),style:const TextStyle(fontSize:12,color:Colors.white70))),
                  content,
                  const SizedBox(height:4),
                  Text(fmtTime(m['time']),style:const TextStyle(fontSize:10,color:Colors.white54)),
                ])))),
              );
            });
          })),
        Container(color:panel,padding:const EdgeInsets.all(8),child:Row(children:[
          IconButton(icon:const Icon(Icons.image,color:green),onPressed:_sendImage),
          IconButton(icon:Icon(_recording?Icons.stop_circle:Icons.mic,color:_recording?Colors.red:green,size:30),onPressed:_toggleRecord),
          Expanded(child:TextField(controller:_ctrl,decoration:InputDecoration(hintText:tr('write'),filled:true,fillColor:waBg,border:OutlineInputBorder(borderRadius:BorderRadius.circular(25),borderSide:BorderSide.none)))),
          const SizedBox(width:6),
          CircleAvatar(backgroundColor:green,child:IconButton(icon:const Icon(Icons.send,color:Colors.white),onPressed:_sendText)),
        ])),
        if(_recording) Container(color:Colors.red.withOpacity(0.2),padding:const EdgeInsets.all(8),child:const Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.mic,color:Colors.red),SizedBox(width:8),Text('يسجل الآن... اضغط ايقاف للإرسال 🎤',style:TextStyle(color:Colors.red,fontWeight:FontWeight.bold))])),
      ]),
    );
  }
}
