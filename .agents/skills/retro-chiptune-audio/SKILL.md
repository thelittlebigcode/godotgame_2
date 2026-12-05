---
name: retro-chiptune-audio
description: >-
  Use this skill when designing 8-bit chiptune soundscapes, FM synth audio,
  arcade SFX (explosions, lasers, coin pickups, power-ups), and audio bus layouts in Godot 4.
---

# Audio y Sonidos Chiptune de los 80 en Godot 4

El sonido de los 80 se caracteriza por chips de sonido programables (PSG como el Ricoh 2A03 de la NES o el YM2612 de la Genesis/Megadrive):
- **Canal de Pulso / Onda Cuadrada (Square wave)**: Melodías, saltos, láseres y monedas.
- **Canal Triangular**: Bajos melódicos redondos y suaves.
- **Canal de Ruido Blanco (Noise)**: Explosiones, disparos de percusión y chispas.

---

## 1. Diseño de Efectos de Sonido Retro

Para minijuegos de ritmo rápido:
- **Láser / Disparo arcade**: Pulso con modulación rápida de frecuencia descendente (de 1200 Hz a 200 Hz en 0.1s).
- **Moneda / Pickup**: Dos notas cuadradas en arpegio ascendente rápido (ej. B5 seguido inmediatamente de E6).
- **Explosión**: Ráfaga de ruido blanco con envolvente de decaimiento exponencial rápido (0.3s a 0.5s).
- **Victoria del Minijuego**: Fanfarria corta de 3 a 4 notas triunfales (ej. Do - Mi - Sol - Do agudo).
- **Derrota / Game Over**: Descenso cromático o nota baja disonante.

---

## 2. Buses de Audio Recomendados (`default_bus_layout.tres`)

- **Master**
  - **Music**: Bus para pistas de música chiptune.
  - **SFX**: Bus para efectos de sonido con un limitador (`AudioEffectLimiter`) para evitar distorsiones no deseadas cuando ocurren muchas explosiones simultáneas.
  - **UI / Jingle**: Bus para fanfarrias de minijuegos con prioridad sobre la música.
