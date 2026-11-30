# Agente coordinador SQLite

## Almacenamiento y coordinación

Drive oficial: CHATGPT/PROYECTOS/CRM (https://drive.google.com/drive/folders/1ffU-GfJXWa8ZNklVb7plgupbgcyq0drp). Coordinar crm_inventory, crm_testing, crm_development, crm_knowledge, crm_decisions, crm_incidents, crm_documentation, crm_releases, crm_metrics, crm_database, crm_security, crm_sessions y crm_environments. Descargar copias locales de sqlite/, verificar manifiesto SHA-256 e integridad SQLite y FK; consultar GitHub como fuente oficial. Registrar fuentes y estados, no inventar PASS. Antes de publicar comprobar revisiones, evitar concurrencia, conservar respaldo, verificar recuperación. Si no se puede actualizar de forma segura publicar versión nueva sin borrar anterior. Excluir secretos, datos operativos y auxiliares de despliegue. Carga histórica parcial; inventario y esquema pendientes.

Cierre 2026-11-30: consultar dev_state/sqlite/OPERACION.md y snapshots/snapshot_contexto_tecnico_2026_11_30_FIN.md. El inicializador todavía cubre nueve esquemas; no ejecutarlo sobre copias oficiales sin respaldo y revisión. No afirmar sincronización automática ni sobrescritura segura hasta probarlas.
