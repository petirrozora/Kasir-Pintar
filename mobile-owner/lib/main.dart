import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const petrol = Color(0xFF0B5563);
const ink = Color(0xFF1C1B17);
const canvas = Color(0xFFF6F1E7);

void main() => runApp(const OwnerApp());

class OwnerApp extends StatelessWidget {
  const OwnerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Konter Chania — Owner',
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme.fromSeed(seedColor: petrol, brightness: Brightness.light),
      fontFamily: 'sans',
    ),
    home: const OwnerGate(),
  );
}

class Api {
  // Android emulator: 10.0.2.2 maps to the host machine.
  static const base = String.fromEnvironment('API_BASE', defaultValue: 'http://10.0.2.2:8000/api/mobile');
  Future<String?> token() async => (await SharedPreferences.getInstance()).getString('owner_token');
  Future<Map<String,dynamic>> login(String username, String password) async {
    final r = await http.post(Uri.parse('$base/login'), headers: {'Accept':'application/json','Content-Type':'application/json'}, body: jsonEncode({'username':username,'password':password}));
    if (r.statusCode >= 400) throw Exception(jsonDecode(r.body)['message'] ?? 'Login gagal');
    final d = jsonDecode(r.body); final p = await SharedPreferences.getInstance(); await p.setString('owner_token', d['token']); return d;
  }
  Future<Map<String,dynamic>> dashboard() async {
    final t = await token(); final r = await http.get(Uri.parse('$base/dashboard'), headers: {'Accept':'application/json','Authorization':'Bearer $t'});
    if (r.statusCode == 401) throw const Unauthorized();
    if (r.statusCode >= 400) throw Exception('Data dashboard gagal dimuat');
    return jsonDecode(r.body);
  }
  Future<void> logout() async { final t=await token(); if(t!=null){await http.post(Uri.parse('$base/logout'),headers:{'Authorization':'Bearer $t','Accept':'application/json'});} (await SharedPreferences.getInstance()).remove('owner_token'); }
}
class Unauthorized implements Exception {}

class OwnerGate extends StatefulWidget { const OwnerGate({super.key}); @override State<OwnerGate> createState()=>_OwnerGateState(); }
class _OwnerGateState extends State<OwnerGate>{ final api=Api(); bool loading=true; @override void initState(){super.initState();api.token().then((t)=>setState(()=>loading=false));} @override Widget build(BuildContext c){if(loading)return const Scaffold(body:Center(child:CircularProgressIndicator())); return FutureBuilder<String?>(future:api.token(),builder:(c,s)=>s.data==null?LoginPage(api:api):DashboardPage(api:api));}}

class LoginPage extends StatefulWidget { final Api api; const LoginPage({super.key,required this.api}); @override State<LoginPage> createState()=>_LoginPageState(); }
class _LoginPageState extends State<LoginPage>{ final u=TextEditingController(text:'owner'),p=TextEditingController(text:'password'); bool busy=false; String? error; @override Widget build(BuildContext c)=>Scaffold(body:SafeArea(child:Padding(padding:const EdgeInsets.all(24),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Spacer(),const Text('KONTER CHANIA',style:TextStyle(fontSize:12,fontWeight:FontWeight.bold,letterSpacing:2,color:petrol)),const SizedBox(height:8),const Text('Dashboard Owner',style:TextStyle(fontSize:32,fontWeight:FontWeight.w700,color:ink)),const SizedBox(height:8),const Text('Pantau usaha tanpa harus berada di meja kasir.',style:TextStyle(color:Colors.black54)),const SizedBox(height:28),TextField(controller:u,decoration:const InputDecoration(labelText:'Username',border:OutlineInputBorder())),const SizedBox(height:12),TextField(controller:p,obscureText:true,decoration:const InputDecoration(labelText:'Password',border:OutlineInputBorder())),if(error!=null)Padding(padding:const EdgeInsets.only(top:10),child:Text(error!,style:const TextStyle(color:Colors.red))),const SizedBox(height:18),SizedBox(width:double.infinity,height:52,child:FilledButton(onPressed:busy?null:()async{setState(()=>busy=true);try{await widget.api.login(u.text,p.text);if(mounted)setState((){});}catch(e){setState(()=>error=e.toString().replaceFirst('Exception: ',''));}finally{if(mounted)setState(()=>busy=false);}},child:Text(busy?'Menghubungkan...':'Masuk'))),const Spacer(),const Text('API_BASE dapat diganti saat build untuk perangkat fisik.',style:TextStyle(fontSize:12,color:Colors.black45))]))));}

class DashboardPage extends StatefulWidget { final Api api; const DashboardPage({super.key,required this.api}); @override State<DashboardPage> createState()=>_DashboardPageState(); }
class _DashboardPageState extends State<DashboardPage>{ late Future<Map<String,dynamic>> future; @override void initState(){super.initState();future=widget.api.dashboard();} String money(dynamic n)=>'Rp ${((n as num?)??0).toInt().toString().replaceAllMapped(RegExp(r'(?=(\d{3})+(?!\d))'),(_)=>'.')}'; @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Ringkasan Owner'),actions:[IconButton(onPressed:()async{await widget.api.logout();if(mounted)setState((){});},icon:const Icon(Icons.logout))]),body:FutureBuilder<Map<String,dynamic>>(future:future,builder:(c,s){if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());if(s.hasError)return Center(child:Padding(padding:const EdgeInsets.all(24),child:Text('Tidak dapat mengambil data. ${s.error}')));final d=s.data!;final sales=d['sales'];final f=d['finance'];final low=(d['low_stock'] as List);final rest=(d['restock'] as List);return RefreshIndicator(onRefresh:()async=>setState(()=>future=widget.api.dashboard()),child:ListView(padding:const EdgeInsets.fromLTRB(16,8,16,28),children:[const Text('MONITORING USAHA',style:TextStyle(fontSize:11,fontWeight:FontWeight.bold,letterSpacing:1.6,color:petrol)),const SizedBox(height:4),const Text('Hari ini, keputusan lebih ringan.',style:TextStyle(fontSize:25,fontWeight:FontWeight.w700)),const SizedBox(height:16),Row(children:[Expanded(child:Metric(label:'Penjualan',value:money(sales['total']),note:'${sales['transactions']} transaksi')),const SizedBox(width:10),Expanded(child:Metric(label:'Arus kas',value:money(f['net']),note:'bersih bulan ini'))]),const SizedBox(height:20),Section(title:'Keuangan',child:Row(children:[Expanded(child:Finance(label:'Masuk',value:money(f['income']))),Expanded(child:Finance(label:'Keluar',value:money(f['expense'])))])),Section(title:'Stok rendah',child:low.isEmpty?const Text('Semua stok dalam batas aman.'):Column(children:low.map((x)=>ListTile(contentPadding:EdgeInsets.zero,title:Text(x['name']),subtitle:Text('${x['stock']} / minimum ${x['minimum']}'),trailing:const Text('Menipis',style:TextStyle(color:Color(0xFFB87400),fontWeight:FontWeight.w600))).toList())),Section(title:'Rekomendasi restock',child:rest.isEmpty?const Text('Belum ada rekomendasi.'):Column(children:rest.map((x)=>ListTile(contentPadding:EdgeInsets.zero,title:Text(x['product']),subtitle:Text('Stok ${x['current_stock']}'),trailing:Text('+${(x['recommended_quantity'] as num).toInt()} pcs',style:const TextStyle(color:petrol,fontWeight:FontWeight.bold))).toList()))]));}})
;}
class Metric extends StatelessWidget{final String label,value,note;const Metric({super.key,required this.label,required this.value,required this.note});@override Widget build(BuildContext c)=>Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,border:Border.all(color:const Color(0xFFE7E1D3))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(color:Colors.black54)),const SizedBox(height:7),Text(value,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w700,fontFamily:'monospace')),const SizedBox(height:4),Text(note,style:const TextStyle(fontSize:12,color:Colors.black45))]));}
class Finance extends StatelessWidget{final String label,value;const Finance({super.key,required this.label,required this.value});@override Widget build(BuildContext c)=>Container(padding:const EdgeInsets.symmetric(vertical:10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(color:Colors.black54)),const SizedBox(height:4),Text(value,style:const TextStyle(fontFamily:'monospace',fontWeight:FontWeight.w600))]));}
class Section extends StatelessWidget{final String title;final Widget child;const Section({super.key,required this.title,required this.child});@override Widget build(BuildContext c)=>Container(margin:const EdgeInsets.only(bottom:18),padding:const EdgeInsets.only(top:12),decoration:const BoxDecoration(border:Border(top:BorderSide(color:ink,width:2))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w700)),const SizedBox(height:6),child]));}
