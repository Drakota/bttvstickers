import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/json_serializable.dart';

class Emote implements JsonSerializable {
  final String id;
  final String? paginationId;
  final String code;
  final String imageType;
  final String imageUrl;

  Emote({
    required this.id,
    required this.code,
    this.paginationId,
    required this.imageType,
    required this.imageUrl,
  });

  bool get isAnimated => imageType == 'gif';

  factory Emote.fromJson(Map<String, dynamic> json) {
    return Emote(
      id: json['id'] as String,
      paginationId: json['paginationId'] as String?,
      code: json['code'] as String,
      imageType: json['imageType'] as String,
      imageUrl: "$kEmoteCdnUrl/${json['id']}/3x.${json['imageType']}",
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'imageType': imageType,
      'imageUrl': imageUrl,
    };
  }
}
