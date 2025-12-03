import 'package:flutter/material.dart';
import '../../../utils/helpers/api_test_helper.dart';
import '../../../utils/constants/colors.dart';

class ApiStatusWidget extends StatefulWidget {
  const ApiStatusWidget({super.key});

  @override
  State<ApiStatusWidget> createState() => _ApiStatusWidgetState();
}

class _ApiStatusWidgetState extends State<ApiStatusWidget> {
  Map<String, dynamic>? _apiStatus;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkApiStatus();
  }

  Future<void> _checkApiStatus() async {
    setState(() => _isLoading = true);
    final status = await ApiTestHelper.getApiStatus();
    print('[DEBUG] API Status: $status');
    setState(() {
      _apiStatus = status;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 12),
              Text('Verificando API...'),
            ],
          ),
        ),
      );
    }

    if (_apiStatus == null) {
      return const SizedBox.shrink();
    }

    final isConnected = _apiStatus!['connected'] as bool;
    final status = _apiStatus!['status'] as String;

    return Card(
      color: isConnected ? ConsColors.success.withOpacity(0.1) : ConsColors.red.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isConnected ? Icons.check_circle : Icons.error,
                  color: isConnected ? ConsColors.success : ConsColors.red,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    status,
                    style: TextStyle(
                      color: isConnected ? ConsColors.success : ConsColors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _checkApiStatus,
                  iconSize: 20,
                ),
              ],
            ),
            if (!isConnected) ...[
              const SizedBox(height: 8),
              const Text(
                '💡 Para resolver:\n'
                '1. Abra o terminal na pasta ZapServer/api\n'
                '2. Execute: npm run dev\n'
                '3. Aguarde a mensagem "Server running on port 8847"',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}