enum TransferStatus { waiting, transferring, completed, failed, paused }

class TransferTask {
  final String id;
  final String fileName;
  final String filePath;
  final int fileSize;
  final String? destinationDeviceId;
  final TransferStatus status;
  final double progress;
  final int transferredBytes;
  final double speedBytesPerSec;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? error;

  const TransferTask({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.fileSize,
    this.destinationDeviceId,
    this.status = TransferStatus.waiting,
    this.progress = 0.0,
    this.transferredBytes = 0,
    this.speedBytesPerSec = 0,
    this.startedAt,
    this.completedAt,
    this.error,
  });

  bool get isIncoming => destinationDeviceId == null;

  String get fileSizeFormatted {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    if (fileSize < 1024 * 1024 * 1024) {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(fileSize / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  String get speedFormatted {
    if (speedBytesPerSec < 1024) return '${speedBytesPerSec.toStringAsFixed(0)} B/s';
    if (speedBytesPerSec < 1024 * 1024) {
      return '${(speedBytesPerSec / 1024).toStringAsFixed(1)} KB/s';
    }
    return '${(speedBytesPerSec / (1024 * 1024)).toStringAsFixed(1)} MB/s';
  }

  TransferTask copyWith({
    String? id,
    String? fileName,
    String? filePath,
    int? fileSize,
    String? destinationDeviceId,
    TransferStatus? status,
    double? progress,
    int? transferredBytes,
    double? speedBytesPerSec,
    DateTime? startedAt,
    DateTime? completedAt,
    String? error,
  }) {
    return TransferTask(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      fileSize: fileSize ?? this.fileSize,
      destinationDeviceId: destinationDeviceId ?? this.destinationDeviceId,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      transferredBytes: transferredBytes ?? this.transferredBytes,
      speedBytesPerSec: speedBytesPerSec ?? this.speedBytesPerSec,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      error: error ?? this.error,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fileName': fileName,
        'filePath': filePath,
        'fileSize': fileSize,
        'destinationDeviceId': destinationDeviceId,
        'status': status.index,
        'progress': progress,
        'transferredBytes': transferredBytes,
        'speedBytesPerSec': speedBytesPerSec,
        'startedAt': startedAt?.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'error': error,
      };

  factory TransferTask.fromJson(Map<String, dynamic> json) {
    return TransferTask(
      id: json['id'] as String,
      fileName: json['fileName'] as String,
      filePath: json['filePath'] as String,
      fileSize: json['fileSize'] as int,
      destinationDeviceId: json['destinationDeviceId'] as String?,
      status: TransferStatus.values[json['status'] as int],
      progress: (json['progress'] as num).toDouble(),
      transferredBytes: json['transferredBytes'] as int,
      speedBytesPerSec: (json['speedBytesPerSec'] as num).toDouble(),
      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      error: json['error'] as String?,
    );
  }
}
