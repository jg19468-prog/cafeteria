# Café Express — Simulador de cafetería

App en Dart/Flutter con `StatefulWidget`, `Scaffold`, `AppBar`, `BottomNavigationBar`,
`TextField`, `ElevatedButton`, `Text` y `setState`. **Sin paquetes externos.**

## Estructura

```
lib/
  main.dart                    MaterialApp
  models/datos_cafeteria.dart  Datos en memoria (productos, precios, ventas, pedidos)
  utils/entradas.dart          Validación de lo que se escribe y formato de dinero
  pages/
    home_page.dart             Scaffold principal: AppBar + body + BottomNavigationBar
    pedido_page.dart           Pestaña 1: pedido, total, vuelto, registrar cobro
    menu_page.dart             Pestaña 2: precios actuales y cambio de precio
    resumen_page.dart          Pestaña 3: acumulados del turno y reinicio
  widgets/                     StatelessWidget reutilizables
    tarjeta_seccion.dart  campo_numero.dart  mensaje_estado.dart
    fila_dato.dart        tarjeta_metrica.dart
```

## Cómo se comparten los datos entre pestañas (investigación)

**Qué investigué:** cómo compartir datos en memoria entre varias pantallas en Flutter.
Las opciones que encontré fueron: (1) *levantar el estado* ("lifting state up", la
recomendación de la documentación oficial de Flutter para estado simple), (2)
`InheritedWidget` / `ChangeNotifier`, y (3) paquetes como Provider, Riverpod o Bloc.
Como la práctica pide no usar gestores avanzados ni paquetes, descarté (3) y (2).

**Qué apliqué:** una sola instancia de la clase `DatosCafeteria` se crea en el `State` de
`HomePage` (el Scaffold principal). Esa misma instancia se pasa por constructor a las tres
pestañas, junto con una función `onCambio`. Cuando una pestaña modifica los datos (cobra,
cambia un precio o reinicia), lo hace dentro de su `setState` y luego llama a `onCambio`,
que hace `setState` en `HomePage`. Así se reconstruye todo el árbol: el AppBar
(que muestra "Ventas $X") y las demás pestañas ven el cambio al instante. Se usa
`IndexedStack` para que cada pestaña conserve lo escrito al navegar.

## Decisiones

- Los montos se guardan en **centavos (int)** para que los cálculos y el vuelto sean exactos.
- **Pedido:** "Calcular" muestra total y vuelto; "Registrar cobro" valida de nuevo, guarda la
  venta en los datos del turno y limpia el formulario.
- **Validaciones:** campos vacíos, texto no numérico, negativos, cantidades no enteras,
  pedido vacío (total $0), pago menor al total y precios en cero o con más de 2 decimales.
  Se muestran con `Text` en pantalla.
- **Reiniciar turno** pone en cero ventas, pedidos y acumulados; los precios se conservan.

## Ejecutar

```sh
flutter pub get
flutter run -d chrome
flutter test
```

Este proyecto solo incluye la plataforma web. Para Android: `flutter create --platforms=android .`
"# cafeteria" 
