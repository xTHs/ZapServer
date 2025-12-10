import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import '../models/service_model.dart';
import '../controllers/oferta_controller.dart';
import '../../authentication/controllers/auth_controller.dart';

class ServiceDetailScreen extends StatefulWidget {
  final ServiceModel service;
  
  const ServiceDetailScreen({super.key, required this.service});

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  final ofertaController = Get.find<OfertaController>();
  final authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    ofertaController.getOfertasByService(widget.service.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConsColors.background,
      appBar: AppBar(
        backgroundColor: ConsColors.primary,
        title: Text(widget.service.titulo),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildServiceInfo(),
            const SizedBox(height: 24),
            _buildOffersSection(),
            const SizedBox(height: 24),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.service.titulo, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            if (widget.service.descricao != null) ...[
              const SizedBox(height: 8),
              Text(widget.service.descricao!),
            ],
            const SizedBox(height: 8),
            Text('Status: ${_getStatusText(widget.service.status)}'),
          ],
        ),
      ),
    );
  }

  Widget _buildOffersSection() {
    return Obx(() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Ofertas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (ofertaController.ofertas.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Nenhuma oferta ainda')))
        else
          ...ofertaController.ofertas.map((oferta) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Prestador: ${oferta.prestadorNome ?? 'N/A'}'),
                  Text('Preço inicial: R\$ ${oferta.precoInicial.toStringAsFixed(2)}'),
                  if (oferta.precoFinal != null)
                    Text('Preço final: R\$ ${oferta.precoFinal!.toStringAsFixed(2)}'),
                  Text('Status: ${oferta.statusText}'),
                  const SizedBox(height: 8),
                  _buildOfferActions(oferta),
                ],
              ),
            ),
          )),
      ],
    ));
  }

  Widget _buildOfferActions(oferta) {
    final userType = authController.user.value?.tipo;
    final userId = authController.user.value?.id;

    if (userType == 'cliente' && widget.service.clienteId == userId) {
      if (oferta.status == 'pending') {
        return ElevatedButton(
          onPressed: () => ofertaController.acceptOferta(oferta.id),
          child: const Text('Aceitar Oferta'),
        );
      } else if (oferta.status == 'final_price_sent') {
        return ElevatedButton(
          onPressed: () => ofertaController.acceptFinalPrice(oferta.id),
          child: const Text('Aceitar Preço Final'),
        );
      }
    } else if (userType == 'prestador' && oferta.prestadorId == userId) {
      if (oferta.status == 'accepted') {
        return ElevatedButton(
          onPressed: () => _showFinalPriceDialog(oferta.id),
          child: const Text('Enviar Preço Final'),
        );
      }
    }

    return const SizedBox.shrink();
  }

  Widget _buildActionButtons() {
    final userType = authController.user.value?.tipo;

    if (userType == 'prestador' && widget.service.status == 'open') {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _showCreateOfferDialog,
          child: const Text('Fazer Oferta'),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  void _showCreateOfferDialog() {
    final precoController = TextEditingController();
    final descricaoController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fazer Oferta'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: precoController,
              decoration: const InputDecoration(labelText: 'Preço (R\$)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descricaoController,
              decoration: const InputDecoration(labelText: 'Descrição (opcional)'),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final preco = double.tryParse(precoController.text);
              if (preco != null) {
                await ofertaController.createOferta(
                  servicoId: widget.service.id,
                  precoInicial: preco,
                  descricao: descricaoController.text.isEmpty ? null : descricaoController.text,
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Enviar Oferta'),
          ),
        ],
      ),
    );
  }

  void _showFinalPriceDialog(int ofertaId) {
    final precoController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Preço Final'),
        content: TextField(
          controller: precoController,
          decoration: const InputDecoration(labelText: 'Preço Final (R\$)'),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final preco = double.tryParse(precoController.text);
              if (preco != null) {
                await ofertaController.sendFinalPrice(ofertaId, preco);
                Navigator.pop(context);
              }
            },
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'draft': return 'Rascunho';
      case 'open': return 'Aberto';
      case 'with_offers': return 'Com Ofertas';
      case 'in_progress': return 'Em Progresso';
      case 'awaiting_final_payment': return 'Aguardando Pagamento Final';
      case 'completed': return 'Concluído';
      case 'cancelled': return 'Cancelado';
      default: return status;
    }
  }
}