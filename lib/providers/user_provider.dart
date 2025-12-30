import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:image_dectection_app/models/user.dart';

class UserProvider extends ChangeNotifier {
  static const String _userKey = 'user_data';
  User? _user;
  final ImagePicker _picker = ImagePicker();

  User? get user => _user;

  UserProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    
    if (userJson != null) {
      _user = User.fromJson(json.decode(userJson));
    } else {
      // Create default user if none exists
      _user = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: 'Samuel Joe',
        imagePath: 'assets/images/profile_picture.jpeg',
      );
      await _saveUser();
    }
    notifyListeners();
  }

  Future<void> _saveUser() async {
    final prefs = await SharedPreferences.getInstance();
    if (_user != null) {
      await prefs.setString(_userKey, json.encode(_user!.toJson()));
    }
    notifyListeners();
  }

  Future<void> updateName(String newName) async {
    if (_user != null) {
      _user = User(
        id: _user!.id,
        name: newName,
        imagePath: _user!.imagePath,
      );
      await _saveUser();
    }
  }

  Future<void> updateImage(File imageFile) async {
    if (_user != null) {
      // Save image path to shared preferences
      // Note: For production, you might want to save the image to app directory
      // and store the file path
      _user = User(
        id: _user!.id,
        name: _user!.name,
        imagePath: imageFile.path,
      );
      await _saveUser();
    }
  }

  Future<void> updateImageFromCamera() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (photo != null) {
      await updateImage(File(photo.path));
    }
  }

  Future<void> updateImageFromGallery() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image != null) {
      await updateImage(File(image.path));
    }
  }

  Future<void> resetToDefault() async {
    _user = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Samuel Joe',
      imagePath: 'assets/images/profile_picture.jpeg',
    );
    await _saveUser();
  }
}