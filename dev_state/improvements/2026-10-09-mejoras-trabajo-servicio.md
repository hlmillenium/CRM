# Sugerencias y mejoras para el trabajo de CRM Servicio

Estas ideas no son requisitos aprobados ni autorizan cambios SQL.

## Mejoras de arquitectura

- Crear un bootstrap común único para cargar configuración, sesión, autorización y auditoría, evitando que cada módulo repita conexiones PDO y validaciones.
- Incorporar una matriz de permisos reutilizable que compruebe `ROLE`, `SCOPE`, `BRANCH_IDS`, tabla y acción antes de cada operación.
- Separar claramente `src/common/`, `src/modules/service/` y `src/modules/sys/` antes de agregar nuevas pantallas funcionales.

## Mejoras de calidad

 - Agregar pruebas automatizadas para resolución de roles, grupos y permisos normalizados, selección de sucursal, vista consolidada, expiración de sesión y control de permisos.
- Agregar una prueba de despliegue que copie `src/` a un directorio temporal y compruebe que ninguna URL pública contiene `/src/`.
- Ejecutar PHPStan o una herramienta equivalente cuando la estructura de dependencias esté estabilizada.
- Mantener un único registro de estado por snapshot y enlazar desde él las preguntas y mejoras activas.

## Mejoras de seguridad

- Implementar limitación de intentos de login y auditoría de cambios de rol antes de habilitar el ABM de usuarios en producción.
 - Evitar que el listado global dependa de claves de autorización por sucursal; resolver permisos mediante las tablas RBAC normalizadas.
- Añadir una función central para registrar `SYS_ERRORLOG` sin exponer excepciones, rutas, secretos ni consultas.

## Mejoras de flujo de trabajo

- Trabajar por entregas pequeñas: primero bootstrap/autorización, luego clientes, órdenes, stock y finalmente backup/purga.
- Para cada entrega, registrar archivos afectados, validaciones ejecutadas, preguntas abiertas y próximo paso en un snapshot.
- Mantener SQL en modo de diseño hasta cerrar todas las relaciones y reglas de borrado; después presentar el diff completo antes de solicitar `ACTUALIZAR SQL`.
