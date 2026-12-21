# Snapshot de continuidad CRM — 2026-12-19

> Actualización 2026-12-21: se generalizaron las menciones a la rama revisada por solicitud del usuario. El usuario indicó que prevé borrarla; esta actualización no ejecuta el borrado.

## Motivo

Continuidad de la revisión e integración de una rama de trabajo del instalador en `main`, conforme al flujo vigente en ese momento y a la instrucción entonces vigente de conservar las ramas hasta terminar la integración de todas. Luego se debía pedir autorización antes de borrar ramas.

## Fuentes consultadas

- `AGENTS.md` en `main`, con actualización documental del 2026-12-19.
- `docs/desarrollo/directivas/instalador/README.md`.
- `docs/desarrollo/directivas/instalador/01_acceso.md`.
- `docs/desarrollo/directivas/instalador/02_env.md`.
- `docs/desarrollo/directivas/instalador/03_crypto.md`.
- `docs/estructura_directorios_crm.md`.
- `docs/manual_instalacion.md` y `docs/manual_proyecto.md`.
- Comparación remota entre `main` y la rama de trabajo del instalador.

## Directivas vigentes relevantes

- Se distribuyen dos ZIP: el usuario extrae el instalador PHP nativo y este extrae el ZIP de la aplicación.
- Paso 1: mostrar el subdirectorio público, su ruta relativa al DocumentRoot y su ruta física; pedir el HOME físico; preparar directorios y registrar rutas dinámicamente en `<directorio público CRM>/.config/home_dir.php`.
- Paso 2: preparar `.env`, preservando una APP_KEY válida existente.
- Paso 3: preparar `.crypto` para claves propias del CRM.
- Paso 4: base de datos. Esta documentación no autoriza alterar esquema o datos.
- AES-256-GCM se aprobó para datos propios nuevos: clave de 32 bytes, nonce de 12 bytes único por clave y etiqueta de autenticación de 16 bytes. El formato, rotación, custodia y recuperación siguen pendientes.
- Distinguir decisiones documentadas de implementación y pruebas. No regenerar claves ante errores de lectura o permisos.

## Estado de la rama revisada

La comparación remota reportó la rama divergida: 15 commits adelante y 39 detrás de `main` después de los cambios actuales de integración. Cambios enumerados en la comparación:

- Reorganización/renombre de entradas, CSS y assets públicos a `WWW/crm/app/`.
- Cambios en directivas de pasos 1–3, estructura de directorios, manuales y `AGENTS.md`.
- Adición de `docs/desarrollo/directivas/instalador/estado_integracion_pasos_2_3.md`.

La estructura pública ya se representa en `main`; las entradas y archivos de la rama no se copiaron encima de versiones más nuevas de `main`. Las directivas actuales de pasos 1–3 en `main` contienen el flujo actualizado. El texto de la rama que describe `WWW/crm/.config/home_dir` sin extensión y la secuencia anterior de releases quedó clasificado como histórico, no como directiva vigente.

## Cambios realizados en main durante esta integración

1. Se creó `docs/desarrollo/directivas/instalador/estado_integracion_pasos_2_3.md` con el estado adaptado, dependencias y pendientes verificables.
2. Se enlazó el documento desde `docs/desarrollo/directivas/instalador/README.md`.

Commits de integración documental:
- `5db0fe7d514648eabe18eab11a59ab99f97abe5a` — crear seguimiento vigente de pasos 2 y 3.
- `6a063e6a1fa04b44517c711774e7f0c0a24e9fa0` — enlazar seguimiento desde el índice.

La integración realizada es por contenido adaptado. Los 15 commits originales siguen apareciendo como exclusivos de la rama; no se hizo un merge literal porque la rama incluye directivas y descripciones históricas que no corresponden al estado vigente. La rama se conserva a solicitud del usuario.

## Hechos confirmados y límites

- Se verificó por lectura remota que el nuevo documento existe en `main` y que el índice lo enlaza.
- Los documentos de pasos 2 y 3 en `main` ya describen preservación de APP_KEY y los parámetros acordados de AES-256-GCM.
- El diagnóstico AES en servidor se registra como información reportada por el usuario; no demuestra integración del instalador, almacenamiento persistente o recuperación de claves.
- No se ejecutaron pruebas ni se cambió PHP, SQL, configuración del servidor o datos.
- No se borró ni modificó la rama fuente.

## Pendientes

- Integrar/revisar las demás ramas antes de solicitar autorización de borrado.
- Definir e implementar, con las autorizaciones aplicables, el formato y recuperación de `.crypto`, límites de uso y rotación.
- Verificar la carga efectiva de `.env` por Laravel y la ruta dinámica en código; preservar cualquier configuración existente y planificar transiciones sin sobrescritura.
- Probar el instalador y verificar ubicaciones/permisos en el entorno autorizado. La documentación actual no acredita esas pruebas.
- Al terminar la integración de todas las ramas, pedir autorización explícita antes de borrar la rama de trabajo del instalador.

## Próximo punto de continuidad

Continuar con la siguiente rama acordada. Mantener disponible la rama de trabajo del instalador hasta cerrar la integración de todas las ramas y obtener autorización para borrarla.
