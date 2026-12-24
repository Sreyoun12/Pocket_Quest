import 'package:flutter/material.dart';

void showErrorMessage(BuildContext context, Exception error) {
  final message = error.toString().replaceFirst('Exception: ', '');
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
