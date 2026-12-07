import 'package:flutter/material.dart';

/// TextField numérico reutilizable. No filtra lo que se escribe a propósito:
/// la validación (vacío, texto, negativo) se hace al presionar el botón.
class CampoNumero extends StatelessWidget {
  const CampoNumero({
    super.key,
    required this.controller,
    required this.etiqueta,
    this.prefijo,
    this.permitirDecimales = true,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String etiqueta;
  final String? prefijo;
  final bool permitirDecimales;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: permitirDecimales),
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      decoration: InputDecoration(
        labelText: etiqueta,
        prefixText: prefijo,
        isDense: true,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
