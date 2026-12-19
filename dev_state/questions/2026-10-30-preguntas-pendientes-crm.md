# Inventario canónico de preguntas pendientes de CRM

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


Fecha: 2026-10-30  
Alcance: CRM Servicio

Este archivo consolida las preguntas abiertas de `dev_state/questions/`, `specs/`, `docs/` y `agents/`. Es la fuente canónica para decidir qué temas siguen pendientes. No autoriza por sí mismo cambios de código, migraciones, ejecución de SQL, modificación del dump protegido ni cambios de `AGENTS.md`.

La copia de uso manual se encuentra en `test/preguntas_pendientes_crm.md`.

## 1. Entorno, proxy y empaquetado

1. ¿Cuál es la lista concreta de proxies inversos confiables y sus direcciones IP o rangos CIDR IPv4/IPv6?
2. ¿Qué topologías de proxy encadenado deben soportarse?
3. ¿Se aceptará también el encabezado estándar `Forwarded`, además de `X-Forwarded-Proto`, `X-Forwarded-Host` y `X-Forwarded-For`?
4. ¿Qué hosts públicos quedarán autorizados?
5. Cuando un encabezado reenviado falte o sea inválido, ¿se ignorará y continuará la solicitud o se rechazará?
6. ¿Cuál será el conjunto final de validaciones de entorno que bloqueará el instalador?
7. ¿Qué configuración y validación final de Vite/npm y assets compilados falta completar antes del empaquetado?
8. **Resuelta 2026-12-18:** las versiones exactas se fijan en `composer.lock` y `package-lock.json`. Composer fija Laravel `13.48.0`, Livewire `4.4.13`, PHPMailer `7.5.0` (`^7.4`), Collision `8.9.6` y PHPUnit `12.5.50`; npm fija Vite `8.4.4` y sus dependencias directas. La validación del paquete final y de los assets compilados sigue pendiente.
9. ¿Se mantendrá la compatibilidad PSR-4 de clases Laravel con la regla histórica de nombres minúsculos?

## 2. Esquema, SQL y configuración

10. ¿Debe realizarse una comparación formal entre el esquema instalado y `database/computacioncom_crm.sql`, incluyendo columnas, tipos, índices, claves foráneas, checks, triggers y huérfanos?
11. ¿Cuál es el diff SQL completo que se presentará antes de cualquier cambio autorizado?
12. ¿Qué decisiones de `PASSWORD_CHANGED_AT` requieren todavía validación en la base real y autorización `ACTUALIZAR SQL`?
13. ¿Qué precisión y escala tendrá cada clave de configuración de tipo `DECIMAL`?
14. ¿La unicidad lógica de `GLO_TABLES`, `GLO_BRANCH_TABLES` y `BCH_ID` quedará solo en backend o también se reforzará con índices/restricciones SQL?
15. ¿Cuándo se ejecutarán las correcciones referenciales de `cambios7.sql` y `cambios8.sql`, después de confirmar nombres, tipos, índices y huérfanos?
16. ¿Cómo se reconciliará definitivamente la discrepancia entre `SERVICE_STK_STMO` y `GLO_STK_ITEMS_MOV`/`GLO_STK_ITEMS_MAIN` del diagnóstico?
17. ¿Se autoriza actualizar las referencias de implementación `BCH_ENTITY` a `BCH_CRM` en código y SQL?
18. ¿Se conservará temporalmente `$_SESSION['BCH_ENTITY']` o se reemplazará por `$_SESSION['BCH_CRM']`?
19. ¿Qué dependencias de selección de CRM, sucursal y cambio de entidad deben actualizarse sin incorporar CRM Ventas?

## 3. Sucursales y configuración por sucursal

20. ¿Qué tipo y compatibilidad final tendrá `GLO_BRANCHES.BCH_TIMEZONE` en todas las instalaciones?
21. ¿Cómo se verificará en la base instalada la sucursal principal de CRM Servicio (`BCH_CRM = 2`, `BCH_HQ = 1`)?
22. ¿Cómo se implementará la separación efectiva entre `SYS_CONFIG` global y `GLO_BRANCH_CONFIG` por sucursal?
23. ¿La carga de `GLO_BRANCH_TABLES` se ejecutará desde una pantalla de configuración y no automáticamente al crear una sucursal?
24. ¿Qué pruebas comprobarán sucursal deshabilitada, vista consolidada y prohibición de persistir `BRANCH_ID = 0`?

## 4. Criptografía y recuperación

25. Pregunta reemplazada el 2026-11-03: la autorización vigente no requiere descifrar datos de permisos.
26. ¿Qué efecto tendrá la rotación sobre privilegios, contraseñas SMTP y demás valores cifrados existentes?
27. ¿Cuál será el procedimiento técnico si ambos `GLOBAL_ADMIN` olvidan sus contraseñas?
28. ¿Cómo se identificará al administrador recuperado y cómo se limitarán los intentos de recuperación?
29. ¿Cómo se garantizará que una recuperación no deje menos de dos `GLOBAL_ADMIN` habilitados?
30. ¿Qué mecanismo externo conservará la clave maestra independiente de recuperación?

## 5. Imagen corporativa

31. ¿Qué permisos de filesystem y controles compensatorios exactos tendrá `src/images/` para el procedimiento manual aprobado?
32. ¿Cómo se hará el respaldo y recuperación de `company_logo.png` y `service_image.jpg` antes de un reemplazo autorizado?
33. ¿Cómo se registrará la auditoría del reemplazo sin almacenar el contenido del archivo ni datos sensibles?

Decisiones ya cerradas y no reabrir: aplicación inmediata de la paleta; formatos, tamaños y validaciones de imágenes aprobados; nombres `company_logo.png` y `service_image.jpg`; fallbacks `company_logo_seguro.jpg` y `service_image_seguro.jpg`; reemplazo durante instalación por el instalador autenticado y posteriormente solo por `GLOBAL_ADMIN`; sin validación automática en cada inicio.

## 6. Login, contraseñas y bloqueo

34. ¿Cuál será el procedimiento exacto de desbloqueo cuando ambos `GLOBAL_ADMIN` no puedan autenticarse?
35. ¿Qué roles podrán desbloquear administrativamente a un usuario?
36. ¿Qué reautenticación adicional se exigirá para desbloquearlo?
37. ¿Qué estructura persistente registrará los intentos fallidos, bloqueos de 15 y 30 minutos y bloqueo administrativo?
38. ¿Cuál será la implementación final de la política estricta de contraseñas, incluyendo lista de comprometidas, caracteres permitidos e historial de reutilización?
39. ¿Cuál es la expresión SQL definitiva para el umbral de `SESSION_VERSION` y cómo se resolverán dos logins concurrentes?
40. ¿Qué pruebas verificarán `SESSION_VERSION`, vencimiento de contraseña, `REQUIERES_PSW_CHANGE`, cambio de IP e invalidación de sesiones?
41. ¿Qué pruebas cubrirán pestañas, ventanas, perfiles separados, inactividad y mezcla de contexto de sesión?

## 7. Sucursal durante el login y sesión

42. ¿Se confirma que cambiar de sucursal durante una sesión exige cerrar sesión e iniciar sesión nuevamente?
43. ¿Qué pruebas formales validarán la selección automática cuando existe una sola sucursal autorizada?
44. ¿Qué comportamiento tendrá una sucursal deshabilitada durante una sesión activa?

## 8. Stock y referencias comerciales

45. ¿Qué validación exacta se aplicará a `REFERENCE_ID` contra las claves reales de `SERVICE_INVS_HEADER` y `SERVICE_SVC_ORDERS`?
46. ¿Las referencias comerciales tendrán claves foráneas específicas o se validarán exclusivamente desde PHP?
47. ¿Cómo se comprobará que los nuevos movimientos respeten `MOV_REQUEST_ID`, `USERS_ID`, `QUANTITY`, `IN_OUT` y `MOV_TYPE`?

La migración de movimientos históricos no aplica actualmente porque `GLO_STK_ITEMS_MOV` está vacía; solo se reabrirá si se importan datos antiguos.

## 9. SMTP y notificaciones

48. ¿Qué destinatario o grupo recibirá el email de prueba durante la instalación?
49. ¿Qué URL pública exacta se utilizará para `Resolución de problemas` en los mensajes enviados?
50. ¿Qué pruebas confirmarán el failover entre SMTP principal y alternativo sin exponer credenciales?

## 10. Backup y restauración

51. ¿Cuál será el comportamiento exacto de la restauración de prueba en la base temporal?
52. ¿Qué comprobaciones mínimas validarán cada parte de un backup global antes de permitir descarga o restauración?
53. ¿Cómo se restaurará por separado el `Conjunto 1 - Datos`, el `Conjunto 2 - Código` o ambos?
54. ¿Qué formato y ubicación final tendrá `PURGE_BACKUP` antes de confirmar la purga?
55. ¿Qué registros impedirán duplicar la limpieza anual y cómo se verificará la retención de cinco días?
56. ¿Qué procedimiento seguirá el administrador cuando falle la eliminación automática de un backup vencido?

## 11. Instalador, cierre y primer módulo

57. ¿Qué marca persistente bloqueará el wizard una vez finalizado?
58. ¿Qué operación administrativa permitirá reabrir una fase individual?
59. ¿Qué información incluirá el resumen final y qué información deberá excluirse obligatoriamente?
60. ¿Cuál será el conjunto mínimo definitivo de pruebas de autenticación, RBAC, sucursales, sesiones, auditoría, seguridad, responsive, SMTP y reversión?
61. ¿Cuál será el primer módulo funcional: clientes, órdenes, stock, estados, textos o configuración?
62. ¿`BACKUP_OPERATOR` tendrá una ruta y controlador exclusivos antes de la navegación común?
63. ¿Se implementará primero una biblioteca central de autorización, auditoría y validación de sucursal?
64. ¿Qué módulo será candidato para un piloto aislado y reversible de Laravel sin alterar autenticación, backup ni operaciones críticas?

## Reglas de seguimiento

- Las preguntas SQL no autorizan ejecución. Para modificar el dump se requiere mostrar el diff completo y recibir exactamente `ACTUALIZAR SQL`.
- Para modificar `AGENTS.md` se requiere recibir exactamente `CAMBIAR DIRECTIVAS`.
- Las preguntas resueltas no deben volver a incorporarse a esta lista salvo que cambie explícitamente el alcance.
