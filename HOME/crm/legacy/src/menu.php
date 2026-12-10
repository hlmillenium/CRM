<?php
declare(strict_types=1);

require_once __DIR__ . '/config/config.php';
require_once APP_ROOT . '/config/session.php';
require_once APP_ROOT . '/libs/auth.php';
require_once APP_ROOT . '/libs/authorization.php';

crm_session_start();
crm_require_authenticated();

/**
 * Front End corporativo compartido por todos los módulos.
 *
 * El archivo de configuración debe cargarse antes de incluir este archivo para
 * disponer de APP_ROOT y BASE_URL.
 */
if (!defined('BASE_URL')) {
    throw new RuntimeException('La configuración global debe cargarse antes del menú.');
}

$menuEscape = static fn (string $value): string => htmlspecialchars($value, ENT_QUOTES, 'UTF-8');
$activeUserName = (string) ($_SESSION['usuario_nombre'] ?? $_SESSION['usuario_valido'] ?? 'Usuario');
$menuCsrfToken = (string) ($_SESSION['csrf_token'] ?? '');
$menuPrivileges = is_array($_SESSION['PRIVILEGES'] ?? null) ? $_SESSION['PRIVILEGES'] : [];
$menuIsAdministrator = crm_auth_is_administrator($menuPrivileges);
$menuCan = static fn (string $table, string $action): bool => crm_menu_can($menuPrivileges, $table, $action);
$menuAny = static function (string $table, array $actions) use ($menuCan): bool {
    foreach ($actions as $action) {
        if ($menuCan($table, $action)) {
            return true;
        }
    }
    return false;
};
$menuOrders = $menuAny('SERVICE_SVC_ORDERS', ['CREATE', 'READ', 'LIST', 'DISABLE']);
$menuCustomers = $menuAny('SERVICE_CUSTOMERS', ['CREATE', 'DELETE', 'UPDATE', 'LIST']);
$menuStock = $menuAny('SERVICE_STK_ITEMS', ['CREATE', 'DELETE', 'UPDATE', 'LIST'])
    || $menuAny('SERVICE_STK_STMO', ['CREATE', 'UPDATE', 'LIST']);
$menuAuxiliary = $menuAny('SERVICE_CHARGE', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])
    || $menuAny('GLO_CURRENCY', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])
    || $menuAny('SERVICE_KIND', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])
    || $menuAny('GLO_POSTAL_CODE', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])
    || $menuAny('SERVICE_STATUS', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])
    || $menuAny('SERVICE_TAX_KIND', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])
    || $menuAny('SERVICE_TXT_IN', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])
    || $menuAny('SERVICE_TXT_OBSERV', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])
    || $menuAny('SERVICE_TXT_PRESUP', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])
    || $menuAny('SYS_USERS', ['CREATE', 'READ', 'UPDATE', 'DELETE', 'LIST']);
?>
<header class="top-header">
    <h1 class="top-header__title">CRM SERVICIOS</h1>
    <div class="top-header__user">
        <span><?= $menuEscape($activeUserName) ?></span>
        <form method="post" action="<?= $menuEscape(BASE_URL . '/logout.php') ?>">
            <input type="hidden" name="csrf_token" value="<?= $menuEscape($menuCsrfToken) ?>">
            <button class="logout-button" type="submit">Cerrar sesión</button>
        </form>
    </div>
</header>

<section class="navigation-row" aria-label="Navegación corporativa">
    <a class="company-logo" href="<?= $menuEscape(BASE_URL . '/index.php') ?>" aria-label="Ir al inicio">
        <img src="<?= $menuEscape(BASE_URL . '/logo-phonemark-web-1536x240.png') ?>" alt="phonemark">
    </a>

    <nav class="main-navigation" aria-label="Menú principal">
        <ul class="menu-list">
            <?php if ($menuOrders): ?>
            <li class="menu-item">
                <button class="menu-heading" type="button" aria-haspopup="true">ÓRDENES</button>
                <ul class="submenu">
                    <?php if ($menuCan('SERVICE_SVC_ORDERS', 'CREATE')): ?><li><a class="submenu-link" href="#new_order">Ingreso de órdenes</a></li><?php endif; ?>
                    <?php if ($menuCan('SERVICE_SVC_ORDERS', 'READ')): ?><li><a class="submenu-link" href="#search_order">Buscar órdenes</a></li><?php endif; ?>
                    <?php if ($menuCan('SERVICE_SVC_ORDERS', 'LIST')): ?><li><a class="submenu-link" href="#list_orders">Listado de órdenes</a></li><?php endif; ?>
                    <?php if ($menuCan('SERVICE_SVC_ORDERS', 'DISABLE')): ?><li><a class="submenu-link" href="#disable_order">Deshabilitar órdenes</a></li><?php endif; ?>
                </ul>
            </li>
            <?php endif; ?>

            <?php if ($menuCustomers): ?>
            <li class="menu-item">
                <button class="menu-heading" type="button" aria-haspopup="true">CLIENTES</button>
                <ul class="submenu">
                    <?php if ($menuCan('SERVICE_CUSTOMERS', 'CREATE')): ?><li><a class="submenu-link" href="#new_customers">Alta de Clientes</a></li><?php endif; ?>
                    <?php if ($menuCan('SERVICE_CUSTOMERS', 'DELETE')): ?><li><a class="submenu-link" href="#del_customers">Baja de Clientes</a></li><?php endif; ?>
                    <?php if ($menuCan('SERVICE_CUSTOMERS', 'UPDATE')): ?><li><a class="submenu-link" href="#mod_customers">Modificación de Clientes</a></li><?php endif; ?>
                    <?php if ($menuCan('SERVICE_CUSTOMERS', 'LIST')): ?><li><a class="submenu-link" href="#list_customers">Listado de Clientes</a></li><?php endif; ?>
                </ul>
            </li>
            <?php endif; ?>

            <?php if ($menuStock): ?>
            <li class="menu-item">
                <button class="menu-heading" type="button" aria-haspopup="true">STOCK</button>
                <ul class="submenu">
                    <?php if ($menuCan('SERVICE_STK_ITEMS', 'CREATE')): ?><li><a class="submenu-link" href="#new_stock">Alta de Stock</a></li><?php endif; ?>
                    <?php if ($menuCan('SERVICE_STK_ITEMS', 'DELETE')): ?><li><a class="submenu-link" href="#del_stock">Baja de Stock</a></li><?php endif; ?>
                    <?php if ($menuCan('SERVICE_STK_ITEMS', 'UPDATE')): ?><li><a class="submenu-link" href="#mod_stock">Modificación de Stock</a></li><?php endif; ?>
                    <?php if ($menuCan('SERVICE_STK_ITEMS', 'LIST')): ?><li><a class="submenu-link" href="#list_stock">Listado de Stock</a></li><?php endif; ?>
                    <?php if ($menuCan('SERVICE_STK_STMO', 'CREATE') || $menuCan('SERVICE_STK_STMO', 'UPDATE')): ?><li><a class="submenu-link" href="#mov_stock">Ingreso o Egreso de Stock</a></li><?php endif; ?>
                </ul>
            </li>
            <?php endif; ?>

            <?php if ($menuAuxiliary): ?>
            <li class="menu-item">
                <button class="menu-heading" type="button" aria-haspopup="true">AUXILIARES</button>
                <ul class="submenu">
                    <?php if ($menuAny('SERVICE_CHARGE', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])): ?><li><a class="submenu-link" href="#ndm_charge">ABM Cargos</a></li><?php endif; ?>
                    <?php if ($menuAny('GLO_CURRENCY', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])): ?><li><a class="submenu-link" href="#ndm_currency">ABM Monedas</a></li><?php endif; ?>
                    <?php if ($menuAny('SERVICE_KIND', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])): ?><li><a class="submenu-link" href="#ndm_kind">ABM Tipos</a></li><?php endif; ?>
                    <?php if ($menuAny('GLO_POSTAL_CODE', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])): ?><li><a class="submenu-link" href="#ndm_postal_code">ABM C&oacute;digo Postal</a></li><?php endif; ?>
                    <?php if ($menuAny('SERVICE_STATUS', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])): ?><li><a class="submenu-link" href="#ndm_status">ABM Estado</a></li><?php endif; ?>
                    <?php if ($menuAny('SERVICE_TAX_KIND', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])): ?><li><a class="submenu-link" href="#ndm_tax_kind">ABM Pos.Impos.</a></li><?php endif; ?>
                    <?php if ($menuAny('SERVICE_TXT_IN', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])): ?><li><a class="submenu-link" href="#ndm_txt_in">ABM Textos Para Ingresos</a></li><?php endif; ?>
                    <?php if ($menuAny('SERVICE_TXT_OBSERV', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])): ?><li><a class="submenu-link" href="#ndm_txt_observ">ABM Textos para Observaciones</a></li><?php endif; ?>
                    <?php if ($menuAny('SERVICE_TXT_PRESUP', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])): ?><li><a class="submenu-link" href="#ndm_txt_presup">ABM Textos para Presupuestos</a></li><?php endif; ?>
                    <?php if ($menuAny('SERVICE_TXT_PRESUP', ['CREATE', 'UPDATE', 'DELETE', 'LIST'])): ?><li><a class="submenu-link" href="#ndm_vaca">ABM Definir Vacaciones</a></li><?php endif; ?>
                    <?php if ($menuAny('SYS_USERS', ['CREATE', 'READ', 'UPDATE', 'DELETE', 'LIST'])): ?><li><a class="submenu-link" href="<?= $menuEscape(BASE_URL . '/modules/sys/users/users.php') ?>">ABM Users</a></li><?php endif; ?>
                </ul>
            </li>
            <?php endif; ?>

            <?php if (($menuPrivileges['ROLE'] ?? '') === 'GLOBAL_ADMIN'): ?>
                <li class="menu-item">
                    <button class="menu-heading" type="button" aria-haspopup="true">CONFIGURACIÓN</button>
                    <ul class="submenu">
                        <li><a class="submenu-link" href="<?= $menuEscape(BASE_URL . '/modules/sys/branches/change_entity.php') ?>">Cambiar CRM de la sucursal</a></li>
                    </ul>
                </li>
            <?php endif; ?>
        </ul>
    </nav>
</section>
