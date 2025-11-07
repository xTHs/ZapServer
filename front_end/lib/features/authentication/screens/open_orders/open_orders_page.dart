import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/categories.dart';
import 'widgets/order_card.dart';

class OpenOrdersPage extends StatefulWidget {
  const OpenOrdersPage({super.key, this.selectedCategory});
  
  final String? selectedCategory;

  @override
  State<OpenOrdersPage> createState() => _OpenOrdersPageState();
}

class _OpenOrdersPageState extends State<OpenOrdersPage> {
  String? _selectedCategory;
  
  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.selectedCategory;
  }

  List<Map<String, dynamic>> get _filteredOrders {
    if (_selectedCategory == null || _selectedCategory == 'Todas') {
      return _mockOrders;
    }
    return _mockOrders.where((order) => order['category'] == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConsColors.background,
      appBar: AppBar(
        backgroundColor: ConsColors.primary,
        title: const Text(
          'Pedidos Abertos',
          style: TextStyle(
            color: ConsColors.blackText,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: ConsColors.blackText),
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
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filteredOrders.length,
              itemBuilder: (context, index) {
                return OrderCard(order: _filteredOrders[index]);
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
    'createdAt': DateTime.now().subtract(const Duration(hours: 2)),
  },
  {
    'id': 2,
    'title': 'Limpeza pós obra',
    'description': 'Limpeza completa de apartamento após reforma',
    'category': 'Limpeza',
    'address': 'Av. Principal, 456',
    'clientName': 'Maria Santos',
    'createdAt': DateTime.now().subtract(const Duration(hours: 5)),
  },
  {
    'id': 3,
    'title': 'Pintura de quarto',
    'description': 'Pintar quarto de casal, cor branca',
    'category': 'Pintura',
    'address': 'Rua Central, 789',
    'clientName': 'Pedro Costa',
    'createdAt': DateTime.now().subtract(const Duration(days: 1)),
  },
  {
    'id': 4,
    'title': 'Conserto de torneira',
    'description': 'Torneira da cozinha está vazando',
    'category': 'Encanamento',
    'address': 'Av. Brasil, 321',
    'clientName': 'Ana Lima',
    'createdAt': DateTime.now().subtract(const Duration(hours: 8)),
  },
];