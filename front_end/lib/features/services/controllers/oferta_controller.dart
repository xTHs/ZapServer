import 'package:get/get.dart';
import '../../../core/base/base_controller.dart';
import '../../../data/repositories/oferta_repository.dart';
import '../models/oferta_model.dart';

class OfertaController extends BaseController {
  final IOfertaRepository _ofertaRepository;
  OfertaController(this._ofertaRepository);

  final RxList<OfertaModel> ofertas = <OfertaModel>[].obs;

  // Criar oferta
  Future<void> createOferta({
    required int servicoId,
    required double precoInicial,
    String? descricao,
  }) async {
    await withLoading(() async {
      print('DEBUG: Criando oferta - servicoId: $servicoId, preco: $precoInicial');
      await _ofertaRepository.createOferta(
        servicoId: servicoId,
        precoInicial: precoInicial,
        descricao: descricao,
      );
      print('DEBUG: Oferta criada com sucesso');
      showSuccessMessage('Oferta enviada com sucesso!');
      await getOfertasByService(servicoId);
    }).catchError((e) {
      print('DEBUG: Erro ao criar oferta: $e');
      handleError(e);
      return null;
    });
  }

  // Aceitar oferta
  Future<void> acceptOferta(int ofertaId) async {
    await withLoading(() async {
      print('DEBUG: Aceitando oferta $ofertaId');
      await _ofertaRepository.acceptOferta(ofertaId);
      showSuccessMessage('Oferta aceita com sucesso!');
      if (ofertas.isNotEmpty) {
        await getOfertasByService(ofertas.first.servicoId);
      }
    }).catchError((e) {
      print('DEBUG: Erro ao aceitar oferta: $e');
      handleError(e);
      return null;
    });
  }

  // Enviar preço final
  Future<void> sendFinalPrice(int ofertaId, double precoFinal) async {
    await withLoading(() async {
      print('DEBUG: Enviando preço final - ofertaId: $ofertaId, preco: $precoFinal');
      await _ofertaRepository.sendFinalPrice(ofertaId, precoFinal);
      showSuccessMessage('Preço final enviado com sucesso!');
      if (ofertas.isNotEmpty) {
        await getOfertasByService(ofertas.first.servicoId);
      }
    }).catchError((e) {
      print('DEBUG: Erro ao enviar preço final: $e');
      handleError(e);
      return null;
    });
  }

  // Aceitar preço final
  Future<void> acceptFinalPrice(int ofertaId) async {
    await withLoading(() async {
      print('DEBUG: Aceitando preço final - ofertaId: $ofertaId');
      await _ofertaRepository.acceptFinalPrice(ofertaId);
      showSuccessMessage('Serviço concluído com sucesso!');
      if (ofertas.isNotEmpty) {
        await getOfertasByService(ofertas.first.servicoId);
      }
    }).catchError((e) {
      print('DEBUG: Erro ao aceitar preço final: $e');
      handleError(e);
      return null;
    });
  }

  // Buscar ofertas de um serviço
  Future<void> getOfertasByService(int servicoId) async {
    try {
      print('DEBUG: Buscando ofertas para serviço $servicoId');
      final result = await _ofertaRepository.getOfertasByService(servicoId);
      ofertas.value = result;
      print('DEBUG: Encontradas ${result.length} ofertas');
    } catch (e) {
      print('DEBUG: Erro ao buscar ofertas: $e');
      handleError(e);
    }
  }
}