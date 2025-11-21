import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class THelperFunctions {
  /// --- MEDIAQUERY HELPERS (usando GetX para acessar o context global) ---
  static Size screenSize() => MediaQuery.of(Get.context!).size;

  static double screenHeight() => MediaQuery.of(Get.context!).size.height;

  static double screenWidth() => MediaQuery.of(Get.context!).size.width;

  /// --- DATE FORMAT ---
  static String getFormattedDate(
    DateTime date, {
    String format = 'dd MMM yyyy',
  }) {
    return DateFormat(format).format(date);
  }

  /// --- LIST HELPERS ---
  static List<T> removeDuplicates<T>(List<T> list) {
    return list.toSet().toList();
  }

  /// Quebra uma lista de widgets em linhas (Rows) de tamanho fixo.
  /// Ex.: wrapWidgets([w1,w2,w3,w4,w5], 2) -> [Row(w1,w2), Row(w3,w4), Row(w5)]
  static List<Widget> wrapWidgets(List<Widget> widgets, int rowSize) {
    final wrappedList = <Widget>[];
    for (var i = 0; i < widgets.length; i += rowSize) {
      final rowChildren =
          widgets.sublist(i, i + rowSize > widgets.length ? widgets.length : i + rowSize);
      wrappedList.add(Row(children: rowChildren));
    }
    return wrappedList;
  }

  /// --- TEXT HELPERS ---
  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) {
      return text;
    } else {
      return '${text.substring(0, maxLength)}...';
    }
  }
}
