# Preguntas pendientes: base Laravel y login

> Nota de estado 2026-10-29: las preguntas de sesiones, auditoría y prueba inicial fueron respondidas y consolidadas en `dev_state/snapshots/snapshot_contexto_tecnico_2026_10_29_FIN.md`. Este archivo se conserva como historial.

Estado: abiertas al 2026-10-27. Estas preguntas no autorizan cambios SQL ni despliegue.

1. Pregunta reemplazada el 2026-11-03: las claves globales no se utilizan para descifrar autorizaciones; deben validarse únicamente para configuraciones que sí requieran cifrado.
2. Resuelta: `SYS_SESSIONS` es la tabla final y `user_id` es compatible con `SYS_USERS.USERS_ID`.
3. ¿Se mantiene la regla de nombres totalmente minúsculos para rutas y archivos, aceptando las convenciones PSR-4 de clases Laravel (`SysUser.php`, `Login.php`) dentro del espacio aislado?
4. Resuelta: la primera prueba se realizará en el entorno de desarrollo actual, conservando los datos existentes.
5. ¿Se autoriza configurar Vite/npm para assets propios, manteniendo Livewire sin cargar Alpine.js dos veces?
6. Resuelta: los accesos y rechazos de login se registrarán en `SYS_AUDIT_LOGS`; no se utilizará `SERVICE_SYS_LOGS`.
7. ¿La selección automática de sucursal cuando existe una sola autorizada debe evitar la pantalla intermedia y redirigir directamente al dashboard corporativo?
