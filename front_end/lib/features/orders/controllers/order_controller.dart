import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:front_end/core/base/base_controller.dart';
import 'package:front_end/data/services/order_service.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/api_constants.dart';

class OrderController extends BaseController {
  OrderService get _orderService => Get.find<OrderService>();

  final RxList<Map<String, dynamic>> openOrders = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> myOrders = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _checkAuthAndLoad();
  }

  void _checkAuthAndLoad() {
    final storage = GetStorage();
    final token = storage.read(ApiConstants.accessTokenKey);
    
    if (token != null) {
      loadOpenOrders();
      loadMyOrders();
    } else {
      openOrders.value = [];
      myOrders.value = [];
    }
  }

  Future<void> loadOpenOrders() async {
    try {
      await withLoading(() async {
        final orders = await _orderService.getOpenOrders();
        openOrders.value = orders;
      });
    } catch (e) {
      if (e.toString().contains('401') || e.toString().contains('Unauthorized')) {
        openOrders.value = [];
      } else {
        openOrders.value = [];
        handleError(e, 'Erro ao carregar pedidos abertos');
      }
    }
  }

  Future<void> loadMyOrders() async {
    try {
      await withLoading(() async {
        final orders = await _orderService.getMyOrders();
        myOrders.value = orders;
      });
    } catch (e) {
      if (e.toString().contains('401') || e.toString().contains('Unauthorized')) {
        myOrders.value = [];
      } else {
        myOrders.value = [];
        handleError(e, 'Erro ao carregar meus pedidos');
      }
    }
  }

  Future<void> refreshData() async {
    await Future.wait([
      loadOpenOrders(),
      loadMyOrders(),
    ]);
  }

  void clearData() {
    openOrders.clear();
    myOrders.clear();
  }

  bool get hasOpenOrders => openOrders.isNotEmpty;
  bool get hasMyOrders => myOrders.isNotEmpty;

  Future<void> acceptOrder(int orderId) async {
    try {
      await withLoading(() async {
        await _orderService.acceptOrder(orderId);
        
        final order = openOrders.firstWhereOrNull((o) => o['id'] == orderId);
        if (order != null) {
          openOrders.removeWhere((o) => o['id'] == orderId);
          order['status'] = 'aceito';
          myOrders.add(order);
        }
      });

      Get.snackbar(
        'Sucesso',
        'Pedido aceito com sucesso!',
        backgroundColor: ConsColors.success,
        colorText: ConsColors.white,
      );
    } catch (e) {
      handleError(e, 'Erro ao aceitar pedido');
    }
  }

  Future<void> rejectOrder(int orderId) async {
    try {
      await withLoading(() async {
        await _orderService.rejectOrder(orderId);
        openOrders.removeWhere((o) => o['id'] == orderId);
      });

      Get.snackbar(
        'Pedido Recusado',
        'Pedido recusado com sucesso',
        backgroundColor: ConsColors.gray,
        colorText: ConsColors.white,
      );
    } catch (e) {
      handleError(e, 'Erro ao recusar pedido');
    }
  }

  Future<void> cancelOrder(int orderId) async {
    try {
      await withLoading(() async {
        await _orderService.cancelOrder(orderId);
        myOrders.removeWhere((o) => o['id'] == orderId);
      });

      Get.snackbar(
        'Pedido Cancelado',
        'Pedido cancelado com sucesso',
        backgroundColor: ConsColors.orange,
        colorText: ConsColors.white,
      );
    } catch (e) {
      handleError(e, 'Erro ao cancelar pedido');
    }
  }
}