import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'generated/l10n.dart';
import 'ui/screens/home_screen.dart';
import 'ui/themes/app_theme.dart';
import 'services/network/network_service.dart';
import 'services/network/tcp_service.dart';
import 'services/file/file_service.dart';
import 'services/transfer/transfer_service.dart';
import 'services/history/history_service.dart';
import 'services/platform/firewall_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FileSyncApp());
}

class FileSyncApp extends StatelessWidget {
  const FileSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    final networkService = NetworkService();
    final tcpService = TcpTransferService();
    final fileService = FileService();
    final historyService = HistoryService();
    final transferService = TransferService(
      tcpService: tcpService,
      fileService: fileService,
      historyService: historyService,
    );

    // Start TCP server, sync port, subscribe to events BEFORE discovery
    tcpService.startServer().then((_) {
      networkService.setTcpPort(tcpService.port);
      transferService.initServer();
      FirewallService.ensureFirewallRule(tcpService.port);
      networkService.discoverDevices();
    }).catchError((e) {
      // Server start failed — can still send, just can't receive
      debugPrint('Failed to start TCP server: $e');
      networkService.discoverDevices();
    });

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: networkService),
        ChangeNotifierProvider.value(value: transferService),
        ChangeNotifierProvider.value(value: historyService),
        Provider.value(value: tcpService),
        Provider.value(value: fileService),
      ],
      child: MaterialApp(
        title: 'FileSync',
        debugShowCheckedModeBanner: false,

        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en'), Locale('zh')],
        locale: const Locale('zh', 'CN'),

        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,

        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
        },
      ),
    );
  }
}
