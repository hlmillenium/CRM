# Pendientes que requieren autorización especial

Fecha: 2026-10-30  
Alcance: CRM Servicio

## `AGENTS.md`

No se modificó. Para actualizar sus directivas con las decisiones aprobadas de imagen corporativa, estado de login y flujo de trabajo se requiere la autorización exacta `CAMBIAR DIRECTIVAS`.

## `src/` y dependencias

No se modificó código porque la instrucción actual solicita no modificarlo. Quedan pendientes, para una tarea de implementación separada:

- completar autenticación Laravel sobre `SYS_USERS`;
- aplicar `SESSION_VERSION`, vencimiento de contraseñas, `REQUIERES_PSW_CHANGE`, bloqueos y auditoría;
- completar selección y cambio de sucursal;
- implementar carga autorizada de imágenes, validación, fallback y auditoría;
- integrar paleta inmediata en las vistas;
- completar Vite/assets y pruebas de login, RBAC, sesiones, seguridad y responsive.

## SQL protegido

No se modificó `database/computacioncom_crm.sql` ni se ejecutaron migraciones. Cualquier cambio de esquema requiere mostrar el diff completo y recibir exactamente `ACTUALIZAR SQL`.
