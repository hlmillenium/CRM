# Sugerencias para mejorar continuidad y ejecución — 2026-11-17

Estas ideas mejoran la trazabilidad del trabajo. No autorizan código, cambios de base, dependencias, movimientos físicos ni despliegues.

## Fuente de verdad y vigencia

- Mantener una tabla breve con decisión, documento fuente, fecha, estado (vigente, histórico, pendiente) y archivos afectados.
- Al actualizar directivas, añadir una sección vigente fechada y conservar el texto histórico solo cuando aporte contexto; evitar que notas antiguas se lean como políticas actuales.
- Revisar al cerrar cada tarea las referencias a “pendiente”, “fuera de alcance”, rutas de publicación y topología del proxy.

## Alcance y autorización

- Antes de cada etapa, registrar el objetivo, archivos permitidos, archivos protegidos, cambios de base, pruebas autorizadas y criterio de cierre.
- Para cambios de código, entregar primero un inventario de archivos y un diff propuesto; solicitar aprobación para ese alcance concreto.
- Mantener una lista de operaciones prohibidas en cada snapshot: SQL, dependencias, .env, vendor, movimientos y producción.

## Reorganización física segura

- Preparar un manifiesto archivo por archivo con origen, destino, clasificación privada/pública, referencias que deben actualizarse y verificación posterior.
- Registrar hashes antes y después para distinguir movimientos de cambios de contenido.
- Inspeccionar public_html y detectar colisiones antes de escribir allí; conservar los archivos preexistentes y hacer una revisión de exposición de rutas privadas.
- Confirmar en el hosting real DocumentRoot, soporte de enlaces simbólicos, permisos, versión PHP y proxy antes del despliegue.

## Dependencias y compatibilidad

- Definir una matriz de runtime coherente con el destino: PHP, Laravel, Livewire y motor MariaDB/MySQL. Usar una base de pruebas equivalente al motor objetivo para cualquier validación de integración.
- No actualizar versiones de Composer/npm ni regenerar lockfiles dentro de tareas solo documentales.
- Mantener inventarios de src/ y dependencias en documentación; no ejecutar comandos que muten autoload, caches o archivos generados durante una revisión de solo lectura.

## Seguridad y credenciales

- Evitar que .env y .env_prod permanezcan versionados. Coordinar rotación de credenciales si fueron compartidas o publicadas; no imprimir secretos en diagnósticos.
- Separar contenido privado de recursos HTTP en el mapa de despliegue y revisar que vendor, storage, configuración, pruebas y secretos no sean servibles por HTTP.
- Registrar los permisos y responsables de cada artefacto de recuperación sin guardar claves o contraseñas en documentación.

## Snapshots y pruebas

- Crear un snapshot por sesión significativa con evidencia: comandos ejecutados, rutas inspeccionadas, archivos cambiados, pruebas ejecutadas/no ejecutadas, límites y siguiente acción.
- Etiquetar resultados de pruebas como históricos o ejecutados en la sesión actual. No atribuir ejecuciones anteriores a una sesión nueva.
- Mantener cualquier futura ejecución de pruebas explícitamente autorizada y sin ampliar su alcance automáticamente.
