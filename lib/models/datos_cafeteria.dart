import 'package:flutter/material.dart';

/// Producto del menú. El precio se guarda en centavos.
class Producto {
  Producto({
    required this.nombre,
    required this.icono,
    required this.precioCentavos,
  });

  final String nombre;
  final IconData icono;
  int precioCentavos;

  // Acumulados del turno.
  int unidadesVendidas = 0;
  int ingresoCentavos = 0;
}

/// Datos en memoria de la cafetería. Una sola instancia vive en HomePage y
/// se entrega a las tres pestañas (ver README: "levantar el estado").
class DatosCafeteria {
  final List<Producto> productos = [
    Producto(nombre: 'Café americano', icono: Icons.coffee, precioCentavos: 150),
    Producto(nombre: 'Capuchino', icono: Icons.coffee_maker, precioCentavos: 225),
    Producto(nombre: 'Croissant', icono: Icons.bakery_dining, precioCentavos: 175),
    Producto(nombre: 'Jugo natural', icono: Icons.local_drink, precioCentavos: 200),
  ];

  int ventasCentavos = 0;
  int pedidos = 0;
  int vueltoEntregadoCentavos = 0;

  /// Sube cada vez que cambia un precio; permite saber si un cálculo
  /// mostrado en pantalla quedó desactualizado.
  int versionPrecios = 0;

  int totalPedido(List<int> cantidades) {
    var total = 0;
    for (var i = 0; i < productos.length; i++) {
      total += productos[i].precioCentavos * cantidades[i];
    }
    return total;
  }

  void registrarCobro({required List<int> cantidades, required int pagadoCentavos}) {
    final total = totalPedido(cantidades);
    for (var i = 0; i < productos.length; i++) {
      productos[i].unidadesVendidas += cantidades[i];
      productos[i].ingresoCentavos += productos[i].precioCentavos * cantidades[i];
    }
    ventasCentavos += total;
    vueltoEntregadoCentavos += pagadoCentavos - total;
    pedidos++;
  }

  void cambiarPrecio(int indice, int centavos) {
    productos[indice].precioCentavos = centavos;
    versionPrecios++;
  }

  /// Reinicia SOLO lo acumulado del turno; los precios se conservan.
  void reiniciarTurno() {
    ventasCentavos = 0;
    pedidos = 0;
    vueltoEntregadoCentavos = 0;
    for (final p in productos) {
      p.unidadesVendidas = 0;
      p.ingresoCentavos = 0;
    }
  }

  int get ticketPromedioCentavos => pedidos == 0 ? 0 : ventasCentavos ~/ pedidos;

  Producto? get masVendido {
    Producto? mejor;
    for (final p in productos) {
      if (p.unidadesVendidas > 0 &&
          (mejor == null || p.unidadesVendidas > mejor.unidadesVendidas)) {
        mejor = p;
      }
    }
    return mejor;
  }
}
