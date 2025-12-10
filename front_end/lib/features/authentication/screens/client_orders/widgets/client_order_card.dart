import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import '../../../../services/controllers/oferta_controller.dart';
import '../../../controllers/auth_controller.dart';
import '../../service_detail/service_detail_page.dart';

class ClientOrderCard extends StatefulWidget {
  final Map<String, dynamic> order;

  const ClientOrderCard({super.key, required this.order});

  @override
  State<ClientOrderCard> createState() => _ClientOrderCardState();
}

class _ClientOrderCardState extends State<ClientOrderCard> {
  final ofertaController = Get.find<OfertaController>();
  final authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    ofertaController.getOfertasByService(widget.order['id']);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ServiceDetailPage(service: widget.order),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.order['title'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(widget.order['service']?.status),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getStatusText(widget.order['service']?.status),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                widget.order['description'],
                style: const TextStyle(
                  fontSize: 14,
                  color: ConsColors.gray,
                ),
              ),
              const SizedBox(height: 8),
              _buildOffersSection(),
              const SizedBox(height: 12),
              _buildActionButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOffersSection() {
    return Obx(() {
      if (ofertaController.ofertas.isEmpty) {
        return const Text(
          'Nenhuma oferta recebida ainda',
          style: TextStyle(fontSize: 12, color: ConsColors.gray),
        );
      }

      final pendingOffers = ofertaController.ofertas.where((o) => o.status == 'pending').length;
      final acceptedOffers = ofertaController.ofertas.where((o) => o.status == 'accepted').length;
      final finalPriceOffers = ofertaController.ofertas.where((o) => o.status == 'final_price_sent').length;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pendingOffers > 0)
            Text(
              '$pendingOffers oferta(s) pendente(s)',
              style: const TextStyle(fontSize: 12, color: ConsColors.orange, fontWeight: FontWeight.w500),
            ),
          if (acceptedOffers > 0)
            Text(
              '$acceptedOffers oferta(s) aceita(s)',
              style: const TextStyle(fontSize: 12, color: ConsColors.green, fontWeight: FontWeight.w500),
            ),
          if (finalPriceOffers > 0)
            Text(
              '$finalPriceOffers preço(s) final(is) recebido(s)',
              style: const TextStyle(fontSize: 12, color: ConsColors.blue, fontWeight: FontWeight.w500),
            ),
        ],
      );
    });
  }

  Widget _buildActionButton() {
    final status = widget.order['service']?.status;

    return Obx(() {
      final pendingOffers = ofertaController.ofertas.where((o) => o.status == 'pending').length;
      final finalPriceOffers = ofertaController.ofertas.where((o) => o.status == 'final_price_sent').length;

      if (pendingOffers > 0) {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ServiceDetailPage(service: widget.order),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ConsColors.orange,
              foregroundColor: Colors.white,
            ),
            child: Text('Ver $pendingOffers Oferta(s)'),
          ),
        );
      }

      if (finalPriceOffers > 0) {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ServiceDetailPage(service: widget.order),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ConsColors.blue,
              foregroundColor: Colors.white,
            ),
            child: Text('Ver Preço(s) Final(is)'),
          ),
        );
      }

      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ServiceDetailPage(service: widget.order),
              ),
            );
          },
          child: const Text('Ver Detalhes'),
        ),
      );
    });
  }

  String _getStatusText(String? status) {
    switch (status) {
      case 'open': return 'Aberto';
      case 'with_offers': return 'Com Ofertas';
      case 'in_progress': return 'Em Progresso';
      case 'awaiting_final_payment': return 'Aguardando Pagamento';
      case 'completed': return 'Concluído';
      case 'cancelled': return 'Cancelado';
      default: return 'Aberto';
    }
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'open': return ConsColors.blue;
      case 'with_offers': return ConsColors.orange;
      case 'in_progress': return ConsColors.purple;
      case 'awaiting_final_payment': return ConsColors.amber;
      case 'completed': return ConsColors.green;
      case 'cancelled': return ConsColors.red;
      default: return ConsColors.gray;
    }
  }
}