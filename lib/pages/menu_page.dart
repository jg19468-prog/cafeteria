import 'package:flutter/material.dart';

import '../models/datos_cafeteria.dart';
import '../utils/entradas.dart';
import '../widgets/campo_numero.dart';
import '../widgets/mensaje_estado.dart';
import '../widgets/tarjeta_seccion.dart';

/// Pestaña 2: lista los productos con su precio y permite cambiarlo.
class MenuPage extends StatefulWidget {
  const MenuPage({super.key, required this.datos, required this.onCambio});

  final DatosCafeteria datos;
  final VoidCallback onCambio;

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  late final List<TextEditingController> _controles;
  late final List<String?> _mensajes;
  late final List<bool> _esError;

  @override
  void initState() {
    super.initState();
    final n = widget.datos.productos.length;
    _controles = [for (var i = 0; i < n; i++) TextEditingController()];
    _mensajes = List<String?>.filled(n, null);
    _esError = List<bool>.filled(n, false);
  }

  @override
  void dispose() {
    for (final c in _controles) {
      c.dispose();
    }
    super.dispose();
  }

  void _actualizar(int i) {
    final producto = widget.datos.productos[i];
    final lectura = leerDinero(
      _controles[i].text,
      'el nuevo precio',
      permitirCero: false,
    );
    setState(() {
      if (lectura.error != null) {
        _mensajes[i] = lectura.error;
        _esError[i] = true;
      } else {
        widget.datos.cambiarPrecio(i, lectura.valor!);
        _mensajes[i] = 'Precio de ${producto.nombre} actualizado a '
            '${formatearDinero(lectura.valor!)}.';
        _esError[i] = false;
        _controles[i].clear();
      }
    });
    if (lectura.error == null) widget.onCambio();
  }

  @override
  Widget build(BuildContext context) {
    final productos = widget.datos.productos;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const MensajeEstado(
          mensajes: ['Los nuevos precios se aplican a los siguientes pedidos.'],
          tipo: TipoMensaje.info,
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < productos.length; i++)
          TarjetaSeccion(
            titulo: productos[i].nombre,
            icono: productos[i].icono,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Precio actual: ${formatearDinero(productos[i].precioCentavos)}',
                  key: Key('precio-$i'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CampoNumero(
                        key: Key('nuevo-precio-$i'),
                        controller: _controles[i],
                        etiqueta: 'Nuevo precio',
                        prefijo: '\$ ',
                        onSubmitted: () => _actualizar(i),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      key: Key('btn-actualizar-$i'),
                      onPressed: () => _actualizar(i),
                      child: const Text('Actualizar'),
                    ),
                  ],
                ),
                if (_mensajes[i] != null)
                  MensajeEstado(
                    mensajes: [_mensajes[i]!],
                    tipo: _esError[i] ? TipoMensaje.error : TipoMensaje.exito,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
