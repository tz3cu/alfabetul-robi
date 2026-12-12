import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() => runApp(const MaterialApp(debugShowCheckedModeBanner:false, home: Avion()));

class Avion extends StatefulWidget {
  const Avion({super.key});
  @override State<Avion> createState()=>_AvionState();
}
class _AvionState extends State<Avion> with SingleTickerProviderStateMixin {
  final tts=FlutterTts();
  final letters=['A','V','I','O','N'];
  final slots=List<String?>.filled(5,null);
  final positions=[const Offset(.08,.10),const Offset(.66,.12),const Offset(.37,.36),const Offset(.10,.67),const Offset(.68,.68)];
  late final AnimationController anim;
  bool playing=false,done=false;
  @override void initState(){super.initState();anim=AnimationController(vsync:this,duration:const Duration(seconds:3))..repeat(); tts.setLanguage('ro-RO');tts.setSpeechRate(.4);}
  Future<void> speak(String s)async{try{await tts.stop();await tts.speak(s);}catch(_){}}
  void start(){setState((){playing=true;done=false;for(var i=0;i<5;i++){slots[i]=null;}});speak('Hai să construim cuvântul AVION! Trage literele la locul lor!');}
  void drop(int piece,int target){if(slots[target]!=null||done)return;if(piece!=target){speak('Mai încearcă!');return;}setState((){slots[target]=letters[piece];done=slots.every((e)=>e!=null);});speak(done?'Bravo! Ai construit cuvântul AVION!':'Bravo!');}
  @override void dispose(){tts.stop();anim.dispose();super.dispose();}
  @override Widget build(BuildContext c)=>Scaffold(body:Container(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFFBDEBFF),Color(0xFFEAF8FF),Color(0xFFFFF1D8)])),child:SafeArea(child:Column(children:[
    Padding(padding:const EdgeInsets.all(12),child:Row(children:[const Expanded(child:Text('ALFABETUL PRIETENOS',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFF17324D),fontWeight:FontWeight.w900))),IconButton(onPressed:()=>speak('Salut! Eu sunt Robo!'),icon:const Icon(Icons.volume_up))])),
    if(!playing) Expanded(child:Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
      const CircleAvatar(radius: forty,backgroundColor:Color(0xFF16B8B0),child:Icon(Icons.smart_toy,size:50,color:Colors.white)),
      const SizedBox(height:18),const Text('Salut! Eu sunt Robo! Hai să descoperim litera A!',textAlign:TextAlign.center,style:TextStyle(fontSize:22,fontWeight:FontWeight.w800,color:Color(0xFF17324D))),
      const SizedBox(height:20),const Text('A a',style:TextStyle(fontSize:78,fontWeight:FontWeight.w900,color:Color(0xFFE65B43))),
      const Icon(Icons.flight_takeoff,size:78,color:Color(0xFF245B87)),const Text('AVION',style:TextStyle(fontSize:32,fontWeight:FontWeight.w900,color:Color(0xFF17324D))),
      const SizedBox(height:20),FilledButton(onPressed:start,child:const Text('Hai să ne jucăm!'))
    ])))),
    if(playing) ...[
      const Text('Construiește cuvântul AVION',style:TextStyle(fontSize:21,fontWeight:FontWeight.w900,color:Color(0xFF17324D))),
      const SizedBox(height:12),
      Row(mainAxisAlignment:MainAxisAlignment.center,children:List.generate(5,(i)=>DragTarget<int>(onWillAcceptWithDetails:(d)=>slots[i]==null,onAcceptWithDetails:(d)=>drop(d.data,i),builder:(c,candidates,rejects)=>Container(width:52,height:60,margin:const EdgeInsets.all(4),alignment:Alignment.center,decoration:BoxDecoration(color:slots[i]!=null?const Color(0xFFBDF1D8):Colors.white,borderRadius:BorderRadius.circular(14),border:Border.all(color:const Color(0xFF16B8B0),width:2)),child:Text(slots[i]??'?',style:const TextStyle(fontSize:28,fontWeight:FontWeight.w900,color:Color(0xFF17324D))))))),
      Expanded(child:LayoutBuilder(builder:(c,b)=>AnimatedBuilder(animation:anim,builder:(c,_)=>Stack(children:[
        for(var i=0;i<5;i++) if(slots[i]==null) Positioned(left:(positions[i].dx*b.maxWidth+7*(anim.value-.5)).clamp(0.0,b.maxWidth-72),top:(positions[i].dy*b.maxHeight).clamp(0.0,b.maxHeight-72),child:Draggable<int>(data:i,feedback:Material(color:Colors.transparent,child:tile(letters[i])),childWhenDragging:Opacity(opacity:.2,child:tile(letters[i])),child:tile(letters[i])))
      ])))),
      if(done) Padding(padding:const EdgeInsets.all(12),child:Text('BRAVO! AVIONUL ZBOARĂ!',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Colors.green.shade700))),
      Padding(padding:const EdgeInsets.all(12),child:Text('Ține apăsată litera și trage-o la locul ei.',style:TextStyle(color:Color(0xFF17324D)))),
      TextButton(onPressed:start,child:const Text('Joacă din nou'))
    ]
  ]))));
  Widget tile(String s)=>Container(width:72,height:72,decoration:BoxDecoration(gradient:LinearGradient(colors:s=='A'?[const Color(0xFFFF9870),const Color(0xFFE64E48)]:[const Color(0xFFFFD66D),const Color(0xFFFFA83D)]),borderRadius:BorderRadius.circular(22),border:Border.all(color:Colors.white,width:3),boxShadow:const[BoxShadow(color:Color(0x44315B78),blurRadius:9,offset:Offset(0,5))]),child:Stack(alignment:Alignment.center,children:[const Positioned(top:8,child:Text('•  •',style:TextStyle(color:Colors.white,fontSize:18))),Padding(padding:const EdgeInsets.only(top:10),child:Text(s,style:const TextStyle(color:Colors.white,fontSize:43,fontWeight:FontWeight.w900))),const Positioned(bottom:9,child:Text('⌣',style:TextStyle(color:Color(0xFF8B342D),fontSize:18)))]));
}
const double forty=40;
