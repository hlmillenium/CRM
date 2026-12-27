# Listado de archivos a borrar (obsoletos / duplicados)

**Estado:** **EJECUTADO el 2026-12-26.** Se borraron **37** archivos (borrado físico + `git rm`; tracked y untracked). Las referencias colgantes en el resto de `*.md` fueron corregidas.
**Fecha:** 2026-12-26.
**Criterio acordado:** incluir vacíos **y** obsoletos/duplicados; borrado **físico + `git rm`**; actúa sobre **tracked y untracked** (`AGENTS §2.2/§4.3` respetados).
**Evidencia:** `find`/`md5sum`/lectura de cabeceras en modo solo lectura. No hay duplicados **byte-idénticos**; la redundancia es **temática/iterativa**.

> Nota: `temp/` está en `.gitignore` (no versionado). Los `snapshots/` y `questions/` **sí** están versionados → borrar ahí queda reflejado en Git (recuperable con `git checkout`).

---

## 0. Archivos `*.md` vacíos

**No existe ninguno.** `*.md` con `0` bytes: **0**; con `<10` bytes: **0**; solo whitespace: **0**. Los únicos 0-bytes son `WWW/instalador1/.gitkeep` y `WWW/instalador2/.gitkeep`, que **no son `*.md`** (excluidos). ⇒ nada que borrar por este criterio.

---

## 1. Snapshots de "ráfaga" del 2026-11-12 — 18 archivos

Serie de snapshots intermedios generados en ~30 minutos de una misma tarde (15:23–15:54). Se conservan los del día que cierran la jornada (`15-54`) y el consolidado `snapshot_contexto_tecnico_2026_11_12a.md`.

| Ruta | Tamaño |
|---|---|
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-23.md` | 7422 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-29.md` | 4860 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-30.md` | 3462 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-31.md` | 2931 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-32.md` | 2617 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-33.md` | 3233 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-35.md` | 2997 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-38.md` | 3035 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-39.md` | 2472 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-40.md` | 2320 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-41.md` | 2521 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-43.md` | 2964 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-44.md` | 2573 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-46.md` | 2782 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-47.md` | 2543 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-48.md` | 2511 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-50.md` | 2293 |
| `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-54.md` | 6119 |

**Confianza:** media-alta. Son estado intermedio; pueden solaparse entre sí. **Requiere tu OK explícito** (es material de continuidad versionado).

---

## 2. Preguntas iterativas "por pantalla" — 6 archivos

Sucesivas versiones del mismo listado; las tempranas quedan superadas por las últimas.

| Ruta | Fecha | Comentario |
|---|---|---|
| `dev_state/questions/2026-10-30-preguntas-pendientes-por-pantalla.md` | 10-30 | "Fuente canónica detallada" → **conservar** |
| `dev_state/questions/2026-11-04-preguntas-pendientes-por-pantalla.md` | 11-04 | iteración |
| `dev_state/questions/2026-11-10-preguntas-pendientes-por-pantalla.md` | 11-10 | "complementa las anteriores" |
| `dev_state/questions/2026-11-11-preguntas-pendientes-por-pantalla.md` | 11-11 | iteración |
| `dev_state/questions/2026-11-12-preguntas-pendientes-por-pantalla.md` | 11-12 | iteración |
| `dev_state/questions/2026-11-13-preguntas-pendientes-por-pantalla.md` | 11-13 | iteración final |

**Propuesta:** conservar `10-30` (canónico) y `11-13` (último); borrar `11-04`, `11-10`, `11-11`, `11-12`. **Requiere tu OK** (conviene revisar que la info siga vigente).

---

## 3. Preguntas iterativas "pendientes-actualizacion" — 2 archivos

| Ruta | Fecha |
|---|---|
| `dev_state/questions/2026-10-15-pendientes-actualizacion.md` | 10-15 |
| `dev_state/questions/2026-10-20-pendientes-actualizacion.md` | 10-20 |

**Propuesta:** conservar `10-20`; borrar `10-15`. **Requiere tu OK.**

---

## 4. Preguntas del instalador ya consolidadas — 7 archivos

Consolidadas en `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md`. Candidatas a borrar **una vez que apruebes el consolidado** (verificando que no se pierda detalle):

- `dev_state/questions/preguntas_pendientes_instalador.md`
- `dev_state/questions/2026-11-30-instalador.md`
- `dev_state/questions/2026-12-10-instalador-rutas.md`
- `dev_state/questions/2026-12-12-instalador.md`
- `dev_state/questions/2026-12-22-instalador-configuracion.md`
- `dev_state/questions/2026-12-24-instalador-rutas-y-pendientes.md`
- `temp/instalador markdowns/instalador2_preguntas.md`

**Confianza:** alta como "respondidas 2 veces". **Requiere tu OK.**

---

## 5. Propuestas históricas de `AGENTS.md` — 2 archivos

| Ruta | Estado |
|---|---|
| `dev_state/improvements/propuesta_actualizacion_agents.md` | aplicada (histórico) |
| `dev_state/improvements/2026-11-27-propuesta-cambio-agents.md` | no aplicada (histórico) |

**Propuesta:** borrar ambas (su contenido ya está reflejado o descartado). **Requiere tu OK.**

---

## 6. Material temporal en `temp/` — varios

`temp/` no forma parte del estado vigente y no se versiona. Candidatos a descartar tras su uso:

- `temp/instalador markdowns/implementar instalador.md` (duplicado de la plantilla centralizada)
- `temp/tirabotas.md`, `temp/tirabotas_snap.md`
- `temp/snapshot_github_2026-12-25.md`
- `temp/instalador markdowns/snapshot_instaladores_2026-12-25.md`

**Requiere tu OK** (los de `temp/` son de trabajo y algunos son insumo).

---

## Resumen

| Grupo | Cantidad | Confianza | Acción propuesta |
|---|---|---|---|
| 0. `*.md` vacíos | 0 | — | nada |
| 1. Snapshots ráfaga 11-12 | 18 | media-alta | borrar 18 |
| 2. Preguntas "por pantalla" | 4 de 6 | media | borrar 4, conservar 2 |
| 3. "pendientes-actualizacion" | 1 de 2 | media | borrar 1 |
| 4. Preguntas instalador consolidadas | 7 | alta | borrar tras aprobar consolidado |
| 5. Propuestas AGENTS históricas | 2 | alta | borrar |
| 6. `temp/` de trabajo | varios | media | borrar tras uso |

**Total candidato:** ~32–40 archivos (según grupos 2, 3 y 6).

**Decisión requerida:** confirma **grupo por grupo** qué autorizas a borrar. Con tu OK ejecuto `rm` + `git rm` y registro el resultado en `temp/CRM_INSTALADORES_INFORME_DE_CAMBIOS.PDF`.

---

**FIN DEL LISTADO** — propuesta, sin ejecutar.
