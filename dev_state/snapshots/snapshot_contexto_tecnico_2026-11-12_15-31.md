# Snapshot de Contexto Técnico — CRM Servicio — 2026-11-12 15:31

## 1. Objetivo

Avanzar en la política de contraseñas de la Etapa 1, cubriendo el cambio obligatorio con un validador compartido y hashes nuevos Argon2id.

## 2. Estado actual

- Se añadió `PasswordPolicy` para longitud de 12 a 128 caracteres, complejidad, espacios iniciales/finales, contraseñas comunes y coincidencia con identificadores del usuario.
- El cambio de contraseña usa la política y guarda el hash con Argon2id. La verificación de la contraseña actual continúa con `password_verify`, compatible con algoritmos de hash previos.
- **Qué funciona:** validación y actualización del hash en el flujo `PasswordChange`.
- **Qué prueba lo demuestra:** revisión estática del servicio y disponibilidad de Argon2id en el PHP local. La prueba funcional con Livewire no se ha ejecutado.
- **Siguiente paso:** aplicar la misma política y Argon2id a la creación administrativa de usuarios y agregar pruebas para contraseñas válidas, comunes, límite de bytes/caracteres y hash legado.

## 3. Archivos modificados

- `src/laravel/app/Services/PasswordPolicy.php` (nuevo)
- `src/laravel/app/Livewire/Auth/PasswordChange.php`

## 4. Decisiones tomadas

- Los hashes de contraseñas nuevas usan Argon2id. Las contraseñas heredadas se verifican con `password_verify`.
- No se incorpora consulta a servicios externos para determinar si una contraseña es común.
- Se mantiene la exigencia de 12–128 caracteres y los datos identificables del usuario quedan excluidos.
- No hay cambios SQL ni de dependencias.

## 5. Problemas detectados

- La lista local de contraseñas comunes es deliberadamente pequeña; el catálogo completo y mantenimiento de una lista comprometida siguen pendientes.
- El historial de las últimas cinco contraseñas requiere una estructura aprobada y continúa sin implementarse.
- La actualización incrementa `SESSION_VERSION` y finaliza la sesión actual, comportamiento pendiente de prueba.

## 6. Pruebas realizadas

- Se confirmó que PHP dispone de Argon2id.
- No se ejecutaron pruebas funcionales para este par.
- No se ejecutó SQL.

## 7. Pendientes

- Aplicar PasswordPolicy y Argon2id a altas administrativas.
- Probar compatibilidad de contraseñas y hashes heredados.
- Ejecutar pruebas Livewire para cambio obligatorio, acceso directo al panel y logout después del cambio.

## 8. Próximo paso

Actualizar el alta de usuarios para aplicar el mismo validador y algoritmo. Añadir pruebas focalizadas del servicio y del cambio de contraseña. Al cerrar los dos archivos siguientes, generar otro snapshot.

## 9. Restricciones y autorizaciones

- Desarrollo funcional de Acceso y sesión autorizado.
- No modificar archivos SQL, configuración protegida ni dependencias.
- CRM Ventas fuera de alcance.
- Registrar después de cada par qué funciona, qué prueba lo demuestra y cuál es el siguiente paso.

