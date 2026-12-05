---
name: godot-mobile-adaptability
description: >-
  Use this skill when implementing mobile-specific adaptations in Godot 4: display safe area
  (notches/Dynamic Island), multiple aspect ratios (16:9 to 21:9), background lifecycle pause,
  battery saving, and left/right-handed control ergonomic layout.
---

# Adaptabilidad Total para Móviles en Godot 4 (iOS / Android)

Para que un juego móvil se sienta verdaderamente profesional y premium en cualquier teléfono, debe resolver los desafíos de hardware móvil:

---

## 1. Safe Area Insets (Notches, Cámaras Perforadas y Barra Home)

Los teléfonos modernos tienen agujeros de cámara (*punch-hole*), *Dynamic Island* y barras de gestos inferiores que tapan la UI si no se usa el área segura.

### Implementación en GDScript:
```gdscript
func update_safe_area(control_node: Control) -> void:
    var safe_area: Rect2i = DisplayServer.get_display_safe_area()
    var window_size: Vector2i = DisplayServer.window_get_size()
    
    if window_size.x == 0 or window_size.y == 0:
        return
        
    var top_margin: float = float(safe_area.position.y) / float(window_size.y)
    var bottom_margin: float = float(window_size.y - safe_area.end.y) / float(window_size.y)
    
    # Aplicar márgenes en el nodo raíz de la UI
    control_node.anchor_top = top_margin
    control_node.anchor_bottom = 1.0 - bottom_margin
```

---

## 2. Gestión de Aspect Ratios (16:9 hasta 21:9 y Tablets 4:3)

- **Modo en `project.godot`**:
  - `stretch/mode = "viewport"`
  - `stretch/aspect = "expand"`
- **Técnica del Marco Arcade Dinámico**:
  - El área central de juego de 360x640 siempre es visible y consistente.
  - En pantallas más alargadas (19.5:9 o 20:9), el espacio extra superior e inferior se rellena con un elegante marco de consola retro / bezel arcade con remaches, luces LED o información diegética (vidas, puntuación), evitando barras negras muertas.

---

## 3. Ciclo de Vida y Pausa en Segundo Plano

En móvil, una llamada entrante o minimizar la app no debe causar muertes injustas ni drenar batería:

```gdscript
func _notification(what: int) -> void:
    match what:
        NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
            # Pausar el juego automáticamente y silenciar
            if GameManager.is_playing:
                GameManager.pause_game(true)
            AudioServer.set_bus_mute(0, true)
            SaveManager.save_game()
        NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED:
            AudioServer.set_bus_mute(0, false)
```

---

## 4. Eficiencia de Batería y Térmica

- Limitar la tasa de cuadros en menús o pausas: `Engine.max_fps = 30` en menús inactivos y `60` (o `120` según pantalla) durante el gameplay.
- Evitar renderizar objetos fuera de la pantalla mediante `VisibleOnScreenNotifier2D`.
