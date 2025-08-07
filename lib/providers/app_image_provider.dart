import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';

class AppImageProvider extends ChangeNotifier {
  Uint8List? currentImage;

  void changeImage(Uint8List imageBytes) {
    currentImage = imageBytes;
    notifyListeners();
  }

  Future<void> changeImageFromFile(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    currentImage = bytes;
    notifyListeners();
  }
}
