import 'package:flutter/material.dart';
import 'package:another_flushbar/flushbar.dart';

void showCustomToast(BuildContext context, String message) {
  Flushbar(
    message: message,
    margin: const EdgeInsets.all(12),
    padding: const EdgeInsets.all(16),
    borderRadius: BorderRadius.circular(12),
    backgroundColor: Colors.black87,
    duration: const Duration(seconds: 3),
    flushbarPosition: FlushbarPosition.BOTTOM,
    flushbarStyle: FlushbarStyle.FLOATING,
    animationDuration: Duration(milliseconds: 500),
  ).show(context);
}
