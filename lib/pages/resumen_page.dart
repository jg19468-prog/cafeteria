import 'package:flutter/material.dart';

import '../models/datos_cafeteria.dart';
import '../utils/entradas.dart';
import '../widgets/fila_dato.dart';
import '../widgets/mensaje_estado.dart';
import '../widgets/tarjeta_metrica.dart';
import '../widgets/tarjeta_seccion.dart';

/// Pestaña 3: muestra lo acumulado del turno y permite reiniciarlo.
class ResumenPage extends StatefulWidget {
  const ResumenPage({super.key, required this.datos, required this.onCambio});

  final DatosCafeteria datos;
  final VoidCallback onCambio;

  @override
  State<ResumenPage> createState() => _ResumenPageState();
}

class _ResumenPageState extends State<ResumenPage> {
  bool _reiniciado = false;

  void _reiniciar() {
    setState(() {
      widget.datos.reiniciarTurno();
      _reiniciado = true;
    });
    widget.onCambio();
  }

  @override
  Widget build(BuildContext context) {
    final datos = widget.datos;
    final masVendido = datos.masVendido;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            TarjetaMetrica(
              key: const Key('metrica-ventas'),
              icono: Icons.attach_money,
              titulo: 'Ventas del turno',
              valor: formatearDinero(datos.ventasCentavos),
            ),
            TarjetaMetrica(
              key: const Key('metrica-pedidos'),
              icono: Icons.receipt_long,
              titulo: 'Pedidos',
              valor: '${datos.pedidos}',
            ),
            TarjetaMetrica(
              icono: Icons.trending_up,
              titulo: 'Ticket promedio',
              valor: formatearDinero(datos.ticketPromedioCentavos),
            ),
            TarjetaMetrica(
              icono: Icons.currency_exchange,
              titulo: 'Vuelto entregado',
              valor: formatearDinero(datos.vueltoEntregadoCentavos),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TarjetaSeccion(
          titulo: 'Productos vendidos',
          icono: Icons.bar_chart,
          child: Column(
            children: [
              for (final p in datos.productos)
                FilaDato(
                  etiqueta: '${p.nombre} × ${p.unidadesVendidas}',
                  valor: formatearDinero(p.ingresoCentavos),
                ),
              const Divider(),
              FilaDato(
                etiqueta: 'Más vendido',
                valor: masVendido == null
                    ? '—'
                    : '${masVendido.nombre} (${masVendido.unidadesVendidas})',
                destacado: true,
              ),
            ],
          ),
        ),
        ElevatedButton(
          key: const Key('btn-reiniciar'),
          onPressed: _reiniciar,
          child: const Text('Reiniciar turno'),
        ),
        if (_reiniciado && datos.pedidos == 0)
          const MensajeEstado(
            mensajes: ['Turno reiniciado: ventas y pedidos en cero. Los precios se conservan.'],
            tipo: TipoMensaje.exito,
          ),
      ],
    );
  }
}
