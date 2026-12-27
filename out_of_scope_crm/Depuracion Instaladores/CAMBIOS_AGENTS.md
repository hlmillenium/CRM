# Cambios propuestos a `AGENTS.md`

**Estado:** **APLICADO el 2026-12-26 — Cambio 1** (autorización `CAMBIAR DIRECTIVAS`). El **Cambio 2** (opcional) **no** fue aplicado.
**Fecha:** 2026-12-26.
**Autorización requerida:** `AGENTS.md` §1.3 exige la frase exacta **`CAMBIAR DIRECTIVAS`** y detención previa. Sin esa frase, no se aplica.

> Registro: no se ha editado `AGENTS.md`. Este archivo vive en `temp/`, que no forma parte del estado vigente (`§2.2`).

---

## Cambio 1 — Política de eliminación de archivos Markdown vacíos

### Antes (texto vigente)

`AGENTS.md` **no contiene ninguna cláusula** sobre eliminación de archivos `*.md` vacíos. Lo más cercano es `§2.2`:

> «Los archivos cuyo nombre termine exactamente en `*.md.bak` son respaldos históricos [...] conservarlos sin modificar ni eliminar».

Es decir: no existe (a) definición de "archivo vacío", (b) criterio de tamaño, ni (c) alcance/extensiones afectadas.

### Después (propuesto — insertar en `§2.2`)

> **Eliminación de archivos `*.md` vacíos.** Se consideran vacíos los archivos con extensión `*.md` (minúsculas) que (a) tengan `0` bytes, (b) tengan menos de `10` bytes, o (c) contengan únicamente espacios o saltos de línea. Estos archivos podrán eliminarse, aplicando tanto a versionados como a no versionados. **Quedan excluidos explícitamente:** `*.md.bak` (protegidos por §2.2), `AGENTS.md`, todo archivo bajo `database/` (§4.3), y el contenido de `.git/`, `vendor/`, `node_modules/`, `storage/`, `temp/`, `.config/`, `.env` y `.crypto`. La eliminación requiere autorización explícita del usuario y se registra sin exponer secretos.

### Alcance del cambio

- **Extensión afectada:** solo `*.md` (minúsculas).
- **Criterio de "vacío":** `0` bytes **o** `<10` bytes **o** solo whitespace.
- **Rutas:** todo el repositorio, recursivo.
- **Estado Git:** tracked y untracked.
- **Exclusiones:** `*.md.bak`, `AGENTS.md`, `database/`, `.git/`, `vendor/`, `node_modules/`, `storage/`, `temp/`, `.config/`, `.env`, `.crypto`.

### Evidencia / impacto

- Reconocimiento del **2026-12-26**: en el repositorio **no existe ningún `*.md` vacío** (0 con `0` bytes; 0 con `<10` bytes; 0 solo whitespace). Los únicos 0-bytes son los `.gitkeep` de `WWW/instalador1` y `WWW/instalador2`, que no son `*.md`. ⇒ **la regla es preventiva**, no elimina contenido actual.
- Sin conflicto con `§2.2` (los `*.md.bak` no son `*.md`) ni con `§4.3`.

### Autorización

No se aplica hasta recibir exactamente:

```text
CAMBIAR DIRECTIVAS
```

---

## Cambio 2 (opcional) — Nota de vigencia de la documentación de instaladores

### Antes

La documentación de instaladores está dispersa y `AGENTS.md` §5.2 remite a `docs/desarrollo/directivas/instalador/`.

### Después (propuesto)

> La documentación vigente del instalador se consolida en `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` (preguntas abiertas) y `dev_state/CRM_INSTALADORES_INSTRUCCIONES.md` (instrucciones/decisiones). Los documentos de `docs/desarrollo/directivas/instalador/` se conservan como referencia por paso; las preguntas obsoletas o repetidas quedan subordinadas a los consolidados.

**Estado:** opcional; no aplicar sin tu confirmación.

---

**FIN** — propuesta sin aplicar. Requiere `CAMBIAR DIRECTIVAS`.
