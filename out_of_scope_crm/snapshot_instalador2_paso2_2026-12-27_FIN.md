# Snapshot de contexto técnico — instalador2 (paso 2) — 2026-12-27 FIN

> **Ubicación:** `out_of_scope_crm/` (material fuera del estado vigente de CRM, `AGENTS.md §2.2`).
> **Alcance:** estado general del trabajo al 2026-12-27. No acredita pruebas en hosting. **No autoriza** cambios de código/SQL ni despliegues.

## 1. Contexto
- CRM en fase de **desarrollo**. Repositorio GitHub `hlmillenium/CRM` (SSH), rama **`main`**, sincronizada con `origin/main`.
- `version.json` = `{ "version": "0.0.2", "desarrollo": true }` (**sin cambios**).
- Instaladores: **instalador1** (archivo único `<raíz pública>/instalador.php`) e **instalador2** (versionado `<raíz pública>/releases/<versión>/instalador2/installer.php`).

## 2. Documentación consolidada del instalador
- `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` — preguntas abiertas (IDs `I1/I2/R/DB/OP`), sección **F** "no volver a preguntar".
- `dev_state/CRM_INSTALADORES_INSTRUCCIONES.md` — instrucciones/decisiones vigentes; §5 = Pasos 1 y 2 de instalador2.

## 3. Limpieza de obsoletos/duplicados (2026-12-26)
- **37 archivos** eliminados (`rm` + `git rm`): 18 snapshots de ráfaga 2026-11-12, preguntas iterativas (por-pantalla 11-04/10/11/12, pendientes-actualizacion 10-15), 6 preguntas de instalador consolidadas + `temp/instalador2_preguntas.md`, 2 propuestas históricas de AGENTS, 5 temporales.
- Referencias colgantes corregidas en **19 archivos** `*.md` (vivos e históricos).
- `blank_database.sql` (dump) publicado con **autorización explícita** (`§8.1.12`).

## 4. Directivas y herramientas (AGENTS.md)
- **§2.2:** `temp/` → **`out_of_scope_crm/`** (y subdirectorios) excluidos; "conservar sin modificar ni eliminar" (`CAMBIAR DIRECTIVAS`).
- **§2.2.1:** política de eliminación de archivos `*.md` vacíos (`CAMBIAR DIRECTIVAS`).
- **`## 13.00` funciones duplicadas** (era `## 14.00`; reorg 2026-12-27) — buscar/reutilizar; nunca `git commit --no-verify`; si falla `tools/duplicadas.php`, eliminar el duplicado.
- **Herramientas:** `tools/duplicadas.php` + `.githooks/pre-commit` (`core.hooksPath=.githooks`). PHP del entorno 8.6.1.

## 5. Redefinición de pasos de instalador2 (2026-12-27)
- **Paso 1 = Acceso** (mecanismo propio `crm_install2_issue_key()`; sesión `__Host-Installer2SessionID`; clave 15 min; throttle 3/30 min). Independiente de instalador1.
- **Paso 2 = Localizar/leer `home_dir.php` + verificación** (pantalla dividida; selector **Fase 1/Fase 2**; por defecto Fase 2).
- **Pasos 3+ pendientes** de redefinición (I2-18).
- Documentos corregidos: `docs/manual_instalacion.md §3`, `docs/desarrollo/directivas/instalador/README.md`, `04_base_de_datos.md`.

## 6. Implementación del paso 2 (código)
`WWW/instalador2/releases/0.0.2/installer.php` (versión **0.0.2**, sin tocar `version.json`):
- `crm_install2_read_home()` lee/valida `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`).
- Pantalla dividida: **izquierda = estado**, **derecha = selector Fase 1/Fase 2 + lista** (`layout-invert`).
- **Fase 1** = lista de verificación de instalador1 (PHP, directorios, `home_dir.php`, `.env`, `.crypto`).
- **Fase 2** = primer renglón **`home_dir` = «Leído ok»** + módulos restantes `PENDIENTE`.
- Funciones nuevas: `crm_install2_status_class`, `_status_table`, `_php_requirements`, `_directory_status`, `_fase1_statuses`, `_fase2_statuses`, `_phase_tabs`. `render_page` reusa `_status_table` y acepta `$swapColumns`.
- Ficha: `docs/desarrollo/modulos/instalador/funciones/instalador2_paso2.md`.

## 7. Estado implementado vs pendiente
- **Implementado local:** gate/mapa `V2` y confirmación en instalador1; `.env`/`.crypto` en instalador1; paso 0 (acceso) y paso 2 (verificación) en instalador2.
- **Pendiente:** pasos 3+ de instalador2 (wizard), base de datos, integración Laravel por constantes, bloqueo HTTP de archivos internos, empaquetado alineado y **pruebas en hosting/HTTPS/MariaDB**.

## 8. Commits de la sesión (2026-12-26/27)
- `c6c5571` consolidar preguntas/instrucciones + limpiar obsoletos
- `d6c9f0f` `.gitkeep` de `out_of_scope_crm/`
- `eccafc6` mover material fuera de alcance a `out_of_scope_crm/`
- `45c6aa5` AGENTS §2.2 (out_of_scope_crm)
- `26cde49` mover registros a `Depuracion Instaladores/`
- `e2a9d15` AGENTS §14.00 + hook pre-commit
- `8bcf5a4` instalador2 paso 2 (Fase 1/Fase 2) + corrección de pasos
- `18707ba` invertir columnas de la pantalla del paso 2
- `a05dd44` snapshot en `out_of_scope_crm/`
- `49dad43` reorg `AGENTS.md` (13.00/14) + diccionario + notas

## 9. Validaciones y evidencias
- `php -l` OK en `WWW/instalador2/releases/0.0.2/installer.php`.
- `tools/duplicadas.php` (hook) OK sin duplicados nuevos; `--todas` muestra pares preexistentes `HOME/crm/app` ↔ `HOME/crm/current`.
- **No** se ejecutaron pruebas funcionales en hosting, HTTPS real, MariaDB ni SQL.

## 10. Pendientes / preguntas abiertas
- Pasos 3+ de instalador2 (I2-18); contenido de la lista de Fase 2 (I2-19).
- `AGENTS.md §5.1` también numera pasos → requiere `CAMBIAR DIRECTIVAS`.
- **Nota de coherencia:** el snapshot se creó en `out_of_scope_crm/`, cuya regla `§2.2` dice "conservar sin modificar". Se hizo con autorización explícita; para uso habitual convendría exceptuar snapshots en `§2.2` (`CAMBIAR DIRECTIVAS`) o ubicarlos en `dev_state/snapshots/`.

## 11. Cierre documental y reorg de AGENTS.md — 2026-12-27 (cont.)

- **AGENTS.md reorganizado:** `## 13.00 funciones duplicadas` quedó antes de `# 14. Historial de estado`; sub-ítems renumerados `14.1…14.13`. Sin referencias colgantes a `13.x`.
- **Diccionario** (`dev_state/manuals/diccionario_terminos.md`): bloque **Instaladores** (13 fichas) y correcciones `AES-256-GCM` y `PHPMailer ^7.4`.
- **Notas** (`dev_state/manuals/notas_de_desarrollo.md`): bloque 2026-12-27 y corrección V1→V2.
- **Informe de cambios** (`out_of_scope_crm/Depuracion Instaladores/CRM_INSTALADORES_INFORME_DE_CAMBIOS.PDF`): regenerado con el estado al cierre.
- **Git:** árbol limpio; `temp/` sin archivos rastreados.
- **Pendiente:** `AGENTS.md §5.1` aún numera pasos (requiere `CAMBIAR DIRECTIVAS`) cuando se definan los pasos 3+.

---

**FIN DEL DOCUMENTO**
