class Producto {
  final String id;
  final String nombre;
  final double precio;
  int cantidad;
  final String imagen;
  final String? descripcion; // <-- debe estar aquí

  Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    this.cantidad = 1,
    required this.imagen,
    this.descripcion, // <-- debe estar aquí
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'nombre': nombre,
    'precio': precio,
    'cantidad': cantidad,
    'imagen': imagen,
    'descripcion': descripcion,
  };

  Producto.fromMap(Map<String, dynamic> map)
    : id = map['id'],
      nombre = map['nombre'],
      precio = map['precio'] is int
          ? (map['precio'] as int).toDouble()
          : map['precio'],
      cantidad = map['cantidad'] ?? 1,
      imagen = map['imagen'],
      descripcion = map['descripcion'];

  double get subtotal => precio * cantidad;
}
