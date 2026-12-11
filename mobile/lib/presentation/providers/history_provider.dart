import 'package:flutter/foundation.dart';

import '../../domain/entities/prediction_result.dart';
import '../../domain/repositories/waste_repository.dart';

/// State management untuk daftar riwayat klasifikasi dan pencarian.
class HistoryProvider extends ChangeNotifier {
  final WasteRepository _repository;

  HistoryProvider(this._repository);

  List<HistoryItem> _items = [];
  bool _isLoading = false;
  String _query = '';

  List<HistoryItem> get items => _items;
  bool get isLoading => _isLoading;
  String get query => _query;

  bool get isEmpty => _items.isEmpty;

  List<HistoryItem> get filteredItems {
    if (_query.isEmpty) return _items;
    final q = _query.toLowerCase();
    return _items
        .where((item) =>
            item.className.toLowerCase().contains(q) ||
            item.filename.toLowerCase().contains(q))
        .toList();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _items = await _repository.getHistory(limit: 50);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> clear() async {
    _isLoading = true;
    notifyListeners();
    final ok = await _repository.clearHistory();
    if (ok) {
      _items = [];
    }
    _isLoading = false;
    notifyListeners();
    return ok;
  }
}
