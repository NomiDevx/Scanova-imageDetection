// lib/providers/history_provider.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_dectection_app/models/detection_history.dart';

class HistoryProvider with ChangeNotifier {
  final List<HistoryItem> _history = [];
  bool _isLoading = false;

  List<HistoryItem> get history => _history;
  int get totalImages => _history.length;
  bool get isLoading => _isLoading;

  HistoryProvider() {
    // Load history when provider is created
    loadHistory();
  }

  // -------------------------
  // Load history from SharedPreferences
  // -------------------------
Future<void> loadHistory() async {
  if (_isLoading) return;
  
  _isLoading = true;
  notifyListeners();

  try {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString('detection_history');
    
    print('=== LOADING HISTORY ===');
    print('JSON string: ${jsonString ?? "null"}');
    
    if (jsonString != null && jsonString.isNotEmpty) {
      print('JSON is not empty, parsing...');
      final List<dynamic> jsonList = json.decode(jsonString);
      print('Parsed list length: ${jsonList.length}');
      
      if (jsonList.isNotEmpty) {
        print('First item in JSON: ${jsonList.first}');
      }
      
      _history.clear();
      for (var e in jsonList) {
        try {
          print('Parsing item: $e');
          final item = HistoryItem.fromJson(e);
          _history.add(item);
          print('Added item with ID: ${item.id}, messages: ${item.messages.length}');
        } catch (e) {
          print('Error parsing history item: $e');
        }
      }
      
      print('Total loaded items: ${_history.length}');
    } else {
      print('No history found or empty JSON');
      _history.clear();
    }
  } catch (e) {
    print('Error loading history: $e');
    print('Stack trace: ${e.toString()}');
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}
  // -------------------------
  // Add new history item
  // -------------------------
  // Future<void> addHistory(HistoryItem item) async {
  //   // Generate unique ID if not provided
  //   if (item.id.isEmpty) {
  //     item.id = DateTime.now().millisecondsSinceEpoch.toString();
  //   }

  //   _history.insert(0, item); // Add to beginning for recent first
    
  //   // Debug log
  //   print('Adding history item: ${item.id}, total items: ${_history.length}');
    
  //   notifyListeners();
  //   await _saveToPrefs();
  // }



Future<void> addHistory(HistoryItem item) async {
  // Convert any File objects in messages to string paths
  for (var msg in item.messages) {
    if (msg['image'] != null && msg['image'] is File) {
      msg['image'] = (msg['image'] as File).path;
    }
  }

  // Generate unique ID if not provided
  if (item.id.isEmpty) {
    item.id = DateTime.now().millisecondsSinceEpoch.toString();
  }

  _history.insert(0, item); // Add to beginning
  notifyListeners();
  await _saveToPrefs();
}

  // -------------------------
  // Delete history item
  // -------------------------
  Future<void> deleteHistory(int index) async {
    if (index >= 0 && index < _history.length) {
      final removedItem = _history.removeAt(index);
      print('Deleted history item: ${removedItem.id}');
      notifyListeners();
      await _saveToPrefs();
    }
  }

  // -------------------------
  // Save current history to SharedPreferences
  // -------------------------
Future<void> _saveToPrefs() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    
    // Debug: Check what's in _history
    print('_history length: ${_history.length}');
    print('_history items:');
    for (var item in _history) {
      print('  - ID: ${item.id}');
      print('    Date: ${item.date}');
      print('    Messages count: ${item.messages.length}');
    }
    
    final String jsonString = json.encode(
      _history.map((e) => e.toJson()).toList(),
    );
    
    // Debug: Print the actual JSON
    print('JSON to save: $jsonString');
    print('JSON length: ${jsonString.length}');
    
    final success = await prefs.setString('detection_history', jsonString);
    print('Save successful: $success');
  } catch (e) {
    print('Error saving to prefs: $e');
    print('Error stack: ${e.toString()}');
  }
}

  // -------------------------
  // Public method to save preferences
  // -------------------------
  Future<void> saveToPreferences() async {
    await _saveToPrefs();
  }

  // Optional: Clear all history
  Future<void> clearHistory() async {
    _history.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('detection_history');
    print('Cleared all history');
  }

  // Get history item by ID
  HistoryItem? getHistoryById(String id) {
    try {
      return _history.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }
}