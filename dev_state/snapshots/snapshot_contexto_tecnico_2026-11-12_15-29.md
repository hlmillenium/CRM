# Snapshot de Contexto Técnico — CRM Servicio — 2026-11-12 15:29

## 1. Objetivo

Continuar la implementación de la Etapa 1, Acceso y sesión, en `src/laravel/`, preservando la base existente y sin modificar SQL.

## 2. Estado actual

- Se completó un primer par de archivos para el flujo de reautenticación de cuentas privilegiadas:
  - `AuthenticationService` acepta un identificador de reautenticación que proviene del servidor, carga esa cuenta directamente y verifica que sea `GLOBAL_ADMIN` o `BRANCH_ADMIN`.
  - Si falla la contraseña de esa cuenta, establece `AUTH_ADMIN_LOCKED`, incrementa `SESSION_VERSION`, registra auditoría y coloca tareas/email pendientes para los administradores globales activos.
  - Las solicitudes de login comunes conservan el flujo de bloqueo escalonado, separado del marcador de reautenticación.
- La notificación se registra como tarea y email pendiente en `SYS_USER_TASKS` y `SYS_USER_TASK_EMAILS`. El envío efectivo depende de integrar el procesador de emails.
- **Qué funciona:** lógica de servicio implementada para distinguir el intento de reautenticación privilegiada del login común y poner el aviso en cola.
- **Qué prueba lo demuestra:** revisión estática del código nuevo. No se han ejecutado pruebas después de este par.
- **Siguiente paso:** completar el middleware y login para establecer, consumir y limpiar el marcador de cuenta reautenticada de modo seguro; después añadir cobertura de pruebas de esos casos.

## 3. Archivos modificados

Archivos implementados en este avance:

- `src/laravel/app/Services/AuthenticationService.php`
- `src/laravel/app/Services/PrivilegedReauthenticationNotifier.php`

Este snapshot documenta el punto de control tras dos archivos. Los cambios parciales previos del proyecto se listan en el snapshot `snapshot_contexto_tecnico_2026-11-12_15-23.md`.

## 4. Decisiones tomadas

- Se conserva `00001` para credenciales incorrectas y el texto aprobado `0002` para ausencia de sucursales.
- Una reautenticación fallida pausa solo a las cuentas `GLOBAL_ADMIN` o `BRANCH_ADMIN` que se están reautenticando.
- El aviso a administradores globales se registra como tarea del sistema y email pendiente para cada administrador habilitado con email.
- Las cuentas bloqueadas por la reautenticación se desbloquean por revisión administrativa, conforme al acuerdo del usuario.
- No se registran contraseñas ni secretos en la tarea.
- No se modifica SQL ni se agregan dependencias.

## 5. Problemas detectados

- El middleware actual todavía no se verificó para conservar de manera segura el ID de la cuenta al invalidar la sesión por cambio de IP. El flujo de reautenticación queda incompleto hasta terminar ese trabajo.
- `Login` ya pasa un tercer argumento a `AuthenticationService::attempt`; el servicio ahora lo acepta. Falta comprobar la ruta completa y limpiar el marcador al finalizar correctamente o fallar.
- El procesador de correo no se integra aquí. La implementación deja los emails en estado `PENDING`, según el flujo de tareas documentado.
- Hay que confirmar mediante pruebas que las tablas y longitudes vigentes aceptan los valores usados, sin alterar el esquema.

## 6. Pruebas realizadas

- No se ejecutaron pruebas en este punto de control.
- La ejecución anterior de PHPUnit quedó sin salida y se interrumpió. Sigue pendiente diagnosticar la conexión a `crm_service_test`.
- No se ejecutó SQL.

## 7. Pendientes

- Asegurar el ID de la cuenta privilegiada en la sesión invalidada por IP y ligarlo al nuevo login de reautenticación.
- Verificar que usuario y contraseña correspondan a esa cuenta específica.
- Probar que una credencial fallida pausa a la cuenta original y que no se pausa a otra cuenta ni en login común.
- Verificar que cada administrador global activo recibe una tarea y un email pendiente, y que un fallo al encolar el aviso no revierte la pausa.
- Implementar Argon2id en cada escritura de contraseñas nuevas, manteniendo la verificación de hashes existentes.
- Completar controles de contraseña obligatoria, logout, inactividad y versión de sesión.
- Agregar y ejecutar pruebas focalizadas de servicio, seguridad y Livewire/HTTP.

## 8. Próximo paso

Revisar y completar el par middleware/login para enlazar el marcador de reautenticación con el usuario autenticado. Luego guardar el siguiente snapshot de dos archivos y continuar con el siguiente par de implementación y sus pruebas.

## 9. Restricciones y autorizaciones

- La implementación de Acceso y sesión está autorizada por el usuario.
- `database/computacioncom_crm.sql` y los demás archivos SQL permanecen sin cambios.
- No modificar configuraciones protegidas ni credenciales.
- CRM Ventas permanece fuera del alcance.
- Cada tarea debe dejar registrado qué funciona, qué prueba lo demuestra y cuál es el siguiente paso.

