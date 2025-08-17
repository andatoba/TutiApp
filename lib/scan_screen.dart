import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'services/classification_service.dart';
import 'services/carrito_service.dart';
import 'models/producto.dart';

// Frame 5: Pantalla de escaneo de productos
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  _ScanScreenState createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  // Colores corporativos
  static const Color colorAzul = Color(0xFF0F0E9F);
  static const Color colorAmarillo = Color(0xFFF7EB10);

  // Controladores para los campos de texto
  final TextEditingController _productoController = TextEditingController();
  final TextEditingController _precioController = TextEditingController();

  // Variables para la cámara y la clasificación
  File? _image;
  final ImagePicker _picker = ImagePicker();
  String _result = '';
  bool _isLoading = false;
  bool _isCameraActive = false;
  final ClassificationService _classificationService = ClassificationService();

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  Future<void> _initializeService() async {
    // Inicializamos el servicio de clasificación
    // Ahora dejaremos que el servicio cargue las etiquetas desde el archivo labels.txt
    bool modelLoaded = await _classificationService.initialize(
      customLabels:
          [], // Dejamos vacío para usar las etiquetas del archivo labels.txt
    );

    if (!modelLoaded) {
      print(
        'Error cargando modelo - verificar model_unquant.tflite en assets/models/',
      );
      // Mostramos un toast informativo
      Fluttertoast.showToast(
        msg:
            "Modo de demostración activado - Usando simulación de clasificación",
        toastLength: Toast.LENGTH_LONG,
        backgroundColor: Colors.orange,
        textColor: Colors.white,
      );
    } else {
      print(
        'Modelo cargado exitosamente - Listo para clasificación de productos',
      );
      Fluttertoast.showToast(
        msg: "Modelo de clasificación listo",
        toastLength: Toast.LENGTH_SHORT,
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
    }
  }

  Future<void> _requestPermissions() async {
    Map<Permission, PermissionStatus> permissions = await [
      Permission.camera,
      Permission.storage,
    ].request();

    bool allGranted = permissions.values.every((status) => status.isGranted);
    if (!allGranted) {
      Fluttertoast.showToast(
        msg: "Se requieren permisos para usar la cámara",
        toastLength: Toast.LENGTH_LONG,
      );
    }
  }

  @override
  void dispose() {
    // Limpieza de controladores
    _productoController.dispose();
    _precioController.dispose();
    _classificationService.dispose();
    super.dispose();
  }

  // Método para activar la cámara y tomar una foto
  Future<void> _getImageFromCamera() async {
    await _requestPermissions();

    setState(() {
      _isCameraActive = true;
    });

    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _image = File(image.path);
        _isCameraActive = false; // Desactivamos la vista de cámara activa
      });
      await _classifyImage();
    } else {
      setState(() {
        _isCameraActive = false; // Desactivamos si se canceló
      });
    }
  }

  // Método para seleccionar una imagen de la galería
  Future<void> _getImageFromGallery() async {
    await _requestPermissions();

    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _image = File(image.path);
      });
      await _classifyImage();
    }
  }

  // Método para clasificar la imagen
  Future<void> _classifyImage() async {
    if (_image == null) return;

    setState(() {
      _isLoading = true;
      _result = '';
    });

    try {
      ClassificationResult result = await _classificationService.classifyImage(
        _image!,
      );

      setState(() {
        if (result.hasError) {
          _result = result.error!;
        } else {
          _result = result.toString();

          // Si hay resultados, llenamos automáticamente el campo de producto
          if (result.classifications.isNotEmpty) {
            final topProduct = result.classifications[0]['label'] as String;
            _productoController.text = topProduct;

            // Obtenemos el precio real del producto
            double precioReal = _obtenerPrecioReal(topProduct.toLowerCase());
            _precioController.text = '\$${precioReal.toStringAsFixed(2)}';
          }
        }
        _isLoading = false;
      });

      Fluttertoast.showToast(
        msg: result.hasError
            ? "Error en clasificación"
            : "Producto identificado exitosamente",
        toastLength: Toast.LENGTH_SHORT,
      );
    } catch (e) {
      setState(() {
        _result = 'Error en la clasificación: $e';
        _isLoading = false;
      });
    }
  }

  // Método para limpiar la imagen y resultados
  void _clearImage() {
    setState(() {
      _image = null;
      _result = '';
    });
  }

  // Método para obtener el precio real basado en el nombre del producto
  double _obtenerPrecioReal(String nombre) {
    // Normalizar el nombre
    final nombreNormalizado = nombre.toLowerCase().trim();

    // Mapeo de precios reales
    final Map<String, double> precios = {
      'cereal': 0.15,
      'chifle': 0.79,
      'pan': 0.79,
      'sal': 0.29,
      'azucar': 0.85,
      'azúcar': 0.85,
      'tostito': 1.59,
      'aceite': 1.69,
      'barquillo': 0.99,
    };

    // Buscar el precio en el mapeo
    if (precios.containsKey(nombreNormalizado)) {
      return precios[nombreNormalizado]!;
    }

    // Si no se encuentra, usamos un precio predeterminado
    return 0.99;
  }

  // Método para obtener la ruta de imagen segura basada en el nombre del producto
  String _obtenerRutaImagenSegura(String nombre) {
    // Normalizar el nombre
    final nombreNormalizado = nombre.toLowerCase().trim();

    // Mapeo de nombres de productos a nombres de archivos
    final Map<String, String> nombresArchivos = {
      'aceite': 'aceite',
      'cereal': 'cereal',
      'chifle':
          'chifle', // Según el pubspec.yaml es 'chifle.jpeg' no 'chifles.jpeg'
      'pan': 'pan',
      'sal': 'sal',
      'azucar': 'azucar',
      'azúcar': 'azucar',
      'tostito': 'tostito',
      'barquillo': 'barquillo',
    };

    // Usamos el mapeo para obtener el nombre del archivo correcto
    if (nombresArchivos.containsKey(nombreNormalizado)) {
      return 'assets/productos/${nombresArchivos[nombreNormalizado]}.jpeg';
    }

    // Si no hay coincidencia, usamos una imagen genérica
    return 'assets/productos/aceite.jpeg';
  }

  @override
  Widget build(BuildContext context) {
    // Obtenemos el tamaño de la pantalla para hacer el diseño adaptable
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Título de la pantalla con logo
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    border: Border.all(color: colorAzul, width: 2),
                    borderRadius: BorderRadius.circular(8),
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
                        'Escanear Producto',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Área de la cámara
                Container(
                  height: screenSize.height * 0.4,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorAzul, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Column(
                      children: [
                        // Título del área de escaneo
                        Container(
                          padding: const EdgeInsets.all(12),
                          width: double.infinity,
                          color: colorAzul,
                          child: const Text(
                            'Capturar imagen',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        // Área de visualización de la imagen
                        Expanded(
                          child: _isCameraActive
                              ? Center(
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      colorAmarillo,
                                    ),
                                    backgroundColor: colorAzul.withOpacity(0.3),
                                  ),
                                )
                              : Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Muestra la imagen si existe
                                    if (_image != null)
                                      Image.file(
                                        _image!,
                                        fit: BoxFit.contain,
                                        width: double.infinity,
                                        height: double.infinity,
                                      )
                                    else
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // Usamos la imagen camara.png en lugar del icono
                                          Image.asset(
                                            'assets/camara.png',
                                            width: 80,
                                            height: 80,
                                            // No aplicamos color para mantener el diseño original
                                          ),
                                          const SizedBox(height: 16),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 20.0,
                                            ),
                                            child: Text(
                                              'Toma una foto o selecciona una imagen',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color: colorAzul,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                    // Muestra un indicador de carga si está procesando
                                    if (_isLoading)
                                      Container(
                                        color: Colors.black.withOpacity(0.5),
                                        child: Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              CircularProgressIndicator(
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(colorAmarillo),
                                              ),
                                              const SizedBox(height: 16),
                                              const Text(
                                                'Analizando imagen...',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                        ),

                        // Botones para tomar foto, seleccionar de galería y limpiar
                        Container(
                          padding: const EdgeInsets.all(8),
                          color: colorAmarillo.withOpacity(0.2),
                          child: Wrap(
                            spacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              ElevatedButton(
                                onPressed: _getImageFromCamera,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colorAzul,
                                  foregroundColor: colorAmarillo,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      'assets/camara.png',
                                      width: 18,
                                      height: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    const Text('Cámara'),
                                  ],
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: _getImageFromGallery,
                                icon: const Icon(Icons.photo, size: 18),
                                label: const Text('Galería'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colorAzul,
                                  foregroundColor: colorAmarillo,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                              ),
                              if (_image != null)
                                ElevatedButton.icon(
                                  onPressed: _clearImage,
                                  icon: const Icon(Icons.delete, size: 18),
                                  label: const Text('Limpiar'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red[700],
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Área de resultado del análisis
                if (_result.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 16),
                    padding: const EdgeInsets.all(12),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: colorAmarillo.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colorAmarillo, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Resultado:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: colorAzul,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _result,
                          style: TextStyle(fontSize: 14, color: colorAzul),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 16),

                // Formulario para los datos del producto
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorAzul),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Información del Producto',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colorAzul,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Campo de nombre del producto
                      TextField(
                        controller: _productoController,
                        decoration: InputDecoration(
                          labelText: 'Nombre del Producto',
                          labelStyle: TextStyle(color: colorAzul),
                          prefixIcon: Icon(
                            Icons.shopping_basket,
                            color: colorAzul,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: colorAzul.withOpacity(0.5),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: colorAzul, width: 2),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Campo de precio
                      TextField(
                        controller: _precioController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Precio',
                          labelStyle: TextStyle(color: colorAzul),
                          prefixIcon: Icon(
                            Icons.attach_money,
                            color: colorAzul,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: colorAzul.withOpacity(0.5),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: colorAzul, width: 2),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Botón para agregar a la lista
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _productoController.text.isNotEmpty
                              ? () {
                                  // Crear un producto con los datos actuales
                                  final nombre = _productoController.text;

                                  // Obtener el precio real del producto
                                  final precio = _obtenerPrecioReal(
                                    nombre.toLowerCase(),
                                  );

                                  // Generar un ID basado en el nombre del producto para identificarlo únicamente
                                  String productId =
                                      'producto_${nombre.toLowerCase().replaceAll(' ', '_')}';

                                  // Crear el producto con el constructor estándar
                                  final producto = Producto(
                                    id: productId, // ID basado en el nombre para que sea consistente
                                    nombre: nombre,
                                    precio: precio,
                                    imagen: _obtenerRutaImagenSegura(
                                      nombre.toLowerCase(),
                                    ),
                                  );

                                  // Añadir al carrito
                                  final carritoService =
                                      Provider.of<CarritoService>(
                                        context,
                                        listen: false,
                                      );
                                  carritoService.agregarProducto(producto);

                                  // Mostrar mensaje con precio real
                                  Fluttertoast.showToast(
                                    msg:
                                        "Producto agregado al carrito: \$${precio.toStringAsFixed(2)}",
                                    toastLength: Toast.LENGTH_SHORT,
                                  );

                                  // Limpiar campos
                                  setState(() {
                                    _productoController.clear();
                                    _precioController.clear();
                                    _image = null;
                                    _result = '';
                                  });
                                }
                              : null, // Desactivamos si no hay producto
                          icon: const Icon(Icons.add_shopping_cart),
                          label: const Text('Agregar a la Lista'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorAzul,
                            foregroundColor: colorAmarillo,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            disabledBackgroundColor: Colors.grey[400],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Botón para regresar al menú
                Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: 160, // Ancho fijo para evitar desbordamiento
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
                          vertical: 10,
                          horizontal: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20), // Espacio adicional al final
              ],
            ),
          ),
        ),
      ),

      // Botón del carrito en la esquina superior derecha
      floatingActionButton: Positioned(
        top: 16,
        right: 16,
        child: Consumer<CarritoService>(
          builder: (context, carritoService, child) {
            return Stack(
              children: [
                FloatingActionButton(
                  mini: true,
                  backgroundColor: colorAzul,
                  onPressed: () {
                    Navigator.pushNamed(context, '/carrito');
                  },
                  child: Icon(Icons.shopping_cart, color: colorAmarillo),
                ),
                if (carritoService.cantidadProductos > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: colorAmarillo,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${carritoService.cantidadProductos}',
                        style: TextStyle(
                          color: colorAzul,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
