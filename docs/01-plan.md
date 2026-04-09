# Plan — doom-congreso

## Visión

Un escenario Doom jugable en el navegador que recrea las inmediaciones del Palacio del Congreso argentino. Corre como sitio estático en el Raspberry Pi. Es **portfolio piece + experimento creativo + aprendizaje de pipeline clásico de modding**.

## Premisa narrativa

> Buenos Aires, un miércoles. Bajo el Monumento a los Dos Congresos se abrió un portal: entidades demoníacas están extrayendo el agua, los glaciares, los recursos naturales del país y llevándoselos al infierno. En el mismo momento, en la misma plaza, se está dando la marcha semanal de los jubilados. Y como cada miércoles, hay un operativo de represión avanzando desde las avenidas.
>
> Sos la única persona que puede cerrar el portal. Tenés que cruzar la plaza esquivando tres amenazas simultáneas: los demonios extractivistas, el gas y los camiones hidrantes de la represión, y proteger a los jubilados que están siendo reprimidos mientras marchan. Llegá al monumento. Cerrá el portal. Que el pueblo salve el agua.

### Las tres capas simultáneas

El mismo mapa, el mismo tiempo, tres lógicas de juego distintas corriendo en paralelo:

| Capa | Qué es | Cómo se juega |
|---|---|---|
| **🔥 Demonios extractivistas** | Entidades corporativas demoníacas que roban recursos naturales. Sprites custom tipo "ejecutivo con casco de minería y tentáculos". Boss final: una mega-excavadora demoníaca que emerge del Monumento a los Dos Congresos. | Shooter clásico de Doom. Les disparás, los matás, son enemigos. |
| **✊ Marcha de jubilados** | NPCs aliados no-combatientes. Cantan, golpean bombos, marchan con carteles. Te dan items, te guían por rutas seguras, cubren tu escape con el ruido cuando los demonios se acercan. Algunos están heridos y los tenés que sacar de zonas peligrosas. | **Invulnerables a tus balas por diseño**. Nunca son daño colateral. Son población que defendés, no targets. Salvarlos te da HP/score. |
| **🛡️ Represión policial** | Policía y Gendarmería. Presencia ambiental: sombras detrás de vallas, camiones hidrantes, gas lacrimógeno, infantería avanzando, helicóptero. Cada tanto se ve un momento de represión sobre un grupo de jubilados. | **No tenés sprites apuntables. No les disparás.** Escapás. Evitás. Te escondés. La represión es ambiente hostil, no enemigo shooteable. |

Esta estructura de tres capas es el **corazón del diseño**: no es otro mod de Doom con escenario argentino, es un Doom que obliga al jugador a resolver un shooter mientras navega un entorno políticamente hostil mientras protege población vulnerable. No existe un mod así.

### Línea roja de diseño (inmutable)

1. **Los policías y gendarmes NUNCA son blancos disparables.** No tienen sprites humanoides apuntables. Son presencias: silueta detrás de un escudo, el casco detrás de la valla, el camión hidrante como objeto ambiental. El jugador no los puede matar ni lo intenta.
2. **Los jubilados NUNCA reciben daño por acciones del jugador.** Mecánicamente invulnerables a las balas del protagonista. Punto.
3. **Ninguna figura política real (ni del oficialismo, ni de la oposición, ni histórica, ni contemporánea) aparece en ninguna forma identificable.** Los demonios son abstractos corporativos.
4. **El edificio del Congreso es escenario, no target.** No hay combate contra la Cámara, no hay "nivel interior", no hay figuras adentro.
5. **Los jubilados reales merecen respeto documental.** Antes de los créditos del juego: *"Para las abuelas y los abuelos que cada miércoles enseñan qué es la dignidad."*

## Alcance geográfico

~4 cuadras alrededor del Congreso:

- **Fachada del Palacio del Congreso** (no entrás, lo ves imponente como fondo)
- **Plaza del Congreso** (la zona de combate principal)
- **Monumento a los Dos Congresos** (landmark central, boss arena)
- **Confitería del Molino** (Callao y Rivadavia, ícono art nouveau)
- **Entrada del subte Línea A - estación Congreso** (secret area + camino al portal)
- **Av. Callao, Rivadavia, Entre Ríos, Yrigoyen** (calles angostas, cover para combate)

## Milestones

### ✅ M0 — Reconocimiento
- Investigar motor (decidido: **js-dos v8** sobre Pi estático)
- Descartar alternativas (DOCKER-DOOM: arquitectura incorrecta)
- Verificar fuentes legales (Wikimedia: 307+ archivos, OSM: cobertura completa, Debian: IWAD shareware)

### 🟡 M1 — Estructura del proyecto ← **ESTAMOS ACÁ**
- [x] Crear árbol de directorios
- [x] README principal con decisiones de arquitectura
- [x] `.gitignore` con assets pesados excluidos
- [x] `web/index.html` skeleton con placeholder
- [x] `docs/` con plan, referencias, pipeline
- [x] `scripts/fetch-assets.sh` para IWAD shareware legal
- [ ] **Siguiente**: `git init` + primer commit

### ⬜ M2 — Doom vanilla en el browser
Objetivo: jugar Doom shareware en `pi.danielaregert.com.ar/juegos.html` sin mod aún.

- [ ] Correr `fetch-assets.sh` (baja `doom1.wad` de Debian)
- [ ] Empaquetar `.jsdos` (DOSBox config + WAD) — investigar si hay un bundle prehecho en dos.zone
- [ ] Activar el `<div id="dos">` en `index.html` (hoy está comentado)
- [ ] Testing local con `python3 -m http.server`
- [ ] Deploy al Pi vía git pull
- [ ] **Criterio de éxito**: alguien puede jugar Doom shareware desde el celu entrando a `pi.danielaregert.com.ar/juegos.html`

### ⬜ M3 — Reconocimiento del terreno real
Objetivo: tener todas las referencias visuales y geométricas antes de tocar el editor.

- [ ] Descargar export OSM del bounding box del Congreso (`mod/references/congreso.osm`)
- [ ] Curar 20-30 fotos Wikimedia Commons en `mod/references/` con metadata de licencia
- [ ] Dibujar mapa conceptual en papel/Figma: dónde empieza el jugador, recorrido, boss arena
- [ ] Decidir escala: ¿unidades Doom por metro? (típico: 48-64 u/m para edificios, 32 u/m para calles)
- [ ] Listar landmarks con coordenadas aproximadas

### ⬜ M4 — Pipeline de modding funcionando
Objetivo: poder generar un `congreso.wad` aunque sea con una sola sala.

- [ ] Instalar SLADE (nativo Mac)
- [ ] Instalar Ultimate Doom Builder (Parallels/VM/Wine — investigar alternativas Mac)
- [ ] Probar pipeline con "hello world": una sala vacía con una textura custom
- [ ] Integrar al `index.html`: cargar `congreso.wad` como PWAD sobre `doom1.wad`
- [ ] **Criterio de éxito**: ver un cuarto con una textura custom al entrar al juego en el Pi

### ⬜ M5 — Primera cuadra (Capa 1: shooter)
Objetivo: el primer fragmento jugable del mapa real con solo la capa de combate contra demonios.

- [ ] Modelar la esquina Callao y Rivadavia (Confitería del Molino como landmark)
- [ ] Calcar la planta desde OSM como background en el editor
- [ ] Texturas reales (mármol, piedra parís, vitrales) desde Wikimedia
- [ ] Spawn del jugador + 3-4 demonios imp + una shotgun
- [ ] Testing iterativo

### ⬜ M5b — Capa 2: Jubilados
Objetivo: agregar los primeros NPCs aliados y validar que la mecánica de "invulnerables al jugador, protegibles" funciona.

- [ ] Definir sprite base de jubilado/a (inicialmente reusar sprites Doom modificados, después custom)
- [ ] Lógica: invulnerable a `MT_PLAYER` attacks, vulnerable a demonios
- [ ] 2-3 NPCs en la plaza con animación de marcha / cacerola
- [ ] Pickups que los NPCs sueltan al "rescatarlos" (sacarlos de zona de peligro)
- [ ] Audio: loop de bombos + cantos (placeholder, versión final en M8)

### ⬜ M5c — Capa 3: Represión ambiental
Objetivo: la capa hostil no-combatible. Esta es la innovación de diseño, hay que prototiparla temprano.

- [ ] Zonas de gas lacrimógeno (damage floor verde)
- [ ] Camión hidrante como "pusher" (sector con empuje direccional + damage)
- [ ] Muro de infantería que avanza lentamente por el mapa cerrando zonas (scripted sector movement)
- [ ] Helicóptero como audio ambiental + spotlight que spawnea demonios adicionales
- [ ] Policías detrás de vallas: decorativos, sin hitbox de ataque hacia el jugador
- [ ] **Test crítico**: confirmar que el jugador NO puede dispararles (y que el juego no lo sugiere visualmente)
- [ ] Script de "momento de represión": cada X tiempo, un grupo de jubilados en una zona específica es "alcanzado" por la represión (animación scripted, el jugador puede llegar a tiempo y salvarlos o no)

### ⬜ M6 — Mapa completo exterior con las tres capas
- [ ] Plaza del Congreso con el monumento
- [ ] Fachada del Palacio del Congreso (exterior, sin interior)
- [ ] Las 4 avenidas alrededor con el cordón de represión entrando desde ellas
- [ ] Entrada del subte como ruta de escape
- [ ] Distribución de grupos de jubilados por la plaza
- [ ] Zonas de gas + trayectorias de hidrantes + rutas de infantería

### ⬜ M7 — Subte + boss final
- [ ] Estación Congreso Línea A (pasillos, andenes, boletería)
- [ ] Boss fight: **mega-excavadora demoníaca** emergiendo del portal bajo el Monumento
- [ ] Victoria → portal se cierra → los jubilados celebran → texto de cierre
- [ ] Dedicatoria final: *"Para las abuelas y los abuelos que cada miércoles enseñan qué es la dignidad."*

### ⬜ M8 — Pulido y ambient
- [ ] Sonido ambiental argentino (bocinazos, bondi, campana del Congreso)
- [ ] Audio de marcha real (bombos, cacerolas, cantos — grabaciones libres o propias)
- [ ] Audio de represión (gas, gritos, sirenas)
- [ ] Pickups re-sprited (medkit = facturas 🥐)
- [ ] Sprites custom de demonios corporativos (ejecutivo-con-tentáculos)
- [ ] Sprites custom de jubilados con cartel / bombo
- [ ] Música (original o placeholder libre)
- [ ] Textos en español en pantalla ("El agua es un derecho", "Ley 26.639")
- [ ] Screenshots + GIF para README

### ⬜ M9 — Release
- [ ] Tag v1.0 en git
- [ ] Post en LinkedIn / portfolio
- [ ] Submit a [/idgames](https://www.doomworld.com/idgames/) (archivo histórico de mods Doom)

## Estimación de esfuerzo

No hago estimaciones de tiempo (regla de la casa). Pero el orden de complejidad de menor a mayor:

`M1 < M2 < M3 < M4 < M5 ≈ M6 < M7 < M8 < M9`

M4 es el momento de la verdad: si el pipeline de generar WADs en Mac es muy doloroso (Ultimate Doom Builder es Windows-only y SLADE a veces es finicky), hay que decidir si vale la pena el laburo o si pivoteamos a un motor más moderno (ej. GZDoom con UDMF / ZScript).

## Principios de diseño

1. **Tres capas, tres lógicas**. Shooter + aliados protegidos + ambiente hostil evitable. Cada capa tiene sus propias reglas y todas coexisten en el mismo espacio.
2. **Violencia dirigida únicamente contra lo abstracto**. Demonios corporativos: sí. Personas reales identificables, uniformes reales de fuerzas reales, figuras políticas: no.
3. **Respeto documental a la marcha de jubilados**. No son comic relief ni decorado: son el alma emocional del juego. La dedicatoria final no es opcional.
4. **100% legal**. Todas las fuentes tienen licencia compatible y atribución.
5. **Iteración rápida**. Cada milestone tiene que ser *jugable* aunque sea incompleto.
6. **Pi-first**. Si algo no corre en un Pi 5 con Cloudflare Tunnel, no entra.
7. **Argentino sin caricatura**. Los guiños culturales tienen que aportar, no ser cringe.
8. **Mensaje político claro, no banalizado**. El juego dice algo sobre extractivismo y represión. No lo disimula, pero tampoco lo reduce a slogan.
