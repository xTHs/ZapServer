import 'package:front_end/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get_storage/get_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Carregar variáveis de ambiente
  // Inicializar GetStorage
  await GetStorage.init();

  runApp(const App());
}
