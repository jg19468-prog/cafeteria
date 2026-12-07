/// Lectura y validación de lo que el usuario escribe en los TextField,
/// y formato de dinero. Los montos se manejan en CENTAVOS (int) para evitar
/// errores de redondeo de double (0.1 + 0.2 != 0.3).

class Lectura<T> {
  const Lectura.ok(this.valor) : error = null;
  const Lectura.error(this.error) : valor = null;

  final T? valor;
  final String? error;
}

/// Convierte 250 -> "$2.50".
String formatearDinero(int centavos) {
  final euros = centavos ~/ 100;
  final resto = (centavos % 100).toString().padLeft(2, '0');
  return '\$$euros.$resto';
}

/// Lee un monto (acepta "2.5" o "2,5"). Devuelve centavos.
/// [campo] se usa para armar el mensaje (ej. "el monto pagado").
Lectura<int> leerDinero(
  String texto,
  String campo, {
  bool permitirCero = true,
}) {
  final t = texto.trim();
  if (t.isEmpty) return Lectura.error('Ingresa $campo.');

  final normalizado = t.replaceAll(',', '.');
  final numero = double.tryParse(normalizado);
  if (numero == null || !numero.isFinite) {
    return Lectura.error('${_cap(campo)} no es un número válido ("$t").');
  }
  if (normalizado.startsWith('-')) {
    return Lectura.error('${_cap(campo)} no puede ser negativo.');
  }
  if (!RegExp(r'^\d{1,6}(\.\d{1,2})?$').hasMatch(normalizado)) {
    return Lectura.error(
        '${_cap(campo)}: usa solo dígitos, máximo 2 decimales y hasta 999999.99.');
  }
  final centavos = (numero * 100).round();
  if (!permitirCero && centavos == 0) {
    return Lectura.error('${_cap(campo)} debe ser mayor que 0.');
  }
  return Lectura.ok(centavos);
}

/// Lee una cantidad entera entre 0 y 99.
Lectura<int> leerCantidad(String texto, String producto) {
  final t = texto.trim();
  if (t.isEmpty) {
    return Lectura.error('Ingresa la cantidad de $producto (0 si no lo lleva).');
  }
  final entero = int.tryParse(t);
  if (entero == null) {
    if (double.tryParse(t.replaceAll(',', '.')) != null) {
      return Lectura.error('La cantidad de $producto debe ser un número entero.');
    }
    return Lectura.error('La cantidad de $producto no es un número válido ("$t").');
  }
  if (entero < 0) {
    return Lectura.error('La cantidad de $producto no puede ser negativa.');
  }
  if (entero > 99) {
    return Lectura.error('La cantidad de $producto no puede superar 99.');
  }
  return Lectura.ok(entero);
}

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
