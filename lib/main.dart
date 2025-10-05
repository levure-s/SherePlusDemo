import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // assets から画像を読み込む
  Future<Uint8List> loadAssetImage() async {
    final byteData = await rootBundle.load('assets/images/GvKblVOaQAA8fHm.jpg');
    return byteData.buffer.asUint8List();
  }

  // 共有処理
  Future<void> shareImage(BuildContext context) async {
    try {
      // 一時フォルダ取得
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/sample.png';

      // assets → ファイルに書き込み
      final bytes = await loadAssetImage();
      final file = File(filePath);
      await file.writeAsBytes(bytes);

      // 共有用パラメータ
      final params = ShareParams(
        text: 'こんにちは！生成した画像です📷',
        files: [XFile(file.path)],
      );

      final result = await SharePlus.instance.share(params);

      if (result.status == ShareResultStatus.success) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('共有しました！')));
      } else if (result.status == ShareResultStatus.dismissed) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('共有をキャンセルしました')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('エラー: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Share Plus Demo',
      home: Scaffold(
        appBar: AppBar(title: const Text('画像シェアテスト')),
        body: Center(
          child: Builder(
            // ← ここを追加
            builder: (BuildContext context) {
              // ← 新しい context を取得
              return ElevatedButton(
                onPressed: () => shareImage(context),
                child: const Text('画像をシェア'),
              );
            },
          ),
        ),
      ),
    );
  }
}
