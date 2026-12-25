# CRM Servicio

Sistema de gestión para servicio técnico y clientes. La aplicación activa está construida con Laravel (PHP >= 8.3) y se encuentra **en fase de desarrollo**: la primera versión todavía no está terminada ni se publica como release.

La rutina de instalación está documentada en [`docs/manual_instalacion.md`](docs/manual_instalacion.md) y especificada en [`specs/spec_rutina_instalacion.md`](specs/spec_rutina_instalacion.md). Las directivas de trabajo están en [`AGENTS.md`](AGENTS.md).

## Estructura del repositorio

```text
/
├── AGENTS.md · version.json · README.md
├── database/                         Dump SQL de referencia (solo lectura; protegido)
├── docs/ · agents/ · specs/ · skills/
├── dev_state/                        Estado de desarrollo, propuestas, preguntas y manuales
├── snapshots/                        Snapshots de contexto técnico
├── scripts/                          Compilación de instalador1 y utilidades de versión
├── config_files_examples/            Ejemplos de configuración sin secretos
├── HOME/crm/
│   ├── app/                          Código fuente Laravel (autenticación, Livewire, servicios, tests)
│   ├── current/                      Copia de la release activa local
│   └── shared/storage/               Almacenamiento compartido de Laravel
└── WWW/
    ├── crm/                          Entrada HTTP y recursos públicos de CRM
    ├── instalador1/                  instalador.php (PHP nativo autónomo)
    └── instalador2/
        ├── releases/<versión>/        Entrada versionada de instalador2
        └── source/                    Código fuente auxiliar de instalador2
```

El material histórico (`LEGACY/`) y los respaldos (`zbaul/`) viven fuera del repositorio, en `../CRM_PRIVATE/`; no se versionan ni se incorporan al contexto de trabajo. Ver `AGENTS.md` §§2.4–2.5.

## Requisitos

- PHP 8.3 o superior (8.4 recomendado) con `pdo_mysql`, `mbstring`, `openssl`, `json`, `zip` y `curl`.
- MySQL/MariaDB para las pruebas de integración.
- Composer y npm/Vite solo para desarrollo y empaquetado; el usuario final recibe dependencias y assets compilados.

## Pruebas

Las pruebas con acceso a base requieren una copia aislada de MySQL/MariaDB con la base `crm_service_test` y el esquema vigente (ver `HOME/crm/app/tests/README.md`). Usan transacciones con rollback y no crean tablas ni ejecutan `DROP`, `TRUNCATE` o `migrate:fresh`.

```bash
cd HOME/crm/app
php artisan test
```

El workflow [`ci.yml`](.github/workflows/ci.yml) ejecuta la validación en GitHub Actions con un servicio MariaDB efímero.

## Empaquetado e instalación

El workflow [`empaquetar-crm.yml`](.github/workflows/empaquetar-crm.yml) se ejecuta manualmente desde **Actions** y genera `paquete_crm.zip` con `instalador.php`, `instalador.zip` y `crm.zip`. El artefacto descargable se llama `paquete-crm-listo`.

El contrato de instalación versionada (mapa `CRM_INSTALL_HOME_V2`, extracción de `instalador.zip`, verificación de `checksums.txt`) se describe en [`docs/manual_instalacion.md`](docs/manual_instalacion.md). Su adaptación al código de instalador2 y al workflow de empaquetado sigue pendiente.

## Documentación

- [Manual de instalación](docs/manual_instalacion.md)
- [Estructura de directorios](docs/estructura_directorios_crm.md)
- [Manual del proyecto](docs/manual_proyecto.md)
- [Requisitos de proxy inverso](docs/requisitos_proxy.md)
- [Notas relevantes de desarrollo](agents/desarrollo_notas_importantes.md)

## Seguridad

No se versionan secretos, credenciales ni claves. Para reportar una vulnerabilidad, consulta [`SECURITY.md`](SECURITY.md).
