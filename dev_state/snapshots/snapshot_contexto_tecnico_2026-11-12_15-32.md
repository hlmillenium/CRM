# Snapshot de Contexto Técnico — CRM Servicio — 2026-11-12 15:32

## 1. Objetivo

Completar la política compartida de contraseñas nuevas en las dos rutas de escritura existentes y comenzar su cobertura unitaria.

## 2. Estado actual

- El alta administrativa de usuarios ahora utiliza `PasswordPolicy` y guarda hashes Argon2id.
- Se agregó una prueba unitaria para la política, la longitud máxima multibyte, el algoritmo de hash y la compatibilidad de verificación con hashes legados.
- **Qué funciona:** los flujos de cambio obligatorio y creación administrativa pasan por el mismo validador y algoritmo para contraseñas nuevas.
- **Qué prueba lo demuestra:** se escribió cobertura unitaria focalizada, aún no ejecutada.
- **Siguiente paso:** asegurar el marcador de sesión de IP e integrar pruebas de middleware y rutas de acceso.

## 3. Archivos modificados

- `src/laravel/app/Services/UserAdminService.php`
- `src/laravel/tests/unit/password_policy_test.php` (nuevo)

## 4. Decisiones tomadas

- Las contraseñas nuevas pasan por las reglas compartidas de `PasswordPolicy` y usan Argon2id.
- La autenticación sigue usando `password_verify` para hashes antiguos.
- Prueba de política no requiere conexión SQL.
- No se agregaron dependencias ni cambios de esquema.

## 5. Problemas detectados

- La prueba unitaria todavía no se ha ejecutado.
- El intento previo de PHPUnit general quedó esperando. Hace falta ejecutar primero el test independiente para validar sintaxis y después diagnosticar la conexión MySQL.
- Aún no hay cobertura Livewire/HTTP del cambio obligatorio ni de reautenticación por IP.

## 6. Pruebas realizadas

- Se añadió `tests/unit/password_policy_test.php`; resultado pendiente de ejecución.
- Argon2id está disponible en PHP 8.5.11 local.
- No se ejecutó SQL.

## 7. Pendientes

- Ejecutar prueba unitaria de política sin base.
- Añadir cobertura para las rutas y el middleware persistente de Livewire.
- Implementar y probar el logout y el bloqueo durante cambio obligatorio.
- Diagnosticar conexión a `crm_service_test`.

## 8. Próximo paso

Añadir pruebas de seguridad para cambio de IP, sesión obsoleta e inactividad, asegurando que el marcador solo se establezca para las cuentas privilegiadas que originaron la sesión. Cerrar el siguiente par de archivos y guardar el snapshot correspondiente.

## 9. Restricciones y autorizaciones

- Implementación funcional de la Etapa 1 autorizada.
- SQL, dump y configuraciones protegidas no se modifican.
- CRM Ventas fuera de alcance.
- Snapshot de continuidad después de cada dos archivos terminados.

