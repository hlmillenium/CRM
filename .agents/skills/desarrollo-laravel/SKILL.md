---
name: desarrollo-laravel
description: Aplicar arquitectura y límites al desarrollo autorizado de Laravel CRM. Usar para tareas autorizadas en el proyecto CRM.
---

# desarrollo-laravel

## Flujo

Consultar módulo, rutas, servicios y pruebas existentes; delimitar archivos; realizar solo cambios autorizados; validar con pruebas pertinentes y documentar consecuencias y riesgos.

## Reglas comunes

Respetar las instrucciones del usuario, AGENTS.md y la documentación vigente. Proteger información sensible. No usar triggers ni procedimientos almacenados. Preferir SQL neutro y validar por motor. No modificar código, SQL, archivos protegidos o producción fuera del alcance autorizado. Tratar `BRANCH_ID = 0` como valor de sesión, no sucursal persistida.

## Entrega

Indicar fuentes, decisiones, evidencias, pruebas ejecutadas, conflictos y pendientes; nunca presentar una propuesta como implementación o prueba realizada.


## Fuentes del CRM

agents/agente_programador_php_laravel.md; docs/plan_reorganizacion_directorios.md; especificaciones de la tarea.
