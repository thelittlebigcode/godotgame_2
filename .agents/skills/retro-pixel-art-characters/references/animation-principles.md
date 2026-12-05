# Principios de Animación en Pixel Art

Adaptación de los principios clásicos de animación a resoluciones bajas (`16x16` a `48x48`) para lograr fluidez y "game feel" moderno.

---

## 1. Ciclos Estándar y Conteo de Frames (FPS Base: 10–15 fps de animación)

| Animación | Frames Recomendados | Notas de Diseño |
| :--- | :--- | :--- |
| **Idle (Reposo)** | 2 a 4 frames | Respiración sutil: bajar la cabeza/torso 1px o usar *sub-pixel animation*. |
| **Run / Walk (Correr)** | 4, 6 u 8 frames | **6 frames** es el punto dulce: Contacto, Down, Passing, High, Contacto opuesto, Passing opuesto. |
| **Jump (Salto)** | 2 a 3 frames | 1 frame de anticipación/compresión (opcional si es instantáneo), subida estirada, vértice, caída. |
| **Attack / Action** | 3 a 5 frames | 1 frame de anticipación, 1 frame de impacto con **Smear Frame**, 1–2 frames de recuperación (*follow-through*). |
| **Hit / Damage** | 1 a 2 frames | Pose arqueada hacia atrás + combinar con *Hit Flash* blanco en Godot (`JuiceManager`). |
| **Death (Muerte)** | 4 a 6 frames | Explosión en partículas de píxel, desintegración o caída clásica con parpadeo. |

---

## 2. Técnicas Clave para Baja Resolución

### A. *Sub-pixel Animation*
Cuando mover un ojo o el pecho 1 píxel entero resulta demasiado brusco (ej. en un `idle` de `16x16`):
- En lugar de desplazar el píxel de posición, **cambia ligeramente el brillo/tono** de los píxeles adyacentes para simular un movimiento de `0.5 px`.

### B. *Smear Frames* (Barrido de Movimiento)
Para ataques rápidos de espada, puñetazos o dashes en 1 solo frame:
- Dibuja un arco translúcido o sólido con el color más brillante del arma/efecto cubriendo toda la trayectoria del golpe.
- Acompáñalo en el siguiente frame con una versión más delgada o fragmentada que se disipa.

### C. *Squash & Stretch* Manual vs. Por Código
- **En el sprite:** Úsalo en momentos clave (ej. el frame de aterrizaje o el impulso de un salto) ensanchando 1–2 px y bajando 1 px de altura manteniendo el volumen visual.
- **En Godot 4:** Puedes combinar sprites limpios con el `Tween` de `scale` de `retro-game-juice` (`(0.7, 1.3)` al saltar, `(1.3, 0.7)` al aterrizar) para multiplicarlo sin dibujar frames extra.

### D. Acción Secundaria (*Follow-through*)
Elementos como bufandas, antenas, colas o capas deben ir **1 frame retrasados** respecto al movimiento del cuerpo:
- Cuando el personaje cae, la capa apunta hacia arriba.
- Cuando se detiene en seco, la bufanda sigue hacia adelante 1 frame antes de caer.

---

## 3. Organización del Sprite Sheet

Estructura recomendada para importar limpiamente en `AnimatedSprite2D` o `AnimationPlayer` de Godot 4:

- **Rejilla uniforme:** Todas las celdas del mismo tamaño (ej. `32x32`).
- **Alineación:** Todos los frames apoyados en la misma línea base inferior (pies en `y = 31` si es `32x32`).
- **Sin espacios variables:** Cero padding irregular entre celdas para poder usar `hframes` y `vframes` directamente.
