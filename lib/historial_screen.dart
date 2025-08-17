import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/carrito_service.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  _HistorialScreenState createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  // Colores corporativos
  static const Color colorAzul = Color(0xFF0F0E9F);
  static const Color colorAmarillo = Color(0xFFF7EB10);

  @override
  void initState() {
    super.initState();
    // Cargar el historial al iniciar la pantalla
    Future.microtask(() async {
      print('Pantalla de historial: Cargando historial de compras...');
      await Provider.of<CarritoService>(
        context,
        listen: false,
      ).cargarHistorial();

      // Verificar que se haya cargado correctamente
      final historial = Provider.of<CarritoService>(
        context,
        listen: false,
      ).historialCompras;
      if (historial.isNotEmpty) {
        print('Historial cargado con éxito: ${historial.length} compras');
        if (historial.first.productos.isNotEmpty) {
          print('Última compra: ${historial.first.fecha.toString()}');
          print('Productos en la última compra:');
          for (var p in historial.first.productos) {
            print('  - ${p.nombre} (${p.cantidad}x): \$${p.precio}');
          }
        }
      } else {
        print('No hay compras en el historial');
      }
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
                    'Historial de Compras',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),

            // Contenido del historial
            Expanded(
              child: Consumer<CarritoService>(
                builder: (context, carritoService, child) {
                  final historial = carritoService.historialCompras;

                  if (historial.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history,
                            size: 80,
                            color: colorAzul.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No hay compras recientes',
                            style: TextStyle(
                              fontSize: 18,
                              color: colorAzul,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tus compras aparecerán aquí',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // Mostrar solo la última compra
                  final ultimaCompra = historial.first;

                  return Column(
                    children: [
                      // Información de la compra
                      Container(
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorAmarillo.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: colorAzul),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Última compra',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: colorAzul,
                                  ),
                                ),
                                Text(
                                  ultimaCompra.fechaFormateada,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                            Divider(color: colorAzul),
                            const SizedBox(height: 8),
                            Text(
                              'Total: \$${ultimaCompra.total.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: colorAzul,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Lista de productos de la compra
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: ultimaCompra.productos.length,
                          itemBuilder: (context, index) {
                            final producto = ultimaCompra.productos[index];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: colorAmarillo.withOpacity(0.5),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 2,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: ListTile(
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: Image.asset(
                                    _obtenerRutaImagenSegura(producto.nombre),
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        width: 50,
                                        height: 50,
                                        color: colorAzul.withOpacity(0.1),
                                        child: Icon(
                                          Icons.shopping_basket,
                                          color: colorAzul,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                title: Text(
                                  producto.nombre,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  'Cantidad: ${producto.cantidad}',
                                ),
                                trailing: Text(
                                  '\$${producto.subtotal.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: colorAzul,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // Botón para volver al menú
            Container(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/menu');
                },
                icon: const Icon(Icons.arrow_back),
                label: const Text('Volver al Menú'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorAzul,
                  foregroundColor: colorAmarillo,
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 24,
                  ),
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Método para obtener la ruta de la imagen de forma segura
  String _obtenerRutaImagenSegura(String nombre) {
    print('Buscando imagen para producto: "$nombre"');

    // Si el nombre viene vacío o es nulo
    if (nombre.isEmpty) {
      print('Nombre de producto vacío, usando imagen genérica');
      return 'assets/productos/cereal.jpeg';
    }

    // Mapeo de nombres de productos a nombres de archivos
    final Map<String, String> nombresArchivos = {
      'aceite': 'aceite',
      'cereal': 'cereal',
      'chifle': 'chifle',
      'pan': 'pan',
      'sal': 'sal',
      'azucar': 'azucar',
      'azúcar': 'azucar',
      'tostito': 'tostito',
      'barquillo': 'barquillo',
      'leche': 'leche',
      'vino': 'vino',
    };

    // Normalizamos el nombre del producto
    final nombreNormalizado = nombre.toLowerCase().trim();
    print('Nombre normalizado: "$nombreNormalizado"');

    // Intentamos encontrar coincidencia parcial si no hay exacta
    String? coincidencia;

    // Usamos el mapeo para obtener el nombre del archivo correcto
    if (nombresArchivos.containsKey(nombreNormalizado)) {
      coincidencia = nombresArchivos[nombreNormalizado];
    } else {
      // Buscar coincidencia parcial
      for (var key in nombresArchivos.keys) {
        if (nombreNormalizado.contains(key)) {
          coincidencia = nombresArchivos[key];
          print('Encontrada coincidencia parcial: $key');
          break;
        }
      }
    }

    if (coincidencia != null) {
      print('Usando imagen: assets/productos/$coincidencia.jpeg');
      return 'assets/productos/$coincidencia.jpeg';
    }

    // Si no hay coincidencia, usamos una imagen genérica
    print('No se encontró imagen, usando genérica');
    return 'assets/productos/cereal.jpeg';
  }
}
