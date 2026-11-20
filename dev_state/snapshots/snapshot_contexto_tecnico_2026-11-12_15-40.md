# Snapshot de Contexto Técnico — CRM Servicio — 2026-11-12 15:40

## 1. Objetivo

Endurecer la creación de sesión tras el login y verificar las dos entradas públicas al formulario.

## 2. Estado actual

- Al autenticar correctamente se regenera el ID de sesión antes de asignar contexto CRM, evitando reutilizar el identificador de sesión previo al login.
- La ruta / y /login se verifican como páginas de login por el kernel HTTP.
- **Qué funciona:** los tests de rutas y middleware del punto anterior pasaron: 7 tests, 56 aserciones.
- **Qué prueba lo demuestra:** PHPUnit para session_version_test.php y route_access_test.php, 7/56 aprobados antes de agregar el test de raíz.
- **Siguiente paso:** ejecutar el test agregado y el conjunto focalizado de autenticación, política y sesión.

## 3. Archivos modificados

- src/laravel/app/Livewire/Auth/Login.php
- src/laravel/tests/feature/route_access_test.php

## 4. Decisiones tomadas

- Laravel renueva el identificador de sesión tras un login exitoso y antes de guardar estado de CRM.
- Tanto / como /login presentan el formulario público de acceso.

## 5. Problemas detectados

- El test de creación de sesión real tras autenticación válida aún requiere cubrir el componente Login y permisos de prueba.
- El envío de correos depende del procesador que consuma los registros PENDING.

## 6. Pruebas realizadas

- session_version_test.php + route_access_test.php antes del test de raíz: 7 tests, 56 aserciones, aprobados.
- No se ejecutó SQL.

## 7. Pendientes

- Ejecutar el test de raíz y suite focalizada completa.
- Probar login Livewire válido, estado de sesión, una sucursal y múltiples sucursales.
- Probar cambio de contraseña Livewire, bloqueo por historial si el esquema queda definido y logout autenticado.
- Probar encolado y alcance de notificación de reautenticación privilegiada.

## 8. Próximo paso

Ejecutar las pruebas actualizadas. Luego añadir pruebas de servicios para la reautenticación privilegiada y encolado de tarea/email, y generar el próximo snapshot al completar el siguiente par.

## 9. Restricciones y autorizaciones

- Etapa 1 autorizada.
- No modificar SQL, configuración protegida ni dependencias.
- CRM Ventas queda fuera del alcance.
- Guardar snapshots tras cada par de archivos completados.
