import 'package:cafe_express/main.dart';
import 'package:cafe_express/models/datos_cafeteria.dart';
import 'package:cafe_express/utils/entradas.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('utilidades', () {
    test('formatearDinero', () {
      expect(formatearDinero(0), '\$0.00');
      expect(formatearDinero(205), '\$2.05');
      expect(formatearDinero(123456), '\$1234.56');
    });

    test('leerDinero valida vacío, texto, negativo y decimales', () {
      expect(leerDinero('', 'el monto').error, isNotNull);
      expect(leerDinero('abc', 'el monto').error, isNotNull);
      expect(leerDinero('-3', 'el monto').error, contains('negativo'));
      expect(leerDinero('1.234', 'el monto').error, isNotNull);
      expect(leerDinero('0', 'el precio', permitirCero: false).error, isNotNull);
      expect(leerDinero('2,5', 'el monto').valor, 250);
      expect(leerDinero(' 10 ', 'el monto').valor, 1000);
    });

    test('leerCantidad valida enteros no negativos', () {
      expect(leerCantidad('', 'Café').error, isNotNull);
      expect(leerCantidad('x', 'Café').error, isNotNull);
      expect(leerCantidad('1.5', 'Café').error, contains('entero'));
      expect(leerCantidad('-1', 'Café').error, contains('negativa'));
      expect(leerCantidad('3', 'Café').valor, 3);
    });
  });

  test('DatosCafeteria acumula y reinicia', () {
    final d = DatosCafeteria();
    d.registrarCobro(cantidades: [2, 0, 1, 0], pagadoCentavos: 1000);
    expect(d.ventasCentavos, 2 * 150 + 175);
    expect(d.pedidos, 1);
    expect(d.vueltoEntregadoCentavos, 1000 - 475);
    d.cambiarPrecio(0, 300);
    d.reiniciarTurno();
    expect(d.ventasCentavos, 0);
    expect(d.pedidos, 0);
    expect(d.productos[0].precioCentavos, 300); // los precios se conservan
  });

  group('app', () {
    void pantallaGrande(WidgetTester tester) {
      tester.view.physicalSize = const Size(900, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('calcula total y vuelto, registra y se ve en Resumen', (tester) async {
      pantallaGrande(tester);
      await tester.pumpWidget(const CafeExpressApp());

      await tester.enterText(find.byKey(const Key('cantidad-0')), '2'); // 2 x 1.50
      await tester.enterText(find.byKey(const Key('cantidad-1')), '1'); // 1 x 2.25
      await tester.enterText(find.byKey(const Key('cantidad-2')), '0');
      await tester.enterText(find.byKey(const Key('cantidad-3')), '0');
      await tester.enterText(find.byKey(const Key('campo-pago')), '10');
      await tester.tap(find.byKey(const Key('btn-calcular')));
      await tester.pump();
      expect(find.text('\$5.25'), findsOneWidget); // total
      expect(find.text('\$4.75'), findsOneWidget); // vuelto

      await tester.tap(find.byKey(const Key('btn-registrar')));
      await tester.pump();
      expect(find.text('Ventas \$5.25'), findsOneWidget); // AppBar

      await tester.tap(find.text('Resumen'));
      await tester.pump();
      expect(find.text('\$5.25'), findsWidgets);
      expect(find.text('1'), findsWidgets);

      await tester.tap(find.byKey(const Key('btn-reiniciar')));
      await tester.pump();
      expect(find.text('Ventas \$0.00'), findsOneWidget);
    });

    testWidgets('muestra error si el pago es insuficiente', (tester) async {
      pantallaGrande(tester);
      await tester.pumpWidget(const CafeExpressApp());
      await tester.enterText(find.byKey(const Key('cantidad-0')), '2');
      await tester.enterText(find.byKey(const Key('cantidad-1')), '0');
      await tester.enterText(find.byKey(const Key('cantidad-2')), '0');
      await tester.enterText(find.byKey(const Key('cantidad-3')), '0');
      await tester.enterText(find.byKey(const Key('campo-pago')), '1');
      await tester.tap(find.byKey(const Key('btn-calcular')));
      await tester.pump();
      expect(find.textContaining('Pago insuficiente'), findsOneWidget);
    });

    testWidgets('un precio cambiado en Menú se usa en el siguiente pedido', (tester) async {
      pantallaGrande(tester);
      await tester.pumpWidget(const CafeExpressApp());

      await tester.tap(find.text('Menú'));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('nuevo-precio-0')), '3');
      await tester.tap(find.byKey(const Key('btn-actualizar-0')));
      await tester.pump();
      expect(find.text('Precio actual: \$3.00'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('nuevo-precio-1')), '-2');
      await tester.tap(find.byKey(const Key('btn-actualizar-1')));
      await tester.pump();
      expect(find.textContaining('negativo'), findsOneWidget);

      await tester.tap(find.text('Pedido'));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('cantidad-0')), '1');
      await tester.enterText(find.byKey(const Key('cantidad-1')), '0');
      await tester.enterText(find.byKey(const Key('cantidad-2')), '0');
      await tester.enterText(find.byKey(const Key('cantidad-3')), '0');
      await tester.enterText(find.byKey(const Key('campo-pago')), '5');
      await tester.tap(find.byKey(const Key('btn-calcular')));
      await tester.pump();
      expect(
        find.descendant(of: find.byKey(const Key('fila-vuelto')), matching: find.text('\$2.00')),
        findsOneWidget,
      ); // vuelto 5 - 3
    });
  });
}
