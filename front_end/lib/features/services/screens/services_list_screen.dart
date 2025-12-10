import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import '../controllers/service_controller.dart';
import '../models/service_model.dart';
import 'service_detail_screen.dart';

class ServicesListScreen extends StatefulWidget {
  const ServicesListScreen({super.key});

  @override
  State<ServicesListScreen> createState() => _ServicesListScreenState();
}

class _ServicesListScreenState extends State<ServicesListScreen> {
  final serviceController = Get.find<ServiceController>();

  @override
  void initState() {
    super.initState();
    serviceController.searchServices();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConsColors.background,
      appBar: AppBar(
        backgroundColor: ConsColors.primary,
        title: const Text('Serviços'),
      ),
      body: Obx(() {
        if (serviceController.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (serviceController.services.isEmpty) {
          return const Center(child: Text('Nenhum serviço encontrado'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: serviceController.services.length,
          itemBuilder: (context, index) {
            final service = serviceController.services[index];
            return _buildServiceCard(service);
          },
        );
      }),
    );
  }

  Widget _buildServiceCard(ServiceModel service) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => Get.to(() => ServiceDetailScreen(service: service)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                service.titulo,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              if (service.descricao != null) ...[
                const SizedBox(height: 8),
                Text(
                  service.descricao!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Status: ${_getStatusText(service.status)}'),
                  if (service.precoEstimado != null)
                    Text('R\$ ${service.precoEstimado!.toStringAsFixed(2)}'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'draft': return 'Rascunho';
      case 'open': return 'Aberto';
      case 'with_offers': return 'Com Ofertas';
      case 'in_progress': return 'Em Progresso';
      case 'awaiting_final_payment': return 'Aguardando Pagamento';
      case 'completed': return 'Concluído';
      case 'cancelled': return 'Cancelado';
      default: return status;
    }
  }
}