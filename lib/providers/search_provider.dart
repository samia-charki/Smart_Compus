import 'package:flutter/material.dart';

class SearchProvider extends ChangeNotifier {
  String _searchText = '';

  String get searchText => _searchText;

  void updateSearch(String value) {
    _searchText = value;
    notifyListeners();
  }

  void clearSearch() {
    _searchText = '';
    notifyListeners();
  }
}