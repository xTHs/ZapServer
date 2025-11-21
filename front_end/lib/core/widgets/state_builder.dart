import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../base/base_controller.dart';
import 'base_widget.dart';
import 'loading_widget.dart';
import 'error_widget.dart';

class StateBuilder<T extends BaseController> extends BaseWidget {
  const StateBuilder({
    super.key,
    required this.builder,
    this.onLoading,
    this.onError,
    this.controller,
  });

  final Widget Function(T controller) builder;
  final Widget? onLoading;
  final Widget Function(String error, VoidCallback retry)? onError;
  final T? controller;

  @override
  Widget buildContent(BuildContext context) {
    final ctrl = controller ?? Get.find<T>();
    
    return Obx(() {
      if (ctrl.isLoading) {
        return onLoading ?? const LoadingWidget();
      }
      
      return builder(ctrl);
    });
  }
}

class AsyncStateBuilder<T extends BaseController> extends BaseWidget {
  const AsyncStateBuilder({
    super.key,
    required this.future,
    required this.builder,
    this.onLoading,
    this.onError,
  });

  final Future<void> Function() future;
  final Widget Function() builder;
  final Widget? onLoading;
  final Widget Function(String error, VoidCallback retry)? onError;

  @override
  Widget buildContent(BuildContext context) {
    return FutureBuilder(
      future: future(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return onLoading ?? const LoadingWidget();
        }
        
        if (snapshot.hasError) {
          return onError?.call(
            snapshot.error.toString(),
            () => future(),
          ) ?? ErrorDisplayWidget(
            message: snapshot.error.toString(),
            onRetry: () => future(),
          );
        }
        
        return builder();
      },
    );
  }
}