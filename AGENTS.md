# Reglas del Proyecto: Colección de Minijuegos Retro con Jugabilidad Moderna (Godot 4)

## 1. Visión: Calidad "PREMIUM" en Móviles
Este proyecto es una compilación de **minijuegos retro inspirados en los años 80**, diseñada específicamente para venderse como un **producto de pago / paquete Premium** (sin anuncios invasivos, sin compras integradas agresivas, con el acabado y mimo de títulos como *Downwell*, *Huntdown*, *UFO 50* o *Gato Roboto*):

### Pilares del Acabado Premium:
1. **Sensación Táctil Háptica de Alta Precisión**:
   - Cada toque de interfaz, disparo, rebote o golpe crítico emite una micro-vibración háptica (`Input.vibrate_handheld`) que da la sensación física de pulsar botones mecánicos reales.
2. **Presentación de Coleccionista**:
   - Menú estilo salón arcade o consola de bolsillo virtual, con cartuchos intercambiables y animaciones al insertar cada juego.
   - Manuales de instrucciones retro ilustrados en pixel art para cada juego dentro del menú.
   - Sistema de logros y desbloqueables estéticos (nuevas paletas de colores: Game Boy, CGA, Neón Neotokyo, marcos arcade personalizables).
3. **Rendimiento a 60 / 120 FPS sin Fricción**:
   - Tiempos de carga inexistentes (transiciones instantáneas entre minijuegos).
   - Soporte para pantallas de alta tasa de refresco (90Hz/120Hz).
   - Soporte para mandos Bluetooth (Xbox, PS5, 8BitDo) con detección automática y ocultamiento del HUD táctil cuando se conecta un mando.
4. **Personalización y Accesibilidad**:
   - Regulador de intensidad del filtro CRT (desde emulación de tubo 100% realista hasta modo "Pixel Art Puro" ultranítido).
   - Modo para diestros y zurdos (reposicionamiento de controles táctiles).

---

## 2. Convenciones Técnicas de Godot 4
- **Resolución nativa de renderizado**: `360 x 640` (Vertical / Portrait) escalado mediante `viewport` y filtro `Nearest`.
- **Lenguaje**: **GDScript** con tipado estático estricto (`var score: int = 0`, `func start_game() -> void:`).
- **Arquitectura de Audio**: Buses separados para `Master`, `Music`, `SFX` y `UI`, con limitador de saturación y mezcla balanceada.

---

## 3. Arquitectura Modular de Minijuegos
Cada minijuego es un módulo independiente que hereda de `MinigameBase`:
- **Clase Base (`MinigameBase`)**:
  - Señales estándar: `minigame_completed(won: bool, score: int)`, `lives_changed(new_lives: int)`.
  - Métodos obligatorios: `start_minigame()`, `pause_minigame()`, `reset_minigame()`.
  - Autonomía: Puede ejecutarse solo presionando `F6` en Godot para pruebas de desarrollo.

---

## 4. Estructura de Carpetas del Proyecto
```text
res://
├── core/                       # Núcleo del juego
│   ├── launcher/               # Menú arcade con selector de cartuchos y récords
│   ├── framework/              # MinigameBase y contratos
│   ├── juice/                  # ScreenShake, FreezeFrame, HapticsManager
│   ├── shaders/                # Shader CRT configurable y paletas indexadas
│   └── save/                   # Sistema de guardado cifrado/seguro de récords y logros
├── minigames/                  # Cada minijuego en su propio directorio aislado
│   ├── astro_burst/            # Shmup vertical con Bullet Graze
│   ├── neon_rebound/           # Rompe-ladrillos reactivo con Parry/Smash
│   └── gravi_runner/           # Inversión de gravedad con estela fantasma
├── assets/                     # Recursos compartidos
│   ├── fonts/                  # Tipografías pixel art legibles en móviles
│   ├── sfx/                    # Efectos de sonido chiptune procesados
│   └── music/                  # Pistas FM Synth / Chiptune
└── autoloads/                  # Singletons (GameManager, SoundManager, JuiceManager, Haptics)
```


---

## 5. Skills del Proyecto (`.agents/skills/`)
1. **`godot-mobile-adaptability`**: Gestión de Safe Area (notches, Dynamic Island), relaciones de aspecto (16:9 a 21:9), ciclo de vida móvil y eficiencia de batería.
2. **`retro-minigame-framework`**: Arquitectura del `MinigameBase`, ciclo de vida (Start, Win, Lose, Reset) y launcher de minijuegos.
3. **`retro-game-juice`**: Implementación de *Screen Shake*, *Hit-Stop (Freeze Frame)*, *Hit Flash* y *Squash & Stretch*.
4. **`retro-shaders-crt`**: Shaders GDShader para emulación CRT (scanlines, curvatura de tubo, aberración cromática y paleta retro).
5. **`retro-pixel-physics`**: Movimiento de plataformas y arcade responsivo con *coyote time*, *jump buffer* y *pixel-perfect alignment*.
6. **`retro-chiptune-audio`**: Configuración de buses de audio 8-bit, generador de SFX arcade y fanfarrias.

---

## 6. Agentes Especializados Disponibles
- **`retro_minigame_architect`**: Diseña el framework central, interfaces de minijuegos, launcher y puntuaciones.
- **`retro_gameplay_mechanics`**: Desarrolla la jugabilidad, controles ultra reactivos y mecánicas específicas de cada minijuego.
- **`retro_shader_vfx_artist`**: Desarrolla shaders CRT, partículas retro en píxeles y estética visual de los 80.
- **`retro_chiptune_sound_designer`**: Diseña el paisaje sonoro 8-bit, sfx y fanfarrias de victoria/derrota.
