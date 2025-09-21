import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import 'package:easy_localization/easy_localization.dart';
import '../widgets/draweradmin.dart';

class Depage extends StatefulWidget {
  const Depage({super.key});
  @override
  State<Depage> createState() => _DepageState();
}

class _DepageState extends State<Depage> {
  String? _result;
  bool _loading = false;
  String? _error;

  Future<void> _testApi() async {
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      final data = await AdminService.getAdminProducts();
                  setState(() {
        _result = data.toString();
        _loading = false;
      });
    } catch (e) {
            setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AdminDrawer(),
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(tr('debug.apiTest')),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFF2C2C54)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: _loading ? null : _testApi,
                child: Text(tr('debug.apiTest')),
              ),
              const SizedBox(height: 24),
              if (_loading) const CircularProgressIndicator(),
              if (_result != null)
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(_result!, style: const TextStyle(fontSize: 14)),
                  ),
                ),
              if (_error != null)
                Text(tr('debug.apiFail') + '\n' + _error!, style: const TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ),
    );
  }
}
