import 'package:flutter/material.dart';

class AppThemeConfig {
  final String id, name, emoji, description;
  final Color primaryColor, secondaryColor, accentColor;
  final int cost;
  final bool isUnlocked;
  const AppThemeConfig({required this.id,required this.name,required this.emoji,
    required this.description,required this.primaryColor,required this.secondaryColor,
    required this.accentColor,this.cost=0,this.isUnlocked=false});
  ThemeData buildLightTheme(TextTheme base) {
    final cs=ColorScheme.fromSeed(seedColor:primaryColor,secondary:secondaryColor,
      tertiary:accentColor,brightness:Brightness.light);
    return _build(cs,base);
  }
  ThemeData buildDarkTheme(TextTheme base) {
    final cs=ColorScheme.fromSeed(seedColor:primaryColor,secondary:secondaryColor,
      tertiary:accentColor,brightness:Brightness.dark);
    return _build(cs,base);
  }
  ThemeData _build(ColorScheme cs,TextTheme base)=>ThemeData(
    useMaterial3:true,colorScheme:cs,textTheme:base,
    scaffoldBackgroundColor:cs.surface,
    appBarTheme:AppBarTheme(backgroundColor:cs.surface,elevation:0,scrolledUnderElevation:0,
      titleTextStyle:TextStyle(fontSize:22,fontWeight:FontWeight.w700,color:cs.onSurface)),
    cardTheme:CardThemeData(color:cs.surface,elevation:0,
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20),
        side:BorderSide(color:cs.outlineVariant.withOpacity(0.4))),margin:EdgeInsets.zero),
    elevatedButtonTheme:ElevatedButtonThemeData(style:ElevatedButton.styleFrom(
      backgroundColor:primaryColor,foregroundColor:Colors.white,elevation:0,
      padding:const EdgeInsets.symmetric(horizontal:24,vertical:16),
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)))),
  );
}

class AppThemes {
  AppThemes._();
  static const List<AppThemeConfig> all = [
    AppThemeConfig(id:'forest',name:'Forest',emoji:'🌿',description:'Classic deep-green.',primaryColor:Color(0xFF2E7D52),secondaryColor:Color(0xFF00BFA5),accentColor:Color(0xFFFFB300),cost:0,isUnlocked:true),
    AppThemeConfig(id:'ocean',name:'Ocean',emoji:'🌊',description:'Cool blues.',primaryColor:Color(0xFF0277BD),secondaryColor:Color(0xFF00ACC1),accentColor:Color(0xFF26C6DA),cost:500),
    AppThemeConfig(id:'sunset',name:'Sunset',emoji:'🌅',description:'Warm oranges.',primaryColor:Color(0xFFE64A19),secondaryColor:Color(0xFFFB8C00),accentColor:Color(0xFFFFCA28),cost:500),
    AppThemeConfig(id:'lavender',name:'Lavender',emoji:'💜',description:'Soft purples.',primaryColor:Color(0xFF6A1B9A),secondaryColor:Color(0xFFAB47BC),accentColor:Color(0xFFCE93D8),cost:750),
    AppThemeConfig(id:'midnight',name:'Midnight',emoji:'🌙',description:'Deep indigo.',primaryColor:Color(0xFF1A237E),secondaryColor:Color(0xFF283593),accentColor:Color(0xFF5C6BC0),cost:750),
    AppThemeConfig(id:'cherry',name:'Cherry',emoji:'🍒',description:'Bold red-pink.',primaryColor:Color(0xFFC62828),secondaryColor:Color(0xFFE91E63),accentColor:Color(0xFFF48FB1),cost:1000),
    AppThemeConfig(id:'mint',name:'Mint',emoji:'🍃',description:'Fresh mint.',primaryColor:Color(0xFF00695C),secondaryColor:Color(0xFF26A69A),accentColor:Color(0xFF80CBC4),cost:1000),
    AppThemeConfig(id:'gold',name:'Prestige',emoji:'✨',description:'Legendary gold.',primaryColor:Color(0xFF795548),secondaryColor:Color(0xFFFF8F00),accentColor:Color(0xFFFFD54F),cost:2000),
  ];
  static AppThemeConfig byId(String id)=>all.firstWhere((t)=>t.id==id,orElse:()=>all.first);
}
