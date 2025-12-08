import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/categories.dart';
import 'package:front_end/features/authentication/controllers/auth_controller.dart';
import 'widgets/order_card.dart';

class OpenOrdersPage extends StatefulWidget {
  const OpenOrdersPage({super.key, this.selectedCategory});

  final String? selectedCategory;

  @override
  State<OpenOrdersPage> createState() => _OpenOrdersPageState();
}

class _OpenOrdersPageState extends State<OpenOrdersPage> {
  String? _selectedCategory;
  late List<Map<String, dynamic>> _orders;
  final _authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.selectedCategory;
    _orders = List.from(_mockOrders);
  }

  String get _userType => _authController.user.value?.tipo ?? 'cliente';

  List<Map<String, dynamic>> get _filteredOrders {
    var filtered = _orders.where((order) => 
      order['status'] != 'completed' && order['status'] != 'cancelled'
    ).toList();
    
    if (_selectedCategory != null && _selectedCategory != 'Todas') {
      filtered = filtered.where((order) => order['category'] == _selectedCategory).toList();
    }
    return filtered;
  }

  void _handleStartService(int orderId) {
    final index = _orders.indexWhere((o) => o['id'] == orderId);
    if (index != -1) {
      setState(() {
        _orders[index]['status'] = 'in_progress';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Serviço iniciado!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _handleCompleteService(int orderId, String userType) {
    final index = _orders.indexWhere((o) => o['id'] == orderId);
    if (index != -1) {
      setState(() {
        if (userType == 'cliente') {
          _orders[index]['cliente_concluiu'] = true;
          _orders[index]['cliente_concluiu_em'] = DateTime.now();
        } else {
          _orders[index]['prestador_concluiu'] = true;
          _orders[index]['prestador_concluiu_em'] = DateTime.now();
        }
        
        if (_orders[index]['cliente_concluiu'] == true && 
            _orders[index]['prestador_concluiu'] == true) {
          _orders[index]['status'] = 'completed';
        }
      });
    }
  }

  void _handleCancelService(int orderId, String userType, String? reason) {
    final index = _orders.indexWhere((o) => o['id'] == orderId);
    if (index != -1) {
      setState(() {
        _orders[index]['status'] = 'cancelled';
        _orders[index]['cancelado_por'] = userType;
        _orders[index]['cancelado_em'] = DateTime.now();
        _orders[index]['motivo_cancelamento'] = reason;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _userType == 'cliente' ? 'Meus Pedidos' : 'Pedidos Recebidos',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Filtrar por categoria',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('Todas as categorias')),
                ...AppCategories.dropdownItems,
              ],
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value;
                });
              },
            ),
          ),
          Expanded(
            child: _filteredOrders.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Nenhum pedido aberto',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredOrders.length,
                    itemBuilder: (context, index) {
                      return OrderCard(
                        order: _filteredOrders[index],
                        userType: _userType,
                        onStartService: () => _handleStartService(_filteredOrders[index]['id']),
                        onCompleteService: () => _handleCompleteService(
                          _filteredOrders[index]['id'],
                          _userType,
                        ),
                        onCancelService: (reason) => _handleCancelService(
                          _filteredOrders[index]['id'],
                          _userType,
                          reason,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

final List<Map<String, dynamic>> _mockOrders = [
  {
    'id': 1,
    'title': 'Reparo elétrico urgente',
    'description': 'Preciso de um eletricista para trocar disjuntor',
    'category': 'Elétrica',
    'address': 'Rua das Flores, 123',
    'clientName': 'João Silva',
    'providerName': 'Carlos Eletricista',
    'status': 'assigned',
    'cliente_concluiu': false,
    'prestador_concluiu': false,
    'createdAt': DateTime.now().subtract(const Duration(hours: 2)),
  },
  {
    'id': 2,
    'title': 'Limpeza pós obra',
    'description': 'Limpeza completa de apartamento após reforma',
    'category': 'Limpeza',
    'address': 'Av. Principal, 456',
    'clientName': 'Maria Santos',
    'providerName': 'Ana Limpeza',
    'status': 'in_progress',
    'cliente_concluiu': false,
    'prestador_concluiu': true,
    'createdAt': DateTime.now().subtract(const Duration(hours: 5)),
  },
  {
    'id': 3,
    'title': 'Conserto de torneira',
    'description': 'Torneira da cozinha está vazando',
    'category': 'Encanamento',
    'address': 'Av. Brasil, 321',
    'clientName': 'Ana Lima',
    'providerName': 'Pedro Encanador',
    'status': 'in_progress',
    'cliente_concluiu': false,
    'prestador_concluiu': false,
    'createdAt': DateTime.now().subtract(const Duration(hours: 8)),
  },
];
