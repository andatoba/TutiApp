import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/carrito_service.dart';
import 'package:fluttertoast/fluttertoast.dart';

class CarritoScreen extends StatefulWidget {
  const CarritoScreen({super.key});

  @override
  _CarritoScreenState createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  // Colores corporativos
  static const Color colorAzul = Color(0xFF0F0E9F);
  static const Color colorAmarillo = Color(0xFFF7EB10);

  @override
  void initState() {
    super.initState();
    // Cargar el carrito cuando se inicie la pantalla
    Future.microtask(() {
      Provider.of<CarritoService>(context, listen: false).cargarCarrito();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Encabezado con logo
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colorAzul, width: 2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorAzul,
                      border: Border.all(color: colorAmarillo, width: 3),
                    ),
                    child: Center(
                      child: Text(
                        'TuTi',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colorAmarillo,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Carrito de Compras',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),

            // Contenido del carrito
            Expanded(
              child: Consumer<CarritoService>(
                builder: (context, carritoService, child) {
                  if (carritoService.productos.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shopping_cart_outlined,
                            size: 80,
                            color: colorAzul.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Tu carrito está vacío',
                            style: TextStyle(
                              fontSize: 18,
                              color: colorAzul,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Agrega productos desde la sección de escaneo',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pushReplacementNamed(context, '/scan');
                            },
                            icon: const Icon(Icons.qr_code_scanner),
                            label: const Text('Ir a escanear productos'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorAzul,
                              foregroundColor: colorAmarillo,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: carritoService.productos.length,
                    itemBuilder: (context, index) {
                      final producto = carritoService.productos[index];

                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: colorAmarillo.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: colorAmarillo.withOpacity(0.5),
                            width: 1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Imagen del producto
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
                                  _obtenerRutaImagenSegura(producto.nombre),
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 60,
                                      height: 60,
                                      color: colorAzul.withOpacity(0.1),
                                      child: Center(
                                        child: Text(
                                          producto.nombre
                                              .substring(0, 1)
                                              .toUpperCase(),
                                          style: TextStyle(
                                            color: colorAzul,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 24,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Información del producto
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      producto.nombre,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: colorAzul,
                                        fontSize: 16,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          '\$${producto.precio.toStringAsFixed(2)} × ${producto.cantidad}',
                                          style: const TextStyle(
                                            color: Colors.black87,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      'Subtotal: \$${producto.subtotal.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Controles de cantidad
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Botón para disminuir cantidad
                                  IconButton(
                                    icon: Icon(
                                      Icons.remove_circle_outline,
                                      color: colorAzul,
                                    ),
                                    padding: const EdgeInsets.all(4),
                                    constraints: const BoxConstraints(),
                                    iconSize: 22,
                                    onPressed: () {
                                      carritoService.actualizarCantidad(
                                        index,
                                        producto.cantidad - 1,
                                      );
                                    },
                                  ),
                                  // Cantidad
                                  Text(
                                    '${producto.cantidad}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  // Botón para aumentar cantidad
                                  IconButton(
                                    icon: Icon(
                                      Icons.add_circle_outline,
                                      color: colorAzul,
                                    ),
                                    padding: const EdgeInsets.all(4),
                                    constraints: const BoxConstraints(),
                                    iconSize: 22,
                                    onPressed: () {
                                      carritoService.actualizarCantidad(
                                        index,
                                        producto.cantidad + 1,
                                      );
                                    },
                                  ),
                                  // Botón para eliminar
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                    ),
                                    padding: const EdgeInsets.all(4),
                                    constraints: const BoxConstraints(),
                                    iconSize: 22,
                                    onPressed: () {
                                      carritoService.eliminarProducto(index);
                                      Fluttertoast.showToast(
                                        msg: "Producto eliminado del carrito",
                                        toastLength: Toast.LENGTH_SHORT,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // Resumen y botón de pago
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Consumer<CarritoService>(
                builder: (context, carritoService, child) {
                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total a pagar:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: colorAzul,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              border: Border.all(color: colorAzul),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '\$${carritoService.total.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: colorAzul,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          // Botón para volver al menú
                          Expanded(
                            flex: 1,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.pushReplacementNamed(
                                  context,
                                  '/menu',
                                );
                              },
                              icon: const Icon(Icons.arrow_back, size: 18),
                              label: const Text('Volver al Menú'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorAzul,
                                foregroundColor: colorAmarillo,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Botón para pagar
                          Expanded(
                            flex: 1,
                            child: ElevatedButton.icon(
                              onPressed: carritoService.productos.isEmpty
                                  ? null
                                  : () {
                                      _mostrarDialogoPago(
                                        context,
                                        carritoService,
                                      );
                                    },
                              icon: const Icon(Icons.payment),
                              label: const Text('Pagar'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorAzul,
                                foregroundColor: colorAmarillo,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                disabledBackgroundColor: Colors.grey[400],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Método para obtener la ruta de la imagen de forma segura
  String _obtenerRutaImagenSegura(String nombre) {
    // Mapeo de nombres de productos a nombres de archivos
    final Map<String, String> nombresArchivos = {
      'aceite': 'aceite',
      'cereal': 'cereal',
      'chifle': 'chifle', // Según el pubspec.yaml
      'pan': 'pan',
      'sal': 'sal',
      'azucar': 'azucar',
      'azúcar': 'azucar',
      'tostito': 'tostito',
      'barquillo': 'barquillo',
    };

    // Normalizamos el nombre del producto
    final nombreNormalizado = nombre.toLowerCase().trim();

    // Usamos el mapeo para obtener el nombre del archivo correcto
    if (nombresArchivos.containsKey(nombreNormalizado)) {
      return 'assets/productos/${nombresArchivos[nombreNormalizado]}.jpeg';
    }

    // Si no hay coincidencia, usamos una imagen genérica
    return 'assets/productos/aceite.jpeg';
  }

  void _mostrarDialogoPago(
    BuildContext context,
    CarritoService carritoService,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Confirmar Pago',
            style: TextStyle(color: colorAzul, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('¿Estás seguro que deseas realizar el pago?'),
              const SizedBox(height: 8),
              Text(
                'Total: \$${carritoService.total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                'Cancelar',
                style: TextStyle(color: Colors.grey[700]),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                // Proceso de pago simulado
                Navigator.pop(context);

                // Guardar la compra en el historial antes de vaciar el carrito
                carritoService
                    .realizarCompra(); // Usar este método en lugar de vaciarCarrito()

                // Mostrar mensaje de éxito
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('¡Pago realizado con éxito!'),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 3),
                  ),
                );

                // Volver al menú
                Future.delayed(const Duration(seconds: 2), () {
                  Navigator.pushReplacementNamed(context, '/menu');
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colorAzul,
                foregroundColor: colorAmarillo,
              ),
              child: Text('Confirmar Pago'),
            ),
          ],
        );
      },
    );
  }
}
