import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();

  // Upload auction images
  Future<List<String>> uploadAuctionImages(List<File> images) async {
    final List<String> urls = [];

    for (final image in images) {
      // Compress image
      final compressedImage = await _compressImage(image);
      
      // Upload to Firebase Storage
      final fileName = '${_uuid.v4()}.jpg';
      final ref = _storage.ref().child('auctions/$fileName');
      
      await ref.putFile(compressedImage);
      final url = await ref.getDownloadURL();
      
      urls.add(url);
    }

    return urls;
  }

  // Upload profile image
  Future<String> uploadProfileImage(File image, String userId) async {
    final compressedImage = await _compressImage(image);
    final ref = _storage.ref().child('profiles/$userId.jpg');
    
    await ref.putFile(compressedImage);
    return await ref.getDownloadURL();
  }

  // Delete file
  Future<void> deleteFile(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      // File might not exist
      print('Error deleting file: $e');
    }
  }

  // Compress image
  Future<File> _compressImage(File file) async {
    final dir = await getTemporaryDirectory();
    final targetPath = '${dir.path}/${_uuid.v4()}.jpg';

    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 85,
      minWidth: 1024,
      minHeight: 1024,
    );

    return File(result!.path);
  }
}
