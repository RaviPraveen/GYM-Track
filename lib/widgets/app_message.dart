import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

void showAppMessage(String message, {bool isError = false}) {
  toastification.show(
    title: Text(message),
    type: isError
        ? ToastificationType.error
        : ToastificationType.success,
    style: ToastificationStyle.flat,
    alignment: Alignment.topCenter,
    backgroundColor: const Color(0xFF1C1C1C),
    foregroundColor: Colors.white,
    primaryColor: isError
        ? const Color(0xFFEF8B83)
        : const Color(0xFFE4B84C),
    showIcon: false,
    autoCloseDuration: const Duration(seconds: 4),
  );
}
