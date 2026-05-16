
import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../services/storage_service.dart';

const kProMonthlyId  = 'focus_forest_pro_monthly';
const kProYearlyId   = 'focus_forest_pro_yearly';
const kProLifetimeId = 'focus_forest_pro_lifetime';

class SubscriptionState {
  final bool isPro, isLoading;
  final String? activeProductId, errorMessage;
  final List<ProductDetails> availableProducts;
  const SubscriptionState({this.isPro=false,this.isLoading=false,
    this.activeProductId,this.errorMessage,this.availableProducts=const[]});
  SubscriptionState copyWith({bool? isPro,bool? isLoading,String? activeProductId,
    String? errorMessage,List<ProductDetails>? availableProducts})=>SubscriptionState(
    isPro:isPro??this.isPro,isLoading:isLoading??this.isLoading,
    activeProductId:activeProductId??this.activeProductId,errorMessage:errorMessage,
    availableProducts:availableProducts??this.availableProducts);
}

class SubscriptionNotifier extends StateNotifier<SubscriptionState> {
  final StorageService _storage;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  SubscriptionNotifier(this._storage):super(const SubscriptionState()){
    _loadPersisted(); _listen(); _loadProducts();
  }
  void _loadPersisted(){
    final raw=_storage.prefs.getString('pro_subscription_v1');
    if(raw!=null){try{
      final m=jsonDecode(raw) as Map<String,dynamic>;
      state=state.copyWith(isPro:m['isPro'] as bool? ??false,activeProductId:m['productId'] as String?);
    }catch(_){}}
  }
  Future<void> _persist()=>_storage.prefs.setString('pro_subscription_v1',
      jsonEncode({'isPro':state.isPro,'productId':state.activeProductId}));
  void _listen(){
    _sub=InAppPurchase.instance.purchaseStream.listen((updates) async {
      for(final p in updates){
        if(p.status==PurchaseStatus.purchased||p.status==PurchaseStatus.restored){
          await _grantPro(p.productID);
          await InAppPurchase.instance.completePurchase(p);
        } else if(p.status==PurchaseStatus.error){
          state=state.copyWith(isLoading:false,errorMessage:p.error?.message??'Purchase failed');
        } else if(p.status==PurchaseStatus.pending){
          state=state.copyWith(isLoading:true);
        }
      }
    },onError:(_){});
  }
  Future<void> _grantPro(String productId) async {
    state=state.copyWith(isPro:true,activeProductId:productId,isLoading:false,errorMessage:null);
    await _persist();
  }
  Future<void> _loadProducts() async {
    final available=await InAppPurchase.instance.isAvailable();
    if(!available)return;
    final r=await InAppPurchase.instance.queryProductDetails({kProMonthlyId,kProYearlyId,kProLifetimeId});
    if(r.productDetails.isNotEmpty)state=state.copyWith(availableProducts:r.productDetails);
  }
  Future<void> purchase(ProductDetails p) async {
    state=state.copyWith(isLoading:true,errorMessage:null);
    await InAppPurchase.instance.buyNonConsumable(purchaseParam:PurchaseParam(productDetails:p));
  }
  Future<void> restorePurchases() async {
    state=state.copyWith(isLoading:true,errorMessage:null);
    await InAppPurchase.instance.restorePurchases();
  }
  Future<void> devUnlockPro()=>_grantPro('dev_unlock');
  Future<void> devRevokePro() async {
    state=state.copyWith(isPro:false,activeProductId:null);
    await _storage.prefs.remove('pro_subscription_v1');
  }
  @override void dispose(){_sub?.cancel();super.dispose();}
}

final subscriptionProvider=StateNotifierProvider<SubscriptionNotifier,SubscriptionState>((ref)=>
    SubscriptionNotifier(ref.read(storageServiceProvider)));
