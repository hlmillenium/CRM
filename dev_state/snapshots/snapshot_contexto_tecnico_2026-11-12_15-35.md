# Snapshot de Contexto Técnico — CRM Servicio — 2026-11-12 15:35

## 1. Objetivo

Ampliar pruebas de autenticación privilegiada y verificar la pantalla de login a través de la ruta pública.

## 2. Estado actual

- Se añadió prueba del rechazo de reautenticación para GLOBAL_ADMIN, comprobando bloqueo administrativo y contador normal de intentos intacto.
- Se añadió prueba que confirma que un usuario normal no puede usar el marcador privilegiado para activar su bloqueo administrativo.
- La ruta pública de login tiene una prueba de respuesta HTTP que verifica título, nombre de CRM y campos de acceso.
- **Qué funciona:** las pruebas previas focalizadas finalizaron correctamente: nueve pruebas y 69 aserciones. También se completó el test unitario de política: tres pruebas, seis aserciones. El test de middleware de sesión pasó con dos pruebas y 24 aserciones.
- **Qué prueba lo demuestra:** salidas verdes de PHPUnit para esos grupos de pruebas ejecutados antes de agregar este último par.
- **Siguiente paso:** ejecutar los tests agregados, corregir lo que fallen y cubrir el cambio obligatorio de contraseña, logout e inactividad.

## 3. Archivos modificados

- src/laravel/tests/unit/authentication_service_test.php
- src/laravel/tests/feature/route_access_test.php

## 4. Decisiones tomadas

- Una falla privilegiada ligada al marcador bloquea la cuenta original, sin incrementar el contador normal.
- Los roles sin privilegio no pueden usar ese camino para bloquear cuentas administrativamente.
- La pantalla se valida por ruta HTTP, además de pruebas de servicios.

## 5. Problemas detectados

- El último par de pruebas está escrito, pero no ejecutado aún.
- Falta cobertura de endpoints y acciones Livewire para cambio forzado de contraseña y logout.

## 6. Pruebas realizadas

- Suite focalizada anterior: 9 tests, 69 aserciones, aprobada.
- Política: 3 tests, 6 aserciones, aprobada.
- Middleware de sesión: 2 tests, 24 aserciones, aprobada.
- Pruebas nuevas de este punto de control: pendientes de ejecución.
- No se ejecutó SQL.

## 7. Pendientes

- Ejecutar las pruebas agregadas y verificar en transacción la pausa privilegiada y notificación pendiente.
- Probar logout y redirecciones forzadas cuando se requiere cambiar contraseña.
- Probar sesión expirada por inactividad y acceso directo al dashboard durante cambio de contraseña obligatorio.
- Confirmar que la notificación de administrador se encola sin exponer secretos y que no revierte el bloqueo.

## 8. Próximo paso

Ejecutar pruebas de autenticación y ruta pública. Luego añadir la cobertura de logout/cambio obligatorio en el siguiente par de pruebas y guardar snapshot al terminarlo.

## 9. Restricciones y autorizaciones

- Cambios de la Etapa 1 autorizados.
- Ningún SQL ni configuración protegida se modifica.
- Dependencias sin cambios.
- CRM Ventas fuera de alcance.
- Mantener snapshots después de cada dos archivos completados con evidencia y siguiente paso.

