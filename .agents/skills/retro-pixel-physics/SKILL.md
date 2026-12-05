---
name: retro-pixel-physics
description: >-
  Use this skill when developing 2D retro movement mechanics with modern responsiveness:
  coyote time, jump buffering, variable jump height, dash ghosting, and pixel-perfect handling.
---

# Físicas y Control 2D Retro con Respuesta Moderna en Godot 4

El secreto de que los juegos retro modernos se sientan tan ágiles (como *Celeste* o *Shovel Knight*) radica en técnicas de tolerancia de entrada y corte de velocidad variable.

---

## 1. Controlador de Personaje 2D de Alta Respuesta

Utiliza como plantilla o componente base:
[retro_player_controller_2d.gd](./references/retro_player_controller_2d.gd)

### Técnicas Implementadas:

1. **Coyote Time (`coyote_time`)**: Permite saltar entre 0.08s y 0.12s después de haber caído de una plataforma. Evita muertes injustas al saltar al borde.
2. **Jump Buffering (`jump_buffer_time`)**: Si el jugador presiona saltar 0.1s antes de tocar el suelo, el salto se ejecutará automáticamente al momento del aterrizaje.
3. **Altura de Salto Variable**: Si se suelta el botón de salto mientras se asciende (`velocity.y < 0`), se corta la velocidad vertical a la mitad para saltos cortos o largos según la pulsación.
4. **Snapping a Píxel (Subpixel jitter fix)**: En el nodo visual (`Sprite2D`), se redondea la posición global a números enteros (`global_position.round()`) para evitar aberraciones de escalado en resoluciones retro bajas.
