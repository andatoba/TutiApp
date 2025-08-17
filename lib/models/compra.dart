import 'producto.dart';

class Compra {
  final String id;
  final List<Producto> productos;
  final DateTime fecha;
  final double total;
  final String estado;

  Compra({
    required this.id,
    required this.productos,
    required this.fecha,
    required this.total,
    this.estado = 'Completado',
  });

  // Convertir a un mapa para guardar en SharedPreferences
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productos': productos.map((producto) => producto.toMap()).toList(),
      'fecha': fecha.millisecondsSinceEpoch,
      'total': total,
      'estado': estado,
    };
  }

  // Crear desde un mapa para recuperar de SharedPreferences
  factory Compra.fromMap(Map<String, dynamic> map) {
    return Compra(
      id: map['id'] ?? '',
      productos: (map['productos'] as List)
          .map((item) => Producto.fromMap(Map<String, dynamic>.from(item)))
          .toList(),
      fecha: DateTime.fromMillisecondsSinceEpoch(map['fecha']),
      total: map['total']?.toDouble() ?? 0.0,
      estado: map['estado'] ?? 'Completado',
    );
  }

  // Método para formatear la fecha
  String get fechaFormateada {
    return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year} ${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}';
  }
}
