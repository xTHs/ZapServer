import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:front_end/features/home/controllers/home_controller.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:get/get.dart';
import '../../../../features/services/controllers/service_controller.dart';
import '../../../../features/services/controllers/oferta_controller.dart';
import '../../controllers/auth_controller.dart';
import '../open_orders/widgets/order_card.dart';
import 'widgets/provider_order_card.dart';

class ProviderOrdersPage extends StatefulWidget {
  const ProviderOrdersPage({super.key});

  @override
  State<ProviderOrdersPage> createState() => _ProviderOrdersPageState();
}

class _ProviderOrdersPageState extends State<ProviderOrdersPage> {
  late final ServiceController _serviceController;
  late final AuthController _authController;
  late final HomeController _homeController;
  late final OfertaController _ofertaController;

  @override
  void initState() {
    super.initState();
    // Recupera os controllers apenas uma vez
    _serviceController = Get.find<ServiceController>();
    _authController = Get.find<AuthController>();
    _homeController = Get.find<HomeController>();
    _ofertaController = Get.find<OfertaController>();
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = _authController.user.value?.id;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: ConsColors.background,
        appBar: AppBar(
          backgroundColor: ConsColors.primary,
          title: const Text(
            'Meus Trabalhos',
            style: TextStyle(
              color: ConsColors.blackText,
              fontWeight: FontWeight.w600,
            ),
          ),
          automaticallyImplyLeading: false,
          bottom: const TabBar(
            labelColor: ConsColors.blackText,
            tabs: [
              Tab(text: 'Disponíveis'),
              Tab(text: 'Meus Trabalhos'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildAvailableOrders(
              _serviceController,
              _homeController,
              currentUserId,
            ),
            _buildMyJobs(
              _serviceController,
              _homeController,
              _ofertaController,
              currentUserId,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailableOrders(
    ServiceController serviceController,
    HomeController homeController,
    int? currentUserId,
  ) {
    return Obx(() {
      if (serviceController.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      final availableOrders = serviceController.services.where((service) {
        return service.status == 'open' && service.clienteId != currentUserId;
      }).toList();

      if (availableOrders.isEmpty) {
        return const Center(
          child: Text('Nenhum pedido disponível no momento'),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: availableOrders.length,
        itemBuilder: (context, index) {
          final service = availableOrders[index];
          final category = homeController.categories.firstWhereOrNull(
            (cat) => cat.id == service.categoriaId,
          );
          final categoryName =
              category?.nome ?? 'Categoria ${service.categoriaId}';

          return OrderCard(
            order: {
              'id': service.id,
              'title': service.titulo,
              'description': service.descricao ?? '',
              'category': categoryName,
              'categoryName': categoryName,
              'address': service.enderecoTexto ?? '',
              'clientName': service.cliente?.nome ?? 'Cliente',
              'createdAt': service.postedAt,
              'service': service,
              'clienteId': service.clienteId,
              'status': service.status,
            },
          );
        },
      );
    });
  }

  Widget _buildMyJobs(
    ServiceController serviceController,
    HomeController homeController,
    OfertaController ofertaController,
    int? currentUserId,
  ) {
    return Obx(() {
      if (serviceController.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      // Buscar serviços onde o prestador tem ofertas aceitas/finais
      final myJobs = serviceController.services.where((service) {
        // Carregar ofertas para este serviço se necessário
        if (service.status == 'in_progress' ||
            service.status == 'awaiting_final_payment') {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ofertaController.getOfertasByService(service.id);
          });
        }

        // Verificar se o prestador tem ofertas neste serviço
        final hasMyOffer = ofertaController.ofertas.any((oferta) =>
            oferta.servicoId == service.id &&
            oferta.prestadorId == currentUserId &&
            (oferta.status == 'accepted' ||
                oferta.status == 'final_price_sent' ||
                oferta.status == 'completed'));

        // Ou se já é o prestador oficial do serviço
        final isMyJob = service.prestadorId == currentUserId &&
            (service.status == 'in_progress' ||
                service.status == 'awaiting_final_payment' ||
                service.status == 'completed');

        return hasMyOffer || isMyJob;
      }).toList();

      if (myJobs.isEmpty) {
        return const Center(
          child: Text('Você ainda não tem trabalhos aceitos'),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: myJobs.length,
        itemBuilder: (context, index) {
        final service = myJobs[index];
        final category = homeController.categories.firstWhereOrNull(
          (cat) => cat.id == service.categoriaId,
        );
        final categoryName =
            category?.nome ?? 'Categoria ${service.categoriaId}';

        return ProviderOrderCard(
          service: service,
          currentUserId: currentUserId,
        );
      },
      );
    });
  }
}
