
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../models/ambient_sound_model.dart';
import '../services/storage_service.dart';

class AmbientSoundState {
  final String activeSoundId;
  final double volume;
  final bool isPlaying;
  const AmbientSoundState({this.activeSoundId='none',this.volume=0.5,this.isPlaying=false});
  AmbientSound get activeSound=>AmbientSounds.byId(activeSoundId);
  AmbientSoundState copyWith({String? activeSoundId,double? volume,bool? isPlaying})=>
    AmbientSoundState(activeSoundId:activeSoundId??this.activeSoundId,
      volume:volume??this.volume,isPlaying:isPlaying??this.isPlaying);
}

class AmbientSoundNotifier extends StateNotifier<AmbientSoundState> {
  final StorageService _storage;
  final AudioPlayer _player=AudioPlayer();
  AmbientSoundNotifier(this._storage):super(const AmbientSoundState()){
    _load(); _player.setLoopMode(LoopMode.one);
  }
  void _load(){
    final id=_storage.prefs.getString('active_ambient_sound')??'none';
    final vol=_storage.prefs.getDouble('ambient_volume')??0.5;
    state=AmbientSoundState(activeSoundId:id,volume:vol);
    _player.setVolume(vol);
  }
  Future<void> selectSound(String id,{required bool isPro,required bool userHasPro}) async {
    if(isPro&&!userHasPro)return;
    await _player.stop();
    state=state.copyWith(activeSoundId:id,isPlaying:false);
    await _storage.prefs.setString('active_ambient_sound',id);
  }
  Future<void> startPlaying() async {
    final sound=state.activeSound;
    if(sound.id=='none'||sound.assetPath.isEmpty)return;
    try{
      await _player.setAsset(sound.assetPath);
      await _player.setVolume(state.volume);
      await _player.play();
      state=state.copyWith(isPlaying:true);
    }catch(_){state=state.copyWith(isPlaying:false);}
  }
  Future<void> stopPlaying() async {
    await _player.stop(); state=state.copyWith(isPlaying:false);
  }
  Future<void> setVolume(double v) async {
    final c=v.clamp(0.0,1.0);
    await _player.setVolume(c);
    state=state.copyWith(volume:c);
    await _storage.prefs.setDouble('ambient_volume',c);
  }
  @override void dispose(){_player.dispose();super.dispose();}
}

final ambientSoundProvider=StateNotifierProvider<AmbientSoundNotifier,AmbientSoundState>((ref)=>
    AmbientSoundNotifier(ref.read(storageServiceProvider)));
