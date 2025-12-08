import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/features/chat/screens/chat_page.dart';

class OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final String userType;
  final VoidCallback? onStartService;
  final VoidCallback? onCompleteService;
  final Function(String?)? onCancelService;

  const OrderCard({
    super.key,
    required this.order,
    required this.userType,
    this.onStartService,
    this.onCompleteService,
    this.onCancelService,
  });

  bool get _isCliente => userType == 'cliente';
  bool get _isPrestador => userType == 'prestador';

  String get _status => order['status'] ?? 'open';
  bool get _clienteConcluiu => order['cliente_concluiu'] ?? false;
  bool get _prestadorConcluiu => order['prestador_concluiu'] ?? false;

  bool get _canStartService => _isPrestador && _status == 'assigned';
  
  bool get _canCompleteAsProvider => 
      _isPrestador && _status == 'in_progress' && !_prestadorConcluiu;
  
  bool get _canConfirmAsClient => 
      _isCliente && _status == 'in_progress' && _prestadorConcluiu && !_clienteConcluiu;

  String get _statusMessage {
    if (_status == 'completed') return 'Concluído';
    if (_status == 'cancelled') return 'Cancelado';
    
    if (_status == 'assigned') {
      return _isPrestador ? 'Aguardando início' : 'Aceito pelo prestador';
    }
    
    if (_status == 'in_progress') {
      if (_prestadorConcluiu && _clienteConcluiu) return 'Concluído';
      if (_prestadorConcluiu && !_clienteConcluiu) {
        return _isCliente ? 'Aguardando sua confirmação' : 'Aguardando confirmação do cliente';
      }
      if (!_prestadorConcluiu) {
        return _isPrestador ? 'Em execução' : 'Em andamento';
      }
    }
    
    return 'Aberto';
  }

  Color get _statusColor {
    if (_status == 'completed') return Colors.green;
    if (_status == 'cancelled') return Colors.red;
    if (_canConfirmAsClient) return Colors.orange;
    if (_status == 'in_progress') return Colors.blue;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSecondary = isDark ? Colors.grey[400] : Colors.grey[600];

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 12),
            Text(
              order['description'] ?? '',
              style: TextStyle(fontSize: 14, color: textSecondary),
            ),
            const SizedBox(height: 12),
            _buildLocation(textSecondary),
            const SizedBox(height: 8),
            _buildContactInfo(context),
            const SizedBox(height: 12),
            _buildStatusBadge(),
            const SizedBox(height: 16),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            order['title'] ?? '',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).primaryColor,
              width: 1,
            ),
          ),
          child: Text(
            order['category'] ?? '',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocation(Color? textSecondary) {
    return Row(
      children: [
        Icon(Icons.location_on, size: 16, color: textSecondary),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            order['address'] ?? '',
            style: TextStyle(fontSize: 12, color: textSecondary),
          ),
        ),
      ],
    );
  }

  Widget _buildContactInfo(BuildContext context) {
    final name = _isCliente 
        ? order['providerName'] 
        : order['clientName'];
    final label = _isCliente ? 'Prestador: ' : 'Cliente: ';

    return Row(
      children: [
        Icon(Icons.person_outline, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          '$label$name',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _statusColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _statusColor, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getStatusIcon(), size: 14, color: _statusColor),
          const SizedBox(width: 6),
          Text(
            _statusMessage,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _statusColor,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon() {
    if (_status == 'completed') return Icons.check_circle;
    if (_status == 'cancelled') return Icons.cancel;
    if (_canConfirmAsClient) return Icons.warning_amber_rounded;
    if (_status == 'in_progress') return Icons.hourglass_empty;
    return Icons.info_outline;
  }

  Widget _buildActions(BuildContext context) {
    if (_isCliente) {
      return _buildClientActions(context);
    } else {
      return _buildProviderActions(context);
    }
  }

  Widget _buildClientActions(BuildContext context) {
    return Column(
      children: [
        if (_canConfirmAsClient) ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showConfirmDialog(context),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Confirmar que o serviço foi realizado'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _openChat(context),
                icon: const Icon(Icons.chat_bubble_outline, size: 18),
                label: const Text('Chat'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showCancelDialog(context),
                icon: const Icon(Icons.close, size: 18),
                label: const Text('Cancelar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProviderActions(BuildContext context) {
    return Column(
      children: [
        if (_canStartService) ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onStartService,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Iniciar serviço'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (_canCompleteAsProvider) ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showProviderCompleteDialog(context),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Concluir serviço'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _openChat(context),
                icon: const Icon(Icons.chat_bubble_outline, size: 18),
                label: const Text('Chat'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showCancelDialog(context),
                icon: const Icon(Icons.close, size: 18),
                label: const Text('Cancelar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar conclusão'),
        content: const Text(
          'Você confirma que o serviço foi realizado corretamente?\n\n'
          'Após a confirmação, o pedido será movido para "Finalizados".',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Voltar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onCompleteService?.call();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Serviço confirmado como concluído!'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _showProviderCompleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Concluir serviço'),
        content: const Text(
          'Você confirma que concluiu o serviço?\n\n'
          'O cliente será notificado e precisará confirmar também.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Voltar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onCompleteService?.call();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Serviço marcado como concluído. Aguardando confirmação do cliente.'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 3),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Concluir'),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar pedido'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tem certeza que deseja cancelar este pedido?',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Motivo do cancelamento (opcional)',
                border: OutlineInputBorder(),
                hintText: 'Ex: Não consegui comparecer',
              ),
              maxLines: 3,
              maxLength: 200,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Manter pedido'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onCancelService?.call(reasonController.text.trim().isEmpty 
                  ? null 
                  : reasonController.text.trim());
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pedido cancelado'),
                  backgroundColor: Colors.red,
                  duration: Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Cancelar pedido'),
          ),
        ],
      ),
    );
  }

  void _openChat(BuildContext context) {
    Get.to(
      () => ChatPage(
        serviceId: order['id'],
        serviceTitle: order['title'],
        serviceStatus: order['status'],
      ),
    );
  }
}
