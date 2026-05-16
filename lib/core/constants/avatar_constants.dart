class AvatarDefinitions {
  AvatarDefinitions._();
  static const List<Map<String, dynamic>> all = [
    {'id':'seedling', 'emoji':'🌱','name':'Seedling',      'cost':0,    'unlocked':true},
    {'id':'sprout',   'emoji':'🌿','name':'Sprout',        'cost':300,  'unlocked':false},
    {'id':'tree',     'emoji':'🌳','name':'Oak Tree',      'cost':600,  'unlocked':false},
    {'id':'cherry',   'emoji':'🌸','name':'Cherry Blossom','cost':800,  'unlocked':false},
    {'id':'cactus',   'emoji':'🌵','name':'Desert Focus',  'cost':800,  'unlocked':false},
    {'id':'sunflower','emoji':'🌻','name':'Sunflower',     'cost':1000, 'unlocked':false},
    {'id':'mushroom', 'emoji':'🍄','name':'Mushroom',      'cost':1200, 'unlocked':false},
    {'id':'dragon',   'emoji':'🐉','name':'Focus Dragon',  'cost':2500, 'unlocked':false},
  ];
  static Map<String, dynamic> byId(String id) =>
      all.firstWhere((a) => a['id'] == id, orElse: () => all.first);
}
