# Personajele din peisaj

Cavalerii, vikingii, arcașii, vrăjitorii, steagurile și dragonii din fundal sunt modele 3D,
randate cadru cu cadru și împachetate câte un atlas mic pentru fiecare
(`assets/images/cast/*.webp` + `cast.json`). Le desenează `lib/sky_cast.dart`.

## Modelele (toate CC0, domeniu public)

| fișier în MODELS | de unde |
| --- | --- |
| `Knight.glb`, `Barbarian.glb`, `Mage.glb`, `Rogue_Hooded.glb` | KayKit: Adventurers Character Pack 1.0, Kay Lousberg — github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0 |
| `quiver.gltf`, `sword_1handed.gltf` (cu `.bin`-urile lor, `rogue_texture.png` și `knight_texture.png`) | același pachet KayKit, `Assets/gltf` |
| `horse_white.glb` | Quaternius — poly.pizza/m/bEdE4rmZy9 |
| `horse_brown.glb` | Quaternius — poly.pizza/m/qvTrSG9pZF |
| `dragon.glb` | Quaternius — poly.pizza/m/VBvzjFIYws |

## Cum se refac

    blender -b --factory-startup -P tool/characters/render.py -- MODELS GRIDS [unitate ...]
    python3 tool/characters/pack.py GRIDS assets/images/cast

Fără nume de unități se randează toate (cam 6 minute pe procesor). `SAMPLES`, `PX` și
`THREADS` sunt variabile de mediu. Lista unităților, armele și culorile sunt în `UNITS`.
`STEPS=3 SAMPLES=6` dă o previzualizare rapidă.

Arcașii și spadasinii (`hold` în `UNITS`) nu folosesc brațele din animațiile pachetului:
pozițiile lor sunt în `HOLD`, iar arcul e construit în `render.py`. Niciun braț nu se ridică
întins înainte, fiindcă de departe pare un salut.
