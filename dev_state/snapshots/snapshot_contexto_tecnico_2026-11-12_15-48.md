# Snapshot de Contexto Técnico — CRM Servicio — 2026-11-12 15:48

## 1. Objetivo

Añadir pruebas integrales de cambio obligatorio de contraseña Livewire y logout autenticado.

## 2. Estado actual

- La suite focalizada pasó con 20 tests y 167 assertions antes de este par.
- Se agregó un test Livewire que inicia sesión como GLOBAL_ADMIN, cambia la contraseña obligatoria y verifica Argon2id, flag REQUIERES_PSW_CHANGE y SESSION_VERSION.
- Se agregó un test HTTP del logout autenticado que espera redirección al formulario y sesión cerrada.
- **Qué funciona:** suite de servicios, política, rutas y sesiones ya pasa con 20 tests / 167 assertions; los flujos nuevos están implementados en sus tests.
- **Qué prueba lo demuestra:** salida PHPUnit verde previa al par; test nuevo pendiente de ejecución.
- **Siguiente paso:** ejecutar pruebas del componente y logout y atender fallos antes de cerrar la Etapa 1.

## 3. Archivos modificados

- src/laravel/tests/livewire/password_change_test.php (nuevo)
- src/laravel/tests/security/session_version_test.php

## 4. Decisiones tomadas

- El cambio forzado se verifica con autenticación real del proveedor de prueba, componente Livewire, Argon2id y cierre de sesión.
- El logout autenticado debe invalidar Auth y redirigir al login.

## 5. Problemas detectados

- Los dos tests recién agregados aún no se ejecutaron.
- El flujo de login válido por Livewire todavía necesita prueba end-to-end con grupo/permisos/sucursal.
- CAPTCHA e historial de últimas contraseñas están pendientes de decisiones y esquema vigentes.

## 6. Pruebas realizadas

- PHPUnit focalizado previo: 20 tests, 167 aserciones, aprobado.
- No se ejecutó SQL.

## 7. Pendientes

- Ejecutar test de password change Livewire y logout autenticado.
- Probar login correcto/incorrecto por Livewire, regeneración de ID y selección automática de sucursal.
- Probar reautenticación por IP end-to-end con Livewire y cola de notificación.
- Identificar el alcance de CAPTCHA y la política de historial según las decisiones pendientes.

## 8. Próximo paso

Ejecutar los nuevos tests. Si pasan, añadir o completar el test end-to-end de login y reautenticación; documentar limitaciones pendientes de esquema/decisión antes del snapshot de cierre.

## 9. Restricciones y autorizaciones

- Código funcional de Etapa 1 autorizado.
- No modificar SQL, configuraciones protegidas ni dependencias.
- CRM Ventas fuera de alcance.
- Snapshot tras cada dos archivos terminados.
