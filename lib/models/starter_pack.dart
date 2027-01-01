import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/saved_pack.dart';

// Some of BTTV's global emotes, which its team picks, so they stay available
const _emotes = [
  {'id': '55028cd2135896936880fdd7', 'code': 'D:', 'imageType': 'png'},
  {'id': '567b00c61ddbe1786688a633', 'code': 'LuL', 'imageType': 'png'},
  {'id': '555981336ba1901877765555', 'code': 'haHAA', 'imageType': 'png'},
  {'id': '566ca38765dbbdab32ec0560', 'code': 'SourPls', 'imageType': 'gif'},
  {'id': '566ca1a365dbbdab32ec055b', 'code': 'AngelThump', 'imageType': 'png'},
  {'id': '5ffdf28dc96152314ad63960', 'code': 'DogChamp', 'imageType': 'png'},
  {'id': '566c9f6365dbbdab32ec0532', 'code': 'ConcernDoge', 'imageType': 'png'},
  {'id': '566ca04265dbbdab32ec054a', 'code': 'KKona', 'imageType': 'png'},
  {'id': '560577560874de34757d2dc0', 'code': 'KappaCool', 'imageType': 'png'},
  {'id': '54fab7d2633595ca4c713abf', 'code': 'bttvNice', 'imageType': 'png'},
  {'id': '54fa8f1401e468494b85b537', 'code': ':tf:', 'imageType': 'png'},
  {'id': '58d2e73058d8950a875ad027', 'code': 'Wowee', 'imageType': 'png'},
];

/// What someone new gets, so the keyboard has emotes the first time it opens.
SavedPack starterPack() =>
    SavedPack.first([for (final emote in _emotes) Emote.fromJson(emote)]);
