import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../models/transfer_task.dart';
import '../network/tcp_service.dart';
import '../file/file_service.dart';
import '../history/history_service.dart';

class TransferService extends ChangeNotifier {
  final TcpTransferService _tcpService;
  final FileService _fileService;
  final HistoryService? _historyService;
  final List<TransferTask> _tasks = [];

  TransferService({
    required TcpTransferService tcpService,
    required FileService fileService,
    HistoryService? historyService,
  })  : _tcpService = tcpService,
        _fileService = fileService,
        _historyService = historyService;

  List<TransferTask> get tasks => List.unmodifiable(_tasks);
  List<TransferTask> get activeTasks =>
      _tasks.where((t) => t.status == TransferStatus.transferring).toList();
  List<TransferTask> get pendingTasks =>
      _tasks.where((t) => t.status == TransferStatus.waiting).toList();

  void initServer() {
    _tcpService.onFileReceived = _onFileReceived;
    _tcpService.onReceiveError = _onReceiveError;
  }

  int _runningIndex = 0;

  void _onFileReceived(String fileName, Uint8List data) {
    final taskId = (_runningIndex++).toString();
    _tasks.add(TransferTask(
      id: taskId,
      fileName: fileName,
      filePath: '',
      fileSize: data.length,
      status: TransferStatus.transferring,
      startedAt: DateTime.now(),
    ));
    final idx = _tasks.length - 1;
    notifyListeners();

    _fileService.saveReceivedFile(fileName: fileName, data: data).then((file) {
      if (idx < _tasks.length) {
        _tasks[idx] = _tasks[idx].copyWith(
          filePath: file.path,
          status: TransferStatus.completed,
          progress: 1.0,
          transferredBytes: data.length,
          completedAt: DateTime.now(),
        );
        _historyService?.addRecord(_tasks[idx]);
        notifyListeners();
      }
    }).catchError((e) {
      if (idx < _tasks.length) {
        _tasks[idx] = _tasks[idx].copyWith(
          status: TransferStatus.failed,
          error: e.toString(),
          completedAt: DateTime.now(),
        );
        notifyListeners();
      }
    });
  }

  void _onReceiveError(String fileName, String error) {
    _tasks.add(TransferTask(
      id: (_runningIndex++).toString(),
      fileName: fileName,
      filePath: '',
      fileSize: 0,
      status: TransferStatus.failed,
      error: error,
      completedAt: DateTime.now(),
    ));
    notifyListeners();
  }

  Future<void> sendFiles({
    required List<File> files,
    required String host,
    required int port,
    required String savePath,
  }) async {
    for (final file in files) {
      final info = _fileService.getFileInfo(file);
      _tasks.add(TransferTask(
        id: (_runningIndex++).toString(),
        fileName: info['name'] as String,
        filePath: info['path'] as String,
        fileSize: info['size'] as int,
        destinationDeviceId: host,
        status: TransferStatus.waiting,
      ));
    }
    notifyListeners();
    await _processQueue(host, port, savePath);
  }

  Future<void> _processQueue(String host, int port, String savePath) async {
    for (final task in _tasks.where((t) => t.status == TransferStatus.waiting)) {
      final idx = _tasks.indexOf(task);
      _tasks[idx] = task.copyWith(status: TransferStatus.transferring);
      notifyListeners();

      try {
        var lastUpdate = DateTime(2000);
        var lastBytes = 0;

        await _tcpService.sendFile(
          host: host,
          port: port,
          filePath: task.filePath,
          fileName: task.fileName,
          fileSize: task.fileSize,
          savePath: savePath,
          onProgress: (sent, total) {
            final now = DateTime.now();
            final elapsed = now.difference(lastUpdate).inMilliseconds / 1000.0;
            if (elapsed < 0.5 && sent < total) return;
            final bytesDelta = sent - lastBytes;
            final speed = elapsed > 0 ? bytesDelta / elapsed : 0.0;
            _tasks[idx] = _tasks[idx].copyWith(
              progress: sent / total,
              transferredBytes: sent,
              speedBytesPerSec: speed,
              startedAt: _tasks[idx].startedAt ?? DateTime.now(),
            );
            lastUpdate = now;
            lastBytes = sent;
            notifyListeners();
          },
        ).timeout(const Duration(seconds: 10));
        _tasks[idx] = _tasks[idx].copyWith(
          status: TransferStatus.completed,
          progress: 1.0,
          transferredBytes: task.fileSize,
          completedAt: DateTime.now(),
        );
        _historyService?.addRecord(_tasks[idx]);
      } catch (e) {
        _tasks[idx] = _tasks[idx].copyWith(
          status: TransferStatus.failed,
          error: e.toString(),
          completedAt: DateTime.now(),
        );
        _historyService?.addRecord(_tasks[idx]);
      }
      notifyListeners();
    }
  }

  void removeTask(String taskId) {
    _tasks.removeWhere((t) => t.id == taskId);
    notifyListeners();
  }

  void clearCompleted() {
    _tasks.removeWhere((t) => t.status == TransferStatus.completed);
    notifyListeners();
  }

  @override
  void dispose() {
    _tcpService.onFileReceived = null;
    _tcpService.onReceiveError = null;
    super.dispose();
  }
}
