---
name: retro-shaders-crt
description: >-
  Use this skill when implementing CRT monitor screen shaders, scanlines, tube curvature,
  chromatic aberration, and retro palette limitations in Godot 4.
---

# Shaders de Monitor CRT y Estética Retro de los 80 en Godot 4

Recrea la sensación de estar jugando frente a una máquina arcade de recreativas o un televisor de tubo CRT de los años 80.

---

## 1. Shader de Monitor CRT (`retro_crt_screen.gdshader`)

Aplica este shader sobre un `ColorRect` que cubra toda la pantalla en un `CanvasLayer` superior (`layer = 100`):
[retro_crt_screen.gdshader](./references/retro_crt_screen.gdshader)

### Parámetros configurables en el Inspector:
- `scanline_count`: Número de líneas horizontales (típicamente 180 a 240 para resolución retro).
- `scanline_intensity`: Opacidad de las líneas negras (0.15 a 0.35 para que no oscurezca demasiado).
- `curvature`: Curvatura esférica de la pantalla de tubo (0.02 a 0.06).
- `chromatic_aberration`: Separación sutil de los canales rojo y azul en los bordes.
- `vignette_opacity`: Oscurecimiento en las esquinas del tubo.
- `flicker_strength`: Micro-parpadeo de 60 Hz del cañón de electrones.

---

## 2. Paletas de Colores de los 80
Para limitar la paleta a estilos auténticos:
- **CGA**: 4 colores (Negro, Cian, Magenta, Blanco).
- **Game Boy**: 4 tonos de verde oliva.
- **NES / Famicom**: 54 colores clásicos de Nintendo.
- **PICO-8**: 16 colores vibrantes ideales para minijuegos arcade modernos.
- Se puede usar una textura `1D` o `gradient` de 1x16 píxeles para remapear colores en un shader de paleta indexada.
