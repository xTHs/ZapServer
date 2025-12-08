import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/design_system/design_system.dart';
import 'widgets/service_card.dart';
import '../make_services/make_service_page.dart';
import '../../../../features/services/controllers/service_controller.dart';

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
        appBar: ZapAppBar(
          showBackButton: false,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Ativos'),
              Tab(text: 'Concluídos'),
            ],
          ),
        ),
        body: GetX<ServiceController>(
          builder: (controller) {
            final activeServices = controller.services
                .where((s) => s.status != 'completed' && s.status != 'cancelled')
                .toList();
            final completedServices = controller.services
                .where((s) => s.status == 'completed' || s.status == 'cancelled')
                .toList();

            return TabBarView(
              children: [
                activeServices.isEmpty
                    ? const ZapEmptyState(
                        icon: Icons.work_outline,
                        title: 'Nenhum serviço ativo',
                        subtitle: 'Seus serviços ativos aparecerão aqui',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(ZapSpacing.m),
                        itemCount: activeServices.length,
                        itemBuilder: (context, index) {
                          return ServiceCard(service: activeServices[index]);
                        },
                      ),
                completedServices.isEmpty
                    ? const ZapEmptyState(
                        icon: Icons.check_circle_outline,
                        title: 'Nenhum serviço concluído',
                        subtitle: 'Seus serviços finalizados aparecerão aqui',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(ZapSpacing.m),
                        itemCount: completedServices.length,
                        itemBuilder: (context, index) {
                          return ServiceCard(service: completedServices[index]);
                        },
                      ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Get.to(() => const MakeServicePage()),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
