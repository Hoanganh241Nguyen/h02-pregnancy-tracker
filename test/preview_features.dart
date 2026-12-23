import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/main.dart';
import 'package:mama_journey/screens/care.dart';
import 'package:mama_journey/screens/insights.dart';
void main(){
 testWidgets('render actual expanded screens at phone dimensions',(tester)async{
 await tester.binding.setSurfaceSize(const Size(390,844));
 await tester.runAsync(()async{
 for(final family in ['Roboto','Ahem']){
 final loader=FontLoader(family);loader.addFont(File('../../toolchain/flutter/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf').readAsBytes().then(ByteData.sublistView));await loader.load();}
 await Directory('../../feature_previews').create(recursive:true);
 });
 SharedPreferences.setMockInitialValues({});
 final s=MamaState(await SharedPreferences.getInstance());await s.setProfile('Linh',DateTime.now().add(const Duration(days:140)));
 for(int i=0;i<5;i++){final day=DateTime.now().subtract(Duration(days:i));await s.putDaily(DailyRecord(day:dayKey(day),mood:3,waterMl:750+i*150,sleepHours:7+i*.2,activityMinutes:15+i*5,symptoms:{'fatigue':1},note:'Nhật ký mẫu'));}
 await s.upsertLog(LogEntry(id:'sample',type:'appointment',title:'Khám thai định kỳ',note:'Mang hồ sơ khám',date:DateTime.now().add(const Duration(days:3)),location:'Phòng khám sản'));
 await s.putVital(VitalRecord(id:'sample-vital',time:DateTime.now(),systolic:118,diastolic:76,pulse:75));
 await s.toggleTask('t1');await s.toggleTask('t2');await s.toggleTask('t3');
 final pages=<String,Widget>{
 '01-home':Shell(state:s),
 '02-week':WeekScreen(state:s),
 '03-check-in':DailyHealthScreen(state:s),
 '04-report':HealthHistoryScreen(state:s),
 '05-appointment':AppointmentsScreen(state:s),
 '06-vitals':VitalsScreen(state:s),
 '07-checklist':PreparationScreen(state:s),
 '08-insights':Scaffold(body:SafeArea(child:InsightsScreen(state:s))),
 '09-birthplan':BirthPlanScreen(state:s),
 };
 for(final item in pages.entries){
 final key=GlobalKey();
 await tester.pumpWidget(RepaintBoundary(key:key,child:MaterialApp(theme:mamaTheme(),debugShowCheckedModeBanner:false,home:item.value)));
 await tester.pumpAndSettle();await tester.runAsync(()async{await Future<void>.delayed(const Duration(milliseconds:180));});await tester.pump();
 expect(tester.takeException(),isNull,reason:item.key);
 await tester.runAsync(()async{final r=key.currentContext!.findRenderObject()! as RenderRepaintBoundary;final img=await r.toImage(pixelRatio:1.5);final data=await img.toByteData(format:ui.ImageByteFormat.png);await File('../../feature_previews/'+item.key+'.png').writeAsBytes(data!.buffer.asUint8List());img.dispose();});
 }
 await tester.pumpWidget(const SizedBox.shrink());await tester.binding.setSurfaceSize(null);
 },timeout:const Timeout(Duration(minutes:2)));
}
