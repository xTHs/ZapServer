import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'widgets/service_card.dart';
import '../../../../common/widgets/buttons/add_button.dart';
import '../make_services/make_service_page.dart';
import '../../../../features/services/controllers/service_controller.dart';
import '../../controllers/auth_controller.dart';

class ServicePage extends StatefulWidget {
  const ServicePage({super.key});

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<ServiceController>().loadServices();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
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
        body: GetX<ServiceController>(
          builder: (controller) {
            final currentUserId = Get.find<AuthController>().user.value?.id;
            
            final activeServices = controller.services
                .where((s) => 
                    s.clienteId == currentUserId &&
                    (s.status == 'open' || s.status == 'in_progress'))
                .toList();
            final completedServices = controller.services
                .where((s) => 
                    s.clienteId == currentUserId &&
                    (s.status == 'completed' || s.status == 'cancelled'))
                .toList();

            return TabBarView(
              children: [
                activeServices.isEmpty
                    ? const Center(
                        child: Text(
                          'Nenhum serviço ativo',
                          style: TextStyle(color: ConsColors.gray),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: activeServices.length,
                        itemBuilder: (context, index) {
                          final service = activeServices[index];
                          return ServiceCard(
                            service: {
                              'id': service.id,
                              'clienteId': service.clienteId,
                              'title': service.titulo,
                              'description': service.descricao ?? '',
                              'category': service.categoriaId.toString(),
                              'status': service.status,
                              'createdAt': service.createdAt,
                              'address': service.enderecoTexto ?? '',
                              'price': service.precoEstimado,
                            },
                          );
                        },
                      ),
                completedServices.isEmpty
                    ? const Center(
                        child: Text(
                          'Nenhum serviço concluído',
                          style: TextStyle(color: ConsColors.gray),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: completedServices.length,
                        itemBuilder: (context, index) {
                          final service = completedServices[index];
                          return ServiceCard(
                            service: {
                              'id': service.id,
                              'clienteId': service.clienteId,
                              'title': service.titulo,
                              'description': service.descricao ?? '',
                              'category': service.categoriaId.toString(),
                              'status': service.status,
                              'createdAt': service.createdAt,
                              'address': service.enderecoTexto ?? '',
                              'price': service.precoEstimado,
                            },
                          );
                        },
                      ),
              ],
            );
          },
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
