# Snapshot de Contexto Técnico — CRM Servicio — 2026-11-12 15:46

## 1. Objetivo

Endurecer el cambio de contraseña con verificación transaccional de la clave actual y limpiar datos sensibles del componente reactivo.

## 2. Estado actual

- PasswordChange bloquea la fila SYS_USERS, verifica la contraseña actual y valida/cambia la contraseña dentro de una transacción.
- El hash nuevo usa Argon2id y SESSION_VERSION se incrementa en la misma transacción.
- Livewire vacía contraseña actual, nueva y confirmación durante dehydrate.
- Se agregaron casos unitarios de longitud y complejidad.
- **Qué funciona:** suite focalizada anterior aprobada con 18 tests y 150 assertions. PHP lint pasó para los archivos existentes antes de este par.
- **Qué prueba lo demuestra:** PHPUnit verde y lint previo a esta modificación. El cambio actualizado está pendiente de ejecutar.
- **Siguiente paso:** correr el test de política actualizado y lint. Luego revisar el estado de los seis flujos del backlog de Etapa 1.

## 3. Archivos modificados

- src/laravel/app/Livewire/Auth/PasswordChange.php
- src/laravel/tests/unit/password_policy_test.php

## 4. Decisiones tomadas

- La actualización de contraseña verifica el hash vigente bajo bloqueo de fila, para evitar escrituras concurrentes basadas en una clave ya cambiada.
- Los valores de contraseña no persisten en las propiedades del componente después de responder.
- No se implementa reutilización histórica porque la estructura autorizada está pendiente; no se altera SQL.

## 5. Problemas detectados

- El cambio completo por Livewire no está aún probado con una sesión real y conexión de prueba.
- La suite funcional de esta modificación está pendiente de correr.
- CAPTCHA y la estructura del historial siguen siendo decisiones/esquema pendientes.

## 6. Pruebas realizadas

- Suite anterior: 18 tests, 150 aserciones, aprobada antes de los cambios actuales.
- Lint anterior de 12 archivos PHP: sin errores, antes del par actual.
- No se ejecutó SQL.

## 7. Pendientes

- Ejecutar tests de política y sintaxis de PasswordChange.
- Ejecutar suite focalizada completa.
- Probar Livewire de cambio obligatorio con login, actualización Argon2id, incremento de versión y cierre de sesión.
- Confirmar logout autenticado e integración real del proceso de envío de correos fuera de la cola PENDING.

## 8. Próximo paso

Validar los cambios de PasswordChange y ejecutar toda la suite de autenticación. Auditar el diff de Etapa 1 y actualizar un snapshot final con criterios de aceptación cumplidos y pendientes explícitos.

## 9. Restricciones y autorizaciones

- Implementación de Etapa 1 autorizada.
- No modificar SQL, configuraciones protegidas ni dependencias.
- CRM Ventas fuera del alcance.
