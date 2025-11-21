import 'package:flutter/material.dart';

abstract class BaseWidget extends StatelessWidget {
  const BaseWidget({super.key});
  
  @protected
  Widget buildContent(BuildContext context);
  
  @override
  Widget build(BuildContext context) {
    return buildContent(context);
  }
}

abstract class BaseStatefulWidget extends StatefulWidget {
  const BaseStatefulWidget({super.key});
}

abstract class BaseState<T extends BaseStatefulWidget> extends State<T> {
  @protected
  Widget buildContent(BuildContext context);
  
  @override
  Widget build(BuildContext context) {
    return buildContent(context);
  }
}