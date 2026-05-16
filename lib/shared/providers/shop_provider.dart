
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/shop_model.dart';
import '../services/storage_service.dart';
import 'user_provider.dart';
import '../../core/theme/app_themes.dart';

enum PurchaseResult { success, equipped, insufficientFunds, error }

class ShopNotifier extends StateNotifier<ShopState> {
  final StorageService _storage;
  final UserNotifier _userNotifier;
  ShopNotifier(this._storage,this._userNotifier):super(const ShopState()){_load();}

  void _load(){
    final s=_storage.prefs.getString('shop_state_v1');
    if(s!=null){try{state=ShopState.fromJsonString(s);}catch(_){}}
  }
  Future<void> _persist()=>_storage.prefs.setString('shop_state_v1',state.toJsonString());

  Future<PurchaseResult> purchaseTheme(AppThemeConfig theme) async {
    if(theme.cost==0||state.hasPurchased(theme.id)){
      state=state.copyWith(activeThemeId:theme.id); await _persist(); return PurchaseResult.equipped;
    }
    final user=_userNotifier.state.user; if(user==null)return PurchaseResult.error;
    if(user.totalPoints<theme.cost)return PurchaseResult.insufficientFunds;
    await _userNotifier.spendPoints(theme.cost);
    state=state.copyWith(purchases:[...state.purchases,ShopPurchase(itemId:theme.id,
        type:ShopItemType.theme,purchasedAt:DateTime.now(),pricePaid:theme.cost)],
        activeThemeId:theme.id);
    await _persist(); return PurchaseResult.success;
  }

  Future<PurchaseResult> purchaseAvatar(Map<String,dynamic> av) async {
    final id=av['id'] as String; final cost=av['cost'] as int;
    if(cost==0||state.hasPurchased(id)){
      state=state.copyWith(activeAvatarId:id); await _persist(); return PurchaseResult.equipped;
    }
    final user=_userNotifier.state.user; if(user==null)return PurchaseResult.error;
    if(user.totalPoints<cost)return PurchaseResult.insufficientFunds;
    await _userNotifier.spendPoints(cost);
    state=state.copyWith(purchases:[...state.purchases,ShopPurchase(itemId:id,
        type:ShopItemType.avatar,purchasedAt:DateTime.now(),pricePaid:cost)],
        activeAvatarId:id);
    await _persist(); return PurchaseResult.success;
  }

  bool isThemeOwned(String id)=>id=='forest'||state.hasPurchased(id);
  bool isAvatarOwned(String id)=>id=='seedling'||state.hasPurchased(id);
}

final shopProvider=StateNotifierProvider<ShopNotifier,ShopState>((ref)=>
    ShopNotifier(ref.read(storageServiceProvider),ref.read(userProvider.notifier)));

final activeThemeProvider=Provider<AppThemeConfig>((ref)=>
    AppThemes.byId(ref.watch(shopProvider).activeThemeId));
