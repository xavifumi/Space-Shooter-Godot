# Space Shooter (Godot)

Shooter espacial 2D con vista cenital, hecho con **Godot 4.7** (Forward Plus). Sobrevive a oleadas de monstruos en un mundo que da la vuelta sobre sí mismo, recoge armas especiales de los enemigos élite y elige una mejora entre oleada y oleada.

> Nombre interno del proyecto en Godot: `Practica Final`.

## Características

- **Mundo en bucle**: el mapa mide 2560×1440 y no tiene bordes. Enemigos y pickups se recolocan en su copia más cercana al jugador.
- **Oleadas**: 20 oleadas con dificultad creciente (`10 + 5·oleada` enemigos por oleada).
- **Tres tipos de enemigo** con comportamientos distintos (persecución, disparo y carga).
- **Enemigos élite** (10 % de probabilidad): más grandes, con aura dorada y barra de vida propia, ×4 de vida. Siempre sueltan un arma especial y, a veces, una cura.
- **Sistema de armas** con inventario de 3 slots y durabilidad limitada (ver más abajo).
- **Mejoras entre oleadas**: eliges una de tres mejoras aleatorias (propulsores, blindaje, cadencia, munición pesada...), acumulables hasta un máximo.
- **Nave 3D en un mundo 2D**: la cabeza del robot (`.glb`) se renderiza en un `SubViewport` y sus orejas se animan según la velocidad y los giros.
- **Efectos visuales**: shaders de propulsores, fondo de estrellas, planeta procedural, transición de escena en mosaico y desintegración de enemigos.

## Controles

| Acción | Entrada |
| --- | --- |
| Moverse | `WASD` / flechas / stick izquierdo |
| Apuntar | Ratón |
| Disparar | Botón izquierdo del ratón (mantener) |
| Dash | `Shift` |
| Elegir arma | `1` `2` `3` o rueda del ratón |
| Dar un arma (solo debug) | `F1` láser, `F2` cohetes, `F3` granadas |

## Armas

El inventario tiene 3 slots. El **slot 1 es siempre el arma base** (infinita); los slots 2 y 3 guardan armas especiales que se gastan con el uso. Cuando una se rompe, el slot queda libre y vuelves al arma base. Si recoges un arma que ya llevas, se recarga su durabilidad.

| Arma | Comportamiento | Durabilidad |
| --- | --- | --- |
| Base | Balas rectas, infinita | ∞ |
| Láser | Rayo instantáneo que atraviesa a todos los enemigos de su línea | 160 ticks (~20 s) |
| Cohetes | Persiguen al enemigo más cercano y explotan en área | 14 |
| Granadas | Ovaladas, giran y frenan; explotan al tocar a un enemigo | 10 |

Los valores de cada arma (daño, cadencia, durabilidad, radio...) están en `assets/armes/*.tres`.

### Añadir un arma nueva

1. Crea un script que herede de `Arma` (`assets/arma.gd`) y sobrescribe `disparar(nau, angulo)`.
2. Crea su recurso `.tres` en `assets/armes/` con nombre, icono, color, cadencia y durabilidad.
3. Crea un `Powerup` de tipo `ARMA` en `assets/powerups/` que apunte a ese recurso.
4. Añádelo a la lista `ARMES_ELIT` de `escenes/InGame/enemic.gd` para que los élites lo suelten.

## Estructura del proyecto

```
assets/
  arma.gd                 Clase base de las armas
  armes/                  Armas (scripts + .tres) y proyectiles
  inventari_armes.gd      Inventario de 3 slots
  inventari_hud.gd        HUD del inventario
  powerup.gd, powerups/   Drops (curas y armas)
  taula_drops.gd          Tablas de drops ponderadas
  main_thruster/, side_thruster/   Propulsores de la nave
escenes/
  main_menu, game_over, loading_screen   Menús y transición
  game.gd                 Autoload: utilidades del mundo en bucle
  sistema_millores.gd     Autoload: mejoras y stats
  autoload/GestorOnades.gd   Autoload: oleadas y puntuación
  InGame/                 Nave, enemigos, balas, pickups, cámara, minimapa
millores/                 Recursos de mejoras (.tres)
shaders/, fx/, music/, sprites/, fonts/   Recursos gráficos y de audio
addons/juice_shaders_lite/   Shaders de "game feel" (outline, hit flash, dissolve)
```

### Autoloads

| Nombre | Función |
| --- | --- |
| `GestorOnades` | Controla las oleadas, el spawn de enemigos y la puntuación |
| `LoadingScreen` | Cambio de escena con transición de mosaico (capa 128) |
| `Game` | Tamaño del mundo y funciones para el bucle (`wrapped_delta`, `nearest_copy`, `wrap_position`) |
| `SistemaMillores` | Carga las mejoras y calcula los stats con `valor(stat, base)` |

## Cómo ejecutarlo

1. Instala **Godot 4.7** (o la versión indicada en `config/features` de `project.godot`).
2. Abre el proyecto con `project.godot`.
3. Pulsa `F5`. La escena principal es `escenes/main_menu.tscn`.

El repositorio puede usar Git LFS para algunos recursos pesados (`.gitattributes`). Si clonas sin LFS, algunos archivos pueden quedar como punteros; en ese caso instala Git LFS y ejecuta `git lfs pull`.

## Hoja de ruta

- [x] Sistema de armas con inventario y durabilidad
- [x] Enemigos élite con drops de armas
- [ ] Componentes de arma, mejora de armas y reparto de energía (escudos / armas / motor)
- [ ] Mundos con fondos por shader (nido de insectos, niebla espacial, cristales flotantes), peligros del escenario, 4-5 niveles por mundo y un jefe final con recompensa

## Créditos

- Shaders de "game feel": [Juice Shaders Lite](addons/juice_shaders_lite/README.md) (MIT).
- Ambiente espacial: [DylanTheFish](https://freesound.org/people/DylanTheFish/sounds/442180/) y [Bliss](https://freesound.org/people/Bliss/sounds/167212/), vía Freesound.
- Planetas: [Pixel Planet Generator](https://deep-fold.itch.io/pixel-planet-generator), de Deep Fold.
- Música de la carpeta `music/`: pistas de Jovica y otros autores; revisa la licencia de cada una antes de publicar el juego.

## Licencia

Distribuido bajo licencia GPLv3
