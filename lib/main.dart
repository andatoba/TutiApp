import 'package:flutter/material.dart';
import 'dart:async';

import 'package:provider/provider.dart';
import 'scan_screen.dart';
import 'carrito_screen.dart';
import 'services/carrito_service.dart';
import 'services/accesibilidad_service.dart';
import 'catalogo_screen.dart';
import 'historial_screen.dart';
import 'perfil_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CarritoService()),
        ChangeNotifierProvider(create: (_) => AccesibilidadService()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TuTi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF0F0E9F),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F0E9F),
          primary: const Color(0xFF0F0E9F),
          secondary: const Color(0xFFF7EB10),
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => SplashScreen(),
        '/menu': (context) => MenuScreen(),
        '/scan': (context) => ScanScreen(),
        '/carrito': (context) => CarritoScreen(),
        '/catalogo': (context) => CatalogoScreen(),
        '/historial': (context) => HistorialScreen(),
        '/perfil': (context) => PerfilScreen(),
        '/login': (context) => LoginScreen(),
        '/location': (context) => LocationScreen(),
      },
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // Configuración de la animación
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    // Inicia la animación automáticamente
    _animationController.forward();

    // Navegar automáticamente a la pantalla de login después de 3 segundos
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
      );
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0E9F), // Color azul actualizado
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF7EB10), // Color amarillo actualizado
                border: Border.all(color: const Color(0xFFF7EB10), width: 3),
              ),
              child: Center(
                child: Text(
                  'TuTi\nAPP',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F0E9F), // Color azul
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            FadeTransition(
              opacity: _fadeAnimation,
              child: const Text(
                'Bienvenido',
                style: TextStyle(
                  fontSize: 30,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFFF7EB10), // Color amarillo actualizado
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Frame 2: Pantalla de login/inicio de sesión
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String _errorMessage = '';
  bool _isPasswordVisible = false;

  void _login() {
    setState(() {
      // Validar credenciales (admin/admin)
      if (_userController.text == 'admin' &&
          _passwordController.text == 'admin') {
        _errorMessage = '';
        // Navegar a la pantalla de selección de ubicación
        Navigator.pushReplacementNamed(context, '/location');
      } else {
        _errorMessage = 'Usuario o contraseña incorrectos';
      }
    });
  }

  @override
  void dispose() {
    _userController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Color de fondo gris claro
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo TuTi APP
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF0F0E9F), // Color azul actualizado
                      border: Border.all(
                        color: const Color(0xFFF7EB10),
                        width: 3,
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'TuTi\nAPP',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Color(
                            0xFFF7EB10,
                          ), // Color amarillo actualizado
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Mensaje de error si existe
                  if (_errorMessage.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _errorMessage,
                              style: TextStyle(color: Colors.red[700]),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Campo Usuario
                  TextField(
                    controller: _userController,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 15,
                      ),
                      labelText: 'Usuario',
                      hintText: 'Ingrese su usuario',
                      prefixIcon: const Icon(
                        Icons.person,
                        color: Color(0xFF0F0E9F),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Campo Contraseña
                  TextField(
                    controller: _passwordController,
                    obscureText: !_isPasswordVisible,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 15,
                      ),
                      labelText: 'Contraseña',
                      hintText: 'Ingrese su contraseña',
                      prefixIcon: const Icon(
                        Icons.lock,
                        color: Color(0xFF0F0E9F),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isPasswordVisible
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: const Color(0xFF0F0E9F),
                        ),
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Botón Acceder
                  ElevatedButton(
                    onPressed: _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F0E9F),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      minimumSize: const Size(
                        double.infinity,
                        50,
                      ), // Botón de ancho completo
                    ),
                    child: const Text(
                      'Acceder',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Nota de ayuda
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7EB10).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, color: Color(0xFF0F0E9F)),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Use: admin / admin',
                            style: TextStyle(
                              color: Color(0xFF0F0E9F),
                              fontStyle: FontStyle.italic,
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
        ),
      ),
    );
  }
}

// Frame 3: Pantalla de selección de ubicación (según la imagen)
class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  _LocationScreenState createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  String? selectedOption = 'Seleccione una ubicación';
  List<String> currentOptions = ['Seleccione una ubicación'];

  // Listas de opciones para cada zona
  final List<String> opcionesSur = ['Guasmo sur', 'Centenario sur', 'Los rios'];
  final List<String> opcionesNorte = ['Kennedy norte', 'Vergeles', 'Orellana'];
  final List<String> opcionesCentro = [
    'Parque centenario',
    'Calle primero de mayo',
    'Av. Demetrio Aguilera e Isidro Ayora',
  ];

  // Método para actualizar las opciones del dropdown
  void actualizarOpciones(List<String> nuevasOpciones) {
    setState(() {
      currentOptions = nuevasOpciones;
      selectedOption = nuevasOpciones.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo TuTi APP
                Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFF7EB10), // Amarillo
                      border: Border.all(
                        color: const Color(0xFF0F0E9F),
                        width: 3,
                      ), // Borde azul
                    ),
                    child: const Center(
                      child: Text(
                        'TuTi\nAPP',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F0E9F), // Azul
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Texto "Seleccione un local:"
                const Text(
                  'Seleccione un local:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 20),

                // Dropdown con opciones dinámicas
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7EB10), // Amarillo
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Row(
                      children: [
                        Icon(Icons.search, color: Colors.grey[700]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButton<String>(
                            value: selectedOption,
                            icon: Icon(
                              Icons.arrow_drop_down,
                              color: Colors.grey[700],
                            ),
                            isExpanded: true,
                            underline: const SizedBox(),
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 16,
                            ),
                            onChanged: (String? newValue) {
                              setState(() {
                                selectedOption = newValue;
                                // Si se seleccionó una ubicación válida, navegar al menú principal
                                if (selectedOption !=
                                        'Seleccione una ubicación' &&
                                    selectedOption != null) {
                                  // Mostrar mensaje de confirmación
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Ubicación seleccionada: $selectedOption. Cargando menú...',
                                      ),
                                      backgroundColor: const Color(0xFF0F0E9F),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                  // Pequeña pausa antes de navegar para que el usuario vea lo que seleccionó
                                  Future.delayed(
                                    const Duration(milliseconds: 1000),
                                    () {
                                      Navigator.pushReplacementNamed(
                                        context,
                                        '/menu',
                                      );
                                    },
                                  );
                                }
                              });
                            },
                            items: currentOptions.map<DropdownMenuItem<String>>(
                              (String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              },
                            ).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Botón Sur
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      actualizarOpciones(opcionesSur);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Mostrando ubicaciones del Sur'),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F0E9F), // Azul
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Sur',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Botón Norte
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      actualizarOpciones(opcionesNorte);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Mostrando ubicaciones del Norte'),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F0E9F), // Azul
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Norte',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Botón Centro
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      actualizarOpciones(opcionesCentro);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Mostrando ubicaciones del Centro'),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F0E9F), // Azul
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Centro',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),

                // Se ha eliminado el botón Continuar
                // Ahora la aplicación navega automáticamente al seleccionar una ubicación
                const SizedBox(height: 30),

                // Texto informativo
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7EB10).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.info_outline, color: Color(0xFF0F0E9F)),
                        SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            'Seleccione una ubicación para continuar',
                            style: TextStyle(
                              color: Color(0xFF0F0E9F),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Frame 4: Pantalla de menú
class MenuScreen extends StatelessWidget {
  // Colores corporativos
  static const Color colorAzul = Color(0xFF0F0E9F);
  static const Color colorAmarillo = Color(0xFFF7EB10);

  MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Logo y título
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Menú Principal',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '¿Qué deseas hacer hoy?',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Indicador de carrito con contador
                    Consumer<CarritoService>(
                      builder: (context, carritoService, child) {
                        return Stack(
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.shopping_cart,
                                color: colorAzul,
                                size: 30,
                              ),
                              onPressed: () {
                                Navigator.pushNamed(context, '/carrito');
                              },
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
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Opciones del menú
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: [
                    _buildMenuOption(
                      context,
                      'Escanear',
                      Icons.qr_code_scanner,
                      '/scan',
                    ),
                    _buildMenuOption(
                      context,
                      'Catálogo',
                      Icons.category,
                      '/catalogo',
                    ),
                    _buildMenuOption(
                      context,
                      'Carrito',
                      Icons.shopping_cart,
                      '/carrito',
                    ),
                    _buildMenuOption(
                      context,
                      'Historial',
                      Icons.history,
                      '/historial',
                    ),
                    _buildMenuOption(
                      context,
                      'Perfil',
                      Icons.person,
                      '/perfil',
                    ),
                    _buildMenuOption(
                      context,
                      'Cerrar Sesión',
                      Icons.exit_to_app,
                      '/login',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuOption(
    BuildContext context,
    String title,
    IconData icon,
    String route,
  ) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, route);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: colorAzul),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorAzul,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
