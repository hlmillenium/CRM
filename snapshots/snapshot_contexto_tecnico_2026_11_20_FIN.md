# Snapshot de Contexto Técnico CRM — 2026-11-20 FIN

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


## Objetivo

Cerrar la sesión de relevamiento de Stock, alinear directivas y documentación, registrar decisiones y pendientes, y preservar el contexto para la futura etapa de implementación.

## Estado actual

- Arquitectura objetivo: Laravel con Ventas, Service y Administración Central; Ventas y Service comparten identidad, seleccionan módulo por permisos y mantienen sesiones independientes. Administración Central tiene autenticación propia.
- Código legado en home/crm/legacy/src/; release Laravel en home/crm/releases/0.0.1/; datos compartidos en home/crm/shared/ y entrada pública en home/public_html/crm/. Estas rutas existen; src/ en la raíz y home/current no existen en este checkout.
- composer.json declara PHP >=8.3, Laravel ^13.0, Livewire ^4.0 y PHPUnit ^12.0. No se modificaron dependencias.
- El dump revisado contiene el nombre anterior de la tabla de sucursales con DIVISION_ID y BCH_HQ, y GLO_DIVISIONS. GLO_BRANCHES es el nombre objetivo; no se confirmó el estado efectivo del renombrado en el servidor.
- El usuario informó ejecución parcial de SQL y errores 150 y 1046. El dump revisado contenía tablas de productos, depósitos y ubicaciones con aplicación parcial de índices; no se presume que el servidor siga exactamente en ese estado.
- El intento de diagnóstico remoto con el archivo de conexión devolvió SQLSTATE 2002; no se consultó el estado remoto ni se expusieron credenciales. No se ejecutó SQL por el asistente.

## Archivos modificados o creados

- AGENTS.md: secciones 21 y 22 para Stock y continuidad.
- agents/stock_multideposito.md: directivas y propuesta futura. También se actualizaron las aclaraciones de agente_programador_php_laravel.md, backup_verification.md, desarrollo_notas_importantes.md y foreign_keys_integrity.md.
- skills/: aclaraciones en crm-backup-purge, crm-identificadores, crm-installer y crm-tests-etapa.
- specs/: aclaraciones en preguntas_resueltas_instalador_backups.md, spec_backup_verification.md, spec_configuration_tables_validation.md, spec_database_indexes_and_drafts.md, spec_errorlog_email_smtp_installer.md, spec_plantilla_corporativa.md, spec_referential_integrity_review.md, spec_rutina_instalacion.md y spec_ui_identificadores_corporativos.md.
- docs/: aclaraciones en crm_service_manual_proyecto.md, crm_ventas_manual_proyecto.md, manual_configuracion_comun.md, manual_instalacion.md, manual_mantenimiento.md, manual_operador_backup.md y manual_proyecto.md.
- dev_state/manuals/: notas_de_desarrollo.md y roles.md. El diccionario se actualizó después de recibir ACTUALIZAR TERMINOS.
- dev_state/questions/2026-10-26-pendientes-inventario-usuarios.md y dev_state/questions/2026-11-20-pendientes-stock.md: pendientes de stock, compras, permisos y devoluciones.
- dev_state/improvements/2026-11-20-mejoras-stock-continuidad.md: propuestas de conciliación, migración y seguridad.
- snapshots/snapshot_contexto_tecnico_2026_11_20_FIN.md: este snapshot.
- En la sesión se prepararon en temp/ una propuesta SQL de stock, una propuesta de renombrado de sucursales y una plantilla privada de conexión; temp/ no es fuente vigente ordinaria. No se incluyen credenciales ni su contenido.

## Decisiones

- Stock es una etapa futura. Cada división tiene catálogo propio, definido primero en su HQ; las sucursales gestionan existencias, ubicaciones, precios, impuestos y reposición locales.
- Existen depósitos con ubicaciones internas; lote/serie se conserva en los movimientos, reservas y entregas que lo requieran. Reserva al confirmar pedido, FEFO y FIFO cuando no hay vencimiento; entregas parciales conservan el resto reservado.
- Disponible excluye reservas; total incluye asignado; SCRAP y vencidos están separados. El tratamiento de SCRAP vencido requiere reconciliar decisiones.
- Precio base por sucursal; listas comunes por división y locales, con precio fijo o descuento. Promociones especiales quedan para el futuro. Costos centralizados en HQ, promedio ponderado sin impuestos; remito registra cantidad recibida y factura cargada en HQ actualiza costos.
- Stock negativo requiere configuración global de la sucursal y habilitación del artículo. Agrupamientos en JSON son descriptivos y no convierten unidades.
- La reposición automática genera sugerencias usando objetivo configurado por artículo/sucursal menos disponible y cantidad en pedido; se prevé aviso a Compras en su etapa futura.

## Problemas y limitaciones

- El borrador de DDL no es una migración validada; requiere cotejo de tablas existentes, índices, tipos, duplicados, datos y dependencias. DDL puede producir commits implícitos.
- El borrador propone VARCHAR(4000) para algunos TEXT: no está demostrada la conservación de datos ni su viabilidad física; revisar antes de migrar.
- El código, manuales históricos y directivas contienen nombres previos; las notas de continuidad señalan el cambio, sin afirmar que el código fue actualizado.
- Revisar seguridad y custodia del archivo de credenciales local fuera del repositorio; no registrar secretos.

## Pruebas y verificaciones

- Lectura de documentación, dump y composer.json; inventario de rutas y revisión estática de 18 CREATE y 66 ALTER en el borrador.
- No se ejecutaron pruebas de aplicación, migraciones, DDL ni validación de MySQL/MariaDB durante este cierre.
- El resultado histórico de 2026-11-13 fue 35 tests y 417 assertions; no se repitió y no acredita el estado actual.

## Pendientes y próximo paso

- Resolver preguntas en dev_state/questions/2026-11-20-pendientes-stock.md y 2026-10-26-pendientes-inventario-usuarios.md.
- Cuando se retome Stock, diagnosticar la base en lectura, contrastar el dump y los cambios parciales, preparar matriz completa de campos y migración, y validar en copia de desarrollo.
- El usuario autorizó y se realizó revisión de solo lectura del código. Adaptar home/crm/legacy/src/, home/crm/releases/0.0.1/ y dependencias solo cuando se autorice una implementación concreta.
- Revisar el tratamiento de nombres el nombre anterior de la tabla de sucursales/GLO_BRANCHES y referencias de sucursales en código y documentación.

## Restricciones y autorizaciones

- No modificar database/computacioncom_crm.sql ni otros archivos protegidos.
- La autorización CAMBIAR DIRECTIVAS se recibió para actualizar AGENTS.md. Los cambios SQL requieren presentación y autorización específica conforme a las directivas.
- No modificar código ni dependencias durante este cierre; el usuario solicita autorización para esos cambios.
- Excluir temp/ y archivos *.md.bak del contexto ordinario salvo solicitud explícita. No ejecutar operaciones destructivas ni revelar credenciales.


## Continuidad posterior — revisión de código autorizada

- Se revisaron en lectura 70 archivos seleccionados del legado y release, excluyendo vendor, node_modules, storage, temp, .env, *.md.bak y archivos mayores a 1 MB. No se ejecutaron pruebas ni se modificaron código, dependencias o SQL.
- El release usa GLO_BRANCHES/BCH_CRM en AuthorizationService, EnsureCrmContext, BranchSelection y UserAdminService; Login y BranchSelection usan crm.bch_crm. UserAdminService utiliza GLO_BRANCHES como recurso RBAC. Las pruebas tienen fixtures con los nombres históricos.
- El legado contiene referencias en index.php, libs/auth.php, libs/installer_verification.php, modules/sys/branches/change_entity.php y modules/sys/users/users.php. Su modificación no fue autorizada.
- No se encontró package.json en la raíz del release; quedan pendientes el inventario de frontend y la verificación de assets.
- El diagnóstico detallado se guarda en dev_state/manuals/diagnostico_sucursales_divisiones_2026-11-20.md. Se actualizaron AGENTS.md, agents/agente_programador_php_laravel.md, agents/stock_multideposito.md, las preguntas y mejoras del 2026-11-20.
- Próximo paso: verificar en lectura el esquema y los permisos instalados; definir transición de DIVISION_ID, sesiones, auditoría y recursos RBAC; presentar alcance de cambios y validarlos sobre copia de desarrollo con autorización.
