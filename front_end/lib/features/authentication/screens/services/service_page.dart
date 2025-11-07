import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'widgets/service_card.dart';
import '../../../../common/widgets/buttons/add_button.dart';
import '../make_services/make_service_page.dart';

class ServicePage extends StatelessWidget {
  const ServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    final activeServices = _mockServices.where((s) => s['status'] != 'Concluído').toList();
    final completedServices = _mockServices.where((s) => s['status'] == 'Concluído').toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: ConsColors.background,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: AppBar(
            backgroundColor: ConsColors.background,
            elevation: 0,
            automaticallyImplyLeading: false,
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Ativos'),
                Tab(text: 'Concluídos'),
              ],
            ),
          ),
        ),
        body: TabBarView(
          children: [
            ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: activeServices.length,
              itemBuilder: (context, index) {
                return ServiceCard(service: activeServices[index]);
              },
            ),
            ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: completedServices.length,
              itemBuilder: (context, index) {
                return ServiceCard(service: completedServices[index]);
              },
            ),
          ],
        ),
        floatingActionButton: AddButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MakeServicePage(),
              ),
            );
          },
        ),
      ),
    );
  }
}

final List<Map<String, dynamic>> _mockServices = [
  {
    'id': 1,
    'title': 'Reparo elétrico em casa',
    'description': 'Preciso trocar disjuntor da cozinha',
    'category': 'Elétrica',
    'status': 'Aberto',
    'createdAt': DateTime.now().subtract(const Duration(hours: 2)),
  },
  {
    'id': 2,
    'title': 'Limpeza pós mudança',
    'description': 'Limpeza completa do apartamento',
    'category': 'Limpeza',
    'status': 'Em andamento',
    'createdAt': DateTime.now().subtract(const Duration(days: 1)),
  },
  {
    'id': 3,
    'title': 'Pintura da sala',
    'description': 'Pintar parede da sala de estar',
    'category': 'Pintura',
    'status': 'Concluído',
    'createdAt': DateTime.now().subtract(const Duration(days: 3)),
  },
];
