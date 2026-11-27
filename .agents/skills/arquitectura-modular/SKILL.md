---
name: arquitectura-modular
description: Revisar impacto de cambios entre módulos y servicios compartidos. Usar para tareas autorizadas en el proyecto CRM.
---

# arquitectura-modular

## Flujo

Distinguir Service, Ventas, Central y servicios comunes; revisar contratos, acceso y sesiones; identificar dependencias y restricciones de etapa; entregar mapa de impacto.

## Reglas comunes

Respetar las instrucciones del usuario, AGENTS.md y la documentación vigente. Proteger información sensible. No usar triggers ni procedimientos almacenados. Preferir SQL neutro y validar por motor. No modificar código, SQL, archivos protegidos o producción fuera del alcance autorizado. Tratar `BRANCH_ID = 0` como valor de sesión, no sucursal persistida.

## Entrega

Indicar fuentes, decisiones, evidencias, pruebas ejecutadas, conflictos y pendientes; nunca presentar una propuesta como implementación o prueba realizada.


## Fuentes del CRM

docs/crm_service_manual_proyecto.md; docs/crm_ventas_manual_proyecto.md; docs/manual_configuracion_comun.md.
