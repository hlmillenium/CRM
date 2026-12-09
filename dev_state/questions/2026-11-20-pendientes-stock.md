# Preguntas pendientes — Stock multidepósito — 2026-11-20

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


Estas preguntas corresponden al diseño futuro; no autorizan SQL ni implementación. Las preguntas de destinatarios, permisos y devoluciones de 2026-10-26-pendientes-inventario-usuarios.md siguen abiertas.

1. SCRAP y vencimiento: resolver si el SCRAP vencido se reclasifica o permanece terminal hasta descarte.
2. Saldos: garantizar unicidad por artículo, ubicación y lote/serie incluso sin lote o serie; definir cantidad y coexistencia de lote y serie.
3. Saldo inicial desconocido: preservar NULL en la migración sin convertirlo silenciosamente en cero.
4. Precios: mapear los cuatro precios históricos a listas y precio base sin pérdida; revisar impuestos y descuentos existentes.
5. Migración: conservar íntegramente TEXT, JSON y datos históricos; comprobar longitudes, capacidad por fila y referencias.
6. Costos: definir promedio HQ ante cantidades facturadas diferentes de las recibidas, existencias sin facturar, salidas previas y valores iniciales desconocidos.
7. Compras y recepciones: definir documentos, permisos, destinatarios, facturas y remitos; stock en pedido deriva de compras y transferencias abiertas.
8. Reservas: definir vínculo con pedidos, ajustes por supervisor, permisos, concurrencia y FEFO cuando haya lotes con y sin vencimiento.
9. Devoluciones y productos defectuosos: definir campos, estados, listados, transiciones y política; resolver el punto 1.
10. División: asegurar consistencia entre artículo, sucursal, lista, depósito y ubicación.
11. Maestros y claves: cotejar unidades, categorías, monedas, impuestos, usuarios y pedidos; decidir tipos, índices, FKs, reversión y generación de IDs.
12. Transferencias e idempotencia: distinguir operación y movimientos vinculados, manteniendo unicidad de solicitud y atomicidad.
13. Sucursales: verificar el estado instalado del renombrado el nombre anterior de la tabla de sucursales a GLO_BRANCHES, sus referencias y plan de reversión y adaptación.
14. Acceso remoto: confirmar custodia privada de credenciales, permisos y conectividad antes de otro diagnóstico.
15. Campos: cotejar STKBR_AUTO_BUY con STKBR_AUTO_ORDER y todos los campos omitidos, derivados o reubicados antes de aprobar DDL.


## Preguntas de integración de sucursales y divisiones

16. ¿Cómo se resolverán y migrarán los recursos RBAC que usan GLO_BRANCHES, sin conceder permisos adicionales ni perder DENY?
17. ¿Cuál será el contrato de sesión al sustituir crm.bch_crm por contexto de división y cómo se invalidarán o tratarán sesiones anteriores?
18. ¿Cómo se selecciona DIVISION_ID para usuarios con uno, varios o ningún módulo autorizado y cómo se conservan sesiones independientes?
19. ¿Se adapta o retira cada flujo legado identificado? La lógica heredada necesita alcance y autorización independientes.
20. ¿Cuál es el estado real del renombrado y de las claves de stock en la base tras las ejecuciones parciales informadas?
21. ¿Dónde se gestiona la compilación de frontend y cuáles son los assets existentes? La ausencia de package.json en la raíz del release no resuelve esta cuestión.
