---
name: retro-pixel-art-characters
description: >-
  Use this skill when designing, drawing, generating, or animating pixel art
  characters, sprites, sprite sheets, and color palettes for retro 2D games
  in Godot 4 (silhouettes, anatomy by resolution, hue shifting, outlines,
  animation cycles, and pixel-perfect import settings).
---

# Diseño Profesional de Personajes en Pixel Art (Retro + Moderno)

Guía de producción para crear personajes memorables, legibles y listos para animar en juegos retro con acabado moderno (*UFO 50*, *Huntdown*, *Downwell*, *Gato Roboto*, *Celeste*), optimizada para la resolución nativa `360 x 640` en Godot 4.

---

## 1. Elección de Escala y Proporciones

Elige el tamaño del lienzo según el rol del personaje y la densidad de pantalla (`360 x 640`):

| Tamaño de Celda | Estilo de Referencia | Proporción Cabeza / Cuerpo | Uso Recomendado |
| :--- | :--- | :--- | :--- |
| **`16 x 16`** | NES / Game Boy / *Downwell* | 1:1 o 1:2 (cabezón, sin cuello) | Enemigos pequeños, proyectiles, minijuegos rápidos |
| **`24 x 24` / `32 x 32`** | *Celeste* / *Gato Roboto* / *Shovel Knight* | 1:2 a 1:3 (rasgos claros, armas legibles) | **Estándar recomendado** para protagonistas de minijuegos |
| **`48 x 48` / `64 x 64`** | *Huntdown* / Arcade 16-bit | 1:3 a 1:4 (anatomía estilizada, detalles) | Bosses, retratos de manuales retro, menú arcade |

> **Regla de oro:** Si un arma, capa o animación de ataque sale del cuadro base (`32 x 32`), amplía **todas** las celdas del sprite sheet de forma uniforme (ej. `48 x 48` o `64 x 48`) manteniendo el pivote (pies) centrado y consistente.

---

## 2. Flujo de Trabajo Creativo (6 Pasos)

### Paso 1: Silueta Primero (*Silhouette First*)
Antes de poner un solo color o detalle interno:
1. Dibuja la pose base (generalmente 3/4 lateral o perfil clásico arcade) usando un solo color sólido oscuro.
2. Verifica que el personaje sea **100% reconocible** en silueta negra sobre el fondo.
3. Crea **espacio negativo** (aire entre torso y brazo, entre piernas en reposo) para que las extremidades no se fundan en un bloque confuso.
4. Exagera 1 o 2 rasgos icónicos (visera brillante, mochila propulsora, bufanda, antena, cuernos) para darle identidad instantánea.

### Paso 2: Bloqueo de Colores Base (*Color Blocking*)
- Separa visualmente: **cabeza/rostro**, **torso**, **extremidades** y **elemento focal/arma**.
- Asegura un contraste de valor (luminosidad) alto entre el personaje y los fondos típicos del minijuego.
- Limita la paleta del personaje a **4–12 colores** (ver paletas y rampas en [palettes-and-shading.md](./references/palettes-and-shading.md)).

### Paso 3: Volúmenes y *Hue Shifting*
- Define una **dirección de luz consistente** (estándar retro: arriba-izquierda o cenital).
- Pinta bloques de luz y sombra siguiendo la forma 3D simplificada (esfera para la cabeza, cilindro para el torso), nunca bordes uniformes alrededor (*pillow shading*).
- Aplica **Hue Shifting**: al oscurecer, desplaza el matiz hacia tonos fríos (azul/violeta); al iluminar, hacia tonos cálidos (amarillo/cian).

### Paso 4: Contornos Selectivos (*Sel-Out*) y Limpieza
- **Evita el contorno negro puro (`#000000`) en todo el borde** salvo que la estética sea específicamente tipo cómic/GBA sobre fondos muy claros.
- Usa **Sel-Out**: contorno muy oscuro del mismo matiz en zonas de sombra, y un tono medio-oscuro en zonas donde da la luz directa.
- Limpia errores técnicos de píxel:
  - **Jaggies:** Curvas o diagonales con escalones irregulares (ej. `3px, 1px, 4px` en lugar de `3px, 2px, 1px`).
  - **Doubles (L-shapes):** Píxeles extra en las esquinas de una línea de 1px que la hacen ver gruesa y sucia.
  - **Orphan pixels:** Píxeles sueltos aislados que añaden ruido sin aportar lectura.

### Paso 5: Animación Expresiva
- Diseña primero las poses clave (*Keyframes*): contacto, anticipación, impacto y recuperación.
- Aplica *Squash & Stretch*, *Smear Frames* para ataques rápidos y *Sub-pixel animation* para respiraciones sutiles en *Idle*.
- Consulta los conteos de frames y técnicas detalladas en [animation-principles.md](./references/animation-principles.md).

### Paso 6: Exportación e Integración en Godot 4
1. Exporta el **Sprite Sheet** en formato `.png` sin pérdidas (RGBA), con celdas de tamaño fijo y ordenadas por filas (fila 0 = `idle`, fila 1 = `run`, etc.).
2. En el panel **Import** de Godot 4, asegúrate de que la textura no tenga mipmaps innecesarios y en el nodo (`Sprite2D` o `AnimatedSprite2D`):
   - **CanvasItem → Texture → Filter**: `Nearest` (o `Inherit` del viewport `360 x 640`).
   - **Offset / Centered**: Activa `Centered = true` o ajusta el `offset` para que el origen `(0, 0)` coincida con los pies del personaje si usa colisiones de plataforma.
3. Si el personaje cambia de dirección con `flip_h`, mantén el pivote simétrico en la celda para evitar saltos visuales al girar.

---

## 3. Checklist de Calidad Antes de Finalizar

- [ ] ¿Se distingue la silueta del personaje a escala `1x` (sin zoom) en `360 x 640`?
- [ ] ¿Hay suficiente contraste de valor entre el personaje y el fondo del nivel?
- [ ] ¿Las curvas y diagonales están libres de *jaggies* y *doubles*?
- [ ] ¿Se evitó el *pillow shading* y se definió una fuente de luz clara?
- [ ] ¿El sprite sheet tiene dimensiones uniformes por celda y el pivote alineado en todos los frames?
- [ ] ¿En Godot 4 se visualiza con filtro `Nearest` sin desenfoque?
