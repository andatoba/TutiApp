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
      print('Intentando cargar carrito desde SharedPreferences');
      final prefs = await SharedPreferences.getInstance();
      final String? carritoString = prefs.getString('carrito');

      if (carritoString == null || carritoString.isEmpty) {
        print('No hay datos de carrito guardados en SharedPreferences');
        return;
      }

      try {
        print('Decodificando datos del carrito');
        final List<dynamic> carritoJson = jsonDecode(carritoString);

        print(
          'Se encontraron ${carritoJson.length} productos en el carrito guardado',
        );

        // Convertir cada ítem del JSON a un objeto Producto
        _productos = carritoJson
            .map((item) {
              try {
                // Asegurar que cada item es un Map<String, dynamic>
                Map<String, dynamic> productoMap = Map<String, dynamic>.from(
                  item,
                );

                // Validar que tiene los campos requeridos
                if (!productoMap.containsKey('id') ||
                    !productoMap.containsKey('nombre') ||
                    !productoMap.containsKey('precio')) {
                  print(
                    'Error: Producto guardado con datos incompletos: $productoMap',
                  );
                  return null;
                }

                // Crear el objeto Producto
                Producto producto = Producto.fromMap(productoMap);
                print(
                  'Cargado producto: ${producto.nombre} con cantidad: ${producto.cantidad}',
                );
                return producto;
              } catch (e) {
                print('Error al procesar producto individual: $e');
                return null;
              }
            })
            .whereType<Producto>() // Filtrar posibles nulos
            .toList();

        print('Carrito cargado con éxito: ${_productos.length} productos');
        notifyListeners();
      } catch (e) {
        print('Error al decodificar JSON del carrito: $e');
      }
    } catch (e) {
      print('Error al cargar el carrito: $e');
    }
  }

  // Método para cargar el historial desde SharedPreferences
  Future<void> cargarHistorial() async {
    try {
      print('Cargando historial de compras...');
      final prefs = await SharedPreferences.getInstance();
      final String? historialString = prefs.getString('historial');

      if (historialString == null || historialString.isEmpty) {
        print('No hay historial de compras guardado');
        _historialCompras = [];
        notifyListeners();
        return;
      }

      try {
        print('Decodificando historial JSON...');
        final List<dynamic> historialJson = jsonDecode(historialString);
        print('Se encontraron ${historialJson.length} compras en el historial');

        // Procesar cada compra
        List<Compra> comprasCargadas = [];

        for (int i = 0; i < historialJson.length; i++) {
          try {
            Map<String, dynamic> compraMap = Map<String, dynamic>.from(
              historialJson[i],
            );

            // Verificar datos de la compra
            if (!compraMap.containsKey('productos') ||
                !compraMap.containsKey('fecha') ||
                !compraMap.containsKey('total')) {
              print('Error: Compra #$i tiene datos incompletos');
              continue;
            }

            // Convertir la fecha
            if (compraMap['fecha'] is! int) {
              print('Error: Formato de fecha inválido en compra #$i');
              continue;
            }

            // Verificar productos
            List productos = compraMap['productos'] as List;
            if (productos.isEmpty) {
              print('Advertencia: Compra #$i no tiene productos');
            } else {
              print('Compra #$i tiene ${productos.length} productos:');
              for (var p in productos) {
                if (p is Map) {
                  print(
                    '  - ${p['nombre'] ?? 'Sin nombre'} (${p['cantidad'] ?? 1}x): \$${p['precio'] ?? 0.0}',
                  );
                }
              }
            }

            // Crear objeto Compra
            Compra compra = Compra.fromMap(compraMap);
            print(
              'Compra #$i cargada: ${compra.productos.length} productos, total: \$${compra.total.toStringAsFixed(2)}',
            );
            comprasCargadas.add(compra);
          } catch (e) {
            print('Error al procesar compra #$i: $e');
          }
        }

        _historialCompras = comprasCargadas;
        print('Historial cargado con ${_historialCompras.length} compras');

        if (_historialCompras.isNotEmpty &&
            _historialCompras.first.productos.isNotEmpty) {
          print(
            'Última compra: ${_historialCompras.first.productos.length} productos',
          );
          for (var p in _historialCompras.first.productos) {
            print('  - ${p.nombre} (${p.cantidad}x): \$${p.precio}');
          }
        }

        notifyListeners();
      } catch (e) {
        print('Error al decodificar JSON del historial: $e');
      }
    } catch (e) {
      print('Error al cargar el historial: $e');
    }
  }

  // Método para guardar el carrito en SharedPreferences
  Future<void> _guardarCarrito() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Convertimos los productos a mapas
      final List<Map<String, dynamic>> productosMap = _productos
          .map((p) => p.toMap())
          .toList();

      // Verificamos que la lista no esté vacía
      if (productosMap.isEmpty) {
        print('Guardando carrito vacío');
      } else {
        print('Guardando carrito con ${productosMap.length} productos');
        for (var p in productosMap) {
          print('  - ${p['nombre']} (${p['cantidad']}): \$${p['precio']}');
        }
      }

      // Codificamos a JSON y guardamos
      final String carritoString = jsonEncode(productosMap);
      await prefs.setString('carrito', carritoString);
      print('Carrito guardado correctamente en SharedPreferences');
    } catch (e) {
      print('Error al guardar el carrito: $e');
    }
  }

  // Método para agregar un producto al carrito
  void agregarProducto(Producto producto) {
    try {
      print(
        'Intentando agregar producto: ${producto.nombre} con ID: ${producto.id}',
      );

      // Verificar si el producto ya está en el carrito
      final index = _productos.indexWhere((item) => item.id == producto.id);

      if (index >= 0) {
        print('Producto ya existe en el carrito, incrementando cantidad');
        // Si ya existe, incrementar la cantidad
        _productos[index].cantidad += 1;
      } else {
        print('Añadiendo nuevo producto al carrito');
        // Si no existe, añadirlo
        _productos.add(producto);
      }

      print(
        'Carrito actualizado. Total productos: ${_productos.length}, Total items: $cantidadProductos',
      );
      notifyListeners();
      _guardarCarrito();
    } catch (e) {
      print('Error al agregar producto al carrito: $e');
    }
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
      print('Iniciando proceso de compra...');
      print('Productos en el carrito antes de la compra: ${_productos.length}');

      // Crear una copia profunda de los productos actuales
      List<Producto> productosCopia = [];
      for (var producto in _productos) {
        productosCopia.add(
          Producto(
            id: producto.id,
            nombre: producto.nombre,
            precio: producto.precio,
            cantidad: producto.cantidad,
            imagen: producto.imagen,
            descripcion: producto.descripcion,
          ),
        );
      }

      print('Productos copiados para la compra: ${productosCopia.length}');
      for (var p in productosCopia) {
        print('  - ${p.nombre} (${p.cantidad}x): \$${p.precio}');
      }

      // Calcular el total antes de crear la compra
      double totalCompra = productosCopia.fold(
        0,
        (sum, p) => sum + (p.precio * p.cantidad),
      );
      print('Total calculado: \$${totalCompra.toStringAsFixed(2)}');

      // Crear una nueva compra
      final compra = Compra(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        productos: productosCopia,
        fecha: DateTime.now(),
        total: totalCompra,
      );

      print(
        'Compra creada con ID: ${compra.id}, total: \$${compra.total.toStringAsFixed(2)}',
      );
      print('La compra tiene ${compra.productos.length} productos');

      // Guardar la compra en el historial
      final prefs = await SharedPreferences.getInstance();

      // Leer historial existente
      final String historialString = prefs.getString('historial') ?? '[]';
      final List<dynamic> historialJson = jsonDecode(historialString);
      print('Historial actual tiene ${historialJson.length} compras');

      // Convertir la compra a mapa y verificar sus datos
      final compraMap = compra.toMap();
      print('Compra serializada: ${compraMap["productos"].length} productos');

      // Añadir la nueva compra al inicio del historial
      historialJson.insert(0, compraMap);

      // Guardar el historial actualizado
      final String nuevoHistorialString = jsonEncode(historialJson);
      await prefs.setString('historial', nuevoHistorialString);
      print('Historial guardado en SharedPreferences');

      // Actualizar la lista local de historial
      _historialCompras.insert(0, compra);
      print('Historial local actualizado: ${_historialCompras.length} compras');

      // Vaciar el carrito después de la compra
      _productos.clear();
      notifyListeners();
      _guardarCarrito();
      print('Carrito vaciado después de la compra');
    } catch (e) {
      print('Error al realizar la compra: $e');
    }
  }
}
