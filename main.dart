import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
void main(){runApp(const App());}
bool isEn=false;
bool ghost=false;
String tr(String ar,String en)=>isEn?en:ar;
const dark=Color(0xFF075E54);
const green=Color(0xFF25D366);
class App extends StatefulWidget{const App({super.key});@override State<App> createState()=>_App();}
class _App extends State<App>{
  @override Widget build(BuildContext c)=>MaterialApp(debugShowCheckedModeBanner:false,
  builder:(c,ch)=>Directionality(textDirection:isEn?TextDirection.ltr:TextDirection.rtl,child:ch!),
  theme:ThemeData(primaryColor:dark,useMaterial3:true),home:const Login());
}
class Login extends StatefulWidget{const Login({super.key});@override State<Login> createState()=>_Login();}
class _Login extends State<Login>{
  var n=TextEditingController(),code=TextEditingController(),pass=TextEditingController();
  void go()async{
    if(n.text.trim().split(' ').where((e)=>e.isNotEmpty).length<4||code.text.length!=3||pass.text.length!=8){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr('اكتب اسمك الرباعي + 3 رموز + كلمة سر 8','Full name + 3 codes + 8 password'))));return;}
    var p=await SharedPreferences.getInstance();await p.setString('name',n.text);
    if(!mounted)return;Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>Home(name:n.text)));
  }
  @override Widget build(BuildContext c)=>Scaffold(backgroundColor:const Color(0xFF0B141A),body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(20),child:Column(children:[
    const Text('🎓',style:TextStyle(fontSize:60)),const SizedBox(height:10),
    Text(tr('واتساب الأكاديمي','Academic WhatsApp'),style:const TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.bold)),
    Text(tr('إعداد المهندس عبد الفتاح محمد محمد الزوطي','By Eng. Abdulfattah Al-Zwaty'),style:const TextStyle(color:Colors.grey)),
    Text(tr('دردش وتعلم براحتك - خصوصيتك خط احمر','Chat & learn - Your privacy is protected'),style:const TextStyle(color:green)),
    const SizedBox(height:16),
    for(var f in [n,code,pass])...[TextField(controller:f,obscureText:f==pass,maxLength:f==code?3:f==pass?8:null,style:const TextStyle(color:Colors.white),decoration:InputDecoration(counterText:'',hintText:f==n?tr('الاسم الرباعي كامل','Full name'):f==code?tr('3 رموز','3 codes'):tr('كلمة سر 8','8 password'),hintStyle:const TextStyle(color:Colors.grey),filled:true,fillColor:const Color(0xFF2A3942),border:const OutlineInputBorder(borderRadius:BorderRadius.all(Radius.circular(12))))),const SizedBox(height:10)],
    SizedBox(width:double.infinity,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:green,padding:const EdgeInsets.all(14)),onPressed:go,child:Text(tr('دخول - مرة واحدة فقط','Login - One time'),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)))),
  ])))));
}
class Home extends StatefulWidget{final String name;const Home({super.key,required this.name});@override State<Home> createState()=>_Home();}
class _Home extends State<Home>{
  int tab=0;
  List<String> chats=['محمد احمد علي حسن','سارة محمد احمد علي','أحمد محمد سعيد علي'];
  List<String> channels=['قناة الشعر','قناة المبرمجين','قناة الدروس','قناة التلخيص'];
  List<String> followed=[];
  @override Widget build(BuildContext c)=>Scaffold(
    appBar:AppBar(backgroundColor:dark,title:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(widget.name,style:const TextStyle(color:Colors.white,fontSize:15)),Text(ghost?tr('آخر ظهور مخفي','Last seen hidden'):tr('متصل الآن - مشفر','Online - Encrypted'),style:const TextStyle(color:green,fontSize:11))])),
    actions:[IconButton(icon:Icon(ghost?Icons.visibility_off:Icons.visibility,color:Colors.white),onPressed:()=>setState(()=>ghost=!ghost)),
    IconButton(icon:const Icon(Icons.language,color:Colors.white),onPressed:()=>setState(()=>isEn=!isEn))]),
    body:tab==0?ListView.builder(itemCount:chats.length,itemBuilder:(c,i)=>ListTile(leading:CircleAvatar(backgroundColor:green,child:Text(chats[i][0],style:const TextStyle(color:Colors.white))),title:Text(chats[i]),subtitle:Text(tr('دردشة خاصة - مشفرة - خصوصية تامة','Private chat - Encrypted')),trailing:const Icon(Icons.lock,color:green),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>Chat(name:chats[i])))))
    :tab==1?ListView.builder(itemCount:channels.length,itemBuilder:(c,i){bool f=followed.contains(channels[i]);return Card(margin:const EdgeInsets.all(8),child:ListTile(leading:const CircleAvatar(backgroundColor:dark,child:Icon(Icons.campaign,color:Colors.white)),title:Text(channels[i]),subtitle:Text(tr('قناة تعليمية - تظهر للجميع بعد موافقة المالك','Educational channel - Visible after owner approval')),trailing:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:f?Colors.grey:green),onPressed:()=>setState(()=>f?followed.remove(channels[i]):followed.add(channels[i])),child:Text(f?tr('إلغاء','Unfollow'):tr('متابعة','Follow'),style:const TextStyle(color:Colors.white))),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>Chat(name:channels[i])))));})
    :ListView(children:[ListTile(leading:const CircleAvatar(backgroundColor:green,child:Icon(Icons.call,color:Colors.white)),title:Text(tr('اتصال صوتي HD','HD Voice Call')),subtitle:Text(tr('جودة عالية - الجيل الخامس','High quality - 5G')),trailing:const Icon(Icons.call,color:green),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>CallPage(name:widget.name)))))]),
    bottomNavigationBar:BottomNavigationBar(currentIndex:tab,selectedItemColor:dark,onTap:(v)=>setState(()=>tab=v),items:[
      BottomNavigationBarItem(icon:const Icon(Icons.chat),label:tr('دردشة','Chats')),
      BottomNavigationBarItem(icon:const Icon(Icons.campaign),label:tr('قنوات','Channels')),
      BottomNavigationBarItem(icon:const Icon(Icons.call),label:tr('اتصال','Calls')),
    ]),
    floatingActionButton:FloatingActionButton(backgroundColor:green,child:const Icon(Icons.add,color:Colors.white),onPressed:()async{var t=TextEditingController();var r=await showDialog<String>(context:context,builder:(_)=>AlertDialog(title:Text(tr('انشاء جديد','Create')),content:TextField(controller:t),actions:[TextButton(onPressed:()=>Navigator.pop(context,t.text),child:Text(tr('انشاء','Create')))]));if(r!=null&&r.isNotEmpty)setState(()=>tab==1?channels.add(r):chats.add(r));}),
  );
}
class Chat extends StatefulWidget{final String name;const Chat({super.key,required this.name});@override State<Chat> createState()=>_Chat();}
class _Chat extends State<Chat>{
  var ctrl=TextEditingController();List<String> msgs=[tr('دردش وتعلم براحتك - اهلا فيك','Chat & learn - Welcome')];List<bool> mine=[false];
  void send(){var t=ctrl.text.trim();if(t.isEmpty)return;setState((){msgs.add(t);mine.add(true);ctrl.clear();});}
  @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(backgroundColor:dark,title:Text(widget.name,style:const TextStyle(color:Colors.white)),actions:[IconButton(icon:const Icon(Icons.call,color:Colors.white),onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>CallPage(name:widget.name))))]),
  body:Column(children:[Container(width:double.infinity,padding:const EdgeInsets.all(8),color:const Color(0xFFE8F5E9),child:Text(tr('خصوصيتك خط احمر - محادثتك مشفرة','Your privacy is protected - Encrypted'),textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:12))),
  Expanded(child:ListView.builder(padding:const EdgeInsets.all(10),itemCount:msgs.length,itemBuilder:(c,i)=>Align(alignment:mine[i]?Alignment.centerRight:Alignment.centerLeft,child:Container(margin:const EdgeInsets.symmetric(vertical:4),padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:mine[i]?const Color(0xFFDCF8C6):Colors.white,borderRadius:BorderRadius.circular(12)),child:Text(msgs[i]))))),
  Container(color:Colors.white,padding:const EdgeInsets.all(8),child:Row(children:[Expanded(child:TextField(controller:ctrl,decoration:InputDecoration(hintText:tr('اكتب رسالتك','Type message'),border:InputBorder.none))),IconButton(icon:const Icon(Icons.send,color:dark),onPressed:send)]))]));
}
class CallPage extends StatelessWidget{final String name;const CallPage({super.key,required this.name});@override Widget build(BuildContext c)=>Scaffold(backgroundColor:const Color(0xFF0B141A),body:Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const CircleAvatar(radius:60,backgroundColor:green,child:Text('🎓',style:TextStyle(fontSize:40))),const SizedBox(height:16),Text(name,style:const TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.bold)),Text(tr('جاري الاتصال - HD - مشفر','Calling - HD - Encrypted'),style:const TextStyle(color:Colors.grey)),const SizedBox(height:30),Row(mainAxisAlignment:MainAxisAlignment.center,children:[const CircleAvatar(radius:30,backgroundColor:Colors.grey,child:Icon(Icons.mic,color:Colors.white)),const SizedBox(width:20),GestureDetector(onTap:()=>Navigator.pop(c),child:const CircleAvatar(radius:30,backgroundColor:Colors.red,child:Icon(Icons.call_end,color:Colors.white)))])])));}
