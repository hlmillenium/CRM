# Especificación de plantilla corporativa — CRM Servicio

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


Fecha: 2026-11-03  
Estado: diseño aprobado como referencia para implementación futura  
Referencia visual temporal: `temp/index4.html`

## Alcance

Esta especificación conserva la distribución visual aprobada para CRM Servicio. La maqueta HTML temporal sirve como referencia visual, pero `temp/` no forma parte del estado vigente de implementación. La versión definitiva se construirá posteriormente como plantilla Blade/Livewire dentro de Laravel.

La plantilla se aplicará a las páginas HTML operativas, administrativas, listados, formularios y errores de CRM Servicio. Las páginas de impresión y los PDF podrán tener diseño específico.

## Estructura principal

La pantalla se organiza en estas áreas:

1. Barra superior.
2. Cabecera corporativa de tres renglones.
3. Contenido principal del módulo.
4. Pie informativo.

### Barra superior

La barra superior contiene:

- `crm.brand.logo`: logo corporativo o enlace visual al inicio.
- `crm.brand.name`: nombre comercial `Computación por Servicios`.
- `crm.session.user`: usuario conectado.
- `crm.session.branch`: sucursal activa o vista consolidada.
- `crm.session.logout`: acción para cerrar sesión.

El cierre de sesión utiliza `POST`, CSRF, invalidación segura de sesión y redirección al login.

### Cabecera corporativa de tres renglones

La cabecera utiliza dos columnas en escritorio:

- Columna izquierda: ancho visual de referencia `399.36px`.
- Columna derecha: ocupa el espacio restante.

La columna izquierda se distribuye así:

- Primer renglón: `crm.header.title`, con el texto `CRM SERVICIOS`.
- Segundo y tercer renglón: `crm.header.service_image`, con la imagen de CRM Servicio.

La columna derecha se distribuye así:

- Primer renglón: `crm.version.number`, `crm.datetime.local` y `crm.datetime.timezone`.
- Segundo renglón: `crm.tasks.label`, `crm.tasks.pending_count` y, únicamente para `GLOBAL_ADMIN`, `crm.backup.status`.
- Tercer renglón: menú autorizado del sistema.

## Menú

Los identificadores actuales del menú son:

- `crm.menu.orders`
- `crm.menu.clients`
- `crm.menu.stock`
- `crm.menu.reports`
- `crm.menu.settings`

La visibilidad y ejecución dependen de `SYS_GROUP_PERMISSIONS`. Los elementos no autorizados no se muestran. El menú activo debe identificarse mediante `primary`, sin depender únicamente del color.

Los identificadores de acciones `crm.action.new_order` y `crm.action.view_tasks` quedan fuera de la implementación actual y no se definen en esta especificación.

## Contenido principal

El contenido del módulo utiliza:

- `crm.content.eyebrow`: etiqueta contextual opcional.
- `crm.content.title`: título principal.
- `crm.content.description`: descripción opcional.

Los contenidos se resolverán desde el módulo activo y sus traducciones. No se almacenará HTML ejecutable dentro de estos valores.

## Paletas y apariencia

La plantilla no utilizará colores hexadecimales fijos por componente. Todos los estilos deben resolver roles semánticos de la paleta activa:

- `primary`
- `secondary`
- `accent`
- `background`
- `surface`
- `text`
- `muted`
- `border`
- `success`
- `warning`
- `error`
- `info`
- `disabled`

La paleta global se obtiene mediante `PALETTE_DEFAULT`. Cuando la política global lo permita, la preferencia individual válida se obtiene de `SYS_USERS.PALETTE_ACTIVE`; si no existe o es inválida, se utiliza la paleta global.

Las paletas aprobadas son `PALETTE_BLUE`, `PALETTE_WARM_MODERN`, `PALETTE_EMERALD`, `PALETTE_TEAL_MODERN`, `PALETTE_VIOLET_MODERN`, `PALETTE_GRAPHITE`, `PALETTE_ORANGE_MODERN` y `PALETTE_HIGH_CONTRAST`.

`PALETTE_HIGH_CONTRAST` utiliza la variante seleccionada de `temp/alto6.html`: verde oscuro `#073B2A`, verde secundario `#0E6245`, fondo verde claro `#DCEFE5`, superficie `#FBFFFC`, amarillo de resaltado `#F4D35E` y texto violeta claro `#E9D5FF` sobre los fondos verdes oscuros. Es una paleta independiente de `PALETTE_GRAPHITE`.

El logo y la imagen de CRM Servicio conservan sus colores originales. La paleta solo controla el contenedor, textos, bordes, fondos, estados y controles que los rodean.

## Accesibilidad

- Validar contraste entre texto y fondo antes de aplicar una combinación.
- Usar texto, etiquetas o iconos además del color para representar estados.
- Mantener foco visible mediante `focus-visible`.
- Definir estados `hover`, `active`, `disabled` y `focus-visible` para controles.
- Usar texto negro sobre fondos claros cuando corresponda.
- No ocultar información importante únicamente mediante diferencias cromáticas.
- Mantener la legibilidad en pantallas pequeñas y con ampliación del navegador.

## Diseño responsive

En pantallas pequeñas:

- La cabecera pasa de dos columnas a una sola.
- Los tres renglones de la columna izquierda se apilan verticalmente.
- La imagen conserva una altura mínima legible.
- La información de versión, fecha y zona horaria puede organizarse en columna.
- El menú puede envolver sus elementos sin perder el foco ni el orden lógico.
- No se debe recortar el título, el usuario, la sucursal ni el botón de cierre de sesión.

## Fuentes de datos

- Logo: `SYS_CONFIG.CONFIG_ID = 'COMPANY_________LOGO'`.
- Nombre comercial: `COMPANY_________NAME` con fallback `Computación por Servicios`.
- Título del producto: `SERVICE________NAME` con fallback `CRM SERVICIOS`.
- Imagen del servicio: `SYS_CONFIG.CONFIG_ID = 'SERVICE________IMAGE'`.
- Versión: `version.json`.
- Usuario: sesión y `SYS_USERS.NAME`.
- Sucursal: sesión, `GLO_BRANCHES` y `BRANCH_ID`.
- Zona horaria: `GLO_BRANCHES.BCH_TIMEZONE` o configuración global.
- Idioma y país: `GLO_BRANCHES.BCH_LANGUAGE` y `GLO_BRANCHES.BCH_COUNTRY`.
- Tareas: `SYS_USER_TASKS` según permisos y alcance.
- Backup: estado global, visible solo para `GLOBAL_ADMIN`.

## Restricciones

- No publicar `/src/` en URLs públicas.
- No colocar credenciales ni datos sensibles en la plantilla.
- No usar `BRANCH_ID = 0` como sucursal persistente.
- No conceder permisos desde la interfaz visual.
- No modificar el dump protegido como parte de esta especificación.


## Actualización aprobada — 2026-11-12

- La plantilla corporativa persistente solo se utiliza con sesión autenticada, autorización válida y contexto seleccionado.
- Login, logout, errores y pantallas sin sesión válida utilizan una interfaz moderna independiente con `CRM SERVICIOS` e imagen del CRM.
- Cada pantalla de módulo conserva la cabecera corporativa y cambia el área de contenido según módulo, tabla, permisos y sucursal.
- La vista consolidada requiere una matriz explícita por módulo y tabla; no se asume que todas las tablas pueden mostrarse o actualizarse.
