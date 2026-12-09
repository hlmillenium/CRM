# 03 · Configuración privada

Preparar y verificar la configuración privada fuera de `public_html`, con la ubicación acordada `home/.crm/config/`. El archivo `.env` previsto contiene configuración sensible. Ubicar el almacenamiento persistente previsto en `home/.crm/storage/` y los respaldos en `home/crm_backup/`, fuera de la release y preservar configuraciones y claves existentes.

**Estado:** la ubicación acordada requiere integración y verificación en cada entorno; el diagnóstico actual consulta `shared/.env`. No regenerar una APP_KEY existente ni sobrescribir configuración sin analizar el impacto.

[Volver al índice](README.md)
