import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'game/ui_assets.dart';
import 'screens/map_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 预加载全部 UI 素材（卡牌背景、战场/地图背景、节点图标）
  await UiAssets.preload();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    _logError('FLUTTER_ERROR: ${details.exception}\n${details.stack}');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    _logError('PLATFORM_ERROR: $error\n$stack');
    return true;
  };

  runApp(const AiGameApp());
}

void _logError(String msg) {
  try {
    if (kDebugMode) {
      debugPrint(msg);
      return;
    }
    final f = File('error_log.txt');
    f.writeAsStringSync(
      '[${DateTime.now()}] $msg\n${'=' * 60}\n',
      mode: FileMode.append,
      flush: true,
    );
  } catch (e) {
    debugPrint('日志写入失败: $e\n$msg');
  }
}

class AiGameApp extends StatelessWidget {
  const AiGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '塔之试炼',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B6B93),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF1A1A2E),
      ),
      home: const MapScreen(),
    );
  }
}
