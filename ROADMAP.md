# ROADMAP: Trilogía "NEON ARCADE 1984" (Edición Premium Móvil)

Este documento guía el desarrollo del pack de 3 minijuegos retro para móvil con acabado de producto **Premium de pago** (cero anuncios, cero microtransacciones, sensación háptica milimétrica y presentación de coleccionista).

## Estado General del Proyecto
- [ ] **Fase 0**: Configuración Base Premium (`project.godot` 360x640 vertical, `HapticsManager`, `JuiceManager`, `SoundManager`, Shaders CRT)
- [ ] **Fase 1**: Hub de Coleccionista (Selector de cartuchos animados, manuales retro y soporte de mandos Bluetooth)
- [ ] **Fase 2**: Juego 1 - ASTRO-BURST (Micro-Shmup vertical con control relativo y *Bullet Graze*)
- [ ] **Fase 3**: Juego 2 - NEON REBOUND (Rompe-ladrillos reactivo con *Smash/Parry* a dos pulgares)
- [ ] **Fase 4**: Juego 3 - GRAVI-RUNNER (Plataformas de inversión de gravedad con *Ghosting*)
- [ ] **Fase 5**: Desbloqueables de Coleccionista (Paletas de color retro, trofeos y optimización 60/120 FPS)

---

## Criterios Clave de Calidad "Premium"
1. **Sensación Háptica**: Cada impacto, toque de menú y *graze* produce micro-vibraciones hápticas graduadas.
2. **Presentación Visual**: Selector de cartuchos con inserción animada y manuales pixel art ilustrados integrados.
3. **Control Híbrido**: Detección automática de gamepad Bluetooth (Xbox, PS5, 8BitDo) que oculta el HUD táctil.
4. **Personalización**: Regulador de intensidad de scanlines CRT y paletas cosméticas desbloqueables (Game Boy, CGA, Neón).
