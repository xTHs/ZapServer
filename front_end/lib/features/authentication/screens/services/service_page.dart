import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/theme/app_colors.dart';
import 'widgets/service_card.dart';
import '../../../../common/widgets/buttons/add_button.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: AppBar(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            elevation: 0,
            automaticallyImplyLeading: false,
            bottom: TabBar(
              indicatorColor: primary,
              labelColor: textPrimary,
              unselectedLabelColor: textSecondary,
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              tabs: const [
                Tab(text: 'Ativos'),
                Tab(text: 'Concluídos'),
              ],
            ),
          ),
        ),
        body: GetX<ServiceController>(
          builder: (controller) {
            final activeServices = controller.services
                .where((s) => s.status != 'completed' && s.status != 'cancelled' && s.status != 'concluido' && s.status != 'cancelado')
                .toList();
            final completedServices = controller.services
                .where((s) => s.status == 'completed' || s.status == 'cancelled' || s.status == 'concluido' || s.status == 'cancelado')
                .toList();

            return TabBarView(
              children: [
                activeServices.isEmpty
                    ? Center(
                        child: Text(
                          'Nenhum serviço ativo',
                          style: TextStyle(color: textSecondary),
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
                    ? Center(
                        child: Text(
                          'Nenhum serviço concluído',
                          style: TextStyle(color: textSecondary),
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
