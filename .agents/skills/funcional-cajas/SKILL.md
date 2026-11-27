---
name: funcional-cajas
description: Analizar decisiones y flujos de Cajas Simples del CRM. Usar para tareas autorizadas en el proyecto CRM.
---

# funcional-cajas

## Flujo

Localizar fuentes primarias y estado de Ronda 1; mapear cajas, acopio, movimientos, confirmaciones, permisos y auditoría; identificar incertidumbres. Mantener suspendida la Ronda 2 salvo nueva instrucción.

## Reglas comunes

Respetar las instrucciones del usuario, AGENTS.md y la documentación vigente. Proteger información sensible. No usar triggers ni procedimientos almacenados. Preferir SQL neutro y validar por motor. No modificar código, SQL, archivos protegidos o producción fuera del alcance autorizado. Tratar `BRANCH_ID = 0` como valor de sesión, no sucursal persistida.

## Entrega

Indicar fuentes, decisiones, evidencias, pruebas ejecutadas, conflictos y pendientes; nunca presentar una propuesta como implementación o prueba realizada.


## Fuentes del CRM

Fuentes primarias aprobadas de Cajas Simples disponibles en el proyecto; documentar si faltan. Ronda 1 aprobada y Ronda 2 suspendida según continuidad.
