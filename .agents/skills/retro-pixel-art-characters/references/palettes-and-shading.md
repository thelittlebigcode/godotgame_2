# Paletas de Color, Hue Shifting y Sombreo en Pixel Art

## 1. Teoría de Rampas de Color y *Hue Shifting*

En pixel art profesional no se sombrea añadiendo negro ni se ilumina añadiendo blanco (eso produce colores apagados y "sucios"). En su lugar se usa **Hue Shifting** (desplazamiento de matiz):

- **Hacia la luz:** Sube el valor (brillo), ajusta la saturación y desplaza el matiz (*Hue*) hacia el **amarillo** (o cian si es una luz fría/neón).
- **Hacia la sombra:** Baja el valor, aumenta ligeramente la saturación en tonos medios-oscuros y desplaza el matiz hacia el **azul, violeta o púrpura**.

### Ejemplo de Rampa de 4 Tonos (Piel / Armadura Cálida)
1. **Highlight (Luz máxima):** Amarillo crema cálido (`#FFF0B8`)
2. **Base (Medio tono):** Naranja/Durazno (`#E88A56`)
3. **Sombra:** Rojo terracota (`#A8434E`)
4. **Sombra profunda / Sel-out:** Púrpura oscuro (`#4A203E`)

> **Consejo:** Reutiliza el color más oscuro de una rampa (ej. `#4A203E`) como sombra o contorno de otros materiales para unificar toda la paleta del personaje (*color harmony*).

---

## 2. Contraste de Valor (La Prueba de Escala de Grises)

La legibilidad en pantallas pequeñas (móviles) depende más del **valor (luminosidad)** que del color:
- Si conviertes tu sprite a escala de grises y dos partes contiguas (ej. brazo y torso) se ven casi del mismo gris, **sepáralas** aumentando el contraste o añadiendo una línea de sombra entre ellas.
- Reserva los valores más brillantes (85%–100% de brillo) para la **cabeza, ojos, visera o arma**, guiando la vista del jugador al punto importante.

---

## 3. Paletas Retro de Referencia (Para Desbloqueables y Estilos)

Alineado con la visión del proyecto (paletas intercambiables tipo *Downwell* / *UFO 50*):

| Estilo | N.º Colores | Características Clave |
| :--- | :--- | :--- |
| **Game Boy (4 tonos)** | 4 | Contraste estricto por valor. Sin contorno negro si el fondo es oscuro; usa el tono #2 y #3 para lectura. |
| **CGA / Retro PC** | 4 (Cyan, Magenta, Blanco, Negro) | Usa *dithering* (tramado ajedrez 1x1) para simular tonos intermedios. |
| **NES / 8-bit** | 3 colores + 1 transparente por sprite | Máxima economía. Ideal para `16 x 16`. |
| **PICO-8 / Indie Moderno** | 16 globales | Colores saturados, sombras moradas/azules unificadas. |
| **Neón Neotokyo** | 8–12 | Fondos muy oscuros (`#0D0B1A`), siluetas oscuras con *rim light* (luz de borde) en cian/magenta brillante. |

---

## 4. Técnicas de Sombreo y Errores Comunes

### Qué SÍ hacer:
- **Cluster Shading:** Agrupa los píxeles del mismo color en bloques limpios y con forma definida. Evita píxeles sueltos dispersos (*noise*).
- **Rim Lighting (Luz de contorno):** Un borde de 1px muy brillante en el lado opuesto a la luz principal hace que el personaje "salte" sobre fondos oscuros (clave en juegos arcade como *Downwell* o *Astro Burst*).
- **Dithering selectivo:** Úsalo con moderación en superficies grandes (capas, cielos, torsos de `48x48+`), nunca en caras o sprites de `16x16` donde ensucia la lectura.

### Qué EVITAR:
- **Pillow Shading:** Sombrear siguiendo el contorno del sprite hacia adentro como un cojín inflado. Rompe el volumen 3D.
- **Banding:** Alinear bloques de sombra paralelos al contorno formando franjas escalonadas repetitivas.
- **Mixels:** Mezclar píxeles de distinto tamaño o rotar partes del sprite sin limpiar la grilla.
