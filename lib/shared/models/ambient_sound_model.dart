class AmbientSound {
  final String id, name, emoji, description, assetPath;
  final bool isPro;
  const AmbientSound({required this.id,required this.name,required this.emoji,
    required this.description,required this.assetPath,this.isPro=false});
}

class AmbientSounds {
  AmbientSounds._();
  static const List<AmbientSound> all = [
    AmbientSound(id:'none',name:'Silent',emoji:'🔇',description:'No sound.',assetPath:''),
    AmbientSound(id:'white_noise',name:'White Noise',emoji:'📻',description:'Broadband noise.',assetPath:'assets/sounds/white_noise.mp3'),
    AmbientSound(id:'rain',name:'Gentle Rain',emoji:'🌧️',description:'Soft rainfall.',assetPath:'assets/sounds/rain.mp3'),
    AmbientSound(id:'forest',name:'Forest',emoji:'🌲',description:'Birdsong.',assetPath:'assets/sounds/forest.mp3'),
    AmbientSound(id:'cafe',name:'Coffee Shop',emoji:'☕',description:'Cafe ambience.',assetPath:'assets/sounds/cafe.mp3'),
    AmbientSound(id:'ocean',name:'Ocean Waves',emoji:'🌊',description:'Rolling waves.',assetPath:'assets/sounds/ocean.mp3'),
    AmbientSound(id:'lofi',name:'Lo-Fi Beats',emoji:'🎵',description:'Chill lo-fi.',assetPath:'assets/sounds/lofi.mp3',isPro:true),
    AmbientSound(id:'thunderstorm',name:'Thunderstorm',emoji:'⛈️',description:'Deep thunder.',assetPath:'assets/sounds/thunderstorm.mp3',isPro:true),
    AmbientSound(id:'fireplace',name:'Fireplace',emoji:'🔥',description:'Crackling logs.',assetPath:'assets/sounds/fireplace.mp3',isPro:true),
  ];
  static AmbientSound byId(String id)=>all.firstWhere((s)=>s.id==id,orElse:()=>all.first);
}
