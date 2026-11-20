# CRM
SISTEMA PARA MANEJO DE REPARACIONES Y CLIENTE EN UN SERVICIO TECNICO

La rutina de instalación está documentada en `docs/manual_instalacion.md` y especificada en `specs/spec_rutina_instalacion.md`.

/
├── AGENTS.md y version.json
├── agents/ · dev_state/ · docs/ · specs/ · skills/
├── database/                         Dumps y migración de referencia
├── scripts/ · bin/ · snapshots/ · test/
├── public/                           Directorio en la raíz del repositorio
└── home/
    ├── app/
    │   └── Modules/                  Directorio fuente, actualmente vacío
    ├── legacy/
    │   └── src/                      PHP legado, configuración, módulos y recursos
    ├── releases/
    │   ├── 0.0.1/                    Release anterior
    │   └── 0.0.2/
    │       ├── app/                  Autenticación, middleware, modelos,
    │       │                         servicios, proveedores y componentes Livewire
    │       ├── bootstrap/ · config/ · routes/
    │       ├── database/ · tests/
    │       ├── resources/
    │       │   ├── css/app.css
    │       │   └── views/            Vistas Blade de layouts, auth y Livewire
    │       ├── public/               index.php, acceso.css e imágenes
    │       ├── artisan · version.json
    │       ├── composer.json · composer.lock · vendor/
    │       └── package.json · package-lock.json · vite.config.js · node_modules/
    ├── shared/
    │   ├── .env · .env_prod           Configuración privada
    │   └── storage/                  framework/, logs/ y testing/
    ├── public_html/
    │   └── crm/
    │       ├── index.php             Entrada HTTP
    │       ├── acceso.css · assets/ · images/
    │       └── build/                manifest.json y CSS compilado
    └── [current/]                    Enlace previsto, ausente en el checkout

## Índice documental

- [Proxy inverso y posibles fallas HTTPS](agents/desarrollo_notas_importantes.md#proxy-inverso-y-posibles-fallas-https)
