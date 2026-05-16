import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../../models/transfer_task.dart';

class HistoryService extends ChangeNotifier {
  final List<TransferTask> _history = [];
  File? _historyFile;

  List<TransferTask> get history => List.unmodifiable(_history);

  HistoryService() {
    _init();
  }

  Future<void> _init() async {
    final dir = await getApplicationDocumentsDirectory();
    final syncDir = Directory('${dir.path}${Platform.pathSeparator}FileSync');
    if (!await syncDir.exists()) {
      await syncDir.create(recursive: true);
    }
    _historyFile = File('${syncDir.path}${Platform.pathSeparator}transfer_history.json');
    await _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      if (_historyFile == null || !await _historyFile!.exists()) return;
      final content = await _historyFile!.readAsString();
      final list = jsonDecode(content) as List<dynamic>;
      _history.clear();
      for (final item in list) {
        _history.add(TransferTask.fromJson(item as Map<String, dynamic>));
      }
      _history.sort((a, b) {
        final aTime = a.completedAt ?? a.startedAt ?? DateTime(2000);
        final bTime = b.completedAt ?? b.startedAt ?? DateTime(2000);
        return bTime.compareTo(aTime);
      });
      notifyListeners();
    } catch (_) {
      _history.clear();
    }
  }

  Future<void> _saveHistory() async {
    if (_historyFile == null) return;
    final list = _history.map((t) => t.toJson()).toList();
    await _historyFile!.writeAsString(jsonEncode(list));
  }

  Future<void> addRecord(TransferTask task) async {
    _history.insert(0, task);
    notifyListeners();
    await _saveHistory();
  }

  Future<void> clearAll() async {
    _history.clear();
    notifyListeners();
    if (_historyFile != null && await _historyFile!.exists()) {
      await _historyFile!.delete();
    }
  }
}
