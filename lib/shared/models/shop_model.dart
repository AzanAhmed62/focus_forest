import 'dart:convert';

enum ShopItemType { theme, avatar }

class ShopPurchase {
  final String itemId;
  final ShopItemType type;
  final DateTime purchasedAt;
  final int pricePaid;
  const ShopPurchase({required this.itemId,required this.type,required this.purchasedAt,required this.pricePaid});
  Map<String,dynamic> toJson()=>{'itemId':itemId,'type':type.name,'purchasedAt':purchasedAt.toIso8601String(),'pricePaid':pricePaid};
  factory ShopPurchase.fromJson(Map<String,dynamic> j)=>ShopPurchase(
    itemId:j['itemId'] as String,type:ShopItemType.values.firstWhere((e)=>e.name==j['type'],orElse:()=>ShopItemType.theme),
    purchasedAt:DateTime.parse(j['purchasedAt'] as String),pricePaid:j['pricePaid'] as int? ??0);
}

class ShopState {
  final List<ShopPurchase> purchases;
  final String activeThemeId, activeAvatarId;
  const ShopState({this.purchases=const[],this.activeThemeId='forest',this.activeAvatarId='seedling'});
  bool hasPurchased(String id)=>purchases.any((p)=>p.itemId==id);
  ShopState copyWith({List<ShopPurchase>? purchases,String? activeThemeId,String? activeAvatarId})=>ShopState(
    purchases:purchases??this.purchases,activeThemeId:activeThemeId??this.activeThemeId,activeAvatarId:activeAvatarId??this.activeAvatarId);
  Map<String,dynamic> toJson()=>{'purchases':purchases.map((p)=>p.toJson()).toList(),'activeThemeId':activeThemeId,'activeAvatarId':activeAvatarId};
  factory ShopState.fromJson(Map<String,dynamic> j)=>ShopState(
    purchases:(j['purchases'] as List? ??[]).map((e)=>ShopPurchase.fromJson(e as Map<String,dynamic>)).toList(),
    activeThemeId:j['activeThemeId'] as String? ?? 'forest',activeAvatarId:j['activeAvatarId'] as String? ?? 'seedling');
  String toJsonString()=>jsonEncode(toJson());
  factory ShopState.fromJsonString(String s)=>ShopState.fromJson(jsonDecode(s) as Map<String,dynamic>);
}
