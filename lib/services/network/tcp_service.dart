import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

class TcpTransferService {
  static const int defaultPort = 9876;

  int _port;
  int get port => _port;
  ServerSocket? _server;
  final List<Socket> _clients = [];

  void Function(String fileName, Uint8List data)? onFileReceived;
  void Function(String fileName, String error)? onReceiveError;

  TcpTransferService({int port = defaultPort}) : _port = port;

  bool get isRunning => _server != null;

  Future<void> startServer() async {
    if (_server != null) return;
    int tryPort = port;
    for (; tryPort < port + 10; tryPort++) {
      try {
        _server = await ServerSocket.bind(InternetAddress.anyIPv4, tryPort);
        _port = tryPort;
        break;
      } on SocketException {
        if (tryPort >= port + 9) rethrow;
        continue;
      }
    }
    _server!.listen(_handleConnection);
  }

  void _handleConnection(Socket socket) {
    _clients.add(socket);
    socket.setOption(SocketOption.tcpNoDelay, true);
    final fileBuffer = BytesBuilder();
    bool headerParsed = false;
    bool completed = false;
    String fileName = '';
    int fileSize = 0;

    socket.listen(
      (data) {
        try {
          fileBuffer.add(data);

          if (!headerParsed) {
            final allBytes = fileBuffer.toBytes();
            final newlineIdx = allBytes.indexOf(10);
            if (newlineIdx == -1) return;

            final headerStr = utf8.decode(allBytes.sublist(0, newlineIdx));
            final header = jsonDecode(headerStr) as Map<String, dynamic>;
            fileName = header['fileName'] as String;
            fileSize = header['fileSize'] as int;
            headerParsed = true;

            fileBuffer.clear();
            if (newlineIdx + 1 < allBytes.length) {
              fileBuffer.add(allBytes.sublist(newlineIdx + 1));
            }
            final remaining = allBytes.length - newlineIdx - 1;
            if (remaining >= fileSize) {
              completed = true;
              _emitComplete(fileName, fileBuffer.toBytes());
              return;
            }
            return;
          }

          final currentSize = fileBuffer.toBytes().length;
          if (currentSize >= fileSize && !completed) {
            completed = true;
            _emitComplete(fileName, fileBuffer.toBytes());
          }
        } catch (e) {
          onReceiveError?.call(fileName, 'Receiver error: $e');
        }
      },
      onDone: () {
        _clients.remove(socket);
        if (headerParsed && !completed) {
          final buf = fileBuffer.toBytes();
          _emitComplete(fileName, buf);
        }
      },
      onError: (e) {
        _clients.remove(socket);
        onReceiveError?.call(fileName, e.toString());
      },
      cancelOnError: false,
    );
  }

  void _emitComplete(String fileName, Uint8List data) {
    onFileReceived?.call(fileName, data);
  }

  Future<void> sendFile({
    required String host,
    required int port,
    required String filePath,
    required String fileName,
    required int fileSize,
    required String savePath,
    void Function(int sent, int total)? onProgress,
  }) async {
    final socket = await Socket.connect(
      host,
      port,
      timeout: const Duration(seconds: 10),
    );
    socket.setOption(SocketOption.tcpNoDelay, true);

    final file = File(filePath);
    final bytes = await file.readAsBytes();

    final header = jsonEncode({
      'fileName': fileName,
      'fileSize': fileSize,
      'savePath': savePath,
    });
    socket.add(utf8.encode('$header\n'));
    socket.add(bytes);
    onProgress?.call(fileSize, fileSize);

    await socket.flush();
    await socket.close();
  }

  Future<void> stopServer() async {
    await _server?.close();
    _server = null;
    for (final c in _clients) {
      await c.close();
    }
    _clients.clear();
    onFileReceived = null;
    onReceiveError = null;
  }
}
