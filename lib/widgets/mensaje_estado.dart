import 'package:flutter/material.dart';

enum TipoMensaje { error, exito, info }

/// Muestra uno o varios mensajes (un Text por línea) con color según el tipo.
/// Si la lista está vacía no ocupa espacio.
class MensajeEstado extends StatelessWidget {
  const MensajeEstado({super.key, required this.mensajes, required this.tipo});

  final List<String> mensajes;
  final TipoMensaje tipo;

  @override
  Widget build(BuildContext context) {
    if (mensajes.isEmpty) return const SizedBox.shrink();
    final colores = Theme.of(context).colorScheme;
    final (fondo, texto, icono) = switch (tipo) {
      TipoMensaje.error => (colores.errorContainer, colores.onErrorContainer, Icons.error_outline),
      TipoMensaje.exito => (colores.primaryContainer, colores.onPrimaryContainer, Icons.check_circle_outline),
      TipoMensaje.info => (colores.secondaryContainer, colores.onSecondaryContainer, Icons.info_outline),
    };
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: fondo, borderRadius: BorderRadius.circular(10)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 20, color: texto),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final m in mensajes)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(m, style: TextStyle(color: texto)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
