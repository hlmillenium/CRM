# Operación SQLite auxiliar

Ejecutar `python dev_state/sqlite/initialize.py` desde una copia del repositorio con Python 3. Inicializa nueve bases locales e importa el inventario JSON de 30.827 entradas. No sobrescribe registros existentes. GitHub conserva esquemas y fuentes textuales; no subir binarios concurrentemente. Exportar cambios estructurados y reconciliar antes de compartir. Excluir bases, WAL, SHM y respaldos del paquete cPanel. No almacenar secretos ni datos reales. La actualización incremental y las exportaciones de registros nuevos quedan pendientes.
