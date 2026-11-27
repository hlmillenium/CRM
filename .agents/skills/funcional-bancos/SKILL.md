---
name: funcional-bancos
description: Analizar bancos, cuentas, cheques y ON del CRM. Usar para tareas autorizadas en el proyecto CRM.
---

# funcional-bancos

## Flujo

Recuperar especificaciones y SQL de referencia; distinguir decisiones de código o tablas implementadas; revisar sucursales, titularidad, estados, autorizaciones y trazabilidad; señalar datos no verificados.

## Reglas comunes

Respetar las instrucciones del usuario, AGENTS.md y la documentación vigente. Proteger información sensible. No usar triggers ni procedimientos almacenados. Preferir SQL neutro y validar por motor. No modificar código, SQL, archivos protegidos o producción fuera del alcance autorizado. Tratar `BRANCH_ID = 0` como valor de sesión, no sucursal persistida.

## Entrega

Indicar fuentes, decisiones, evidencias, pruebas ejecutadas, conflictos y pendientes; nunca presentar una propuesta como implementación o prueba realizada.


## Fuentes del CRM

Fuentes primarias del CRM sobre Bancos y Valores; documentar si faltan. No asumir que las tablas propuestas estén instaladas.
