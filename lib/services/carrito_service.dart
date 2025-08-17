import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/producto.dart';
import '../models/compra.dart';

class CarritoService with ChangeNotifier {
  List<Producto> _productos = [];
  List<Compra> _historialCompras = [];

  // Getters
  List<Producto> get productos => _productos;
  List<Compra> get historialCompras => _historialCompras;

  // Getter para total
  double get total {
    double sum = 0;
    for (var item in _productos) {
      sum += item.precio * item.cantidad;
    }
    return sum;
  }

  // Getter para cantidadProductos
  int get cantidadProductos {
    int cantidad = 0;
    for (var item in _productos) {
      cantidad += item.cantidad;
    }
    return cantidad;
  }

  // Método para cargar el carrito desde SharedPreferences
  Future<void> cargarCarrito() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? carritoString = prefs.getString('carrito');

      if (carritoString != null && carritoString.isNotEmpty) {
        final List<dynamic> carritoJson = jsonDecode(carritoString);
        _productos = carritoJson
            .map((item) => Producto.fromMap(Map<String, dynamic>.from(item)))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      print('Error al cargar el carrito: $e');
    }
  }

  // Método para cargar el historial desde SharedPreferences
  Future<void> cargarHistorial() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? historialString = prefs.getString('historial');

      if (historialString != null && historialString.isNotEmpty) {
        final List<dynamic> historialJson = jsonDecode(historialString);
        _historialCompras = historialJson
            .map((item) => Compra.fromMap(Map<String, dynamic>.from(item)))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      print('Error al cargar el historial: $e');
    }
  }

  // Método para guardar el carrito en SharedPreferences
  Future<void> _guardarCarrito() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String carritoString = jsonEncode(
        _productos.map((p) => p.toMap()).toList(),
      );
      await prefs.setString('carrito', carritoString);
    } catch (e) {
      print('Error al guardar el carrito: $e');
    }
  }

  // Método para agregar un producto al carrito
  void agregarProducto(Producto producto) {
    // Verificar si el producto ya está en el carrito
    final index = _productos.indexWhere((item) => item.id == producto.id);
    if (index >= 0) {
      // Si ya existe, incrementar la cantidad
      _productos[index].cantidad += 1;
    } else {
      // Si no existe, añadirlo
      _productos.add(producto);
    }
    notifyListeners();
    _guardarCarrito();
  }

  // Método para actualizar la cantidad de un producto
  void actualizarCantidad(int index, int cantidad) {
    if (index >= 0 && index < _productos.length) {
      if (cantidad <= 0) {
        // Si la cantidad es 0 o menos, eliminar el producto
        _productos.removeAt(index);
      } else {
        // Actualizar la cantidad
        _productos[index].cantidad = cantidad;
      }
      notifyListeners();
      _guardarCarrito();
    }
  }

  // Método para eliminar un producto
  void eliminarProducto(int index) {
    if (index >= 0 && index < _productos.length) {
      _productos.removeAt(index);
      notifyListeners();
      _guardarCarrito();
    }
  }

  // Método para realizar una compra
  Future<void> realizarCompra() async {
    if (_productos.isEmpty) return;

    try {
      // Crear una nueva compra
      final compra = Compra(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        productos: List.from(
          _productos,
        ), // Crear una copia de los productos actuales
        fecha: DateTime.now(),
        total: total,
      );

      // Guardar la compra en el historial
      final prefs = await SharedPreferences.getInstance();
      final String historialString = prefs.getString('historial') ?? '[]';
      final List<dynamic> historialJson = jsonDecode(historialString);

      historialJson.add(compra.toMap());
      await prefs.setString('historial', jsonEncode(historialJson));

      // Actualizar la lista local de historial
      _historialCompras.insert(0, compra);

      // Vaciar el carrito después de la compra
      _productos.clear();
      notifyListeners();
      _guardarCarrito();
    } catch (e) {
      print('Error al realizar la compra: $e');
    }
  }
}
