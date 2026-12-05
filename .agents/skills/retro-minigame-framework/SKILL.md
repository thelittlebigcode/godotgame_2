---
name: retro-minigame-framework
description: >-
  Use this skill when creating new minigames, defining minigame lifecycle contracts,
  handling score/timer systems, or implementing the arcade launcher in Godot 4.
---

# Framework Modular de Minijuegos Retro en Godot 4

Este framework permite crear docenas de minijuegos independientes, desacoplados y con transiciones instantáneas (estilo *WarioWare*, *UFO 50* o *GameCenter CX*).

---

## 1. Contrato Base (`MinigameBase`)

Todo minijuego en el proyecto debe extender de la clase base:
[minigame_base.gd](./references/minigame_base.gd)

### Ciclo de Vida:
1. `_ready()`: Inicializa variables locales y UI interna.
2. `start_minigame()`: Inicia el temporizador de cuenta regresiva, activa el control del jugador y el gameplay.
3. `pause_minigame(is_paused)`: Pausa o reanuda la lógica del minijuego.
4. `complete_minigame(won: bool, final_score: int)`: Emite la señal `minigame_completed(won, final_score)` y detiene procesos.
5. `reset_minigame()`: Reinicia el estado sin necesidad de recargar la escena completa desde disco.

---

## 2. Parámetros Estándar de Minijuego

Cada minijuego expone en el Inspector:
- `game_title: String`: Nombre arcade (e.g. "ASTRO-DODGE 1984").
- `instruction_text: String`: Instrucción de una palabra/frase corta (e.g. "¡ESQUIVA!", "¡DESTRUYE!", "¡SALTA!").
- `time_limit_seconds: float`: Tiempo límite (e.g. 5.0 a 15.0 segundos para microjuegos, o 0 para tiempo libre hasta perder vidas).
- `initial_lives: int`: Vidas iniciales del minijuego.

---

## 3. Ejecución Independiente (Modo Standalone F6)
Para acelerar el desarrollo, cada escena de minijuego (`res://minigames/<nombre>/minigame_<nombre>.tscn`) debe poder ejecutarse directamente con `F6` en Godot. Si detecta que no tiene un Launcher padre en `_ready()`, llama automáticamente a `start_minigame()`.
