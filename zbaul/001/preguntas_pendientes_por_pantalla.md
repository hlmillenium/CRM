# Preguntas pendientes por pantalla de CRM Servicio

Fecha: 2026-10-30  
Fuente canónica detallada: `dev_state/questions/2026-10-30-preguntas-pendientes-crm.md`

## 1. Prevuelo y entorno

- Proxies confiables, CIDR, proxies encadenados y encabezados aceptados.
- Hosts públicos autorizados y política ante encabezados inválidos.
- Validaciones de entorno que bloquean el avance.

## 2. Dependencias y assets

- Validación final de Vite/npm, assets compilados y dependencias exactas.
- Compatibilidad definitiva entre nombres minúsculos y PSR-4.

## 3. Conexión y esquema

- Comparación formal entre esquema instalado y dump protegido.
- Diff SQL completo y autorización de cambios.
- Validación de `PASSWORD_CHANGED_AT` en la base real.
- Precisión y escala de claves `DECIMAL`.
- Unicidad de `GLO_TABLES`, `GLO_BRANCH_TABLES` y `BCH_ID`.
- Aplicación controlada de las FKs de `cambios7.sql`/`cambios8.sql`.
- Reconciliación de `SERVICE_STK_STMO` con `GLO_STK_ITEMS_MOV`/`GLO_STK_ITEMS_MAIN`.
- Corrección autorizada de referencias `BCH_ENTITY`/`BCH_CRM`.

## 4. Sucursal principal y configuración

- Validación final de `BCH_TIMEZONE`.
- Confirmación de HQ CRM Servicio en la base instalada.
- Separación efectiva entre configuración global y por sucursal.
- Carga controlada de `GLO_BRANCH_TABLES`.
- Pruebas de sucursal deshabilitada, vista consolidada y `BRANCH_ID = 0`.

## 5. Criptografía y recuperación

- Rotación de clave/IV y efecto sobre datos cifrados.
- Recuperación cuando ambos `GLOBAL_ADMIN` no pueden entrar.
- Identificación, límites y auditoría de recuperación.
- Conservación mínima de dos administradores globales.
- Custodia externa de la clave de recuperación.

## 6. Configuración visual

- Permisos de filesystem y controles compensatorios de `src/images/`.
- Respaldo y recuperación antes de reemplazar imágenes.
- Auditoría del reemplazo sin guardar contenido sensible.

Decisiones cerradas: paleta inmediata; `company_logo.png`; `service_image.jpg`; fallbacks `company_logo_seguro.jpg` y `service_image_seguro.jpg`; reemplazo autorizado por instalador durante instalación o por `GLOBAL_ADMIN` después; sin validación automática en cada inicio.

## 7. Login y usuarios

- Desbloqueo cuando ambos `GLOBAL_ADMIN` olvidan sus contraseñas.
- Roles autorizados para desbloquear y reautenticación requerida.
- Estructura de intentos fallidos, bloqueos y bloqueo administrativo.
- Política completa de contraseñas e historial.
- Fórmula y concurrencia de `SESSION_VERSION`.
- Pruebas de expiración, cambio obligatorio, IP, sesiones y pestañas.

## 8. Selección de sucursal y sesión

- Confirmación del cambio de sucursal con cierre y nuevo login.
- Pruebas de selección automática y sucursal deshabilitada en sesión.

## 9. Stock y referencias

- Validación de `REFERENCE_ID` contra claves reales.
- Decidir FKs específicas o validación PHP.
- Pruebas de los campos obligatorios de nuevos movimientos.

## 10. SMTP

- Destinatario del email de prueba.
- URL pública de resolución de problemas.
- Pruebas de failover sin exposición de credenciales.

## 11. Backup, restauración y purga

- Restauración de prueba en base temporal.
- Validación de partes de backup.
- Restauración de datos, código o ambos.
- Formato/ubicación de `PURGE_BACKUP`.
- Marca anual, retención y fallo de eliminación.

## 12. Cierre y primer módulo

- Marca persistente de cierre y reapertura administrativa del wizard.
- Resumen final sin secretos.
- Pruebas mínimas definitivas.
- Primer módulo funcional.
- Ruta exclusiva de `BACKUP_OPERATOR`.
- Biblioteca central de autorización/auditoría/sucursal.
- Módulo candidato para piloto Laravel reversible.
