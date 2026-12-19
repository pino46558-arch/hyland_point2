# Hyland Point 3D (C++ / Raylib)

Gioco 3D low-poly cartoon ispirato a *Schedule I*, scritto in **C++17** con **Raylib 5.5**, compatibile sia con **OpenGL 3.3 (Windows / Linux Desktop)** sia con **OpenGL ES 3.1 (Raspberry Pi 5 / Batocera Linux ARM64)**.

## Controlli (Gamepad Batocera + Tastiera/Mouse)

| Azione | Gamepad | Tastiera / Mouse |
| :--- | :--- | :--- |
| Movimento | Stick Sinistro | `WASD` |
| Telecamera FPS | Stick Destro | Mouse |
| Usa oggetto / Raccogli | `R2` | Click Sinistro |
| Accovacciati (Stealth) | `L2` | `CTRL` / Click Destro |
| Interagisci / Salta | `A` (Croce) | `E` (interagisci) / `Spazio` (salta) |
| Apri/Chiudi Smartphone | `Y` (Triangolo) | `Tab` / `P` |
| Indietro / Scendi Skate | `B` (Cerchio) | `Esc` / `Q` |
| Sali sullo Skate | `X` (Quadrato) | `F` |
| Cambia slot hotbar (6 slot) | `L1` / `R1` | `1`–`6` / Rotellina |
| Menu Pausa | `START` | `Esc` |
| Fullscreen / 1080p | — | `F11` |

## Build Desktop (Windows / Linux OpenGL 3.3)

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j
./build/hyland_point
```

Su Windows con MinGW-w64:
```powershell
cmake -S . -B build -G "MinGW Makefiles" -DCMAKE_BUILD_TYPE=Release
cmake --build build -j
.\build\hyland_point.exe
```

## Build Nativa Raspberry Pi 5 / Batocera Linux ARM64 (OpenGL ES 3.1)

Con **CMake**:
```bash
cmake -S . -B build_rpi5 -DRPI5_ES31=ON -DCMAKE_BUILD_TYPE=Release
cmake --build build_rpi5 -j4
```

Con **Makefile** (se `libraylib` GLES3/DRM è già installata):
```bash
make TARGET=rpi5 -j4
```

## Salvataggio Portabile

I progressi vengono salvati automaticamente in `./savegame.json` nella stessa cartella dell'eseguibile (compatibile con i permessi di Batocera Linux).

## Verifica Rapida (Smoke Test)

```bash
./build/hyland_point --smoke-test
```
