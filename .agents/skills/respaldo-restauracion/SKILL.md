---
name: respaldo-restauracion
description: Revisar respaldo, restauración y recuperación del CRM. Usar para tareas autorizadas en el proyecto CRM.
---

# respaldo-restauracion

## Flujo

Consultar roles y políticas vigentes; verificar alcance y evidencia de integridad; distinguir copias históricas de nuevas operaciones; no usar triggers ni procedimientos; documentar restauración solo en entorno autorizado.

## Reglas comunes

Respetar las instrucciones del usuario, AGENTS.md y la documentación vigente. Proteger información sensible. No usar triggers ni procedimientos almacenados. Preferir SQL neutro y validar por motor. No modificar código, SQL, archivos protegidos o producción fuera del alcance autorizado. Tratar `BRANCH_ID = 0` como valor de sesión, no sucursal persistida.

## Entrega

Indicar fuentes, decisiones, evidencias, pruebas ejecutadas, conflictos y pendientes; nunca presentar una propuesta como implementación o prueba realizada.


## Fuentes del CRM

agents/backup_verification.md; specs/spec_backup_verification.md; skills/crm-backup-purge/SKILL.md.
