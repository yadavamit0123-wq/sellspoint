import 'package:eClassify/utils/json_helper.dart';

class PublishSpot {
  const PublishSpot({required this.key, required this.name});

  final String key;
  final String name;

  factory PublishSpot.fromJson(Json json) {
    return PublishSpot(
      key: (json['key'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? '',
    );
  }
}
