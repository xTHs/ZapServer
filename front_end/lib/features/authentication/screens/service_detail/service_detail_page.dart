import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:collection/collection.dart';
import 'package:front_end/utils/constants/colors.dart';
import '../../../../features/services/controllers/oferta_controller.dart';
import '../../../authentication/controllers/auth_controller.dart';

class ServiceDetailPage extends StatefulWidget {
  final Map<String, dynamic> service;

  const ServiceDetailPage({super.key, required this.service});

  @override
  State<ServiceDetailPage> createState() => _ServiceDetailPageState();
}

class _ServiceDetailPageState extends State<ServiceDetailPage> {
  final ofertaController = Get.find<OfertaController>();
  final authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    ofertaController.getOfertasByService(widget.service['id']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConsColors.background,
      appBar: AppBar(
        backgroundColor: ConsColors.primary,
        title: const Text(
          'Detalhes do Pedido',
          style: TextStyle(
            color: ConsColors.blackText,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: ConsColors.blackText),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.service['title'] ?? 'Título não disponível',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _getStatusColor(widget.service['status']),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            _getStatusText(widget.service['status']),
            style: const TextStyle(
              color: ConsColors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 16),
        _buildInfoRow(
          Icons.description,
          'Descrição',
          widget.service['description'] ?? 'Descrição não disponível',
        ),
        const SizedBox(height: 16),
        if (widget.service['address'] != null) ...[
          _buildInfoRow(
            Icons.location_on,
            'Endereço',
            widget.service['address'],
          ),
          const SizedBox(height: 16),
        ],
        if (widget.service['price'] != null) ...[
          _buildInfoRow(
            Icons.attach_money,
            'Preço Estimado',
            'R\$ ${widget.service['price'].toStringAsFixed(2)}',
          ),
          const SizedBox(height: 16),
        ],
        _buildInfoRow(
          Icons.category,
          'Categoria',
          widget.service['category'] ?? 'Não informado',
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: ConsColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: ConsColors.gray,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  color: ConsColors.blackText,
                ),
              ),
            ],
          ),
        ),
      ],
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

    if (userType == 'cliente' && widget.service['clienteId'] == userId) {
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
    final status = widget.service['status'];
    final userId = authController.user.value?.id;
    final clienteId = widget.service['clienteId'];

    print('DEBUG: _buildActionButtons - userType: $userType, status: $status, userId: $userId, clienteId: $clienteId');

    if (userType == 'prestador' && status == 'open' && clienteId != userId) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            print('DEBUG: Botão Fazer Oferta clicado');
            _showCreateOfferDialog();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: ConsColors.primary,
            foregroundColor: ConsColors.blackText,
          ),
          child: const Text('Fazer Oferta'),
        ),
      );
    }

    // Botão para enviar preço final se o prestador tem oferta aceita
    if (userType == 'prestador' && status == 'in_progress') {
      return Obx(() {
        final myAcceptedOffer = ofertaController.ofertas.firstWhereOrNull(
          (oferta) => oferta.prestadorId == userId && oferta.status == 'accepted'
        );
        
        if (myAcceptedOffer != null) {
          return SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _showFinalPriceDialog(myAcceptedOffer.id),
              style: ElevatedButton.styleFrom(
                backgroundColor: ConsColors.orange,
                foregroundColor: ConsColors.white,
              ),
              child: const Text('Enviar Preço Final'),
            ),
          );
        }
        return const SizedBox.shrink();
      });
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
              if (preco != null && preco > 0) {
                print('DEBUG: Tela - Criando oferta com preço $preco');
                try {
                  await ofertaController.createOferta(
                    servicoId: widget.service['id'],
                    precoInicial: preco,
                    descricao: descricaoController.text.isEmpty ? null : descricaoController.text,
                  );
                  Navigator.pop(context);
                } catch (e) {
                  print('DEBUG: Tela - Erro ao criar oferta: $e');
                }
              } else {
                print('DEBUG: Tela - Preço inválido: ${precoController.text}');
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
              if (preco != null && preco > 0) {
                print('DEBUG: Tela - Enviando preço final $preco para oferta $ofertaId');
                try {
                  await ofertaController.sendFinalPrice(ofertaId, preco);
                  Navigator.pop(context);
                } catch (e) {
                  print('DEBUG: Tela - Erro ao enviar preço final: $e');
                }
              } else {
                print('DEBUG: Tela - Preço final inválido: ${precoController.text}');
              }
            },
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
  }

  String _getStatusText(String? status) {
    switch (status) {
      case 'draft': return 'Rascunho';
      case 'open': return 'Aberto';
      case 'with_offers': return 'Com Ofertas';
      case 'in_progress': return 'Em Progresso';
      case 'awaiting_final_payment': return 'Aguardando Pagamento Final';
      case 'completed': return 'Concluído';
      case 'cancelled': return 'Cancelado';
      default: return status ?? 'Status não disponível';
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