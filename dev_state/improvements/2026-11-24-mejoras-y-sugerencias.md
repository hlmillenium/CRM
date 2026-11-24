# Sugerencias e ideas de mejora — CRM — 2026-11-24

1. Añadir una comprobación automatizada que confirme que el public path de Laravel resuelve `home/public_html/crm/build/manifest.json`; así se detecta una raíz pública incorrecta antes de renderizar el login.
2. Incorporar una prueba de navegador para mostrar/ocultar contraseña, accesibilidad del formulario y estado de envío, además de las pruebas de servidor.
3. Mantener dos niveles de informe: ejecución focalizada por cambio y suite completa antes de cerrar una etapa; registrar base de datos y comando exactos en el snapshot.
4. Actualizar una sola sección de estado vigente en `AGENTS.md` y enlazar desde agentes, skills y manuales; dejar resultados antiguos bajo encabezados históricos.
5. Para pruebas manuales, usar cuentas y sucursales ficticias en una copia aislada. No guardar credenciales ni depender del `.env` productivo.
6. Antes del despliegue, documentar una verificación repetible de `home/crm/current`, symlink, DocumentRoot, subdirectorio `/crm`, permisos y entrega de assets.
7. Revisar el estado Git del dump protegido con su responsable antes de preparar un commit; esta tarea no debe editar ni revertir ese archivo.