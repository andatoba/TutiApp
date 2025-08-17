import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/carrito_service.dart';
import 'services/accesibilidad_service.dart'; // Importar el servicio de accesibilidad
import 'models/producto.dart';
import 'package:fluttertoast/fluttertoast.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  _CatalogoScreenState createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  // Colores corporativos
  static const Color colorAzul = Color(0xFF0F0E9F);
  static const Color colorAmarillo = Color(0xFFF7EB10);

  // Lista de productos con sus precios REALES
  final List<Map<String, dynamic>> _productos = [
    {
      'nombre': 'Cereal',
      'precio': 0.15,
      'imagen': 'assets/productos/cereal.jpeg',
    },
    {
      'nombre': 'Chifle',
      'precio': 0.79,
      'imagen': 'assets/productos/chifle.jpeg',
    },
    {'nombre': 'Pan', 'precio': 0.79, 'imagen': 'assets/productos/pan.jpeg'},
    {'nombre': 'Sal', 'precio': 0.29, 'imagen': 'assets/productos/sal.jpeg'},
    {
      'nombre': 'Azúcar',
      'precio': 0.85,
      'imagen': 'assets/productos/azucar.jpeg',
    },
    {
      'nombre': 'Tostito',
      'precio': 1.59,
      'imagen': 'assets/productos/tostito.jpeg',
    },
    {
      'nombre': 'Aceite',
      'precio': 1.69,
      'imagen': 'assets/productos/aceite.jpeg',
    },
    {
      'nombre': 'Barquillo',
      'precio': 0.99,
      'imagen': 'assets/productos/barquillo.jpeg',
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Obtén el servicio de accesibilidad
    final acceService = Provider.of<AccesibilidadService>(context);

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
                    'Catálogo',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const Spacer(),
                  // Botones de accesibilidad
                  IconButton(
                    icon: Icon(
                      acceService.ttsEnabled
                          ? Icons.volume_up
                          : Icons.volume_off,
                      color: colorAzul,
                    ),
                    onPressed: () {
                      acceService.toggleTts();
                      if (acceService.ttsEnabled) {
                        acceService.speak("Texto a voz activado");
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Texto a voz desactivado'),
                          ),
                        );
                      }
                    },
                  ),
                  IconButton(
                    icon: Icon(
                      acceService.highContrast
                          ? Icons.contrast
                          : Icons.contrast_outlined,
                      color: colorAzul,
                    ),
                    onPressed: () {
                      acceService.toggleHighContrast();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            acceService.highContrast
                                ? 'Alto contraste activado'
                                : 'Alto contraste desactivado',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Lista de productos
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 16,
                ),
                itemCount: _productos.length,
                itemBuilder: (context, index) {
                  final producto = _productos[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: acceService.highContrast
                          ? Colors.black
                          : colorAmarillo.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: colorAmarillo.withOpacity(0.5),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          offset: const Offset(0, 2),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/productos/${producto['nombre'].toLowerCase()}.jpeg',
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
                                  producto['nombre']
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
                      title: Text(
                        producto['nombre'],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: acceService.highContrast
                              ? Colors.white
                              : colorAzul,
                        ),
                      ),
                      subtitle: Text(
                        'Precio unitario',
                        style: TextStyle(
                          color: acceService.highContrast
                              ? Colors.grey[300]
                              : Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: colorAmarillo,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '\$${producto['precio'].toStringAsFixed(2)}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colorAzul,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Icon(
                              Icons.add_shopping_cart,
                              color: acceService.highContrast
                                  ? Colors.white
                                  : colorAzul,
                            ),
                            onPressed: () {
                              // Si texto a voz está activado, anunciar la acción
                              if (acceService.ttsEnabled) {
                                acceService.speak(
                                  "${producto['nombre']} añadido al carrito, precio ${producto['precio']} dólares",
                                );
                              }

                              // Añadir al carrito
                              final carritoService =
                                  Provider.of<CarritoService>(
                                    context,
                                    listen: false,
                                  );

                              // Generar un ID basado en el nombre del producto para identificarlo únicamente
                              String productId =
                                  'producto_${producto['nombre'].toString().toLowerCase().replaceAll(' ', '_')}';

                              carritoService.agregarProducto(
                                Producto(
                                  id: productId,
                                  nombre: producto['nombre'],
                                  precio: producto['precio'],
                                  imagen: producto['imagen'],
                                ),
                              );

                              // Mostrar mensaje
                              Fluttertoast.showToast(
                                msg: "${producto['nombre']} añadido al carrito",
                                toastLength: Toast.LENGTH_SHORT,
                                backgroundColor: colorAzul,
                                textColor: Colors.white,
                              );
                            },
                          ),
                        ],
                      ),
                      onTap: () {
                        // Describir el producto cuando se toca
                        if (acceService.ttsEnabled) {
                          acceService.speak(
                            "${producto['nombre']}, precio: ${producto['precio']} dólares. Toca el botón de carrito para añadir.",
                          );
                        }
                      },
                    ),
                  );
                },
              ),
            ),

            // Botones de navegación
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
              child: Row(
                children: [
                  // Botón para volver al menú
                  Expanded(
                    flex: 1,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (acceService.ttsEnabled) {
                          acceService.speak("Volviendo al menú principal");
                        }
                        Navigator.pushReplacementNamed(context, '/menu');
                      },
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: const Text('Volver al Menú'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorAzul,
                        foregroundColor: colorAmarillo,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Botón para ir al carrito
                  Expanded(
                    flex: 1,
                    child: Consumer<CarritoService>(
                      builder: (context, carritoService, child) {
                        return ElevatedButton.icon(
                          onPressed: () {
                            if (acceService.ttsEnabled) {
                              acceService.speak("Abriendo carrito de compras");
                            }
                            Navigator.pushNamed(context, '/carrito');
                          },
                          icon: Stack(
                            children: [
                              const Icon(Icons.shopping_cart, size: 18),
                              if (carritoService.cantidadProductos > 0)
                                Positioned(
                                  right: -2,
                                  top: -2,
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: colorAmarillo,
                                      shape: BoxShape.circle,
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 12,
                                      minHeight: 12,
                                    ),
                                    child: Text(
                                      '${carritoService.cantidadProductos}',
                                      style: TextStyle(
                                        color: colorAzul,
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          label: const Text('Carrito'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorAzul,
                            foregroundColor: colorAmarillo,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      // Botón flotante circular amarillo en la esquina inferior izquierda
      floatingActionButton: Container(
        width: 50,
        height: 50,
        margin: const EdgeInsets.only(bottom: 70, left: 20),
        decoration: BoxDecoration(shape: BoxShape.circle, color: colorAmarillo),
        child: IconButton(
          icon: Icon(Icons.search, color: colorAzul, size: 28),
          onPressed: () {
            if (acceService.ttsEnabled) {
              acceService.speak("Búsqueda de productos");
            }
          },
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }
}
