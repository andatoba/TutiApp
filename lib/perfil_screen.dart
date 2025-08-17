import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  _PerfilScreenState createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  // Colores corporativos
  static const Color colorAzul = Color(0xFF0F0E9F);
  static const Color colorAmarillo = Color(0xFFF7EB10);

  // Datos del usuario
  String _nombreUsuario = 'Usuario';
  String _correo = 'usuario@example.com';

  @override
  void initState() {
    super.initState();
    _cargarDatosUsuario();
  }

  Future<void> _cargarDatosUsuario() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Intentamos cargar el nombre de usuario guardado
      final nombreGuardado = prefs.getString('usuario');
      if (nombreGuardado != null && nombreGuardado.isNotEmpty) {
        setState(() {
          _nombreUsuario = nombreGuardado;
          // Crear un correo basado en el nombre de usuario
          _correo =
              '${nombreGuardado.toLowerCase().replaceAll(' ', '.')}@tuti.com';
        });
      }
    } catch (e) {
      print('Error al cargar datos del usuario: $e');
    }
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
                    'Mi Perfil',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                children: [
                  const SizedBox(height: 40),

                  // Avatar y nombre de usuario
                  Center(
                    child: Column(
                      children: [
                        // Avatar (imagen de perfil circular)
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colorAmarillo.withOpacity(0.2),
                            border: Border.all(color: colorAzul, width: 4),
                          ),
                          child: Center(
                            child: Text(
                              _obtenerIniciales(_nombreUsuario),
                              style: TextStyle(
                                fontSize: 60,
                                fontWeight: FontWeight.bold,
                                color: colorAzul,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Nombre de usuario
                        Text(
                          _nombreUsuario,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: colorAzul,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Correo electrónico
                        Text(
                          _correo,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Información del perfil
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _crearItemPerfil(
                          icono: Icons.person,
                          titulo: 'Datos Personales',
                          subtitulo: 'Nombre, dirección, teléfono',
                        ),
                        const Divider(height: 1),
                        _crearItemPerfil(
                          icono: Icons.credit_card,
                          titulo: 'Métodos de Pago',
                          subtitulo: 'Tarjetas, efectivo',
                        ),
                        const Divider(height: 1),
                        _crearItemPerfil(
                          icono: Icons.location_on,
                          titulo: 'Direcciones',
                          subtitulo: 'Entrega de productos',
                        ),
                        const Divider(height: 1),
                        _crearItemPerfil(
                          icono: Icons.settings,
                          titulo: 'Configuración',
                          subtitulo: 'Privacidad, notificaciones',
                          mostrarFlecha: false,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Estadísticas de compra
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorAmarillo.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colorAmarillo),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estadísticas',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: colorAzul,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _crearEstadistica(
                              valor: '5',
                              etiqueta: 'Compras',
                              icono: Icons.shopping_bag,
                            ),
                            _crearEstadistica(
                              valor: '12',
                              etiqueta: 'Productos',
                              icono: Icons.inventory,
                            ),
                            _crearEstadistica(
                              valor: '\$25.42',
                              etiqueta: 'Total',
                              icono: Icons.attach_money,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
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
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _crearItemPerfil({
    required IconData icono,
    required String titulo,
    required String subtitulo,
    bool mostrarFlecha = true,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: colorAzul.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icono, color: colorAzul),
      ),
      title: Text(
        titulo,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
      subtitle: Text(
        subtitulo,
        style: TextStyle(color: Colors.grey[600], fontSize: 12),
      ),
      trailing: mostrarFlecha
          ? const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey)
          : null,
      onTap: () {
        // Funcionalidad futura
      },
    );
  }

  Widget _crearEstadistica({
    required String valor,
    required String etiqueta,
    required IconData icono,
  }) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(color: colorAzul, shape: BoxShape.circle),
          child: Icon(icono, color: colorAmarillo, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          valor,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: colorAzul,
          ),
        ),
        Text(etiqueta, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
      ],
    );
  }

  // Método para obtener las iniciales del nombre
  String _obtenerIniciales(String nombre) {
    if (nombre.isEmpty) return '';

    List<String> palabras = nombre.split(' ');
    if (palabras.length == 1) {
      return palabras[0][0].toUpperCase();
    } else {
      return (palabras[0][0] + palabras[1][0]).toUpperCase();
    }
  }
}
