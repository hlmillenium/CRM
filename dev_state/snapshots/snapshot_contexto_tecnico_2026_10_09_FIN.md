# SNAPSHOT_CONTEXTO_TECNICO_FIN

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


fecha: 2026-10-09
proyecto: CRM Servicio
version: 0.0.1
alcance_activo: CRM Servicio
alcance_pausado: CRM Ventas; cambios y ejecucion SQL

## stack

lenguaje: PHP 8.x con strict_types
framework: ninguno; PHP procedural/modular
librerias: PDO MySQL, OpenSSL, PHPMailer 6.9
base_activa: MySQL/MariaDB, esquema c8220_crm
persistencia: SYS_USERS, GLO_BRANCHES, SYS_CONFIG, SERVICE_*, SYS_ERRORLOG

## arquitectura

despliegue: contenido de src/ se copia a la raiz publica; nunca publicar /src/
entrada: src/index.php -> login; src/dashboard.php -> panel; src/logout.php -> cierre
config: src/config/{config.php,session.php,credenciales_mysql.php,manual_config.php}
libs: src/libs/{auth.php,sys_debug.php,backup_verification.php,installer_verification.php,smtp_mailer.php}
comun: src/menu.php, src/template.php, src/global.css
modulos: src/modules/sys/users/users.php; service/ y sales/ quedan para separacion posterior
sesion: __Host-SessionID; BASE_URL dinamica; BRANCH_ID en sesion; vista consolidada = 0 solo en sesion
autorizacion: SYS_USERS.PRIVILEGES cifrado; ROLE/SCOPE/BRANCH_IDS/TABLES; permisos no declarados denegados

## estado_codigo

verificado: todos los PHP pasan php -l; git diff --check limpio; login, sesion, logout, dashboard, ABM SYS_USERS y helpers tienen estructura implementada
no_e2e: no se probaron navegador, credenciales reales, conexion MySQL, SMTP, backup/restauracion ni purga
parcial: instalador completo, RBAC por tabla/accion, seleccion global de sucursal, GLOBAL_BACKUP/PURGE_BACKUP, SMTP completo y modulos funcionales de Servicio
bugs_riesgos: crm_touch_access referencia SERVICE_UACCESS no confirmado en esquema; administracion global de usuarios necesita resolver claves por sucursal; APPLICATIONS aun no se valida en login; backup_verification sigue siendo por sucursal y no GLOBAL_BACKUP
sql: database/c8220_crm.sql protegido; modificaciones pausadas y no ejecutar SQL sin diff completo + autorizacion exacta ACTUALIZAR SQL

## reglas

tipado: declare(strict_types=1), PDO con prepared statements y emulate prepares desactivado
nombres: archivos/directorios PHP en minusculas; tablas conservan prefijos SYS_/SERVICE_/SALES_
rutas: filesystem con __DIR__/APP_ROOT; URLs publicas con BASE_URL; escapar HTML con htmlspecialchars
seguridad: password_hash/password_verify, CSRF random_bytes, session_regenerate_id, cookie __Host-, HTTPS, no secretos en logs
roles: GLOBAL_ADMIN sin restricciones funcionales y auditado; BACKUP_OPERATOR solo GLOBAL_BACKUP; GLOBAL_* global; BRANCH_* mediante BRANCH_IDS
estado: preguntas en dev_state/questions/; mejoras en dev_state/improvements/; snapshots en dev_state/snapshots/

## backlog_manana

1. Crear bootstrap/autorizador comun: validar tabla+accion+sucursal en cada endpoint y resolver correctamente privilegios multi-sucursal.
2. Implementar primer modulo funcional de CRM Servicio, comenzando por el flujo que se confirme: clientes u ordenes.
3. Separar e implementar el flujo real GLOBAL_BACKUP/PURGE_BACKUP y resolver las preguntas de esquema pendientes sin modificar SQL aun.

reactivacion: leer este archivo, AGENTS.md, dev_state/questions/2026-10-09-pendientes-codigo-servicio.md y dev_state/improvements/2026-10-09-mejoras-trabajo-servicio.md antes de editar.
