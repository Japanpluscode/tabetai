import 'dart:io';
import 'package:image_picker/image_picker.dart';

/// Photos for the restaurant's own content (gallery allowed here). The scan and report flows never use this.
class PhotoPicker {
  Future<File?> pick({bool camera = false}) async {
    final x = await ImagePicker().pickImage(source: camera ? ImageSource.camera : ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
    return x == null ? null : File(x.path);
  }
}
