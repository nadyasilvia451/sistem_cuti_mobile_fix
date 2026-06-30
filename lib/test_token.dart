import 'package:flutter/material.dart';
import 'package:sistem_cuti_mobile/services/storage_service.dart';

class TestToken extends StatefulWidget {
  const TestToken({super.key});

  @override
  State<TestToken> createState() => _TestTokenState();
}

class _TestTokenState extends State<TestToken> {
  String token = '';

  @override
  void initState() {
    super.initState();
    checkToken();
  }

  Future<void> checkToken() async {
    final storage = StorageService();
    final t = await storage.getToken();

    setState(() {
      token = t ?? 'TOKEN KOSONG';
    });

    print('TOKEN = $token');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(token),
      ),
    );
  }
}