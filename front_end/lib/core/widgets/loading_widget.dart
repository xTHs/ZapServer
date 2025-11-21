import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/constants/colors.dart';
import 'base_widget.dart';

class LoadingWidget extends BaseWidget {
  const LoadingWidget({
    super.key,
    this.message = 'Carregando...',
    this.color = ConsColors.primary,
  });

  final String message;
  final Color color;

  @override
  Widget buildContent(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: color),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(color: color),
          ),
        ],
      ),
    );
  }
}

class LoadingOverlay extends BaseWidget {
  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.loadingWidget,
  });

  final RxBool isLoading;
  final Widget child;
  final Widget? loadingWidget;

  @override
  Widget buildContent(BuildContext context) {
    return Obx(() => Stack(
      children: [
        child,
        if (isLoading.value)
          Container(
            color: Colors.black54,
            child: loadingWidget ?? const LoadingWidget(),
          ),
      ],
    ));
  }
}