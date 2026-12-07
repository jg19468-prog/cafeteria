import 'package:flutter/material.dart';

import '../models/datos_cafeteria.dart';
import '../utils/entradas.dart';
import '../widgets/campo_numero.dart';
import '../widgets/fila_dato.dart';
import '../widgets/mensaje_estado.dart';
import '../widgets/tarjeta_seccion.dart';

class _Calculo {
  const _Calculo({
    required this.total,
    required this.pagado,
    required this.vuelto,
    required this.versionPrecios,
  });

  final int total;
  final int pagado;
  final int vuelto;
  final int versionPrecios;
}

/// Pestaña 1: arma un pedido, calcula total y vuelto y registra el cobro.
class PedidoPage extends StatefulWidget {
  const PedidoPage({super.key, required this.datos, required this.onCambio});

  final DatosCafeteria datos;

  /// Avisa al Scaffold principal que los datos compartidos cambiaron.
  final VoidCallback onCambio;

  @override
  State<PedidoPage> createState() => _PedidoPageState();
}

class _PedidoPageState extends State<PedidoPage> {
  late final List<TextEditingController> _cantidades;
  final TextEditingController _pago = TextEditingController();

  List<String> _errores = [];
  String? _exito;
  _Calculo? _calculo;

  @override
  void initState() {
    super.initState();
    _cantidades = [
      for (var i = 0; i < widget.datos.productos.length; i++) TextEditingController(),
    ];
  }

  @override
  void dispose() {
    for (final c in _cantidades) {
      c.dispose();
    }
    _pago.dispose();
    super.dispose();
  }

  /// Valida todo y, si es correcto, deja el resultado en [_calculo].
  /// Devuelve las cantidades válidas o null si hubo errores.
  /// Debe llamarse dentro de setState.
  List<int>? _evaluar() {
    final productos = widget.datos.productos;
    final errores = <String>[];
    final cantidades = <int>[];
    _exito = null;
    _calculo = null;

    for (var i = 0; i < productos.length; i++) {
      final lectura = leerCantidad(_cantidades[i].text, productos[i].nombre);
      if (lectura.error != null) {
        errores.add(lectura.error!);
      } else {
        cantidades.add(lectura.valor!);
      }
    }
    final pago = leerDinero(_pago.text, 'el monto pagado');
    if (pago.error != null) errores.add(pago.error!);

    if (errores.isEmpty) {
      final total = widget.datos.totalPedido(cantidades);
      if (total == 0) {
        errores.add('Agrega al menos un producto (cantidad mayor que 0).');
      } else if (pago.valor! < total) {
        errores.add('Pago insuficiente. Total: ${formatearDinero(total)}, '
            'pagó ${formatearDinero(pago.valor!)}; faltan '
            '${formatearDinero(total - pago.valor!)}.');
      } else {
        _calculo = _Calculo(
          total: total,
          pagado: pago.valor!,
          vuelto: pago.valor! - total,
          versionPrecios: widget.datos.versionPrecios,
        );
      }
    }
    _errores = errores;
    return errores.isEmpty ? cantidades : null;
  }

  void _calcular() {
    setState(_evaluar);
  }

  void _registrar() {
    setState(() {
      final cantidades = _evaluar();
      if (cantidades == null) return;
      final c = _calculo!;
      widget.datos.registrarCobro(cantidades: cantidades, pagadoCentavos: c.pagado);
      _exito = 'Cobro registrado: total ${formatearDinero(c.total)}, '
          'vuelto ${formatearDinero(c.vuelto)}.';
      for (final ctrl in _cantidades) {
        ctrl.clear();
      }
      _pago.clear();
    });
    widget.onCambio(); // refleja el cambio en el AppBar y en las otras pestañas
  }

  void _limpiar() {
    setState(() {
      for (final ctrl in _cantidades) {
        ctrl.clear();
      }
      _pago.clear();
      _errores = [];
      _exito = null;
      _calculo = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final productos = widget.datos.productos;
    // Si cambió un precio después de calcular, el resultado ya no vale.
    final calculoVigente =
        _calculo != null && _calculo!.versionPrecios == widget.datos.versionPrecios;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TarjetaSeccion(
          titulo: 'Productos',
          icono: Icons.restaurant_menu,
          child: Column(
            children: [
              for (var i = 0; i < productos.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Icon(productos[i].icono),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(productos[i].nombre),
                            Text(
                              formatearDinero(productos[i].precioCentavos),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 110,
                        child: CampoNumero(
                          key: Key('cantidad-$i'),
                          controller: _cantidades[i],
                          etiqueta: 'Cantidad',
                          permitirDecimales: false,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        TarjetaSeccion(
          titulo: 'Pago del cliente',
          icono: Icons.payments_outlined,
          child: Column(
            children: [
              CampoNumero(
                key: const Key('campo-pago'),
                controller: _pago,
                etiqueta: 'Monto pagado',
                prefijo: '\$ ',
                onSubmitted: _calcular,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      key: const Key('btn-calcular'),
                      onPressed: _calcular,
                      child: const Text('Calcular'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      key: const Key('btn-registrar'),
                      onPressed: _registrar,
                      child: const Text('Registrar cobro'),
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _limpiar,
                  child: const Text('Limpiar'),
                ),
              ),
              MensajeEstado(mensajes: _errores, tipo: TipoMensaje.error),
              if (_exito != null)
                MensajeEstado(mensajes: [_exito!], tipo: TipoMensaje.exito),
            ],
          ),
        ),
        if (calculoVigente)
          TarjetaSeccion(
            titulo: 'Resultado',
            icono: Icons.receipt_long,
            child: Column(
              children: [
                FilaDato(etiqueta: 'Total del pedido', valor: formatearDinero(_calculo!.total)),
                FilaDato(etiqueta: 'Pagó', valor: formatearDinero(_calculo!.pagado)),
                const Divider(),
                FilaDato(
                  key: const Key('fila-vuelto'),
                  etiqueta: 'Vuelto',
                  valor: formatearDinero(_calculo!.vuelto),
                  destacado: true,
                ),
              ],
            ),
          )
        else if (_calculo != null)
          const MensajeEstado(
            mensajes: ['Los precios cambiaron en el Menú. Vuelve a calcular.'],
            tipo: TipoMensaje.info,
          ),
      ],
    );
  }
}
