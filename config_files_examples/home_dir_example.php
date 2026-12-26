<?php
// Mapa de instalación CRM_INSTALL_HOME_V2 (ejemplo). NO MODIFICAR ESTE ARCHIVO.
// Solo entrega el mapa a quien lo carga definiendo CRM_INSTALL_MAP;
// un acceso HTTP directo responde 404 y no expone las rutas.
if (!defined('CRM_INSTALL_MAP')) {
    http_response_code(404);
    exit;
}

return array (
  'format' => 'CRM_INSTALL_HOME_V2',
  'home' => '/home/hjl/crm',
  'config_dir' => '/home/hjl/crm/.config',
  'routes' =>
  array (
    'document_root' => '/var/www/html',
    'public_root' => '/var/www/html/crm',
    'public_url_path' => '/crm/',
    'installer_directory' => '/var/www/html/crm',
  ),
  'remote_ip' => '127.0.0.1',
  'created_at' => '2026-12-25T15:27:36Z',
);
