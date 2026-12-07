import 'package:flutter/material.dart';

import '../models/datos_cafeteria.dart';
import '../utils/entradas.dart';
import 'menu_page.dart';
import 'pedido_page.dart';
import 'resumen_page.dart';

/// Scaffold principal: AppBar + body + BottomNavigationBar.
/// Aquí vive la ÚNICA instancia de [DatosCafeteria] y se pasa a las 3 pestañas.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DatosCafeteria _datos = DatosCafeteria();
  int _indice = 0;

  static const _titulos = ['Nuevo pedido', 'Menú y precios', 'Resumen del turno'];

  /// Las pestañas lo llaman después de modificar [_datos].
  void _datosCambiaron() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Café Express · ${_titulos[_indice]}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                'Ventas ${formatearDinero(_datos.ventasCentavos)}',
                key: const Key('appbar-ventas'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      // IndexedStack conserva lo escrito en cada pestaña al cambiar de una a otra.
      body: IndexedStack(
        index: _indice,
        children: [
          PedidoPage(datos: _datos, onCambio: _datosCambiaron),
          MenuPage(datos: _datos, onCambio: _datosCambiaron),
          ResumenPage(datos: _datos, onCambio: _datosCambiaron),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indice,
        onTap: (i) => setState(() => _indice = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.point_of_sale), label: 'Pedido'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Menú'),
          BottomNavigationBarItem(icon: Icon(Icons.summarize), label: 'Resumen'),
        ],
      ),
    );
  }
}
