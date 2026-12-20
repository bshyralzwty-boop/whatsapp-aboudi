import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:cached_network_image/cached_network_image.dart';

// ===== 0 - الالوان والاعدادات العامة =====
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: const FirebaseOptions(apiKey: 'AIzaSyBs0Z5gHlxNWIV5D74exFR1TLeoDLa4uGA', appId: '1:846061878034:android:ba20853cbae7058404d1cb', messagingSenderId: '846061878034', projectId: 'whatsapp-aboudi', storageBucket: 'whatsapp-aboudi.firebasestorage.app'));
  try { await FirebaseAuth.instance.signInAnonymously(); } catch (_) {}
  await loadLang(); await loadCurrent(); await loadFontSize();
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
const String ownerName = 'عبودي';
const List<String> reservedNames = ['عبودي', 'عبد الفتاح', 'الزوطي', 'aboudi'];
String curUid = ''; String curName = ''; String curPhoto = ''; String curLang = 'ar';
double curFontSize = 15.0;
Future<void> loadFontSize() async { final p = await SharedPreferences.getInstance(); curFontSize = p.getDouble('fontSize') ?? 15.0; }
Future<void> loadLang() async { final p=await SharedPreferences.getInstance(); curLang=p.getString('lang') ?? 'ar'; }
Future<void> toggleLang() async { final p=await SharedPreferences.getInstance(); curLang=curLang=='ar' ? 'en' : 'ar'; await p.setString('lang', curLang); }

// ===== 1 - الترجمات =====
Map<String, Map<String, String>> trMap = {
  'ar': {'app':'واتساب عبودي 👑', 'engineer':'المهندس عبد الفتاح الزوطي', 'chats':'الدردشات', 'groups':'المجموعات', 'community':'المجتمع', 'status':'الحالات', 'search':'بحث عن مستخدم 🔍', 'noUsers':'لا يوجد مستخدمين بعد 👋', 'sendFirst':'ارسل أول رسالة 👋', 'write':'اكتب رسالتك...', 'profile':'بروفايلي 👤', 'privacy':'الخصوصية 👻', 'security':'الأمان 🔒', 'settings':'الإعدادات ⚙️', 'newGroup':'مجموعة جديدة 👥', 'newPost':'منشور جديد ✍️', 'newStatus':'حالة جديدة 📸', 'save':'حفظ', 'cancel':'إلغاء', 'login':'دخول 🚀', 'enterName':'اكتب اسمك .. عبودي', 'online':'متصل الآن 🟢', 'typing':'يكتب الآن... ✍️', 'blocked':'محظور 🚫', 'ghost':'وضع الشبح 👻', 'ghostSub':'اسمك وصورتك ما تظهر عند أي أحد', 'hideOnline':'إخفاء متصل الآن', 'hideOnlineSub':'ما أحد يشوفك متصل', 'hideLast':'إخفاء آخر ظهور', 'hideLastSub':'ما أحد يشوف آخر ظهور لك', 'hideBlue':'إخفاء الصح الزرقاء ✓✓', 'hideBlueSub':'ما أحد يعرف إنك قريت رسالته', 'ghostNote':'👻 وضع الشبح = كل الخصوصية شغالة مع بعض', 'locked':'التطبيق مقفل 🔒', 'pinHint':'الرقم السري', 'open':'فتح', 'wrongPin':'الرقم السري غلط ❌', 'bioHint':'نبذة عنك...', 'saveBio':'حفظ النبذة', 'changePhoto':'تغيير الصورة 🖼️', 'photoUpdated':'تم تحديث صورتك ✅', 'bioSaved':'تم حفظ النبذة ✅', 'wallet':'محفظتي', 'points':'نقطة', 'switchAcc':'حسابي', 'myAcc':'حسابي 👤', 'currentAcc':'الحساب الحالي ✅', 'addAcc':'إضافة حساب', 'newAcc':'حساب جديد', 'newAccHint':'اسم الحساب الجديد', 'add':'إضافة', 'groupNameHint':'اسم المجموعة', 'create':'إنشاء', 'noGroups':'لا توجد مجموعات، أنشئ أول مجموعة 👥', 'createdBy':'أنشأها', 'emptyCommunity':'المجتمع فاضي 👋', 'noStatus':'لا توجد حالات بعد 📸 - الحالات تختفي بعد 24 ساعة', 'statusHint':'اكتب حالتك', 'publish':'نشر', 'reply':'رد', 'copy':'نسخ', 'star':'تثبيت بالنجمة ⭐', 'unstar':'إلغاء النجمة', 'share':'مشاركة', 'edit':'تعديل الرسالة ✏️', 'deleteAll':'حذف عند الجميع', 'editTitle':'تعديل الرسالة ✏️', 'saveEdit':'حفظ التعديل', 'copied':'تم النسخ ✅', 'replyTo':'الرد على:', 'image':'📸 صورة', 'imageErr':'تعذر تحميل الصورة', 'photo':'صورة 🖼️', 'videoCall':'مكالمة فيديو 📹', 'voiceCall':'مكالمة صوتية 📞', 'callLink':'رابط المكالمة: meet.google.com/new', 'copyLink':'نسخ الرابط', 'pinTitle':'حط رقم سري يقفل التطبيق، واتركه فاضي للإلغاء', 'pinExample':'مثال: 1234', 'pinOn':'تم تفعيل القفل 🔒', 'pinOff':'تم إلغاء القفل', 'err':'خطأ: ', 'lastSeen':'آخر ظهور', 'myProfile':'بروفايلي', 'blockedMsg':'تم حظر', 'unblockedMsg':'تم فك حظر', 'oneAccountOnly':'حساب واحد فقط لكل جوال 🚫', 'oneAccountSub':'لا يمكنك انشاء حساب ثاني', 'alreadyHaveAcc':'عندك حساب بالفعل 🚫', 'fontSize':'حجم الخط 🔠', 'fontSub':'كبر أو صغر خط الرسائل', 'doc':'مستند 📄', 'voice':'رسالة صوتية 🎙️', 'aiGirls':'بنات الذكاء الاصطناعي 🤖💖', 'aiSub':'تحدث معهن محادثة حقيقية', 'reserved':'هذا الاسم محجوز لمالك التطبيق 🚫', 'ownerProtect':'حماية المالك 🔒', 'ownerSub':'اسمك وصورتك محمية من السرقة والانتحال', 'lowNet':'وضع النت الضعيف 📶', 'lowNetSub':'صور بجودة خفيفة وتحميل أسرع'},
  'en': {'app':'Aboudi WhatsApp 👑', 'engineer':'Engineer Abdul Fattah Al-Zouti', 'chats':'Chats', 'groups':'Groups', 'community':'Community', 'status':'Status', 'search':'Search user 🔍', 'noUsers':'No users yet 👋', 'sendFirst':'Send first message 👋', 'write':'Type a message...', 'profile':'My Profile 👤', 'privacy':'Privacy 👻', 'security':'Security 🔒', 'settings':'Settings ⚙️', 'newGroup':'New Group 👥', 'newPost':'New Post ✍️', 'newStatus':'New Status 📸', 'save':'Save', 'cancel':'Cancel', 'login':'Login 🚀', 'enterName':'Type your name', 'online':'Online 🟢', 'typing':'Typing... ✍️', 'blocked':'Blocked 🚫', 'ghost':'Ghost Mode 👻', 'ghostSub':'Hidden from everyone', 'hideOnline':'Hide Online', 'hideOnlineSub':'Nobody sees you online', 'hideLast':'Hide Last Seen', 'hideLastSub':'Nobody sees last seen', 'hideBlue':'Hide Blue Ticks ✓✓', 'hideBlueSub':'Nobody knows you read', 'ghostNote':'👻 Ghost = all privacy ON', 'locked':'App is Locked 🔒', 'pinHint':'PIN Code', 'open':'Open', 'wrongPin':'Wrong PIN ❌', 'bioHint':'Bio...', 'saveBio':'Save Bio', 'changePhoto':'Change Photo 🖼️', 'photoUpdated':'Photo updated ✅', 'bioSaved':'Bio saved ✅', 'wallet':'My Wallet', 'points':'points', 'switchAcc':'My Account', 'myAcc':'My Account 👤', 'currentAcc':'Current ✅', 'addAcc':'Add Account', 'newAcc':'New Account', 'newAccHint':'New name', 'add':'Add', 'groupNameHint':'Group name', 'create':'Create', 'noGroups':'No groups yet 👥', 'createdBy':'Created by', 'emptyCommunity':'Community empty 👋', 'noStatus':'No status yet 📸', 'statusHint':'Write status', 'publish':'Publish', 'reply':'Reply', 'copy':'Copy', 'star':'Star ⭐', 'unstar':'Unstar', 'share':'Share', 'edit':'Edit ✏️', 'deleteAll':'Delete for Everyone', 'editTitle':'Edit Message ✏️', 'saveEdit':'Save Edit', 'copied':'Copied ✅', 'replyTo':'Reply to:', 'image':'📸 Photo', 'imageErr':'Failed to load', 'photo':'Photo 🖼️', 'videoCall':'Video Call 📹', 'voiceCall':'Voice Call 📞', 'callLink':'Call link: meet.google.com/new', 'copyLink':'Copy Link', 'pinTitle':'Set PIN to lock app', 'pinExample':'Example: 1234', 'pinOn':'Lock enabled 🔒', 'pinOff':'Lock removed', 'err':'Error: ', 'lastSeen':'Last seen', 'myProfile':'My Profile', 'blockedMsg':'Blocked', 'unblockedMsg':'Unblocked', 'oneAccountOnly':'One account per phone 🚫', 'oneAccountSub':'Cannot create second account', 'alreadyHaveAcc':'You already have an account 🚫', 'fontSize':'Font Size 🔠', 'fontSub':'Change message font size', 'doc':'Document 📄', 'voice':'Voice Message 🎙️', 'aiGirls':'AI Girls 🤖💖', 'aiSub':'Real chat with AI girls', 'reserved':'Name reserved for owner 🚫', 'ownerProtect':'Owner Protection 🔒', 'ownerSub':'Owner name protected from theft', 'lowNet':'Low Internet Mode 📶', 'lowNetSub':'Light images, faster load'},
};
String tr(String k)=>trMap[curLang]?[k] ?? trMap['ar']?[k] ?? k;
String fmtTime(dynamic t){ try{ if(t is Timestamp){ final d=t.toDate(); return '${d.day}/${d.month}/${d.year}  ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}'; } }catch(_){} return curLang=='ar' ? 'جاري الإرسال...' : 'Sending...'; }

// ===== 2 - البنات الذكاء الاصطناعي =====
class AiGirl { final String name; final String photo; final String style; const AiGirl(this.name, this.photo, this.style); }
const List<AiGirl> aiGirls = [
  AiGirl('سارة 💖', 'https://i.pravatar.cc/150?img=47', 'رومانسية وحنونة'),
  AiGirl('نورة 🌸', 'https://i.pravatar.cc/150?img=32', 'مرحة وتضحك كثير'),
  AiGirl('ريم 👑', 'https://i.pravatar.cc/150?img=44', 'رقيقة وذكية'),
  AiGirl('ليان ✨', 'https://i.pravatar.cc/150?img=45', 'هادئة وتحب الشعر'),
  AiGirl('مريم 🌙', 'https://i.pravatar.cc/150?img=31', 'متدينة ومحترمة'),
  AiGirl('جود 🦋', 'https://i.pravatar.cc/150?img=48', 'جريئة ومغامرة'),
];
String botReply(String girl, String msg){
  final m = msg.toLowerCase();
  if(m.contains('سلام') || m.contains('هلا') || m.contains('hi') || m.contains('مرحبا')) return 'هلااا فيك 😍 نورتني والله، كيف يومك؟';
  if(m.contains('احب') || m.contains('حب')) return 'وانا بعد احب اتكلم معك 💖 انت لطيف مرررة';
  if(m.contains('من انت') || m.contains('اسمك')) return 'انا $girl، صديقتك هنا في واتساب عبودي، اسألني أي شي 😊';
  if(m.contains('حزين') || m.contains('طفشان') || m.contains('زعلان')) return 'لا تزعل 🥺 انا هنا معك، احكي لي وش مضايقك؟ بنحلها مع بعض';
  if(m.contains('ضحك') || m.contains('نكتة')) return 'هههههه 😂😂 انت تضحكني دايم، انت احلى واحد هنا';
  if(m.contains('باي') || m.contains('وداع')) return 'لا تروح بسرعة 🥺 بتوحشني، ارجع لي بسرعة';
  if(m.contains('كيفك')) return 'انا تمام دامك موجود 😍 وانت كيفك؟';
  if(m.contains('؟') || m.contains('?')) return 'سؤال حلو 🤔 انا اشوف انك انسان ذكي، وش رايك انت؟';
  final List<String> fall = ['والله كلامك يجنن 😍 كمل', 'صدق؟ احكي لي اكثر ✨', 'انا اسمعك، كمل كلامك 💖', 'انت مميز والله 👑', 'ههههه عجبتني 😂 وش بعد؟'];
  return fall[(DateTime.now().millisecondsSinceEpoch % fall.length)];
}

// ===== 3 - ادوات عامة =====
Widget avatar(String name, dynamic photo, {double r=22}){ final url=(photo??'').toString().trim(); final fb=CircleAvatar(radius:r, backgroundColor:green, child:Text(name.isNotEmpty?name[0].toUpperCase():'?', style:const TextStyle(color:Colors.white, fontWeight:FontWeight.bold))); if(url.isEmpty||!url.startsWith('http')) return fb; return ClipOval(child: CachedNetworkImage(imageUrl: url, width:r*2, height:r*2, fit:BoxFit.cover, placeholder: (c,u)=>fb, errorWidget: (c,u,e)=>fb, memCacheWidth: 200, memCacheHeight: 200)); }
Future<String> uploadFile(String path, String folder, String name) async { try{ final uri=Uri.parse('https://catbox.moe/user/api.php'); final req=http.MultipartRequest('POST', uri)..fields['reqtype']='fileupload'..files.add(await http.MultipartFile.fromPath('fileToUpload', path)); final res=await req.send().timeout(const Duration(seconds: 20)); final url=(await res.stream.bytesToString()).trim(); if(url.startsWith('https://')) return url; }catch(_){} try{ final uri2=Uri.parse('https://0x0.st'); final req2=http.MultipartRequest('POST', uri2)..files.add(await http.MultipartFile.fromPath('file', path)); final res2=await req2.send().timeout(const Duration(seconds: 20)); return (await res2.stream.bytesToString()).trim(); }catch(_){ return ''; } }
Future<List<Map<String,
