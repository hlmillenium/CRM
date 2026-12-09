# CRM — Snapshot técnico 2026-11-30 FIN

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


## 1. Objetivo
Cerrar documentalmente CRM, consolidar instalador y almacenamiento auxiliar, preservar datos y preparar continuidad. Exclusivamente hlmillenium/CRM.

## 2. Estado actual
Desarrollo exclusivamente; sin producción CRM actual. PHP 8.4, Laravel 13, MariaDB 10.6, PHPUnit 12 y Livewire 4 como objetivos. Laravel existente CRM Service; arquitectura objetivo Service, Ventas y Administración Central con BD compartida, identidad común Ventas/Service y sesiones independientes, Central independiente. Release 0.0.2, desarrollo true, version.json raíz maestro y copia runtime idéntica por blob 1dacee73cd82fb24a0232b609aa741e7492f62b5. HOME privado, public_html/crm público, crm/current apunta al release, shared/.env y storage privados; cPanel pendiente de verificar. Preflight nativo solo lectura; security.php no integrado; no hay ZIP funcional acreditado.
SQLite: 13 bases auxiliares en Drive CHATGPT/PROYECTOS/CRM https://drive.google.com/drive/folders/1ffU-GfJXWa8ZNklVb7plgupbgcyq0drp ; sqlite/, backups/, snapshots/, exports/, manifests/. Subida y recuperación reportadas; carga parcial 67 registros reportados. Inventario y esquema MariaDB pendientes. GitHub conserva fuentes y esquemas; nueve esquemas versionados, cuatro adicionales pendientes. No confundir con SQLite privado del instalador.
Inventario recursivo del árbol 610a6375e2200c60cfe20faf0d85f228a33a674b: 30.856 entradas, no truncado. Inventario anterior 30.827, JSON en dev_state/sqlite/inventory/54b87072/. Metadatos no equivalen a revisión integral de contenido.

## 3. Archivos modificados en cierre
- AGENTS.md
- agents/coordinador_sqlite.md
- skills/qa_sqlite/README.md
- specs/spec_rutina_instalacion.md
- docs/manual_mantenimiento.md
- dev_state/manuals/instalador_estado_2026-11-30.md
- home/crm/installer/README.md
- dev_state/sqlite/OPERACION.md
- dev_state/questions/2026-11-30-cierre-tecnico.md
- dev_state/improvements/2026-11-30-cierre-sqlite.md
- snapshots/snapshot_contexto_tecnico_2026_11_30_FIN.md (este archivo)
Base del cierre: 610a6375e2200c60cfe20faf0d85f228a33a674b; último commit previo al snapshot e42a10dc0c34fcaf506c309cf87d8ec4c79415ab. Sin cambios de fuente.

## 4. Decisiones
Instalador nivel 1 PHP nativo >=8.0 independiente; CRM >=8.4; nivel 2 Laravel para operaciones sensibles. Doble habilitación desarrollo true y desarrollo.json privado, Argon2id, operaciones explícitas, HTTPS, CSRF, limitación de intentos, sesiones breves, auditoría sin secretos. Crear primer GLOBAL_ADMIN solo si no existe; recuperar existente conservando ID y revocando sesiones. No habilitar recuperación hasta validar. Producción futura excluye recuperación.
SQLite auxiliar autorizado; copias locales, escritor único, revisión remota, respaldo previo, hashes e integridad, sin secretos ni datos operativos. No asumir sincronización automática.
Roles de permisos y tareas separados, granularidad menú/tabla/campo/acción, escalamiento jerárquico. Cajas Simples ronda 1 aprobada, completa suspendida; Bancos y Valores decisiones aprobadas, implementación gradual; Stock y maestros pendientes. Consultar especificaciones y decisiones originales antes de implementar. Sucursales/divisiones no se eliminan; HQ por división; BRANCH_ID 0 solo vista consolidada. SQL neutro, sin triggers ni procedimientos.

## 5. Problemas
Inicializador solo nueve esquemas; inventario fijo; actualización segura Drive y Codex no probadas. Instalador sin conexión real MariaDB ni arranque Laravel; security.php no invocado por entrada pública. Validación de versión, propiedad y TOCTOU pendientes. el nombre anterior de la tabla de sucursales/DIVISION_ID/BCH_HQ documentados en dump histórico, GLO_BRANCHES objetivo; BCH_CRM histórico no acreditado. BRANCH_ID obligatorio y escrituras globales requieren reconciliación. No cambiar esquema sin autorización. Topología cPanel, permisos, symlink, Argon2id/PDO SQLite pendientes. Skills QA README no acredita descubrimiento automático.

## 6. Pruebas realizadas
En este cierre: consulta árbol Git recursivo no truncado; lectura de documentos seleccionados, tres PHP del instalador y dos version.json; coincidencia de blobs de versión; escrituras documentales aceptadas. No se ejecutaron PHP, PHPUnit, GA, MariaDB ni pruebas cPanel. Resultados anteriores de SQLite y QA deben recuperarse con evidencia; no registrar PASS por relato. La revisión de contenido no fue exhaustiva.

## 7. Pendientes
Ver dev_state/questions/2026-11-30-cierre-tecnico.md y dev_state/improvements/2026-11-30-cierre-sqlite.md (17 tareas). Prioridades: inventario, DDL, decisiones, snapshots, evidencia GA, dependencias, inicializador, actualización segura Drive, sincronización, respaldos, concurrencia, migraciones, FTS5, skills, Codex, retención, informe. Instalador: completar prevuelo, integrar seguridad, operaciones Laravel, pruebas negativas, ZIP y validación cPanel con autorización. No dar por terminada ninguna etapa sin evidencia.

## 8. Próximo paso
Recuperar copias SQLite de Drive y verificar SHA-256, integrity_check y foreign_key_check con evidencia reproducible; reconciliar inventario Git actual. Solicitar autorización específica antes de modificar initialize.py, añadir esquemas auxiliares o tocar PHP. Consultar AGENTS.md y coordinador SQLite.

## 9. Restricciones y autorizaciones
Cierre autorizado solo documental. No modificar fuente, workflows, configuración crítica, dump database/computacioncom_crm.sql, MariaDB ni hosting. Preservar todos los datos incluidos los de prueba; no DROP/TRUNCATE/migrate:fresh ni borrados masivos. Excluir y conservar temp/, *.md.bak, Z_* y W_*. No incrementar versión sin AUTORIZO VERSION NUEVA. SQL y pruebas requieren alcance autorizado; operaciones destructivas solo en aislado expresamente autorizado. No publicar secretos. Otros repositorios fuera de alcance. Ante conflicto o necesidad de tocar código detener y pedir autorización. 
