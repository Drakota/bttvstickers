import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote_provider.dart';
import 'package:bttvstickers/models/json_serializable.dart';

/// Ids are only unique within a provider.
typedef EmoteKey = (EmoteProvider provider, String id);

class Emote implements JsonSerializable {
  final EmoteProvider provider;
  final String id;
  final String? paginationId;
  final String code;
  final String imageType;
  final String imageUrl;

  Emote({
    this.provider = EmoteProvider.bttv,
    required this.id,
    required this.code,
    this.paginationId,
    required this.imageType,
    required this.imageUrl,
  });

  EmoteKey get key => (provider, id);

  /// Reads an emote from BTTV's API or from a saved pack.
  factory Emote.fromJson(Map<String, dynamic> json) {
    // BTTV's API doesn't name it, and neither do packs saved up to 2.2.0
    final savedProvider =
        json['provider'] as String? ?? EmoteProvider.bttv.savedName;
    final provider = EmoteProvider.fromSavedName(savedProvider)!;
    return Emote(
      provider: provider,
      id: json['id'] as String,
      paginationId: json['paginationId'] as String?,
      code: json['code'] as String,
      imageType: json['imageType'] as String,
      // BTTV's API doesn't give the link
      imageUrl: provider == EmoteProvider.bttv
          ? "$kEmoteCdnUrl/${json['id']}/3x.${json['imageType']}"
          : json['imageUrl'] as String,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'provider': provider.savedName,
      'id': id,
      'code': code,
      'imageType': imageType,
      'imageUrl': imageUrl,
    };
  }
}
