---
name: retro-game-juice
description: >-
  Use this skill when implementing modern game feel and juice to retro aesthetics:
  screen shake, hit-stop/freeze frame micro-pauses, hit flashes, and squash & stretch.
---

# Retro Game Juice y Game Feel Moderno en Godot 4

El "Game Juice" transforma una estética simple de píxeles de los 80 en una experiencia moderna, enérgica y satisfactoria (al estilo de *Celeste*, *Nuclear Throne*, *Downwell* o *UFO 50*).

---

## 1. Gestor de Jugosidad (`JuiceManager`)

Utiliza como singleton o nodo de soporte:
[juice_manager.gd](./references/juice_manager.gd)

### Elementos Clave:

### A. Hit-Stop / Freeze Frame
Cuando ocurre un golpe crítico o explosión:
```gdscript
func freeze_frame(duration: float = 0.08, time_scale: float = 0.05) -> void:
    Engine.time_scale = time_scale
    await get_tree().create_timer(duration * time_scale, true, false, true).timeout
    Engine.time_scale = 1.0
```

### B. Screen Shake Basado en Trauma
En lugar de valores aleatorios lineales, usar trauma exponencial (`trauma^2` o `trauma^3`):
- `trauma` va de 0.0 a 1.0.
- Decae rápidamente (`trauma = maxf(0.0, trauma - decay * delta)`).
- Genera desplazamiento angular y de posición suave en la `Camera2D`.

### C. Flash de Impacto (Hit Flash)
- Cambiar temporalmente el `modulate` del sprite a blanco brillante (`Color(10, 10, 10, 1)`) durante 0.05s y retornar a `Color.WHITE` usando un `Tween`.

### D. Squash & Stretch
Al saltar o aterrizar:
- Salto: Escalar sprite a `(0.7, 1.3)` y restaurar a `(1.0, 1.0)` con `Tween.TRANS_BACK` o `TRANS_QUAD`.
- Aterrizaje: Escalar a `(1.3, 0.7)` y restaurar a `(1.0, 1.0)`.
