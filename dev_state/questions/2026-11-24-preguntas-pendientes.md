# Preguntas pendientes — CRM — 2026-11-24

Estas preguntas permanecen abiertas después de implementar y verificar el primer flujo de login. No guardan credenciales ni amplían autorizaciones.

1. **Prueba manual local:** ¿Qué URL/puerto local se usará para abrir `home/public_html/crm/` en el navegador, y se confirmará que `.env` apunta a la base de pruebas antes de ingresar?
2. **Usuarios de prueba:** ¿Qué usuarios ficticios y sucursales se deben usar para validar login válido, bloqueo, cambio obligatorio de contraseña y alcance global? No registrar contraseñas aquí.
3. **Criterio visual:** ¿La pantalla actual cumple marca, texto y comportamiento esperados para la primera revisión manual?
4. **Cierre de cobertura:** ¿Se ejecuta después la suite completa y readiness de integración con `CRM_INTEGRATION_DATABASE=1` explícito?
5. **Producción:** ¿Cuáles son el DocumentRoot, reglas de subdirectorio `/crm`, soporte de symlink y permisos del hosting? No configurar hasta verificar esos datos.
6. **Recuperación sin sucursales:** Siguen pendientes datos, acciones y confirmaciones permitidas para el modo de recuperación de `GLOBAL_ADMIN`.