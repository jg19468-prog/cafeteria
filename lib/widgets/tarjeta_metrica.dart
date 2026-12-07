import 'package:flutter/material.dart';

/// Indicador grande (icono, valor y título) para la pestaña Resumen.
class TarjetaMetrica extends StatelessWidget {
  const TarjetaMetrica({
    super.key,
    required this.icono,
    required this.titulo,
    required this.valor,
  });

  final IconData icono;
  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: tema.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icono, color: tema.colorScheme.onSecondaryContainer),
            const SizedBox(height: 8),
            Text(
              valor,
              style: tema.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: tema.colorScheme.onSecondaryContainer,
              ),
            ),
            Text(titulo, style: TextStyle(color: tema.colorScheme.onSecondaryContainer)),
          ],
        ),
      ),
    );
  }
}
