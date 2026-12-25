# Política de seguridad

CRM Servicio se encuentra en fase de desarrollo. No existe actualmente un entorno de producción y el repositorio puede ser público, por lo que **no debe contener secretos, credenciales reales ni datos de clientes**.

## Reporte de vulnerabilidades

- No publiques detalles de vulnerabilidades, credenciales, tokens ni datos personales en un issue público.
- Informa el problema de forma privada al propietario del repositorio (`@hlmillenium`) mediante el canal privado acordado o un aviso de seguridad de GitHub.
- Incluye una descripción del impacto, los pasos para reproducirlo y, si es posible, una propuesta de mitigación.
- No incluyas secretos reales en la descripción; usa valores de ejemplo.

## Buenas prácticas para colaboradores

- No commitees `.env`, `.crypto`, claves, tokens, contraseñas ni dumps con datos sensibles.
- No modifiques `database/computacioncom_crm.sql` ni los archivos protegidos listados en `AGENTS.md` sin autorización.
- No ejecutes `DROP`, `TRUNCATE`, `migrate:fresh` ni operaciones destructivas sobre bases existentes.
- Las consultas deben usar PDO con sentencias preparadas.
- Las contraseñas nuevas se almacenan con `PASSWORD_ARGON2ID` y se verifican con `password_verify()`.
- Mantén las dependencias actualizadas mediante Dependabot y revisa los avisos de seguridad antes de empaquetar.
