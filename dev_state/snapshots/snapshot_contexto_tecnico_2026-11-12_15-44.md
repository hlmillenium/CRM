# Snapshot de Contexto Técnico — CRM Servicio — 2026-11-12 15:44

## 1. Objetivo

Restringir el acceso de recuperación sin sucursales a GLOBAL_ADMIN con alcance GLOBAL, y mantener la excepción específica de BACKUP_OPERATOR.

## 2. Estado actual

- Login ya no permite que cualquier cuenta GLOBAL continúe cuando no existen sucursales activas; solo lo permite a GLOBAL_ADMIN de alcance GLOBAL. BACKUP_OPERATOR sigue su flujo global independiente.
- Se agregó una prueba unitaria de la regla de recuperación.
- **Qué funciona:** suite anterior de autenticación, política, sesión y rutas pasó con 17 pruebas y 138 aserciones, incluyendo encolado de notificación.
- **Qué prueba lo demuestra:** PHPUnit del 12 de noviembre antes de los cambios de recuperación.
- **Siguiente paso:** ejecutar la suite después del cambio de regla y revalidar PHP lint.

## 3. Archivos modificados

- src/laravel/app/Livewire/Auth/Login.php
- src/laravel/app/Services/AuthenticationService.php
- src/laravel/tests/unit/authentication_service_test.php

Este punto incluyó tres archivos relacionados porque la regla se extrajo al servicio para poder probarla directamente.

## 4. Decisiones tomadas

- La recuperación de sucursales sin sucursales activas es exclusiva de GLOBAL_ADMIN con alcance GLOBAL.
- BACKUP_OPERATOR conserva su acceso a backup global conforme a sus reglas aprobadas.
- El mensaje de falta de sucursales conserva código 0002.

## 5. Problemas detectados

- Nueva prueba de recuperación aún pendiente de ejecución.
- Las decisiones de CAPTCHA y retención de historial de contraseñas siguen sin estructura/definición completa.
- El login integral por Livewire y el logout autenticado deben probarse contra la sesión real.

## 6. Pruebas realizadas

- Suite anterior: 17 tests, 138 assertions, aprobada.
- No se ejecutó SQL.

## 7. Pendientes

- Ejecutar la suite focalizada tras la regla de recuperación.
- Añadir o completar cobertura Livewire para login válido, renovación de sesión, cambio de contraseña y logout autenticado.
- Documentar límites funcionales de CAPTCHA e historial si quedan diferidos por decisiones pendientes.

## 8. Próximo paso

Ejecutar la suite actualizada y lint. Después revisar diffs funcionales, comprobar que todos los accesos sensibles quedan tras middleware persistente y emitir un snapshot final de la Etapa 1 si la validación confirma el cierre.

## 9. Restricciones y autorizaciones

- Etapa 1 autorizada.
- No se modifica SQL, configuración protegida ni dependencias.
- CRM Ventas fuera de alcance.
