# Preguntas y bloqueos — cierre 2026-11-30

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.

- Q1: actualización binaria segura de Drive, control de revisiones y escritor único; validar antes de sustituir originales.
- Q2: inicializador nueve esquemas vs trece bases; faltan esquemas versionados de database/security/sessions/environments. Requiere autorización para modificar initialize.py y añadir SQL auxiliar.
- Q3: integración security.php con entrada pública y Laravel, HTTPS/CSRF/rate limit/sesiones; requiere autorización de código. Validar formato de versión, propiedad de archivos y TOCTOU.
- Q4: verificar topología cPanel, symlink current, permisos, PDO SQLite y Argon2id.
- Q5: reconciliar el nombre anterior de la tabla de sucursales/GLO_BRANCHES, BCH_CRM/BCH_HQ/DIVISION_ID y BRANCH_ID obligatorio; no tocar dump ni datos.
- Q6: confirmar política de dos GLOBAL_ADMIN al finalizar instalación frente a primer administrador de desarrollo.
- Q7: recuperar evidencia real de GA, pruebas PHP y hashes de Drive; no promover resultados históricos no reproducidos.
- Q8: verificar descubrimiento real de skills en Codex y acceso de Codex a Drive.
