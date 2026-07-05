import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:synchronized/synchronized.dart';

// 1. MODELO DE DATOS
class Animal {
  final String nombre;
  final String imagen;
  final String audio;
  final String onomatopeya;

  Animal({
    required this.nombre,
    required this.imagen,
    required this.audio,
    required this.onomatopeya,
  });
}

// LISTA MAESTRA (Aquí puedes meter tus 20, 50 o 100 animales)
final List<Animal> listaAnimales = [
  Animal(
    nombre: 'Caballo\nHorse',
    imagen: 'assets/imagenes/caballo.png',
    audio: 'sonidos/caballo.mp3',
    onomatopeya: '¡Hiii!',
  ),
  Animal(
    nombre: 'Cerdito\nPig',
    imagen: 'assets/imagenes/pig.png',
    audio: 'sonidos/pig.mp3',
    onomatopeya: '¡Oink!',
  ),
  Animal(
    nombre: 'Pato\nDuck',
    imagen: 'assets/imagenes/pato.png',
    audio: 'sonidos/pato.mp3',
    onomatopeya: '¡Cuac!',
  ),
  Animal(
    nombre: 'Vaca\nCow',
    imagen: 'assets/imagenes/Vaca.png',
    audio: 'sonidos/Vaca.mp3',
    onomatopeya: '¡Muuuuu!',
  ),
  Animal(
    nombre: 'Gato\nCat',
    imagen: 'assets/imagenes/gato.png',
    audio: 'sonidos/gato.mp3',
    onomatopeya: '¡Miau!',
  ),
  Animal(
    nombre: 'Perro\nDog',
    imagen: 'assets/imagenes/Perro.png',
    audio: 'sonidos/perro.mp3',
    onomatopeya: '¡Guau!',
  ),
  Animal(
    nombre: 'Pollo\nChicken',
    imagen: 'assets/imagenes/pollo.png',
    audio: 'sonidos/pollo.mp3',
    onomatopeya: '¡kikiriki!',
  ),
  Animal(
    nombre: 'Cabra\nGoat',
    imagen: 'assets/imagenes/cabra.png',
    audio: 'sonidos/cabra.mp3',
    onomatopeya: '¡Bee!',
  ),
  Animal(
    nombre: 'Burro\nDonkey',
    imagen: 'assets/imagenes/burro.png',
    audio: 'sonidos/burro.mp3',
    onomatopeya: '¡buuu!',
  ),
  Animal(
    nombre: 'Pavo\nTurkey',
    imagen: 'assets/imagenes/pavo.png',
    audio: 'sonidos/pavo.mp3',
    onomatopeya: '¡Cucu!',
  ),
  Animal(
    nombre: 'Gallina\nHen',
    imagen: 'assets/imagenes/gallina.png',
    audio: 'sonidos/gallina.mp3',
    onomatopeya: '¡kaa!',
  ),
  Animal(
    nombre: 'Loro\nParrot',
    imagen: 'assets/imagenes/loro.png',
    audio: 'sonidos/loro.mp3',
    onomatopeya: '¡rua!',
  ),
];

// ========================================================
// MOTOR CENTRAL CON AUDIO PLAYER ÚNICO + LOW LATENCY
// ========================================================
class SoundManager {
  static bool _initialized =
      false; // Bandera para evitar inicializaciones múltiples
  static final AudioPlayer _player = AudioPlayer();
  static final Lock _lock =
      Lock(); // Lock para evitar conflictos de reproducción simultánea
  static const int _maxSimultaneous = 4; // Límite de sonidos simultáneos
  static int _playingCount = 0;

  static Future<void> precargarAudios() async {
    if (_initialized) return; // Evita inicializaciones múltiples

    try {
      // Configurar el player para sonidos cortos (lowLatency)
      await _player.setPlayerMode(
        PlayerMode.lowLatency,
      ); // Configura el modo de reproducción para sonidos cortos
      await _player.setReleaseMode(
        ReleaseMode.stop,
      ); // Evita que el sonido se repita automáticamente
      _initialized = true; // Marca como inicializado
      debugPrint('SoundManager initialized con lowLatency');
    } catch (e) {
      debugPrint('Error inicializando: $e');
    }
  }

  // Reproduce sonido deteniendo el anterior inmediatamente
  static Future<void> reproducir(String rutaAudio) async {
    // Usar lock para evitar conflictos con toques simultáneos
    await _lock.synchronized(() async {
      if (!_initialized) return;

      // Límite de seguridad
      if (_playingCount >= _maxSimultaneous) {
        await _player.stop();
        _playingCount = 0;
      }

      try {
        _playingCount++;
        // Detener inmediatamente el sonido anterior
        await _player.stop();
        // Reproducir el nuevo sonido inmediatamente
        await _player.play(
          AssetSource(rutaAudio),
          volume: 1.0,
          mode: PlayerMode.lowLatency,
        );
      } catch (e) {
        debugPrint('Error reproduciendo $rutaAudio: $e');
        _playingCount = (_playingCount - 1).clamp(0, _maxSimultaneous);
      }
    });
  }

  static Future<void> dispose() async {
    await _player.dispose();
    _playingCount = 0;
    _initialized = false;
  }
}

// ========================================================
// PÁGINA PRINCIPAL DE LA APP
// ========================================================
class HomePage
    extends
        StatefulWidget // StatefulWidget para poder cambiar el tema dinámicamente
        {
  final VoidCallback onThemeToggle;
  const HomePage({super.key, required this.onThemeToggle});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState
    extends
        State<HomePage> //
        {
  late Future<void> _initSoundsFuture;

  @override
  void initState() {
    super
        .initState(); // Mandamos a precargar los audios justo cuando la pantalla se está creando
    _initSoundsFuture = SoundManager.precargarAudios();
  }

  @override
  void dispose() //
  {
    SoundManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // Envolvemos el AppBar para darle una altura personalizada
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(
          100.0,
        ), // <-- AQUÍ CONTROLAS EL ANCHO/ALTO
        child: AppBar(
          toolbarHeight: 100.0, // <-- AQUÍ CONTROLAS EL ALTO DEL TOOLBAR
          centerTitle: true,
          title: const Text(
            'Granja de sonidos',
            style: TextStyle(
              fontSize: 40, // Tu texto tamaño 30 ahora respirará perfectamente
              color: Color(0xFFFFB703),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),

      // Usamos un FutureBuilder para mostrar una pantalla de carga mientras se procesan los audios
      body: FutureBuilder<void>(
        future: _initSoundsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFFB703)),
            );
          }

          // Una vez cargados los audios, se dibuja la cuadrícula fluida
          return Padding(
            padding: const EdgeInsets.all(12.0),
            child: GridView.builder(
              itemCount: listaAnimales.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, // Numero de columnas
                crossAxisSpacing: 12, // Espacio horizontal entre tarjetas
                mainAxisSpacing: 25, // Espacio vertical entre tarjetas
                childAspectRatio:
                    119 /
                    130, // Relación de aspecto para que las tarjetas sean más altas que anchas
              ),

              itemBuilder: (context, index) {
                // Aquí se construye cada tarjeta de animal
                final animal = listaAnimales[index];

                return InkWell(
                  onTap: () {
                    SoundManager.reproducir(animal.audio);
                    debugPrint(animal.onomatopeya);
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(
                            0xFFFB8500,
                          ).withValues(alpha: 0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(25),
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Image.asset(
                                animal.imagen,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          animal.nombre,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.small(
        onPressed: widget.onThemeToggle,
        backgroundColor: isDark
            ? const Color(0xFFFFB703)
            : const Color(0xFF023047),
        foregroundColor: isDark ? Colors.black : Colors.white,
        child: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
      ),
    );
  }
}
