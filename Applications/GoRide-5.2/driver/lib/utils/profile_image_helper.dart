import 'package:driver/constant/constant.dart';

/// Helper to normalize profile image URLs
/// Returns a valid placeholder URL if the input is null, empty, or "null" string
class ProfileImageHelper {
  static String normalize(String? imageUrl) {
    if (imageUrl == null) {
      return Constant.userPlaceHolder;
    }
    
    final trimmed = imageUrl.trim();
    if (trimmed.isEmpty || trimmed == 'null' || trimmed == 'Null' || trimmed == 'NULL') {
      return Constant.userPlaceHolder;
    }
    
    return trimmed;
  }
}


