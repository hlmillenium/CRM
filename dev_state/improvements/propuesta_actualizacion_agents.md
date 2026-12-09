# Propuesta de actualización de AGENTS.md

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> Documento histórico. Las propuestas de configuración SMTP y criptografía por sucursal quedaron reemplazadas por las decisiones confirmadas el 2026-10-15. Consultar el snapshot vigente y `dev_state/questions/2026-10-15-pendientes-actualizacion.md` antes de reutilizar cualquier propuesta.

## Estado

La propuesta fue autorizada y aplicada en `AGENTS.md`. Este archivo conserva el detalle comparativo de los cambios realizados.

La modificación fue autorizada expresamente por el usuario mediante:

```text
CAMBIAR DIRECTIVAS
```

## Resumen

Las siguientes decisiones fueron aprobadas durante el análisis de `crm_service` y deberían reflejarse en `AGENTS.md` cuando exista autorización.

## Cambios propuestos

| Tema | Situación actual | Redacción propuesta |
|---|---|---|
| BASE_URL | Se indica una URL fija y se guarda en sesión. | Al iniciar una sesión, calcular `BASE_URL` desde la solicitud HTTPS, incluyendo el subdirectorio de instalación. Guardarla una sola vez en `$_SESSION['BASE_URL']`. Todos los recursos públicos deben construirse desde esa sesión. |
| HTTPS | Se exige cookie segura, pero no se define el entorno de desarrollo. | El sistema debe ejecutarse mediante HTTPS. La cookie debe conservar prefijo `__Host-`, `Secure`, `HttpOnly`, `SameSite=Strict` y `Path=/`. |
| Proxy | No existe una especificación operativa. | Si se usa proxy inverso, solo se confiará en encabezados reenviados desde proxies declarados como confiables. Aplicar las restricciones documentadas en `docs/requisitos_proxy.md`. |
| Clave AES | Se menciona AES-256-CBC, sin definir almacenamiento del IV. | Para cada `BRANCH_ID`, guardar la clave en `SYS_CONFIG` con `CONFIG_ID = 'DEFAULT_PU_KEY_____1'` y el IV en `CONFIG_ID = 'DEFAULT_PU_IV______1'`. Generarlos al instalar y al crear una sucursal. |
| Configuración por sucursal | Se menciona `BRANCH_ID`, pero no se define el alcance de la clave. | La clave AES, el IV y la configuración SMTP se resuelven por `BRANCH_ID`. `SYS_USERS.BRANCH_ID` es la sucursal predeterminada del usuario. |
| Usuarios y sucursales | No se define selección de sucursal al iniciar sesión. | El login debe mostrar todas las sucursales activas. Seleccionar por defecto `SYS_USERS.BRANCH_ID`; si está deshabilitada, seleccionar la primera activa. Guardar la elegida en `$_SESSION['BRANCH_ID']`. |
| Sin sucursales activas | No se define la excepción administrativa. | Si no hay sucursales activas, los usuarios normales no ingresan. Un `GLOBAL_ADMIN` con permisos globales activos puede ingresar para crear o habilitar sucursales y luego debe seleccionar una activa. |
| RBAC normalizado | La autorización anterior se basaba en un campo inexistente. | Usar `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`. Los permisos se definen por tabla con `CREATE`, `READ`, `UPDATE`, `DELETE`, `LIST` y `DISABLE`; lo no declarado queda denegado. |
| Administradores | No se distinguen administradores globales y de sucursal. | Usar `ROLE`: `GLOBAL_ADMIN`, `BRANCH_ADMIN`, `GLOBAL_USER` y `BRANCH_USER`. Usar `SCOPE = GLOBAL` o `SCOPE = BRANCH`. `GLOBAL_ADMIN` puede usar `TABLES: {"*": ["*"]}`. |
| Errores | Se propone registrar todo en `SERVICE_SYS_LOGS`. | Crear `SYS_ERRORLOG` para errores técnicos y funcionales, separada de la auditoría de `SERVICE_SYS_LOGS`. Usar el SQL documentado en `specs/spec_errorlog_email_smtp_installer.md`. |
| Errores de configuración | No se define un procedimiento de resolución. | Mostrar al usuario un mensaje claro con código `CATEGORIA-COMPONENTE-NNN`, registrar el error y documentar la solución en `docs/manual_mantenimiento.md`. No mostrar trazas, rutas, claves ni SQL sensible. |
| Avisos por email | No se define el canal de notificación. | Usar PHPMailer conectado a un SMTP externo. Enviar HTML y texto plano a administradores de sucursal; errores de severidad 3 o 4 también a administradores globales. |
| SMTP | No se define almacenamiento. | Guardar transporte SMTP global en `SYS_CONFIG` y solo `MAIL_FROM_EMAIL`/`MAIL_FROM_NAME` en `GLO_BRANCH_CONFIG`. Instalar con `composer require phpmailer/phpmailer`. |
| Menú de mantenimiento | No existe opción de resolución. | En `CONFIGURACIÓN`, agregar `Resolución de problemas`; `ABML Users` también se administra desde `CONFIGURACIÓN`. ABML significa Alta, Baja, Modificación y Listados. |
| Retención | No se define una política común. | Conservar `SERVICE_SYS_LOGS` y `SYS_ERRORLOG` durante 12 meses. Avisar por email, generar un respaldo y eliminar los registros durante los primeros días de marzo, una sola vez por año. |

## Archivos relacionados

- `specs/spec_errorlog_email_smtp_installer.md`
- `docs/manual_mantenimiento.md`
- `docs/requisitos_proxy.md`
- `specs/preguntas_pendientes_instalador.md`

## Decisiones incorporadas después de la revisión

- La limpieza anual generará primero un respaldo y luego eliminará los registros vencidos.
- El texto final del menú será `Resolución de problemas`.
- El catálogo inicial de códigos fue aprobado.
- La configuración SMTP tendrá servidor principal y alternativo globales, puerto predeterminado `465` y seguridad `SSL/TLS`; solo el remitente dependerá de la sucursal. Si falla el principal, se registrará `MAIL-SMTP-003`, la conmutación se registrará con `MAIL-SMTP-004` y se intentará el alternativo. Si fallan ambos, se registrará `MAIL-SMTP-005` y se mostrará un mensaje seguro al usuario.
- La instalación ejecutará los pasos desde PHP siempre que sea posible. El único comando externo permitido será `composer install --no-dev --optimize-autoloader`; después PHP verificará el resultado y mostrará fallos detallados en HTML con opción de reintento.
- La limpieza anual se ejecutará desde el propio sistema mediante una acción protegida para `GLOBAL_ADMIN`, desde el 1 de marzo, con respaldo previo, confirmación e idempotencia anual.
- La primera ejecución será un wizard HTML secuencial con bloques lógicos, ejemplos y dependencias obligatorias. Después del cierre, un menú administrativo permitirá acceder a cada fase individual con sus validaciones intactas.
- La opción `Configuración` estará disponible mediante submenús protegidos para `GLOBAL_ADMIN`. El wizard completo estará en `src/installer.php`, se ejecutará una sola vez y luego quedará disponible únicamente por fases individuales desde el menú.
- El bootstrap inicial de `src/installer.php` solicitará temporalmente los datos MySQL, verificará la existencia de la base mediante `INFORMATION_SCHEMA.SCHEMATA` y solo continuará si la base no existe. El nombre de la base será dinámico por instalación.
 - El wizard deberá crear exactamente dos usuarios iniciales con identificadores distintos y rol `GLOBAL_ADMIN`, sin nombres genéricos ni el nombre propio del instalador. El rol se identificará mediante `SYS_USERS.ROLE = GLOBAL_ADMIN` y permisos globales activos; no se utilizarán indicadores administrativos legados.
- El catálogo RBAC incluirá administradores, usuarios, gerentes, supervisores, operadores de backup y cajeros. El login validará las sucursales autorizadas y guardará la sucursal elegida en `$_SESSION['BRANCH_ID']`.
 - `USERS_ID` será interno y `LOGIN_ID` será el identificador de acceso único global. El acceso multi-sucursal se resolverá mediante `SYS_USER_BRANCHES`, sin duplicar logins por sucursal.
 - `USER_BRANCHS` será tratado como campo legado. Sus valores se migrarán mediante PHP a `SYS_USER_BRANCHES`, se validarán contra `GLO_BRANCHES` y el campo solo se eliminará después de verificar los accesos.

## Regla de autorización

No modificar `AGENTS.md` hasta recibir exactamente la autorización:

```text
CAMBIAR DIRECTIVAS
```

## Addendum de decisiones posteriores

### Despliegue público de `src/`

Se aprobó que `src/` es el árbol fuente cuyo contenido se copia directamente a la raíz pública de CRM. `src/installer.php` se publica como `installer.php`, junto a `index.php`; `/src` no debe aparecer en ninguna URL. La URL pública se construye como `BASE_URL/installer.php` y admite instalaciones en la raíz del dominio o en cualquier subdirectorio.

Las siguientes decisiones posteriores complementan o sustituyen las redacciones históricas de esta propuesta:

- El SMTP podrá configurarse con valores elegidos por el administrador; los valores predeterminados son puerto `465` y seguridad `SSL/TLS`.
- La limpieza anual se recuerda desde el 1 de marzo en cada login administrativo, pero no bloquea el uso normal del CRM.
- Los backups y purgas son globales, no aceptan filtros de sucursal. `GLOBAL_ADMIN` puede ejecutar manualmente ambos; `BACKUP_OPERATOR` solo puede ejecutar manualmente `GLOBAL_BACKUP`. No existe programación automática.
- El backup de purga es SQL plano, se verifica antes de eliminar, se conserva cinco días y luego se elimina automáticamente.
- La purga debe ejecutarse dentro de una transacción y registrar todos los errores en `SYS_ERRORLOG`.
- El menú mostrará `Configuración` y las pantallas estarán disponibles mediante submenús protegidos.
- La vista consolidada utiliza `BRANCH_ID = 0` únicamente en sesión; permite listar y modificar, pero no crear, eliminar ni deshabilitar registros.
- Las relaciones referenciales del esquema fueron verificadas y documentadas: los `BRANCH_ID` persistidos referencian `GLO_BRANCHES.BRANCH_ID`; los movimientos de stock referencian artículos mediante `STK_ID`; y partes/textos referencian órdenes mediante `ORDER_ID`. Se eliminó la relación duplicada de `SERVICE_SVC_TEXTS.ORDER_ID`.
