import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class MediaService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadImage(XFile image, {String pathPrefix = 'images/'}) async {
    final file = File(image.path);
    final ref = _storage.ref().child('$pathPrefix${DateTime.now().millisecondsSinceEpoch}_${image.name}');
    final task = ref.putFile(file);
    await task.whenComplete(() {});
    return ref.getDownloadURL();
  }

  Future<String> uploadFile(PlatformFile file, {String pathPrefix = 'files/'}) async {
    final ref = _storage.ref().child('$pathPrefix${DateTime.now().millisecondsSinceEpoch}_${file.name}');
    UploadTask task;
    if (file.bytes != null) {
      task = ref.putData(file.bytes!);
    } else if (file.path != null) {
      task = ref.putFile(File(file.path!));
    } else {
      throw Exception('Invalid file');
    }
    await task.whenComplete(() {});
    return ref.getDownloadURL();
  }
}
