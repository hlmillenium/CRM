-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Servidor: localhost:3306
-- Tiempo de generación: 12-11-2026 a las 08:58:00
-- Versión del servidor: 10.6.28-MariaDB
-- Versión de PHP: 8.4.27

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `computacioncom_crm`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_ACCT_FISCAL_YEARS`
--

CREATE TABLE `GLO_ACCT_FISCAL_YEARS` (
  `TAX_YEAR_ID` bigint(20) UNSIGNED NOT NULL,
  `BRANCH_ID` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'ID DEL HQ O NINGUNO',
  `YEAR` smallint(5) UNSIGNED NOT NULL,
  `START_DATE` date NOT NULL,
  `END_DATE` date NOT NULL,
  `CLOSED_YEAR` char(1) NOT NULL DEFAULT '0' COMMENT '0=AÑO ABIERTO, 1=AÑO CERRADO'
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_ACCT_PERIODS`
--

CREATE TABLE `GLO_ACCT_PERIODS` (
  `RECORD_ID` bigint(20) UNSIGNED NOT NULL,
  `TAX_YEAR_ID` bigint(20) UNSIGNED NOT NULL,
  `MONTH_NUMBER` tinyint(3) UNSIGNED NOT NULL COMMENT '1 a 12',
  `NAME` varchar(30) NOT NULL,
  `START_DATE` date NOT NULL,
  `END_DATE` date NOT NULL,
  `CLOSED_PERIOD` char(1) NOT NULL DEFAULT '0' COMMENT '	0=AÑO ABIERTO, 1=AÑO CERRADO',
  `CLOSING_DATE` datetime DEFAULT NULL COMMENT 'Fecha de cierre',
  `TAX_VAT_DATE` date DEFAULT NULL COMMENT 'Presentación del Libro IVA Digital / DDJJ',
  `CLOSED_TAX_VAT` char(1) NOT NULL DEFAULT '0' COMMENT '0=ABIERTO 1= CERRADO\r\nEstado del libro de IVA',
  `NOTES` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_ACCT_PMT_CLEARING_ACCT_DEF`
--

CREATE TABLE `GLO_ACCT_PMT_CLEARING_ACCT_DEF` (
  `PMT_ACCT_ID` bigint(20) UNSIGNED NOT NULL,
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL,
  `CURRENCY_ID` bigint(20) UNSIGNED NOT NULL,
  `USER_ID` bigint(20) NOT NULL,
  `NAME` varchar(40) NOT NULL,
  `SHORT_NAME` char(5) NOT NULL,
  `BALANCE` decimal(20,3) NOT NULL,
  `DEBT` char(1) NOT NULL,
  `LAST_UPDATE` datetime NOT NULL,
  `DISABLED` char(1) NOT NULL COMMENT '0=ENABLED, 1=DISABLED',
  `DISABLED_DATE` datetime NOT NULL,
  `NOTES` varchar(60) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_ACCT_PMT_CLEARING_ACCT_ITEMS`
--

CREATE TABLE `GLO_ACCT_PMT_CLEARING_ACCT_ITEMS` (
  `PMT_ACCT_ID` bigint(20) NOT NULL,
  `DESCRIPTION` varchar(40) NOT NULL,
  `AMOUNT` decimal(20,0) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_ACCT_PURCHASE_LEDGER`
--

CREATE TABLE `GLO_ACCT_PURCHASE_LEDGER` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `empresa_id` int(10) UNSIGNED NOT NULL,
  `periodo_id` int(10) UNSIGNED NOT NULL COMMENT 'Período en que se computa el comprobante',
  `fecha_comprobante` date NOT NULL,
  `tipo_comprobante` smallint(5) UNSIGNED NOT NULL,
  `punto_venta` smallint(5) UNSIGNED NOT NULL COMMENT 'Punto de venta del proveedor; 0 en importaciones',
  `numero_comprobante` bigint(20) UNSIGNED NOT NULL,
  `numero_comprobante_hasta` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'Solo registros por rango (tiques)',
  `despacho_importacion` varchar(16) DEFAULT NULL COMMENT 'Solo comprobante tipo 66',
  `proveedor_id` int(10) UNSIGNED NOT NULL,
  `cae` varchar(14) DEFAULT NULL COMMENT 'CAE/CAI/CAEA (dato de control)',
  `importe_total` decimal(15,2) NOT NULL DEFAULT 0.00,
  `importe_no_gravado` decimal(15,2) NOT NULL DEFAULT 0.00,
  `importe_exento` decimal(15,2) NOT NULL DEFAULT 0.00,
  `percepcion_iva` decimal(15,2) NOT NULL DEFAULT 0.00,
  `percepcion_otros_nacionales` decimal(15,2) NOT NULL DEFAULT 0.00,
  `percepcion_iibb` decimal(15,2) NOT NULL DEFAULT 0.00,
  `percepcion_municipal` decimal(15,2) NOT NULL DEFAULT 0.00,
  `impuestos_internos` decimal(15,2) NOT NULL DEFAULT 0.00,
  `otros_tributos` decimal(15,2) NOT NULL DEFAULT 0.00,
  `moneda_id` tinyint(3) UNSIGNED NOT NULL,
  `tipo_cambio` decimal(14,6) NOT NULL DEFAULT 1.000000,
  `codigo_operacion` char(1) DEFAULT NULL COMMENT 'Obligatorio si no hay alícuotas',
  `credito_fiscal_computable` decimal(15,2) NOT NULL DEFAULT 0.00 COMMENT 'IVA que se toma como crédito (puede ser menor al facturado)',
  `cuit_emisor_corredor` varchar(11) DEFAULT NULL,
  `denominacion_emisor` varchar(30) DEFAULT NULL,
  `iva_comision` decimal(15,2) NOT NULL DEFAULT 0.00,
  `observaciones` varchar(255) DEFAULT NULL,
  `asiento_id` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'Asiento contable generado',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_ACCT_SALES_LEDGER`
--

CREATE TABLE `GLO_ACCT_SALES_LEDGER` (
  `RECORD_ID` bigint(20) UNSIGNED NOT NULL,
  `empresa_id` int(10) UNSIGNED NOT NULL,
  `periodo_id` int(10) UNSIGNED NOT NULL COMMENT 'Período en que se declara',
  `punto_venta_id` int(10) UNSIGNED NOT NULL,
  `tipo_comprobante` smallint(5) UNSIGNED NOT NULL,
  `numero_comprobante` bigint(20) UNSIGNED NOT NULL,
  `numero_comprobante_hasta` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'Solo registros por rango (tiques)',
  `fecha_comprobante` date NOT NULL,
  `concepto` tinyint(3) UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 productos, 2 servicios, 3 ambos',
  `fecha_servicio_desde` date DEFAULT NULL,
  `fecha_servicio_hasta` date DEFAULT NULL,
  `fecha_vencimiento_pago` date DEFAULT NULL,
  `condicion_venta` varchar(40) DEFAULT NULL,
  `tercero_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'Cliente registrado; NULL = consumidor final anónimo',
  `comprador_tipo_documento` smallint(5) UNSIGNED NOT NULL COMMENT 'Dato tal como salió en el comprobante',
  `comprador_nro_documento` varchar(20) NOT NULL COMMENT '0 si es consumidor final sin identificar',
  `comprador_denominacion` varchar(60) NOT NULL,
  `comprador_condicion_iva` smallint(5) UNSIGNED NOT NULL,
  `comprador_domicilio` varchar(150) DEFAULT NULL,
  `importe_no_gravado` decimal(15,2) NOT NULL DEFAULT 0.00,
  `importe_exento` decimal(15,2) NOT NULL DEFAULT 0.00,
  `percepcion_no_categorizados` decimal(15,2) NOT NULL DEFAULT 0.00,
  `percepcion_nacionales` decimal(15,2) NOT NULL DEFAULT 0.00,
  `percepcion_iibb` decimal(15,2) NOT NULL DEFAULT 0.00,
  `percepcion_municipal` decimal(15,2) NOT NULL DEFAULT 0.00,
  `impuestos_internos` decimal(15,2) NOT NULL DEFAULT 0.00,
  `otros_tributos` decimal(15,2) NOT NULL DEFAULT 0.00,
  `importe_total` decimal(15,2) NOT NULL DEFAULT 0.00,
  `moneda_id` tinyint(3) UNSIGNED NOT NULL,
  `tipo_cambio` decimal(14,6) NOT NULL DEFAULT 1.000000,
  `codigo_operacion` char(1) DEFAULT NULL COMMENT 'Obligatorio si no hay alícuotas',
  `tipo_autorizacion` enum('CAE','CAEA','CAI') NOT NULL DEFAULT 'CAE',
  `cae` varchar(14) DEFAULT NULL,
  `fecha_vencimiento_cae` date DEFAULT NULL,
  `resultado_arca` enum('A','R','O') DEFAULT NULL COMMENT 'A aprobado, R rechazado, O observado',
  `observaciones_arca` varchar(500) DEFAULT NULL,
  `estado` enum('BORRADOR','AUTORIZADO','ANULADO') NOT NULL DEFAULT 'BORRADOR',
  `observaciones` varchar(255) DEFAULT NULL,
  `asiento_id` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'Asiento contable generado',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `SVC_WORKING_PERIOD` date DEFAULT NULL,
  `SVC_WORKING_PERIOD_PAYED` char(1) DEFAULT NULL COMMENT 'PAGO TEC APROB',
  `SVC_WORKING_PERIOD_PAYED_RECEIP` varchar(60) DEFAULT NULL,
  `SVC_WORKING_PERIOD_PAYED_DATE` timestamp NULL DEFAULT NULL COMMENT 'PAG.TECN HECHO',
  `SVC_INVOICED_DONE` char(1) DEFAULT NULL COMMENT 'FACTURADA',
  `SVC_INVOICED_RECEIP` varchar(60) DEFAULT NULL,
  `SVC_INVOICED_DATETIME` timestamp NULL DEFAULT NULL COMMENT 'FECHA FACTURA',
  `SVC_INVOICED_CURRENCY` bigint(20) DEFAULT NULL,
  `SVC_INVS_COLLECTED` char(1) DEFAULT NULL,
  `SVC_INVS_COLLECTED_DATE` date DEFAULT NULL,
  `SVC_INVS_COLLECTED_RECEIP` varchar(20) DEFAULT NULL,
  `SVC_INVS_COLLECTED_INFO` varchar(40) DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY` char(1) DEFAULT NULL COMMENT '0=REP PROPIA, 1=GTIA EPSON',
  `SVC_THIRD_PARTY_WARRANTY_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY_AUTH` varchar(60) DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY_RECEIP` varchar(60) DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY_COLLECTED` char(1) DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY_COLLECTD_RECEIP` varchar(60) DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY_COLLECTED_DT` date DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY_COLLECTED_CURRENCY` bigint(20) DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY_COLLECTED_INFO` varchar(60) DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY` char(1) DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_QUOTE` decimal(30,0) DEFAULT NULL COMMENT 'PRESUPUESTO TERCEROS',
  `SVC_SEND_TO_THIRD_PARTY_CURRENCY` bigint(20) DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_APPROVED` char(1) DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_APP_DATE` date DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_SENDED` date DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_PICKEDUP` date DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_PAYED_RECEIP` varchar(60) DEFAULT NULL COMMENT 'DATOS REP',
  `SVC_SEND_TO_THIRD_PARTY_PAYED_DT` date DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_RECEIP` varchar(60) DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_PAYED_INFO` varchar(80) DEFAULT NULL,
  `SVC_WHERE_IS` varchar(60) DEFAULT NULL,
  `SVC_WHERE_IS_DATE` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Libro IVA Ventas - Cabecera de comprobantes emitidos';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_AR_CONCEPTS_INC`
--

CREATE TABLE `GLO_AR_CONCEPTS_INC` (
  `AR_CONC_INC_CODE` char(1) NOT NULL,
  `AR_CONC_INC_DESC` varchar(100) NOT NULL,
  `AR_CONC_INC_DISABLED` char(1) DEFAULT NULL,
  `AR_CONC_INC_DIS_DT` date DEFAULT NULL,
  `AR_CONC_NOTES` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='AGRUPAR POR ESTOS CONCEPTOS EL LIBRO DE IVA';

--
-- Volcado de datos para la tabla `GLO_AR_CONCEPTS_INC`
--

INSERT INTO `GLO_AR_CONCEPTS_INC` (`AR_CONC_INC_CODE`, `AR_CONC_INC_DESC`, `AR_CONC_INC_DISABLED`, `AR_CONC_INC_DIS_DT`, `AR_CONC_NOTES`) VALUES
('1', 'Producto / Exportación definitiva de bienes', NULL, NULL, ''),
('2', 'Servicios', NULL, NULL, ''),
('3', 'Productos y Servicios', NULL, NULL, ''),
('4', 'Otro', NULL, NULL, '');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_AR_COUNTRIES`
--

CREATE TABLE `GLO_AR_COUNTRIES` (
  `CTRY_TWO_LETTERS` char(2) NOT NULL,
  `CTRY_DESC_UL` varchar(80) NOT NULL,
  `CTRY_DESC_UPPER` varchar(80) NOT NULL,
  `CTRY_TAX_AUTHORITY_CODE` varchar(20) DEFAULT NULL COMMENT 'TABLA-20-PAISES-20V.0-20-2028072022',
  `CTRY_0TAX_AUTHORITY_CODE` varchar(20) DEFAULT NULL COMMENT 'FE-paises.xlsx Código tipo de sujeto 0',
  `CTRY_1TAX_AUTHORITY_CODE` varchar(20) DEFAULT NULL COMMENT 'FE-paises.xlsx Código tipo de sujeto 1',
  `CTRY_2TAX_AUTHORITY_CODE` varchar(20) DEFAULT NULL COMMENT 'FE-paises.xlsx Código tipo de sujeto 2'
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='CODIGOS DE PAISES Y AFIP-ARCA';

--
-- Volcado de datos para la tabla `GLO_AR_COUNTRIES`
--

INSERT INTO `GLO_AR_COUNTRIES` (`CTRY_TWO_LETTERS`, `CTRY_DESC_UL`, `CTRY_DESC_UPPER`, `CTRY_TAX_AUTHORITY_CODE`, `CTRY_0TAX_AUTHORITY_CODE`, `CTRY_1TAX_AUTHORITY_CODE`, `CTRY_2TAX_AUTHORITY_CODE`) VALUES
('AD', 'Andorra', 'ANDORRA', '404', NULL, NULL, NULL),
('AE', 'Emiratos Árabes Unidos', 'EMIRATOS ÁRABES UNIDOS', '331', '55000003319', '50000003317', '51600003317'),
('AF', 'Afganistán', 'AFGANISTÁN', '301', '55000003017', '50000003015', '51600003015'),
('AG', 'Antigua y Barbuda', 'ANTIGUA Y BARBUDA', '237', '55000002258', '50000002256', '51600002256'),
('AI', 'Anguila', 'ANGUILA', '652', '55000006520', '50000006529', '51600006529'),
('AL', 'Albania', 'ALBANIA', '401', NULL, NULL, NULL),
('AM', 'Armenia', 'ARMENIA', '349', '55000006024', '50000006022', '51600006022'),
('AO', 'Angola', 'ANGOLA', '149', NULL, NULL, NULL),
('AQ', 'Antártida', 'ANTÁRTIDA', NULL, NULL, NULL, NULL),
('AR', 'Argentina', 'ARGENTINA', '269', '55000002002', '50000002000', '51600002000'),
('AS', 'Samoa Americana', 'SAMOA AMERICANA', '695', '55000006954', '50000006952', '51600006952'),
('AT', 'Austria', 'AUSTRIA', '405', '55000004056', '50000004054', '51600004054'),
('AU', 'Australia', 'AUSTRALIA', '501', '55000004994', '50000004992', '51600004992'),
('AW', 'Aruba', 'ARUBA', '653', '55000006539', '50000006537', '51600006537'),
('AX', 'Islas Aland', 'ISLAS ALAND', NULL, NULL, NULL, NULL),
('AZ', 'Azerbaiyán', 'AZERBAIYÁN', '350', NULL, NULL, NULL),
('BA', 'Bosnia y Herzegovina', 'BOSNIA Y HERZEGOVINA', '446', NULL, NULL, NULL),
('BB', 'Barbados', 'BARBADOS', '201', '55000002010', '50000002019', '51600002019'),
('BD', 'Bangladés', 'BANGLADÉS', '345', NULL, NULL, NULL),
('BE', 'Bélgica', 'BÉLGICA', '406', '55000004064', '50000004062', '51600004062'),
('BF', 'Burkina Faso', 'BURKINA FASO', '101', '55000001014', '50000001012', '51600001012'),
('BG', 'Bulgaria', 'BULGARIA', '407', '55000004072', '50000004070', '51600004070'),
('BH', 'Bahréin', 'BAHRÉIN', '303', NULL, NULL, NULL),
('BI', 'Burundi', 'BURUNDI', '104', '55000001049', '50000001047', '51600001047'),
('BJ', 'Benín', 'BENÍN', '112', '55000001626', '50000001624', '51600001624'),
('BL', 'San Bartolomé', 'SAN BARTOLOMÉ', NULL, '55000007365', '50000007363', '51600007363'),
('BM', 'Bermudas', 'BERMUDAS', '663', '55000006636', '50000006634', '51600006634'),
('BN', 'Brunéi', 'BRUNÉI', '346', NULL, NULL, NULL),
('BO', 'Bolivia', 'BOLIVIA', '271', '55000000042', '50000000040', '51600000040'),
('BQ', 'Bonaire, San Eustaquio y Saba', 'BONAIRE, SAN EUSTAQUIO Y SABA', '243', NULL, NULL, NULL),
('BR', 'Brasil', 'BRASIL', '291', '55000000050', '50000000059', '51600000059'),
('BS', 'Bahamas', 'BAHAMAS', '239', NULL, NULL, NULL),
('BT', 'Bután', 'BUTÁN', '305', '55000002827', '50000002825', '51600002825'),
('BV', 'Isla Bouvet', 'ISLA BOUVET', NULL, '55000007063', '50000007061', '51600007061'),
('BW', 'Botsuana', 'BOTSUANA', '103', NULL, NULL, NULL),
('BY', 'Bielorrusia', 'BIELORRUSIA', '439', NULL, NULL, NULL),
('BZ', 'Belice', 'BELICE', '236', '55000002363', '50000002361', '51600002361'),
('CA', 'Canadá', 'CANADÁ', '204', '55000002045', '50000002043', '51600002043'),
('CC', 'Islas Cocos', 'ISLAS COCOS', NULL, NULL, NULL, NULL),
('CD', 'República Democrática del Congo', 'REPÚBLICA DEMOCRÁTICA DEL CONGO', '109', NULL, NULL, NULL),
('CF', 'República Centroafricana', 'REPÚBLICA CENTROAFRICANA', '107', NULL, NULL, NULL),
('CG', 'República del Congo', 'REPÚBLICA DEL CONGO', '108', NULL, NULL, NULL),
('CH', 'Suiza', 'SUIZA', '430', '55000004307', '50000004305', '51600004305'),
('CI', 'Costa de Marfil', 'COSTA DE MARFIL', '110', '55000001103', '50000001101', '51600001101'),
('CK', 'Islas Cook', 'ISLAS COOK', '654', NULL, NULL, NULL),
('CL', 'Chile', 'CHILE', '208', '55000000034', '50000000032', '51600000032'),
('CM', 'Camerún', 'CAMERÚN', '105', '55000001057', '50000001055', '51600001055'),
('CN', 'China', 'CHINA', '310', NULL, NULL, NULL),
('CO', 'Colombia', 'COLOMBIA', '205', '55000002053', '50000002051', '51600002051'),
('CR', 'Costa Rica', 'COSTA RICA', '206', '55000001588', '50000001586', '51600001586'),
('CU', 'Cuba', 'CUBA', '207', '55000002398', '50000002396', '51600002396'),
('CV', 'Cabo Verde', 'CABO VERDE', '150', NULL, NULL, NULL),
('CW', 'Curazao', 'CURAZAO', '244', '55000007012', '50000007010', '51600007010'),
('CX', 'Isla de Navidad', 'ISLA DE NAVIDAD', NULL, NULL, NULL, NULL),
('CY', 'Chipre', 'CHIPRE', '435', NULL, NULL, NULL),
('CZ', 'República Checa', 'REPÚBLICA CHECA', '451', NULL, NULL, NULL),
('DE', 'Alemania', 'ALEMANIA', '438', NULL, NULL, NULL),
('DJ', 'Yibuti', 'YIBUTI', '153', NULL, NULL, NULL),
('DK', 'Dinamarca', 'DINAMARCA', '409', '55000004099', '50000004097', '51600004097'),
('DM', 'Dominica', 'DOMINICA', '233', NULL, NULL, NULL),
('DO', 'República Dominicana', 'REPÚBLICA DOMINICANA', '209', NULL, NULL, NULL),
('DZ', 'Argelia', 'ARGELIA', '102', '55000001022', '50000001020', '51600001020'),
('EC', 'Ecuador', 'ECUADOR', '210', '55000002428', '50000002426', '51600002426'),
('EE', 'Estonia', 'ESTONIA', '440', '55000004404', '50000004402', '51600004402'),
('EG', 'Egipto', 'EGIPTO', '113', '55000001138', '50000001136', '51600001136'),
('EH', 'Sahara Occidental', 'SAHARA OCCIDENTAL', NULL, '55000007381', '51000007386', '51600007386'),
('ER', 'Eritrea', 'ERITREA', '160', '55000001855', '50000001853', '51600001853'),
('ES', 'España', 'ESPAÑA', '410', '55000004102', '50000004100', '51600004100'),
('ET', 'Etiopía', 'ETIOPÍA', '161', '55000001146', '50000001144', '51600001144'),
('FI', 'Finlandia', 'FINLANDIA', '411', '55000004110', '50000004119', '51600004119'),
('FJ', 'Fiyi', 'FIYI', NULL, NULL, NULL, NULL),
('FK', 'Islas Malvinas', 'ISLAS MALVINAS', NULL, NULL, NULL, NULL),
('FM', 'Micronesia', 'MICRONESIA', NULL, NULL, NULL, NULL),
('FO', 'Islas Feroe', 'ISLAS FEROE', NULL, '55000007217', '50000007215', '51600007215'),
('FR', 'Francia', 'FRANCIA', '412', '55000004129', '50000004127', '51600004127'),
('GA', 'Gabón', 'GABÓN', '115', '55000001154', '50000001152', '51600001152'),
('GB', 'Reino Unido', 'REINO UNIDO', '426', '55000004269', '50000004267', '51600004267'),
('GD', 'Granada', 'GRANADA', '240', NULL, NULL, NULL),
('GE', 'Georgia', 'GEORGIA', '351', '55000003882', '50000003880', '51600003880'),
('GF', 'Guayana Francesa', 'GUAYANA FRANCESA', NULL, NULL, NULL, NULL),
('GG', 'Guernsey', 'GUERNSEY', NULL, NULL, NULL, NULL),
('GH', 'Ghana', 'GHANA', '117', '55000001170', '50000001179', '51600001179'),
('GI', 'Gibraltar', 'GIBRALTAR', NULL, NULL, NULL, NULL),
('GL', 'Groenlandia', 'GROENLANDIA', '666', '55000006660', '50000006669', '51600006669'),
('GM', 'Gambia', 'GAMBIA', '116', '55000001162', '50000001160', '51600001160'),
('GN', 'Guinea', 'GUINEA', '118', '55000001189', '50000001187', '51600001187'),
('GP', 'Guadalupe', 'GUADALUPE', NULL, '55000007020', '50000007029', '51600007029'),
('GQ', 'Guinea Ecuatorial', 'GUINEA ECUATORIAL', '119', '55000001197', '50000001195', '51600001195'),
('GR', 'Grecia', 'GRECIA', '413', '55000004137', '50000004135', '51600004135'),
('GS', 'Islas Georgias del Sur y Sandwich del Sur', 'ISLAS GEORGIAS DEL SUR Y SANDWICH DEL SUR', NULL, NULL, NULL, NULL),
('GT', 'Guatemala', 'GUATEMALA', '213', '55000002134', '50000002132', '51600002132'),
('GU', 'Guam', 'GUAM', '667', '55000006679', '50000006677', '51600006677'),
('GW', 'Guinea-Bisáu', 'GUINEA-BISÁU', '156', NULL, NULL, NULL),
('GY', 'Guyana', 'GUYANA', '214', NULL, NULL, NULL),
('HK', 'Hong Kong', 'HONG KONG', '668', '55000006687', '50000006685', '51600006685'),
('HM', 'Islas Heard y McDonald', 'ISLAS HEARD Y MCDONALD', NULL, NULL, NULL, NULL),
('HN', 'Honduras', 'HONDURAS', '216', '55000002169', '50000002167', '51600002167'),
('HR', 'Croacia', 'CROACIA', '447', '55000006032', '50000006030', '51600006030'),
('HT', 'Haití', 'HAITÍ', '215', '55000002150', '50000002159', '51600002159'),
('HU', 'Hungría', 'HUNGRÍA', '414', '55000004145', '50000004143', '51600004143'),
('ID', 'Indonesia', 'INDONESIA', '316', '55000003165', '50000003163', '51600003163'),
('IE', 'Irlanda', 'IRLANDA', '415', '55000004153', '50000004151', '51600004151'),
('IL', 'Israel', 'ISRAEL', '319', '55000002878', '50000002876', '51600002876'),
('IM', 'Isla de Man', 'ISLA DE MAN', '676', '55000006768', '50000006766', '51600006766'),
('IN', 'India', 'INDIA', '315', '55000003157', '50000003155', '51600003155'),
('IO', 'Territorio Británico del Océano Índico', 'TERRITORIO BRITÁNICO DEL OCÉANO ÍNDICO', NULL, NULL, NULL, NULL),
('IQ', 'Irak', 'IRAK', '317', '55000003173', '50000003171', '51600003171'),
('IR', 'Irán', 'IRÁN', '318', '55000002932', '50000002930', '51600002930'),
('IS', 'Islandia', 'ISLANDIA', '416', '55000003815', '50000003813', '51600003813'),
('IT', 'Italia', 'ITALIA', '417', '55000003548', '50000006642', '51600006642'),
('JE', 'Jersey', 'JERSEY', NULL, NULL, NULL, NULL),
('JM', 'Jamaica', 'JAMAICA', '217', '55000002177', '50000002175', '51600002175'),
('JO', 'Jordania', 'JORDANIA', '321', NULL, NULL, NULL),
('JP', 'Japón', 'JAPÓN', '320', '55000003203', '50000003201', '51600003201'),
('KE', 'Kenia', 'KENIA', '120', '55000001200', '50000001209', '51600001209'),
('KG', 'Kirguistán', 'KIRGUISTÁN', '353', '55000003939', '50000003937', '51600003937'),
('KH', 'Camboya', 'CAMBOYA', '306', '55000003068', '50000003066', '51600003066'),
('KI', 'Kiribati', 'KIRIBATI', NULL, '55000005168', '50000005166', '51600005166'),
('KM', 'Comoras', 'COMORAS', '155', '55000001898', '50000001896', '51600001896'),
('KN', 'San Cristóbal y Nieves', 'SAN CRISTÓBAL Y NIEVES', '238', NULL, NULL, NULL),
('KP', 'Corea del Norte', 'COREA DEL NORTE', '308', NULL, NULL, NULL),
('KR', 'Corea del Sur', 'COREA DEL SUR', '309', NULL, NULL, NULL),
('KW', 'Kuwait', 'KUWAIT', '323', NULL, NULL, NULL),
('KY', 'Islas Caimán', 'ISLAS CAIMÁN', '671', '55000006717', '50000006715', '51600006715'),
('KZ', 'Kazajistán', 'KAZAJISTÁN', '352', NULL, NULL, NULL),
('LA', 'Laos', 'LAOS', '324', '55000003246', '50000003244', '51600003244'),
('LB', 'Líbano', 'LÍBANO', '325', '55000003254', '50000003252', '51600003252'),
('LC', 'Santa Lucía', 'SANTA LUCÍA', '234', '55000002347', '50000002345', '51600002345'),
('LI', 'Liechtenstein', 'LIECHTENSTEIN', '418', NULL, NULL, NULL),
('LK', 'Sri Lanka', 'SRI LANKA', '307', NULL, NULL, NULL),
('LR', 'Liberia', 'LIBERIA', '122', NULL, NULL, NULL),
('LS', 'Lesoto', 'LESOTO', '121', NULL, NULL, NULL),
('LT', 'Lituania', 'LITUANIA', '442', '55000004420', '50000004429', '51600004429'),
('LU', 'Luxemburgo', 'LUXEMBURGO', '419', NULL, NULL, NULL),
('LV', 'Letonia', 'LETONIA', '441', '55000004412', '50000004410', '51600004410'),
('LY', 'Libia', 'LIBIA', '123', '55000001235', '50000001233', '51600001233'),
('MA', 'Marruecos', 'MARRUECOS', '127', '55000001278', '50000001276', '51600001276'),
('MC', 'Mónaco', 'MÓNACO', '421', NULL, NULL, NULL),
('MD', 'Moldavia', 'MOLDAVIA', '443', NULL, NULL, NULL),
('ME', 'Montenegro', 'MONTENEGRO', '453', '55000007314', '50000007312', '51600007312'),
('MF', 'San Martín (Francia)', 'SAN MARTÍN (FRANCIA)', NULL, NULL, NULL, NULL),
('MG', 'Madagascar', 'MADAGASCAR', '124', '55000001243', '50000001241', '51600001241'),
('MH', 'Islas Marshall', 'ISLAS MARSHALL', NULL, NULL, NULL, NULL),
('MK', 'Macedonia del Norte', 'MACEDONIA DEL NORTE', '450', NULL, NULL, NULL),
('ML', 'Malí', 'MALÍ', '126', '55000001634', '50000001632', '51600001632'),
('MM', 'Myanmar', 'MYANMAR', '304', '55000002843', '50000002841', '51600002841'),
('MN', 'Mongolia', 'MONGOLIA', '329', '55000003297', '50000003295', '51600003295'),
('MO', 'Macao', 'MACAO', '344', '55000003440', '50000003449', '51600003449'),
('MP', 'Islas Marianas del Norte', 'ISLAS MARIANAS DEL NORTE', NULL, NULL, NULL, NULL),
('MQ', 'Martinica', 'MARTINICA', NULL, '55000007292', '50000007290', '51600007290'),
('MR', 'Mauritania', 'MAURITANIA', '129', '55000001294', '50000001292', '51600001292'),
('MS', 'Montserrat', 'MONTSERRAT', NULL, '55000006865', '50000006863', '51600006863'),
('MT', 'Malta', 'MALTA', '420', NULL, NULL, NULL),
('MU', 'Mauricio', 'MAURICIO', '128', NULL, NULL, NULL),
('MV', 'Maldivas', 'MALDIVAS', '327', NULL, NULL, NULL),
('MW', 'Malaui', 'MALAUI', '125', NULL, NULL, NULL),
('MX', 'México', 'MÉXICO', '218', '55000002185', '50000002183', '51600002183'),
('MY', 'Malasia', 'MALASIA', '326', '55000003262', '50000003260', '51600003260'),
('MZ', 'Mozambique', 'MOZAMBIQUE', '151', '55000001510', '50000001519', '51600001519'),
('NA', 'Namibia', 'NAMIBIA', '158', '55000001839', '50000001837', '51600001837'),
('NC', 'Nueva Caledonia', 'NUEVA CALEDONIA', NULL, '55000007322', '50000007320', '51600007320'),
('NE', 'Níger', 'NÍGER', '130', '55000001308', '50000001306', '51600001306'),
('NF', 'Isla Norfolk', 'ISLA NORFOLK', NULL, NULL, NULL, NULL),
('NG', 'Nigeria', 'NIGERIA', '131', '55000001316', '50000001314', '51600001314'),
('NI', 'Nicaragua', 'NICARAGUA', '219', '55000002193', '50000002191', '51600002191'),
('NL', 'Países Bajos', 'PAÍSES BAJOS', '423', '55000004234', '50000004232', '51600004232'),
('NO', 'Noruega', 'NORUEGA', '422', '55000004226', '50000004224', '51600004224'),
('NP', 'Nepal', 'NEPAL', '330', '55000003300', '50000003309', '51600003309'),
('NR', 'Nauru', 'NAURU', '503', NULL, NULL, NULL),
('NU', 'Niue', 'NIUE', '687', '55000006873', '50000006871', '51600006871'),
('NZ', 'Nueva Zelanda', 'NUEVA ZELANDA', '504', '55000005044', '50000005042', '51600005042'),
('OM', 'Omán', 'OMÁN', '328', NULL, NULL, NULL),
('PA', 'Panamá', 'PANAMÁ', '220', NULL, NULL, NULL),
('PE', 'Perú', 'PERÚ', '222', '55000002223', '50000002221', '51600002221'),
('PF', 'Polinesia Francesa', 'POLINESIA FRANCESA', '656', '55000006563', '50000006561', '51600006561'),
('PG', 'Papúa Nueva Guinea', 'PAPÚA NUEVA GUINEA', NULL, NULL, NULL, NULL),
('PH', 'Filipinas', 'FILIPINAS', '312', '55000003122', '50000003120', '51600003120'),
('PK', 'Pakistán', 'PAKISTÁN', '332', '55000003327', '50000003325', '51600003325'),
('PL', 'Polonia', 'POLONIA', '424', '55000004242', '50000004240', '51600004240'),
('PM', 'San Pedro y Miquelón', 'SAN PEDRO Y MIQUELÓN', NULL, NULL, NULL, NULL),
('PN', 'Islas Pitcairn', 'ISLAS PITCAIRN', NULL, NULL, NULL, NULL),
('PR', 'Puerto Rico', 'PUERTO RICO', '223', NULL, NULL, NULL),
('PS', 'Palestina', 'PALESTINA', '357', NULL, NULL, NULL),
('PT', 'Portugal', 'PORTUGAL', '425', '55000004250', '50000004259', '51600004259'),
('PW', 'Palaos', 'PALAOS', NULL, NULL, NULL, NULL),
('PY', 'Paraguay', 'PARAGUAY', '221', '55000000026', '50000000024', '51600000024'),
('QA', 'Catar', 'CATAR', '322', NULL, NULL, NULL),
('RE', 'Reunión', 'REUNIÓN', NULL, '55000007349', '50000007347', '51600007347'),
('RO', 'Rumania', 'RUMANIA', '427', '55000004277', '50000004275', '51600004275'),
('RS', 'Serbia', 'SERBIA', '454', '55000004544', '50000004542', '51600004542'),
('RU', 'Rusia', 'RUSIA', '444', NULL, NULL, NULL),
('RW', 'Ruanda', 'RUANDA', '133', '55000001332', '50000001330', '51600001330'),
('SA', 'Arabia Saudita', 'ARABIA SAUDITA', '302', '55000003025', '50000003023', '51600003023'),
('SB', 'Islas Salomón', 'ISLAS SALOMÓN', NULL, '55000005184', '50000005182', '51600005182'),
('SC', 'Seychelles', 'SEYCHELLES', '152', NULL, NULL, NULL),
('SD', 'Sudán', 'SUDÁN', '162', '55000001383', '50000001381', '51600001381'),
('SE', 'Suecia', 'SUECIA', '429', '55000004293', '50000004291', '51600004291'),
('SG', 'Singapur', 'SINGAPUR', '333', '55000003335', '50000003333', '51600003333'),
('SH', 'Santa Elena, Ascensión y Tristán de Acuña', 'SANTA ELENA, ASCENSIÓN Y TRISTÁN DE ACUÑA', NULL, NULL, NULL, NULL),
('SI', 'Eslovenia', 'ESLOVENIA', '449', '55000004498', '50000004496', '51600004496'),
('SJ', 'Svalbard y Jan Mayen', 'SVALBARD Y JAN MAYEN', NULL, NULL, NULL, NULL),
('SK', 'Eslovaquia', 'ESLOVAQUIA', '448', NULL, NULL, NULL),
('SL', 'Sierra Leona', 'SIERRA LEONA', '135', '55000001359', '50000001357', '51600001357'),
('SM', 'San Marino', 'SAN MARINO', '428', NULL, NULL, NULL),
('SN', 'Senegal', 'SENEGAL', '134', '55000001340', '50000001349', '51600001349'),
('SO', 'Somalia', 'SOMALIA', '136', '55000001367', '50000001365', '51600001365'),
('SR', 'Surinam', 'SURINAM', '232', NULL, NULL, NULL),
('SS', 'Sudán del Sur', 'SUDÁN DEL SUR', '163', NULL, NULL, NULL),
('ST', 'Santo Tomé y Príncipe', 'SANTO TOMÉ Y PRÍNCIPE', '157', '55000001820', '50000001829', '51600001829'),
('SV', 'El Salvador', 'EL SALVADOR', '211', '55000002118', '50000002116', '51600002116'),
('SX', 'Sint Maarten (Países Bajos)', 'SINT MAARTEN (PAÍSES BAJOS)', '659', NULL, NULL, NULL),
('SY', 'Siria', 'SIRIA', '334', '55000003343', '50000003341', '51600003341'),
('SZ', 'Esuatini', 'ESUATINI', '137', NULL, NULL, NULL),
('TC', 'Islas Turcas y Caicos', 'ISLAS TURCAS Y CAICOS', '678', NULL, NULL, NULL),
('TD', 'Chad', 'CHAD', '111', '55000001537', '50000001535', '51600001535'),
('TF', 'Tierras Australes y Antárticas Francesas', 'TIERRAS AUSTRALES Y ANTÁRTICAS FRANCESAS', NULL, '55000007403', '50000007401', '51600007401'),
('TG', 'Togo', 'TOGO', '140', '55000001405', '50000001403', '51600001403'),
('TH', 'Tailandia', 'TAILANDIA', '335', '55000002916', '50000002914', '51600002914'),
('TJ', 'Tayikistán', 'TAYIKISTÁN', '354', '55000003890', '50000003899', '51600003899'),
('TK', 'Tokelau', 'TOKELAU', '699', '55000006997', '50000006995', '51600006995'),
('TL', 'Timor Oriental', 'TIMOR ORIENTAL', '358', '55000007411', '51000007416', '51600007416'),
('TM', 'Turkmenistán', 'TURKMENISTÁN', '355', '55000003556', '50000003554', '51600003554'),
('TN', 'Túnez', 'TÚNEZ', '141', NULL, NULL, NULL),
('TO', 'Tonga', 'TONGA', '519', NULL, NULL, NULL),
('TR', 'Turquía', 'TURQUÍA', '436', '55000003505', '50000003503', '51600003503'),
('TT', 'Trinidad y Tobago', 'TRINIDAD Y TOBAGO', '224', NULL, NULL, NULL),
('TV', 'Tuvalu', 'TUVALU', '517', '55000005176', '50000005174', '51600005174'),
('TW', 'Taiwán', 'TAIWÁN', '313', '55000003130', '50000003139', '51600003139'),
('TZ', 'Tanzania', 'TANZANIA', '139', '55000001553', '50000001551', '51600001551'),
('UA', 'Ucrania', 'UCRANIA', '445', '55000006040', '50000006049', '51600006049'),
('UG', 'Uganda', 'UGANDA', '142', '55000001707', '50000001705', '51600001705'),
('UM', 'Islas Menores Alejadas de los Estados Unidos', 'ISLAS MENORES ALEJADAS DE LOS ESTADOS UNIDOS', NULL, NULL, NULL, NULL),
('US', 'Estados Unidos', 'ESTADOS UNIDOS', '212', '55000002126', '50000002124', '51600002124'),
('UY', 'Uruguay', 'URUGUAY', '288', '55000000018', '50000000016', '51600000016'),
('UZ', 'Uzbekistán', 'UZBEKISTÁN', '356', '55000003564', '50000003562', '51600003562'),
('VA', 'Ciudad del Vaticano', 'CIUDAD DEL VATICANO', '431', NULL, NULL, NULL),
('VC', 'San Vicente y las Granadinas', 'SAN VICENTE Y LAS GRANADINAS', '235', '55000002355', '50000002353', '51600002353'),
('VE', 'Venezuela', 'VENEZUELA', '226', '55000002266', '50000002264', '51600002264'),
('VG', 'Islas Vírgenes Británicas', 'ISLAS VÍRGENES BRITÁNICAS', '682', '55000006822', '50000006820', '51600006820'),
('VI', 'Islas Vírgenes de los Estados Unidos', 'ISLAS VÍRGENES DE LOS ESTADOS UNIDOS', '683', NULL, NULL, NULL),
('VN', 'Vietnam', 'VIETNAM', '337', '55000003378', '50000003376', '51600003376'),
('VU', 'Vanuatu', 'VANUATU', NULL, NULL, NULL, NULL),
('WF', 'Wallis y Futuna', 'WALLIS Y FUTUNA', NULL, NULL, NULL, NULL),
('WS', 'Samoa', 'SAMOA', '506', NULL, NULL, NULL),
('YE', 'Yemen', 'YEMEN', '348', NULL, NULL, NULL),
('YT', 'Mayotte', 'MAYOTTE', NULL, NULL, NULL, NULL),
('ZA', 'Sudáfrica', 'SUDÁFRICA', '159', NULL, NULL, NULL),
('ZM', 'Zambia', 'ZAMBIA', '144', '55000001448', '50000001446', '51600001446'),
('ZW', 'Zimbabue', 'ZIMBABUE', '132', NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_AR_PROVINCES`
--

CREATE TABLE `GLO_AR_PROVINCES` (
  `AR_PROV_SHORT` char(1) NOT NULL,
  `AR_PROV_DESC` varchar(35) NOT NULL,
  `AR_PROV_TAX_AUTHORITY_CODE` char(6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='LISTADO DE PROVINCIAS PARA LOS LIBROS';

--
-- Volcado de datos para la tabla `GLO_AR_PROVINCES`
--

INSERT INTO `GLO_AR_PROVINCES` (`AR_PROV_SHORT`, `AR_PROV_DESC`, `AR_PROV_TAX_AUTHORITY_CODE`) VALUES
('A', 'Salta', '9'),
('B', 'Buenos Aires', '1'),
('C', 'Ciudad Autónoma de Buenos Aires', '0'),
('D', 'San Luis', '11'),
('E', 'Entre Ríos', '5'),
('F', 'La Rioja', '8'),
('G', 'Santiago del Estero', '13'),
('H', 'Chaco', '16'),
('J', 'San Juan', '10'),
('K', 'Catamarca', '2'),
('L', 'La Pampa', '21'),
('M', 'Mendoza', '7'),
('N', 'Misiones', '19'),
('P', 'Formosa', '18'),
('Q', 'Neuquén', '20'),
('R', 'Río Negro', '22'),
('S', 'Santa Fe', '12'),
('T', 'Tucumán', '14'),
('U', 'Chubut', '17'),
('V', 'Tierra del Fuego, Antártida e Islas', '24'),
('W', 'Corrientes', '4'),
('X', 'Córdoba', '3'),
('Y', 'Jujuy', '6'),
('Z', 'Santa Cruz', '23');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_AR_RECEIPTS_CODES`
--

CREATE TABLE `GLO_AR_RECEIPTS_CODES` (
  `RCPTS_CODE` char(3) NOT NULL,
  `RCPTS_LETTER` char(1) NOT NULL,
  `RCPTS_DESC` varchar(100) NOT NULL,
  `RCPTS_NOTES` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='CODIGOS DE FACTURAS, ETC PARA FACTURA ELECTRONICA';

--
-- Volcado de datos para la tabla `GLO_AR_RECEIPTS_CODES`
--

INSERT INTO `GLO_AR_RECEIPTS_CODES` (`RCPTS_CODE`, `RCPTS_LETTER`, `RCPTS_DESC`, `RCPTS_NOTES`) VALUES
('001', 'A', 'FACTURA A', NULL),
('002', 'A', 'NOTA DE DEBITO A', NULL),
('003', 'A', 'NOTA DE CREDITO A', NULL),
('004', 'A', 'RECIBO A', NULL),
('005', 'A', 'NOTAS DE VENTA AL CONTADO A', NULL),
('006', 'B', 'FACTURA B', NULL),
('007', 'B', 'NOTA DE DEBITO B', NULL),
('008', 'B', 'NOTA DE CREDITO B', NULL),
('009', 'B', 'RECIBO B', NULL),
('010', 'B', 'NOTAS DE VENTA AL CONTADO B', NULL),
('011', 'C', 'FACTURA C', NULL),
('012', 'C', 'NOTA DE DEBITO C', NULL),
('013', 'C', 'NOTA DE CREDITO C', NULL),
('015', 'C', 'RECIBO C', NULL),
('016', 'C', 'NOTAS DE VENTA AL CONTADO C', NULL),
('017', 'A', 'LIQUIDACION DE SERVICIOS PUBLICOS CLASE A', NULL),
('018', 'B', 'LIQUIDACION DE SERVICIOS PUBLICOS CLASE B', NULL),
('019', '', 'FACTURA POR OPERACIONES CON EL EXTERIOR', NULL),
('020', '', 'NOTA DE DEBITO POR OPERACIONES CON EL EXTERIOR', NULL),
('021', '', 'NOTA DE CREDITO POR OPERACIONES CON EL EXTERIOR', NULL),
('022', '', 'FACTURA PERMISO EXPORTACION SIMPLIFICADO - DTO. 855/97', NULL),
('023', 'A', 'COMPROBANTES CLASE “A” DE COMPRA PRIMARIA PARA EL SECTOR PESQUERO MARITIMO', NULL),
('024', 'A', 'COMPROBANTES CLASE “A” DE CONSIGNACION PRIMARIA PARA EL SECTOR PESQUERO MARITIMO', NULL),
('025', 'B', 'COMPROBANTES CLASE “B” DE COMPRA PRIMARIA PARA EL SECTOR PESQUERO MARITIMO', NULL),
('026', 'B', 'COMPROBANTES CLASE “B” DE CONSIGNACION PRIMARIA PARA EL SECTOR PESQUERO MARITIMO', NULL),
('027', 'A', 'LIQUIDACION UNICA COMERCIAL IMPOSITIVA CLASE A', NULL),
('028', 'B', 'LIQUIDACION UNICA COMERCIAL IMPOSITIVA CLASE B', NULL),
('029', 'C', 'LIQUIDACION UNICA COMERCIAL IMPOSITIVA CLASE C', NULL),
('030', '', 'COMPROBANTE DE COMPRA DE BIENES USADOS', NULL),
('031', '', 'MANDATO - CONSIGNACION', NULL),
('032', '', 'COMPROBANTE DE COMPRA DE MATERIALES A RECICLAR PROVENIENTE DE RESIDUOS', NULL),
('033', '', 'LIQUIDACION PRIMARIA DE GRANOS', NULL),
('034', '', 'COMPROBANTES A DEL ANEXO I, APARTADO A,  INCISO F)  R.G. N°  1415', NULL),
('035', '', 'COMPROBANTES B  DEL ANEXO I, APARTADO A, INC. F), R.G. N° 1415', NULL),
('036', '', 'COMPROBANTES C DEL ANEXO I, APARTADO A, INC.F), R.G. N° 1415', NULL),
('037', '', 'NOTAS DE DEBITO O DOCUMENTOS EQUIVALENTES QUE CUMPLAN CON LA R.G. N° 1415', NULL),
('038', '', 'NOTAS DE CREDITO O DOCUMENTOS EQUIVALENTES QUE CUMPLAN CON LA R.G. N° 1415', NULL),
('039', '', 'OTROS COMPROBANTES A QUE CUMPLEN CON LA R G  N° 1415', NULL),
('040', '', 'OTROS COMPROBANTES B QUE CUMPLAN CON LA R.G. N° 1415', NULL),
('041', '', 'OTROS COMPROBANTES C QUE CUMPLAN CON LA R.G. N° 1415', NULL),
('043', 'B', 'NOTA DE CREDITO LIQUIDACION UNICA COMERCIAL IMPOSITIVA CLASE B', NULL),
('044', 'C', 'NOTA DE CREDITO LIQUIDACION UNICA COMERCIAL IMPOSITIVA CLASE C', NULL),
('045', 'A', 'NOTA DE DEBITO LIQUIDACION UNICA COMERCIAL IMPOSITIVA CLASE A', NULL),
('046', 'B', 'NOTA DE DEBITO LIQUIDACION UNICA COMERCIAL IMPOSITIVA CLASE B', NULL),
('047', 'C', 'NOTA DE DEBITO LIQUIDACION UNICA COMERCIAL IMPOSITIVA CLASE C', NULL),
('048', 'A', 'NOTA DE CREDITO LIQUIDACION UNICA COMERCIAL IMPOSITIVA CLASE A', NULL),
('049', '', 'COMPROBANTES DE COMPRA DE BIENES USADOS NO REGISTRABLES A CONSUMIDORES FINALES', NULL),
('051', '', 'FACTURA A CON LEYENDA “OPERACIÓN SUJETA A RETENCIÓN”', NULL),
('052', '', 'NOTA DE DEBITO A CON LEYENDA “OPERACIÓN SUJETA A RETENCIÓN”', NULL),
('053', '', 'NOTA DE CREDITO A CON LEYENDA “OPERACIÓN SUJETA A RETENCIÓN”', NULL),
('054', '', 'RECIBO A CON LEYENDA “OPERACIÓN SUJETA A RETENCIÓN”', NULL),
('055', '', 'NOTAS DE VENTA AL CONTADO A CON LEYENDA “OPERACIÓN SUJETA A RETENCIÓN”', NULL),
('056', '', 'COMPROBANTES A CON LEYENDA “OPERACIÓN SUJETA A RETENCIÓN” DEL ANEXO I, APARTADO A, INC. F), R.G. N° ', NULL),
('057', '', 'OTROS COMPROBANTES A CON LEYENDA “OPERACIÓN SUJETA A RETENCIÓN”QUE CUMPLAN CON LA R.G. N° 1.415', NULL),
('058', '', 'CUENTA DE VENTA Y LIQUIDO PRODUCTO A CON LEYENDA “OPERACIÓN SUJETA A RETENCIÓN”', NULL),
('059', '', 'LIQUIDACION A CON LEYENDA “OPERACIÓN SUJETA A RETENCIÓN”', NULL),
('060', 'A', 'CUENTAS DE VENTA Y LIQUIDO PRODUCTO A', NULL),
('061', 'B', 'CUENTAS DE VENTA Y LIQUIDO PRODUCTO B', NULL),
('063', 'A', 'LIQUIDACIONES A', NULL),
('064', 'B', 'LIQUIDACIONES B', NULL),
('066', '', 'DESPACHO DE IMPORTACION', NULL),
('080', '', 'INFORME DIARIO DE CIERRE (ZETA) - CONTROLADORES FISCALES', 'Solo emitidos con Controladores Fiscales.'),
('081', 'A', 'TIQUE FACTURA A', 'Solo emitidos con Controladores Fiscales.'),
('082', 'B', 'TIQUE FACTURA B', 'Solo emitidos con Controladores Fiscales.'),
('083', '', 'TIQUE', 'Solo emitidos con Controladores Fiscales.'),
('088', '', 'REMITO ELECTRONICO', NULL),
('089', '', 'RESUMEN DE DATOS', NULL),
('090', '', 'OTROS COMPROBANTES - DOCUMENTOS EXCEPTUADOS - NOTAS DE CREDITO', NULL),
('091', 'R', 'REMITOS R', NULL),
('099', '', 'OTROS COMPROBANTES QUE NO CUMPLEN O ESTÁN EXCEPTUADOS DE LA R.G. 1415 Y SUS MODIF', NULL),
('109', 'C', 'TIQUE C', NULL),
('110', '', 'TIQUE NOTA DE CREDITO', 'Solo emitidos con Controladores Fiscales.'),
('111', 'C', 'TIQUE FACTURA C', 'Solo emitidos con Controladores Fiscales.'),
('112', 'A', 'TIQUE NOTA DE CREDITO A', 'Solo emitidos con Controladores Fiscales.'),
('113', 'B', 'TIQUE NOTA DE CREDITO B', 'Solo emitidos con Controladores Fiscales.'),
('114', 'C', 'TIQUE NOTA DE CREDITO C', 'Solo emitidos con Controladores Fiscales.'),
('115', 'A', 'TIQUE NOTA DE DEBITO A', 'Solo emitidos con Controladores Fiscales.'),
('116', 'B', 'TIQUE NOTA DE DEBITO B', 'Solo emitidos con Controladores Fiscales.'),
('117', 'C', 'TIQUE NOTA DE DEBITO C', 'Solo emitidos con Controladores Fiscales.'),
('201', 'A', 'FACTURA DE CRÉDITO ELECTRÓNICA MiPyMEs (FCE) A', NULL),
('202', 'A', 'NOTA DE DEBITO ELECTRÓNICA MiPyMEs (FCE) A', NULL),
('203', 'A', 'NOTA DE CREDITO ELECTRÓNICA MiPyMEs (FCE) A', NULL),
('206', 'B', 'FACTURA DE CRÉDITO ELECTRÓNICA MiPyMEs (FCE) B', NULL),
('207', 'B', 'NOTA DE DEBITO ELECTRÓNICA MiPyMEs (FCE) B', NULL),
('208', 'B', 'NOTA DE CREDITO ELECTRÓNICA MiPyMEs (FCE) B', NULL),
('211', 'C', 'FACTURA DE CRÉDITO ELECTRÓNICA MiPyMEs (FCE) C', NULL),
('212', 'C', 'NOTA DE DEBITO ELECTRÓNICA MiPyMEs (FCE) C', NULL),
('213', 'C', 'NOTA DE CREDITO ELECTRÓNICA MiPyMEs (FCE) C', NULL),
('331', '', 'LIQUIDACION SECUNDARIA DE GRANOS', NULL),
('332', '', 'CERTIFICACION ELECTRONICA (GRANOS)', NULL),
('991', '', 'REMITO ELECTRÓNICO DE TABACO EN HEBRA', NULL),
('992', '', 'RESUMEN DE DATOS DE TABACO EN HEBRA', NULL),
('993', '', 'REMITO ELECTRÓNICO HARINERO - AUTOMOTOR', NULL),
('994', '', 'REMITO ELECTRÓNICO HARINERO - FERROVIARIO', NULL),
('995', '', 'REMITO ELECTRÓNICO CÁRNICO', NULL),
('997', '', 'Remito Electrónico para Azúcar, Alcohol y Subproductos -Mercado Interno-', NULL),
('998', '', 'Remito Electrónico para Azúcar, Alcohol y Subproductos -Exportación-', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_AR_TAX_AUTHORITY_OTHER_CODE`
--

CREATE TABLE `GLO_AR_TAX_AUTHORITY_OTHER_CODE` (
  `AR_CODE` char(2) NOT NULL,
  `AR_DESC` varchar(60) NOT NULL,
  `AR_NOTES` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='TABLA DE OTROS TRIBUTOS DE FACTURA ELECTRONICA otros_Tributo';

--
-- Volcado de datos para la tabla `GLO_AR_TAX_AUTHORITY_OTHER_CODE`
--

INSERT INTO `GLO_AR_TAX_AUTHORITY_OTHER_CODE` (`AR_CODE`, `AR_DESC`, `AR_NOTES`) VALUES
('01', 'Impuestos nacionales', NULL),
('02', 'Impuestos provinciales', NULL),
('03', 'Tributos municipales', NULL),
('04', 'Impuestos internos', NULL),
('05', 'IIBB', NULL),
('09', 'Otras Percepciones', NULL),
('10', 'Impuesto interno a nivel item', 'Sólo Controladores Fiscales'),
('13', 'Percepción de IVA a no Categorizado', 'Solo FE'),
('14', 'Retención IIGG - RG 830', 'Liquidaciones Pecuarias'),
('15', 'Retención IVA - RG 3873', 'Liquidaciones Pecuarias'),
('16', 'Pago a cuenta IVA - RG 3873', 'Liquidaciones Pecuarias'),
('17', 'Percepción IVA  RG 3873', 'Liquidaciones Pecuarias'),
('18', 'Retención IVA – RG 2616/2009', 'Liquidaciones Pecuarias'),
('19', 'Retención Ganancias – RG 2616/2009', 'Liquidaciones Pecuarias'),
('6', 'Percepción de IVA', NULL),
('7', 'Percepción de IIBB', NULL),
('8', 'Percepciones por Tributos Municipales', NULL),
('99', 'Otros', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_AR_TAX_DEF`
--

CREATE TABLE `GLO_AR_TAX_DEF` (
  `TAX_ID` bigint(20) UNSIGNED NOT NULL,
  `TAX_DESCRIPTION` varchar(60) NOT NULL,
  `TAX_SHORT` varchar(10) NOT NULL,
  `TAX_AUTHORITY_CODE` varchar(20) DEFAULT NULL COMMENT 'OperacionCondicionIV - AFIP/ARCA',
  `TAX_AUTHORITY_OTHER_CODE` char(2) NOT NULL COMMENT 'Tabla otros_Tributos- Afip - Arca',
  `TAX_KIND` char(2) NOT NULL COMMENT '0=IVA, 1=II, 2=IB, ETC',
  `TAX_BY_SALES_ITEM` char(1) NOT NULL DEFAULT '1' COMMENT '1= BY ITEM, 0=BY TOTAL INVOICE',
  `TAX_PERCENTAGE` decimal(8,4) NOT NULL DEFAULT 0.0000,
  `TAX_AR_PAYER_TYPE` char(1) NOT NULL DEFAULT '0' COMMENT '0 DISABLED. 1 CHECK AR PAYER TYPE',
  `TAX_CALC_MODE` char(1) NOT NULL DEFAULT '0' COMMENT 'Calcular impuesto sobre: neto -> 0, total -> 1',
  `TAX_MODE` char(1) NOT NULL DEFAULT '2' COMMENT '0: para todos Pos Impos, 1: Si stock es >0 pos impos, 2: Def Stock, 3: Mayor ambos, 4: Menor Ambos',
  `FREE_TAX_ZONE` char(1) NOT NULL DEFAULT '0' COMMENT '0 DIABLED, 1->TAX=0',
  `TAX_PAPER` varchar(10) DEFAULT NULL,
  `TAX_INFO` tinytext DEFAULT NULL,
  `TAX_DIS_DATE` date DEFAULT NULL,
  `TAX_DISABLED` char(1) NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='DEFINICION DE IMPUESTOS';

--
-- Volcado de datos para la tabla `GLO_AR_TAX_DEF`
--

INSERT INTO `GLO_AR_TAX_DEF` (`TAX_ID`, `TAX_DESCRIPTION`, `TAX_SHORT`, `TAX_AUTHORITY_CODE`, `TAX_AUTHORITY_OTHER_CODE`, `TAX_KIND`, `TAX_BY_SALES_ITEM`, `TAX_PERCENTAGE`, `TAX_AR_PAYER_TYPE`, `TAX_CALC_MODE`, `TAX_MODE`, `FREE_TAX_ZONE`, `TAX_PAPER`, `TAX_INFO`, `TAX_DIS_DATE`, `TAX_DISABLED`) VALUES
(1, 'IMPUESTO AL VALOR AGREGADO', 'IVA21', '5', '01', '0', '1', 21.0000, '1', '0', '2', '1', '3419/91', 'Resolución Afip-Arca 3419/91', NULL, '0'),
(2, 'INGRESOS BRUTOS', 'IB', '', '05', '2', '0', 3.5000, '0', '1', '0', '0', '', '', NULL, '0'),
(3, 'IMPUESTOS INTERNOS', 'II', '', '04', '1', '1', 0.0000, '0', '0', '2', '0', NULL, NULL, NULL, '0'),
(4, 'IMPUESTO AL VALOR AGREGADO', 'IVA5', '8', '01', '0', '1', 5.0000, '1', '0', '2', '1', '3419/91', 'Resolución Afip-Arca 3419/91', NULL, '0'),
(5, 'IMPUESTO AL VALOR AGREGADO', 'IVA0', '3', '01', '0', '1', 0.0000, '1', '0', '2', '1', '3419/91', 'Resolución Afip-Arca 3419/91', NULL, '0'),
(6, 'IMPUESTO AL VALOR AGREGADO', 'IVA10.5', '4', '01', '0', '1', 10.5000, '1', '0', '2', '1', '3419/91', 'Resolución Afip-Arca 3419/91', NULL, '0'),
(7, 'IMPUESTO AL VALOR AGREGADO', ' IVA27', '6', '01', '0', '1', 27.0000, '1', '0', '2', '1', ' IVA27 IVA', 'Resolución Afip-Arca 3419/91\r\n', NULL, '0'),
(8, 'IMPUESTO AL VALOR AGREGADO', 'IVA2.5', '9', '01', '0', '1', 2.5000, '1', '0', '2', '1', '3419/91', 'Resolución Afip-Arca 3419/91', NULL, '0');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_AR_TAX_PAYER_TYPE`
--

CREATE TABLE `GLO_AR_TAX_PAYER_TYPE` (
  `PAYER_TYPE_ID` bigint(20) UNSIGNED NOT NULL,
  `PT_TAX_AUTHORITY_CODE` varchar(20) NOT NULL,
  `PT_DESC` varchar(60) NOT NULL,
  `PT_SHORT` varchar(20) NOT NULL,
  `PT_TAX_PERCENTAGE` decimal(8,0) UNSIGNED NOT NULL DEFAULT 1 COMMENT '<1 decrementa IVA, 0 ANULA, >1 INCREMENTA IVA',
  `PT_ITEMIZED_TAX` char(1) NOT NULL DEFAULT '0' COMMENT '0 DISABLED, 1 ENABLED',
  `PT_INFO` text NOT NULL,
  `PT_DISABLED` char(1) NOT NULL,
  `PT_DIS_DATE` date NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='POSICION IMPOSITIVA';

--
-- Volcado de datos para la tabla `GLO_AR_TAX_PAYER_TYPE`
--

INSERT INTO `GLO_AR_TAX_PAYER_TYPE` (`PAYER_TYPE_ID`, `PT_TAX_AUTHORITY_CODE`, `PT_DESC`, `PT_SHORT`, `PT_TAX_PERCENTAGE`, `PT_ITEMIZED_TAX`, `PT_INFO`, `PT_DISABLED`, `PT_DIS_DATE`) VALUES
(1, '1', 'IVA RESPONSABLE INSCRIPTO', 'RESPONSABLE INSCRIPT', 1, '1', '', '', '2026-11-05'),
(2, '4', 'IVA SUJETO EXENTO', 'IVA SUJETO EXENTO', 1, '0', '', '', '2026-11-05'),
(3, '5', 'CONSUMIDOR FINAL', 'CONSUMIDOR FINAL', 1, '0', '', '', '2026-11-05'),
(4, '6', 'RESPONSABLE MONOTRIBUTO', 'RESPONSABLE MONOTRIB', 1, '0', '', '', '2026-11-05'),
(5, '7', 'SUJETO NO CATEGORIZADO', 'SUJETO NO CATEGORIZA', 1, '0', '', '', '2026-11-05'),
(6, '8', 'PROVEEDOR DEL EXTERIOR', 'PROVEEDOR DEL EXTERI', 1, '0', '', '', '2026-11-05'),
(7, '9', 'CLIENTE DEL EXTERIOR', 'CLIENTE DEL EXTERIOR', 1, '0', '', '', '2026-11-05'),
(8, '10', 'IVA LIBERADO – LEY Nº 19.640', 'IVA LIBERADO', 1, '0', '', '', '2026-11-05'),
(9, '13', 'MONOTRIBUTISTA SOCIAL', 'MONOTRIBUTISTA SOCIA', 1, '0', '', '', '2026-11-05'),
(10, '15', 'IVA NO ALCANZADO', 'IVA NO ALCANZADO', 1, '0', '', '', '2026-11-05'),
(11, '16', 'MONOTRIBUTO TRABAJADOR INDEPENDIENTE PROMOVIDO', 'MONOTRIBUTO TRABAJAD', 1, '0', '', '', '2026-11-05');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_AR_TIN`
--

CREATE TABLE `GLO_AR_TIN` (
  `TIN_CODE_ID` bigint(20) UNSIGNED NOT NULL,
  `TIN_CODE` varchar(10) NOT NULL COMMENT 'CODIGO',
  `TIN_DESC` varchar(60) NOT NULL COMMENT 'DESCRIPCION',
  `TIN_AUTHORITY_CODE` varchar(60) NOT NULL COMMENT 'CODIGO AFIP',
  `TIN_DISABLED` char(1) NOT NULL DEFAULT '0',
  `TIN_DIS_DATE` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='NRO DE CUIT/DOCUMENTO';

--
-- Volcado de datos para la tabla `GLO_AR_TIN`
--

INSERT INTO `GLO_AR_TIN` (`TIN_CODE_ID`, `TIN_CODE`, `TIN_DESC`, `TIN_AUTHORITY_CODE`, `TIN_DISABLED`, `TIN_DIS_DATE`) VALUES
(1, '00', 'C I CAPITAL FEDERAL', '00', '0', NULL),
(2, '01', 'C I BUENOS AIRES', '01', '0', NULL),
(3, '02', 'C I CATAMARCA', '02', '0', NULL),
(4, '03', 'C I CORDOBA', '03', '0', NULL),
(5, '04', 'C I CORRIENTES', '04', '0', NULL),
(6, '05', 'C I ENTRE RIOS', '05', '0', NULL),
(7, '06', 'C I JUJUY', '06', '0', NULL),
(8, '07', 'C I MENDOZA', '07', '0', NULL),
(9, '08', 'C I LA RIOJA', '08', '0', NULL),
(10, '09', 'C I SALTA', '09', '0', NULL),
(11, '10', 'C I SAN JUAN', '10', '0', NULL),
(12, '11', 'C I SAN LUIS', '11', '0', NULL),
(13, '12', 'C I SANTA FE', '12', '0', NULL),
(14, '13', 'C I SGO DEL ESTERO', '13', '0', NULL),
(15, '14', 'C I TUCUMAN', '14', '0', NULL),
(16, '16', 'C I CHACO', '16', '0', NULL),
(17, '17', 'C I CHUBUT', '17', '0', NULL),
(18, '18', 'C I FORMOSA', '18', '0', NULL),
(19, '19', 'C I MISIONES', '19', '0', NULL),
(20, '20', 'C I NEUQUEN', '20', '0', NULL),
(21, '21', 'C I LA PAMPA', '21', '0', NULL),
(22, '22', 'C I RIO NEGRO', '22', '0', NULL),
(23, '23', 'C I SANTA CRUZ', '23', '0', NULL),
(24, '24', 'C I TIERRA DEL FUEGO', '24', '0', NULL),
(25, '80', 'C U I T', '80', '0', NULL),
(26, '86', 'C U I L', '86', '0', NULL),
(27, '87', 'C D I', '87', '0', NULL),
(28, '89', 'LIBRETA DE ENROLAMIENTO', '89', '0', NULL),
(29, '90', 'LIBRETA CIVICA', '90', '0', NULL),
(30, '91', 'C I EXTRANJERA O Pasaporte', '91', '0', NULL),
(31, '92', 'EN TRAMITE', '92', '0', NULL),
(32, '93', 'ACTA DE NACIMIENTO', '93', '0', NULL),
(33, '94', 'PASAPORTE', '94', '0', NULL),
(34, '95', 'C | BS AS R N P', '95', '0', NULL),
(35, '96', 'DOC NACIONAL DE IDENTIDAD', '96', '0', NULL),
(36, '99', 'SIN IDENTIFICAR / VENTA GLOBAL DIARIA', '99', '0', NULL),
(37, 'AFIP_LIVA_', '[\r\n  { \"codigo\": \"001\", \"denominacion\": \"FACTURAS A\" },\r\n  {', 'AFIP_LIVA_COD_COM', '0', NULL),
(38, 'AFIP_LIVA_', '[\r\n  {\r\n    \"codigo\": \"A\",\r\n    \"descripcion_compras\": \"No A', 'AFIP_LIVA_COD_OPER', '0', NULL),
(39, 'AFIP_LIVA_', '{\r\n  \"0003\": 0.00,\r\n  \"0004\": 10.50,\r\n  \"0005\": 21.00,\r\n  \"0', 'AFIP_LIVA_COD_PIVA', '0', NULL),
(40, 'CODIGOS_IV', '[\r\n    {\r\n        \"codigo\": 1,\r\n        \"descripcion\": \"IVA ', 'CODIGOS_IVA', '0', NULL),
(41, 'MONOTRIBUT', '{\r\n  \"CODES\": {\r\n    \"ALCANCE\": \"Información para Monotribut', 'MONOTRIBUTO', '0', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_BRANCHS`
--

CREATE TABLE `GLO_BRANCHS` (
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID INTERNA SUCURSAL',
  `BCH_ID` char(4) NOT NULL COMMENT 'ID SUCURSAL',
  `BCH_CRM` char(1) NOT NULL COMMENT 'CRM DE TRABAJO',
  `BCH_HQ` char(1) NOT NULL DEFAULT '0' COMMENT 'SUCURSAL PRINCIPAL',
  `BCH_COUNTRY` char(2) NOT NULL DEFAULT 'AR' COMMENT 'PAÍS',
  `BCH_LANGUAGE` char(2) NOT NULL DEFAULT 'ES',
  `BCH_NAME` varchar(50) NOT NULL COMMENT 'NOMBRE',
  `BCH_ADRESS` text NOT NULL COMMENT 'DIRECCIÓN',
  `BCH_CONTACT` text NOT NULL COMMENT 'CONTACTO',
  `BCH_TAX_INFO` text NOT NULL COMMENT 'INFO IMPUESTOS',
  `BCH_CREATION_DT` timestamp NULL DEFAULT current_timestamp() COMMENT 'FECHA CREACION',
  `BCH_DISABLED` char(1) NOT NULL DEFAULT '0' COMMENT 'DESABILITADA',
  `BCH_DIS_DT` timestamp NULL DEFAULT NULL COMMENT 'DESAB FECHA',
  `BCH_TIMEZONE` varchar(64) NOT NULL DEFAULT 'America/Argentina/Buenos_Aires' COMMENT 'Zona horaria IANA de la sucursal',
  `BCH_DEF_STK_ITEMS` bigint(20) UNSIGNED DEFAULT NULL,
  `BCH_DEF_STK_IT_MODE` char(1) DEFAULT '0' COMMENT '0 USE CURRENT BCH, 1 USE PREVIUS BRANCH',
  `BCH_DEF_STK_PRICES` bigint(20) UNSIGNED DEFAULT NULL,
  `BCH_DEF_STK_PR_MODE` char(1) NOT NULL DEFAULT '0' COMMENT '0 USE CURRENT BCH, 1 USE PREVIUS BRANCH',
  `BCH_DEF_CST_MAIN` bigint(20) UNSIGNED NOT NULL,
  `BCH_DEF_CST_MODE` char(1) NOT NULL DEFAULT '0' COMMENT '0 USE CURRENT BCH, 1 USE PREVIUS BRANCH',
  `BCH_DEF_CST_BAL` bigint(20) UNSIGNED NOT NULL,
  `BCH_DEF_CST_BAL_MODE` char(1) NOT NULL COMMENT '0 USE CURRENT BCH, 1 USE PREVIUS BRANCH',
  `BCH_DEF_CURRENCY` bigint(20) UNSIGNED NOT NULL,
  `BCH_DEF_CURRENCY_MODE` char(1) NOT NULL COMMENT '0 USE CURRENT BCH, 1 USE PREVIUS BRANCH',
  `BCH_NOTES` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='SUCURSALES';

--
-- Volcado de datos para la tabla `GLO_BRANCHS`
--

INSERT INTO `GLO_BRANCHS` (`BRANCH_ID`, `BCH_ID`, `BCH_CRM`, `BCH_HQ`, `BCH_COUNTRY`, `BCH_LANGUAGE`, `BCH_NAME`, `BCH_ADRESS`, `BCH_CONTACT`, `BCH_TAX_INFO`, `BCH_CREATION_DT`, `BCH_DISABLED`, `BCH_DIS_DT`, `BCH_TIMEZONE`, `BCH_DEF_STK_ITEMS`, `BCH_DEF_STK_IT_MODE`, `BCH_DEF_STK_PRICES`, `BCH_DEF_STK_PR_MODE`, `BCH_DEF_CST_MAIN`, `BCH_DEF_CST_MODE`, `BCH_DEF_CST_BAL`, `BCH_DEF_CST_BAL_MODE`, `BCH_DEF_CURRENCY`, `BCH_DEF_CURRENCY_MODE`, `BCH_NOTES`) VALUES
(1, '0007', '1', '1', 'AR', 'ES', 'VENTAS PRINCIPAL', '{\r\n  \"calle\": \"Av. Corrientes\",\r\n  \"numero\": \"1500\",\r\n  \"piso\": \"4\",\r\n  \"departamento\": \"B\",\r\n  \"codigo_postal\": \"C1043AAN\",\r\n  \"barrio\": \"San Nicolás\",\r\n  \"localidad\": \"Ciudad Autónoma de Buenos Aires\",\r\n  \"partido_o_departamento\": \"Comuna 1\",\r\n  \"provincia\": \"Ciudad Autónoma de Buenos Aires\",\r\n  \"pais\": \"Argentina\",\r\n  \"coordenadas\": {\r\n    \"latitud\": -34.603722,\r\n    \"longitud\": -58.381592\r\n  }\r\n}\r\n', '{\r\n  \"nombre\": \"Ejemplo Negocio\",\r\n  \"tel\": \"+54 11 1234-5678\",\r\n  \"horario\": \"Lunes a viernes de 09:00 a 18:00\"\r\n}\r\n\r\n', '{\r\n  \"CONTACTO1\": {\r\n    \"nombre\": \"Ejemplo Negocio\",\r\n    \"tel\": \"+54 11 1234-5678\",\r\n    \"horario\": \"Lunes a viernes de 09:00 a 18:00\"\r\n  },\r\n  \"CONTACTO2\": {\r\n    \"nombre\": \"Ejemplo Negocio\",\r\n    \"tel\": \"+54 11 1234-5678\",\r\n    \"horario\": \"Lunes a viernes de 09:00 a 18:00\"\r\n  }\r\n}', '2026-10-20 20:43:03', '0', NULL, 'America/Argentina/Buenos_Aires', NULL, '0', NULL, '0', 0, '0', 0, '', 0, '', ''),
(2, '0008', '2', '1', 'AR', 'ES', 'SERVICE PRINCIPAL ', '', '', '', NULL, '0', NULL, 'America/Argentina/Buenos_Aires', NULL, '0', NULL, '0', 0, '0', 0, '', 0, '', NULL),
(3, '0052', '2', '0', 'AR', 'ES', 'SUCURSAL 52', '', '', '', NULL, '0', NULL, 'America/Argentina/Buenos_Aires', NULL, '0', NULL, '0', 0, '0', 0, '', 0, '', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_BRANCH_CONFIG`
--

CREATE TABLE `GLO_BRANCH_CONFIG` (
  `CONFIG_ID` char(20) NOT NULL COMMENT 'IDENTIFICADOR',
  `CONTENT` varchar(256) NOT NULL COMMENT 'CONTENIDO',
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL,
  `NOTES` tinytext DEFAULT NULL COMMENT 'NOTAS'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='CONFIGURACION DE CADA SUCURSAL';

--
-- Volcado de datos para la tabla `GLO_BRANCH_CONFIG`
--

INSERT INTO `GLO_BRANCH_CONFIG` (`CONFIG_ID`, `CONTENT`, `BRANCH_ID`, `NOTES`) VALUES
('DEFAULT_________KIND', 'PRESU', 1, ''),
('DEFAULT_________KIND', 'PRESU', 2, ''),
('DEFAULT_________KIND', 'PRESU', 3, ''),
('DEFAULT_____CURRENCY', 'PESO', 1, ''),
('DEFAULT_____CURRENCY', 'PESO', 2, ''),
('DEFAULT_____CURRENCY', 'PESO', 3, ''),
('DEFAULT__STATUS_KIND', 'SINRE', 1, ''),
('DEFAULT__STATUS_KIND', 'SINRE', 2, ''),
('DEFAULT__STATUS_KIND', 'SINRE', 3, ''),
('MAIL_FROM_EMAIL', '', 1, 'Dirección remitente'),
('MAIL_FROM_EMAIL', '', 2, 'Dirección remitente'),
('MAIL_FROM_EMAIL', '', 3, 'Dirección remitente'),
('MAIL_FROM_NAME', 'CRM', 1, 'Nombre del remitente'),
('MAIL_FROM_NAME', 'CRM', 2, 'Nombre del remitente'),
('MAIL_FROM_NAME', 'CRM', 3, 'Nombre del remitente'),
('SERVICE_ID___COUNTER', '70000', 1, 'PRÓXIMO NÚMERO DE ORDEN'),
('SERVICE_ID___COUNTER', '70000', 2, 'PRÓXIMO NÚMERO DE ORDEN'),
('SERVICE_ID___COUNTER', '70000', 3, 'PRÓXIMO NÚMERO DE ORDEN'),
('STK___NEGATIVE_STOCK', '1', 2, NULL),
('STK__ENAB_PRICE_EDIT', '1', 2, NULL),
('WORKING_DAYS', '[]', 1, 'Días laborables configurados por el instalador'),
('WORKING_DAYS', '[]', 2, 'Días laborables configurados por el instalador'),
('WORKING_DAYS', '[]', 3, 'Días laborables configurados por el instalador');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_BRANCH_TABLES`
--

CREATE TABLE `GLO_BRANCH_TABLES` (
  `TABLE_ID` char(20) NOT NULL COMMENT 'IDENTIFICADOR',
  `TABLE_NAME` char(10) NOT NULL COMMENT 'NOMBRE DE LA TABLA',
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL,
  `CONTENT_TYPE` varchar(20) NOT NULL COMMENT 'TEXT\r\nJSON\r\nINTEGER\r\nDECIMAL\r\nBOOLEAN\r\nDATE',
  `CONTENT` text NOT NULL COMMENT 'CONTENIDO',
  `EXTERNAL_CODE` text NOT NULL COMMENT 'CODIGOS EXTERNOS',
  `NOTES` tinytext DEFAULT NULL COMMENT 'NOTAS',
  `DISABLED` char(1) DEFAULT NULL,
  `DISABLED_DT` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='TABLAS DE CADA SUCURSAL VER SI LA USAMOS';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_CONTACTS_BRANCH`
--

CREATE TABLE `GLO_CONTACTS_BRANCH` (
  `RECORD_ID` bigint(20) UNSIGNED NOT NULL,
  `CTC_ID` bigint(20) UNSIGNED NOT NULL,
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL,
  `CTCBR_BALANCE_CURRENCY` bigint(20) UNSIGNED NOT NULL,
  `CTCBR_BALANCE_AMOUNT` decimal(30,0) NOT NULL,
  `CTCBR_BALANCE_DATE` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='CLIENTES, PROV, ETC: DATOS POR SUCURSAL';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_CONTACTS_MAIN`
--

CREATE TABLE `GLO_CONTACTS_MAIN` (
  `CTC_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'CÓDIGO INTERNO',
  `CTC_CODE` char(20) NOT NULL COMMENT 'CÓDIGO CLIENTE',
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID SUCURSAL',
  `BCH_CRM` char(1) NOT NULL COMMENT 'CRM',
  `CTC_TYPE` char(2) NOT NULL COMMENT 'TIPO',
  `CTC_LOCALE` char(2) DEFAULT 'AR' COMMENT 'PAIS DE INFO DE DATOS.',
  `CTC_ACCOUNT_NAME` char(50) NOT NULL COMMENT 'NOMBRE',
  `CTC_ACCOUNT_ALIAS` varchar(20) DEFAULT NULL COMMENT 'ALIAS',
  `CTC_SHORT_NOTES` varchar(100) DEFAULT NULL COMMENT 'NOTAS CORTAS',
  `CTC_ADDRESS` text DEFAULT NULL COMMENT 'DIRECCIÓN',
  `CTC_TAX_PAYER_ID_NUMBER1` varchar(20) NOT NULL COMMENT 'NRO CUIT, CUIL, DNI',
  `CTC_TAX_CTC_TAX_PAYER_ID_TYPE` bigint(20) UNSIGNED NOT NULL COMMENT 'CUIT, CUIL, DNI GLO_AR_TIN_TYPES',
  `CTC_PAYER_AR_TYPE_ID` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'GLO_AR_TAX_PAYER_TYPE',
  `CTC_FREE_TAX_ZONE` char(1) NOT NULL DEFAULT '0' COMMENT '0 DISABLED, 1 -> TAX=0',
  `CTC_FREE_TAX_ZONE_INFO` varchar(60) DEFAULT NULL,
  `CTC_CREATED` timestamp NULL DEFAULT NULL COMMENT 'CREADO',
  `CTC_UPDATED` timestamp NOT NULL DEFAULT current_timestamp() COMMENT 'ACTUALIZADO',
  `CTC_DEBTOR` char(1) NOT NULL DEFAULT '0' COMMENT 'DEUDOR/ACREEDOR',
  `CTC_SALES_MAN_NO_COMMISSIONS` char(1) NOT NULL DEFAULT '0',
  `CTC_COLLECTOR_NO_COMMISSIONS` char(1) NOT NULL DEFAULT '0',
  `CTC_DISABLED` char(1) NOT NULL,
  `CTC_DISABLED_DT` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='CLIENTES, PROV, ETC: LISTADO PRINCIPAL ';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_CONTACTS_MORE`
--

CREATE TABLE `GLO_CONTACTS_MORE` (
  `CTC_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'CÓDIGO INTERNO',
  `CTCM_TAX_ADITIONAL_INFO` text NOT NULL,
  `CTCM_NOTES` text DEFAULT NULL,
  `CTCM_CREDIT_INFO` text DEFAULT NULL,
  `CTCM_CONTACT_CAMPAING` text DEFAULT NULL COMMENT 'CAMPAÑA',
  `CTCM_CRM_CONTACTS` text DEFAULT NULL COMMENT 'INFO. CONTACTOS',
  `CTCM_SALES_CONTACTS` text DEFAULT NULL COMMENT 'CONTACTOS DE VENTAS',
  `CTCM_COURIER` text DEFAULT NULL COMMENT 'FLETE',
  `CTCM_STATUS` text DEFAULT NULL COMMENT 'ESTADO',
  `CTCM_HOURS` text DEFAULT NULL COMMENT 'HORAS',
  `CTCM_TREES` text DEFAULT NULL COMMENT 'ARBOLES',
  `CTC_HUMAN_DATA` text DEFAULT NULL COMMENT 'DATOS SI ES HUMANO',
  `CTC_STATISTICS` text DEFAULT NULL COMMENT 'ESTADISTICAS'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='CLIENTES, PROV, ETC: TEXTOS';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_CURRENCY`
--

CREATE TABLE `GLO_CURRENCY` (
  `CURRENCY_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID MONEDA',
  `CCY_DESCR` varchar(30) NOT NULL COMMENT 'DESCRIPCION',
  `CCY_ISO_4217_TXT` char(3) NOT NULL,
  `CCY_ISO_4217_NUM` char(3) NOT NULL,
  `CCY_CURRENCY_SHORT` char(10) NOT NULL COMMENT 'MONEDA',
  `CCY_RATE` decimal(31,15) NOT NULL DEFAULT 1.000000000000000 COMMENT 'COTIZACION',
  `CCY_DATE_TIME` datetime NOT NULL DEFAULT current_timestamp() COMMENT 'FECHA Y HORA',
  `CCY_AR_TAX_AUTHORITY_CODE` char(3) DEFAULT NULL COMMENT 'CODIGO AFIP',
  `CCY_EXTERNAL_CODE` text NOT NULL COMMENT 'CODIGO EXTERNO',
  `CCY_COUNTRY_DESC` varchar(60) NOT NULL,
  `CCY_COUNTRY_ISO3166` char(2) NOT NULL,
  `CCY_DISABLED` char(1) DEFAULT NULL,
  `CCY_DISABLED_DT` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='LISTADO DE MONEDAS GENERAL';

--
-- Volcado de datos para la tabla `GLO_CURRENCY`
--

INSERT INTO `GLO_CURRENCY` (`CURRENCY_ID`, `CCY_DESCR`, `CCY_ISO_4217_TXT`, `CCY_ISO_4217_NUM`, `CCY_CURRENCY_SHORT`, `CCY_RATE`, `CCY_DATE_TIME`, `CCY_AR_TAX_AUTHORITY_CODE`, `CCY_EXTERNAL_CODE`, `CCY_COUNTRY_DESC`, `CCY_COUNTRY_ISO3166`, `CCY_DISABLED`, `CCY_DISABLED_DT`) VALUES
(3, 'DOLAR LIBRE EEUU', 'DOL', '', 'DLR.LIBRE', 1.000000000000000, '2026-10-16 11:15:39', '002', '', 'Estados Unidos', '', NULL, NULL),
(4, 'FLORINES HOLANDESES', '', '', 'FLOR.DANE', 1.000000000000000, '2026-10-16 11:15:39', '007', '', '', '', '1', '2026-11-10 12:20:00'),
(5, 'FRANCO SUIZO', 'CHF', '756', 'FRA.SUISO', 1.000000000000000, '2026-10-16 11:15:39', '009', '', 'Suiza y Liechtenstein', '', NULL, NULL),
(6, 'PESOS MEJICANOS', 'MXN', '484', 'PES.MEX', 1.000000000000000, '2026-10-16 11:15:39', '010', '', 'México', '', NULL, NULL),
(7, 'PESOS URUGUAYOS', 'UYU', '858', 'PES.URU', 1.000000000000000, '2026-10-16 11:15:39', '011', '', 'Uruguay', '', NULL, NULL),
(8, 'REAL', 'BRL', '986', 'REAL', 1.000000000000000, '2026-10-16 11:15:39', '012', '', 'Brasil', '', NULL, NULL),
(9, 'CORONAS DANESAS', 'DKK', '208', 'COR.DANE', 1.000000000000000, '2026-10-16 11:15:39', '014', '', 'Dinamarca', '', NULL, NULL),
(10, 'CORONAS NORUEGAS', 'NOK', '578', 'COR.NOR', 1.000000000000000, '2026-10-16 11:15:39', '015', '', 'Noruega', '', NULL, NULL),
(11, 'CORONAS SUECAS', 'SEK', '752', 'COR.SUE', 1.000000000000000, '2026-10-16 11:15:39', '016', '', 'Suecia', '', NULL, NULL),
(12, 'DOLAR CANADIENSE', 'CAD', '124', 'DLR.CAN', 1.000000000000000, '2026-10-16 11:15:39', '018', '', 'Canadá', '', NULL, NULL),
(13, 'YENS', 'JPY', '392', 'YENS', 1.000000000000000, '2026-10-16 11:15:39', '019', '', 'Japón', '', NULL, NULL),
(14, 'LIBRA ESTERLINA', 'GBP', '826', 'LBR.ESTR', 1.000000000000000, '2026-10-16 11:15:39', '021', '', 'Reino Unido', '', NULL, NULL),
(15, 'BOLIVAR VENEZOLANO', 'VED', '926', 'BOL.VEN', 1.000000000000000, '2026-10-16 11:15:39', '023', '', 'Venezuela', '', NULL, NULL),
(16, 'CORONA CHECA', 'CZK', '203', 'COR.CHE', 1.000000000000000, '2026-10-16 11:15:39', '024', '', 'República Checa', '', NULL, NULL),
(17, 'DINAR YUGOSLAVO', '', '', 'DINAR.YU', 1.000000000000000, '2026-10-16 11:15:39', '025', '', '', '', '1', '2026-11-10 12:18:07'),
(18, 'DOLAR AUSTRALIANO', 'AUD', '036', 'DLR.AUST', 1.000000000000000, '2026-10-16 11:15:39', '026', '', 'Australia y Territorios Externos', '', NULL, NULL),
(19, 'DRACMA GRIEGO', '', '', 'DRACMA', 1.000000000000000, '2026-10-16 11:15:39', '027', '', '', '', '1', '2026-11-10 12:16:13'),
(20, 'FLORIN ANTILLAS HOLANDESAS', 'ANG', '532', 'FLORIN', 1.000000000000000, '2026-10-16 11:15:39', '028', '', 'Curazao y Sint Maarten', '', NULL, NULL),
(21, 'GUARANI', 'PYG', '600', 'GUARANI', 1.000000000000000, '2026-10-16 11:15:39', '029', '', 'Paraguay', '', NULL, NULL),
(22, 'SHEKEL ISRAEL', 'ILS', '376', 'SHEKEL', 1.000000000000000, '2026-10-16 11:15:39', '030', '', 'Israel', '', NULL, NULL),
(23, 'PESO BOLIVIANO', 'BOB', '068', 'PES.BOL', 1.000000000000000, '2026-10-16 11:15:39', '031', '', 'Bolivia', '', NULL, NULL),
(24, 'PESO COLOMBIANO', 'COP', '170', 'PES.COL', 1.000000000000000, '2026-10-16 11:15:39', '032', '', 'Colombia', '', NULL, NULL),
(25, 'PESO CHILENO', 'CLP', '152', 'PES.CHI', 1.000000000000000, '2026-10-16 11:15:39', '033', '', 'Chile', '', NULL, NULL),
(26, 'RAND SUDAFRICANO', 'ZAR', '710', 'RAND', 1.000000000000000, '2026-10-16 11:15:39', '034', '', 'Sudáfrica', '', NULL, NULL),
(27, 'NUEVO SOL PERUANO', 'PEN', '604', 'SOL.PERU', 1.000000000000000, '2026-10-16 11:15:39', '035', '', 'Perú', '', NULL, NULL),
(28, 'SUCRE ECUATORIANO', '', '', 'SUCRE.EC', 1.000000000000000, '2026-10-16 11:15:39', '036', '', '', '', '1', '2026-11-10 12:15:37'),
(29, 'NUEVO LEV BULGARO', 'BGN', '975', 'LEV', 1.000000000000000, '2026-10-16 11:15:39', '039', '', 'Bulgaria', '', NULL, NULL),
(30, 'LEI RUMANO', 'RON', '946', 'LEI', 1.000000000000000, '2026-10-16 11:15:39', '040', '', 'Rumania', '', NULL, NULL),
(31, 'DERECHOS ESPECIALES DE GIRO', '', '', 'DEG', 1.000000000000000, '2026-10-16 11:15:39', '041', '', '', '', NULL, NULL),
(32, 'PESO DOMINICANO', 'DOP', '214', 'PES.DOM', 1.000000000000000, '2026-10-16 11:15:39', '042', '', 'República Dominicana', '', NULL, NULL),
(33, 'BALBOAS PANAMENAS', 'PAB', '590', 'BALBOAS', 1.000000000000000, '2026-10-16 11:15:39', '043', '', 'Panamá', '', NULL, NULL),
(34, 'CORDOBA NICARAGUENSE', 'NIO', '558', 'CORDOBA', 1.000000000000000, '2026-10-16 11:15:39', '044', '', 'Nicaragua', '', NULL, NULL),
(35, 'DIRHAM MARROQUI', 'MAD', '504', 'DIRHAM', 1.000000000000000, '2026-10-16 11:15:39', '045', '', 'Marruecos y Sáhara Occidental', '', NULL, NULL),
(36, 'LIBRA EGIPCIA', 'EGP', '818', 'LIBRA.EG', 1.000000000000000, '2026-10-16 11:15:39', '046', '', 'Egipto', '', NULL, NULL),
(37, 'RIYAL SAUDITA', 'SAR', '682', 'RIYAL', 1.000000000000000, '2026-10-16 11:15:39', '047', '', 'Arabia Saudita', '', NULL, NULL),
(38, 'GRAMOS DE ORO FINO', '', '', 'ORO', 1.000000000000000, '2026-10-16 11:15:39', '049', '', '', '', NULL, NULL),
(39, 'DOLAR DE HONG KONG', 'HKD', '344', 'DLR.HK', 1.000000000000000, '2026-10-16 11:15:39', '051', '', 'Hong Kong', '', NULL, NULL),
(40, 'DOLAR DE SINGAPUR', 'SGD', '702', 'DLR.SING', 1.000000000000000, '2026-10-16 11:15:39', '052', '', 'Singapur', '', NULL, NULL),
(41, 'DOLAR DE JAMAICA', 'JMD', '388', 'DLR.JAM', 1.000000000000000, '2026-10-16 11:15:39', '053', '', 'Jamaica', '', NULL, NULL),
(42, 'DOLAR DE TAIWAN', 'TWD', '901', 'DLR.TWN', 1.000000000000000, '2026-10-16 11:15:39', '054', '', 'Taiwán', '', NULL, NULL),
(43, 'QUETZAL GUATEMALTECO', 'GTQ', '320', 'QUETZAL', 1.000000000000000, '2026-10-16 11:15:39', '055', '', 'Guatemala', '', NULL, NULL),
(44, 'FORINT HUNGRIA', 'HUF', '348', 'FORINT', 1.000000000000000, '2026-10-16 11:15:39', '056', '', 'Hungría', '', NULL, NULL),
(45, 'BAHT TAILANDIA', 'THB', '764', 'BAHT', 1.000000000000000, '2026-10-16 11:15:39', '057', '', 'Tailandia', '', NULL, NULL),
(46, 'DINAR KUWAITI', 'KWD', '414', 'DINAR', 1.000000000000000, '2026-10-16 11:15:39', '059', '', 'Kuwait', '', NULL, NULL),
(47, 'EURO', 'EUR', '978', 'EURO', 1.000000000000000, '2026-10-16 11:15:39', '060', '', 'Unión Europea y Eurozona', '', NULL, NULL),
(48, 'ZLOTY POLACO', 'PLN', '985', 'ZLOTY', 1.000000000000000, '2026-10-16 11:15:39', '061', '', 'Polonia', '', NULL, NULL),
(49, 'RUPIA HINDU', 'INR', '356', 'RUPIA', 1.000000000000000, '2026-10-16 11:15:39', '062', '', 'India', '', NULL, NULL),
(50, 'LEMPIRA HONDURENA', 'HNL', '340', 'LEMPIRA', 1.000000000000000, '2026-10-16 11:15:39', '063', '', 'Honduras', '', NULL, NULL),
(51, 'YUAN REP POP CHINA', 'CNY', '156', 'YUAN', 1.000000000000000, '2026-10-16 11:15:39', '064', '', 'China', '', NULL, NULL),
(52, 'DOLAR ESTADOUNIDENSE', 'USD', '840', 'DOLAR', 1.000000000000000, '2026-10-16 11:15:39', 'DOL', '', 'Estados Unidos', '', NULL, NULL),
(53, 'PESOS ARGENTINOS', 'ARS', '032', 'PESOS', 1.000000000000000, '2026-10-16 11:15:39', 'PES', '', 'Argentina', '', NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_CURRENCY_BCH`
--

CREATE TABLE `GLO_CURRENCY_BCH` (
  `CURRENCY` bigint(20) UNSIGNED NOT NULL COMMENT 'ID MONEDA',
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID SUCURSAL',
  `RATE` decimal(31,0) NOT NULL DEFAULT 1 COMMENT 'CAMBIO',
  `DATE_TIME` datetime NOT NULL DEFAULT current_timestamp() COMMENT 'FECHA',
  `DISABLED` char(1) DEFAULT NULL,
  `DISABLED_DT` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='PRECIO DE LA MONEDA EN CADA SUCURSAL';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_ISSUED_DOCS_HEADER`
--

CREATE TABLE `GLO_ISSUED_DOCS_HEADER` (
  `INVOICE_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID FACTURA',
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID SUCURSAL',
  `CUSTOMER_ID` bigint(20) UNSIGNED NOT NULL,
  `INVS_FORM_TYPE` char(4) NOT NULL COMMENT 'TIPOS DE FORMULARIO EN FACTURAS.TXT',
  `INVS_SALE_TYPE` char(4) NOT NULL COMMENT 'POR TIPO DE VENTA.TXT',
  `INVS_DEBT_COLLECTOR_ID` bigint(20) UNSIGNED NOT NULL,
  `INVS_CO_NO_COMMISSIONS` char(1) NOT NULL DEFAULT '0',
  `INVS_SALES_MAN_ID` bigint(20) UNSIGNED NOT NULL,
  `INVS_SM_NO_COMMISSIONS` char(1) NOT NULL DEFAULT '0' COMMENT 'commissions',
  `INVS_CRM` char(1) NOT NULL,
  `INVS_DATE_TIME` datetime NOT NULL,
  `INVS_ITEMS_QUANTITY` int(10) UNSIGNED NOT NULL,
  `INVS_TOTAL` decimal(30,0) NOT NULL,
  `INVS_FREE_TAX_TOTAL` decimal(30,0) NOT NULL,
  `INVS_TOTAL_TAX` decimal(30,0) NOT NULL,
  `INVS_CURRENCY` bigint(20) UNSIGNED NOT NULL,
  `INVS_CURRENCY_CPI``` decimal(24,11) DEFAULT NULL,
  `INVS_COLLECTED` char(1) DEFAULT NULL,
  `INVS_COLLECTED_DATE` date DEFAULT NULL,
  `INVS_COLLECTED_RECEIP` varchar(80) DEFAULT NULL,
  `INVS_COLLECTED_INFO` int(11) DEFAULT NULL,
  `INVS_SEND_BY_EMAIL` char(1) DEFAULT NULL,
  `INVS_SEND_BY_EMAIL_DT` timestamp NULL DEFAULT NULL,
  `INVS_SEND_BY_EMAIL_TO` varchar(80) NOT NULL,
  `INVS_DISABLED` char(1) DEFAULT NULL,
  `INVS_DISABLED_DT` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='ENCABEZADO FACTURAS';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_ISSUED_DOCS_MORE`
--

CREATE TABLE `GLO_ISSUED_DOCS_MORE` (
  `INVOICE_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID FACTURA',
  `INVSM_FULL_DATA` text NOT NULL,
  `INVSM_TAX_INFO` text NOT NULL,
  `INVSM_TAX_ADV_CLF` text DEFAULT NULL,
  `INVSM_SHIPPING` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='DATOS AUXILIARES FACTURAS';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_MEASURE_UNITS`
--

CREATE TABLE `GLO_MEASURE_UNITS` (
  `UOM_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID',
  `UOM_DESC` varchar(60) NOT NULL,
  `UOM_SHORT` char(3) NOT NULL COMMENT 'DESC',
  `UOM_TYPE` varchar(20) DEFAULT NULL COMMENT 'DESCRIPCION',
  `UOM_ORDER` varchar(4) DEFAULT NULL,
  `UOM_AR_AUTHORITY_CODE` char(2) DEFAULT NULL,
  `UOM_DISABLED` char(1) DEFAULT NULL,
  `UOM_DISABLED_DT` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='UNIDADES DE MEDIDA';

--
-- Volcado de datos para la tabla `GLO_MEASURE_UNITS`
--

INSERT INTO `GLO_MEASURE_UNITS` (`UOM_ID`, `UOM_DESC`, `UOM_SHORT`, `UOM_TYPE`, `UOM_ORDER`, `UOM_AR_AUTHORITY_CODE`, `UOM_DISABLED`, `UOM_DISABLED_DT`) VALUES
(184, 'Acre', 'AC', 'SUPE', '90', NULL, NULL, NULL),
(186, 'Area', 'Are', 'SUPE', '60', NULL, NULL, NULL),
(187, 'Carrete', 'CA', 'MISC', '10', NULL, NULL, NULL),
(188, 'Centímetro Cúbico', 'CC', 'VOLU', '20', '27', NULL, NULL),
(189, 'Pie Cúbico', 'CF', 'VOLU', '100', NULL, NULL, NULL),
(190, 'Pulgada Cúbica', 'CI', 'VOLU', '90', NULL, NULL, NULL),
(191, 'Caja', 'CJ', 'MISC', '30', NULL, NULL, NULL),
(192, 'Comprimido', 'CP', 'MISC', NULL, NULL, NULL, NULL),
(193, 'Conjunto', 'CO', 'MISC', '40', NULL, NULL, NULL),
(194, 'Cada una', 'CU', 'MISC', '20', NULL, NULL, NULL),
(195, 'Docena', 'DO', 'MISC', '50', '09', NULL, NULL),
(196, 'Frasco (Bebible)', 'FR', 'MISC', NULL, NULL, NULL, NULL),
(197, 'Pie', 'FT', 'LONG', '70', NULL, NULL, NULL),
(199, 'Gramo', 'GR', 'PESO', '20', '14', NULL, NULL),
(200, 'Gruesa', 'GRU', 'MISC', '60', '54', NULL, NULL),
(201, 'Horas', 'HO', 'TMPO', NULL, NULL, NULL, NULL),
(202, 'Hectárea', 'HE', 'SUPE', '70', NULL, NULL, NULL),
(203, 'Galón Inglés', 'IG', 'VOLU', '80', NULL, NULL, NULL),
(204, 'Pulgada', 'IN', 'LONG', '60', NULL, NULL, NULL),
(205, 'Kilómetro Cuadrado', 'KM2', 'SUPE', '50', NULL, NULL, NULL),
(206, 'Kilómetro Cúbico', 'KM3', 'VOLU', '50', '32', NULL, NULL),
(207, 'Kilogramo', 'KG', 'PESO', '30', '01', NULL, NULL),
(208, 'Kilómetro', 'KM', 'LONG', '50', '17', NULL, NULL),
(209, 'Libra', 'LB', 'PESO', '60', NULL, NULL, NULL),
(210, 'Litro', 'LI', 'VOLU', '60', '05', NULL, NULL),
(211, 'Metro Cuadrado', 'M2', 'SUPE', '40', '03', NULL, NULL),
(212, 'Metro Cúbico', 'm3', 'VOLU', '40', '04', NULL, NULL),
(213, 'Metro', 'm', 'LONG', '40', '02', NULL, NULL),
(214, 'Milla', 'MI', 'LONG', '90', '11', NULL, NULL),
(215, 'Minutos', 'MN', 'TMPO', NULL, NULL, NULL, NULL),
(217, 'Onza', 'ON', 'PESO', '50', NULL, NULL, NULL),
(218, 'Par', 'PA', 'MISC', '70', '08', NULL, NULL),
(219, 'Pieza', 'PI', 'MISC', '80', NULL, NULL, NULL),
(220, 'Paquete', 'PQ', 'MISC', '90', NULL, NULL, NULL),
(221, 'Rollo', 'RO', 'MISC', '110', NULL, NULL, NULL),
(222, 'Segundos', 'SE', 'TMPO', NULL, NULL, NULL, NULL),
(223, 'Sin medida', 'SM', 'MISC', '140', NULL, NULL, NULL),
(224, 'Yarda Cuadrada', 'SY', 'SUPE', '80', NULL, NULL, NULL),
(225, 'Tonelada', 'TN', 'PESO', '40', '29', NULL, NULL),
(226, 'Galón Americano', 'GA', 'VOLU', '70', NULL, NULL, NULL),
(227, 'Unidad', 'UN', 'MISC', '120', '07', NULL, NULL),
(230, 'Yarda', 'YA', 'LONG', '80', NULL, NULL, NULL),
(231, 'Centímetro Cuadrado', 'cm2', 'SUPE', '20', NULL, NULL, NULL),
(232, 'Centímetro', 'cm', 'LONG', '20', '20', NULL, NULL),
(233, 'Decímetro Cuadrado', 'dm2', 'SUPE', '30', NULL, NULL, NULL),
(234, 'Decímetro Cúbico', 'd3', 'VOLU', '30', NULL, NULL, NULL),
(235, 'Decímetro', 'dm', 'LONG', '30', NULL, NULL, NULL),
(236, 'Milímetro Cuadrado', 'mm2', 'SUPE', '10', NULL, NULL, NULL),
(237, 'Milímetro Cúbico', 'mm3', 'VOLU', '10', '16', NULL, NULL),
(238, 'Miligramo', 'mg', 'PESO', '10', '41', NULL, NULL),
(240, 'Milímetro', 'mm', 'LONG', '10', '15', NULL, NULL),
(245, 'QUILATE', 'QUI', 'CALIDAD', '0', '10', NULL, NULL),
(246, 'Hectolitro', 'HL', 'VOLU', '100', '18', NULL, NULL),
(247, 'Decámetro Cúbico', 'DC3', 'VOLU', '60', '30', NULL, NULL),
(248, 'Hectómetro Cubico ', 'HC3', 'VOLU', NULL, '31', NULL, NULL),
(250, 'Microgramo', 'uG', 'PESO', NULL, '33', NULL, NULL),
(251, 'Horma', 'HM', 'MISC', NULL, '63', NULL, NULL),
(253, 'Decametro Cúbico', 'DM3', 'VOLU', NULL, '30', NULL, NULL),
(257, 'Nanogramo', 'nG', 'PESO', NULL, '34', NULL, NULL),
(258, 'Picogramo', 'pG', 'PESO', NULL, '35', NULL, NULL),
(261, 'Pack', 'PK', 'MISC', NULL, '62', NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_POSTAL_CODE`
--

CREATE TABLE `GLO_POSTAL_CODE` (
  `POSTAL_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID POSTAL',
  `POSTAL_CODE` char(20) NOT NULL COMMENT 'CÓDIGO POSTAL',
  `DESCR` varchar(100) NOT NULL COMMENT 'DESCRICIÓN',
  `COUNTRY` char(2) NOT NULL COMMENT 'PAÍS',
  `DISABLED` char(1) DEFAULT NULL,
  `DISABLED_DT` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='CODIGOS POSTALES';

--
-- Volcado de datos para la tabla `GLO_POSTAL_CODE`
--

INSERT INTO `GLO_POSTAL_CODE` (`POSTAL_ID`, `POSTAL_CODE`, `DESCR`, `COUNTRY`, `DISABLED`, `DISABLED_DT`) VALUES
(1, '311', 'MEDELLIN - COLOMBIA', 'CO', NULL, NULL),
(2, '1000', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(3, '1001', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(4, '1002', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(5, '1003', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(6, '1004', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(7, '1005', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(8, '1006', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(9, '1007', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(10, '1008', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(11, '1009', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(12, '1010', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(13, '1011', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(14, '1012', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(15, '1013', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(16, '1014', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(17, '1015', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(18, '1016', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(19, '1017', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(20, '1018', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(21, '1019', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(22, '1020', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(23, '1021', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(24, '1022', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(25, '1023', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(26, '1024', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(27, '1025', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(28, '1026', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(29, '1027', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(30, '1028', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(31, '1029', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(32, '1030', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(33, '1031', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(34, '1032', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(35, '1033', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(36, '1034', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(37, '1035', 'C.A.B.A.  C.A.B.A.', 'AR', NULL, NULL),
(38, '1036', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(39, '1037', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(40, '1038', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(41, '1039', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(42, '1040', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(43, '1041', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(44, '1042', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(45, '1043', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(46, '1044', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(47, '1045', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(48, '1046', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(49, '1047', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(50, '1048', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(51, '1049', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(52, '1050', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(53, '1051', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(54, '1052', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(55, '1053', 'C.A.B.A.  C.A.B.A.', 'AR', NULL, NULL),
(56, '1054', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(57, '1055', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(58, '1056', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(59, '1057', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(60, '1058', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(61, '1059', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(62, '1060', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(63, '1061', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(64, '1062', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(65, '1063', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(66, '1064', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(67, '1065', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(68, '1066', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(69, '1067', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(70, '1068', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(71, '1069', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(72, '1070', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(73, '1071', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(74, '1072', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(75, '1073', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(76, '1074', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(77, '1075', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(78, '1076', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(79, '1077', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(80, '1078', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(81, '1079', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(82, '1080', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(83, '1081', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(84, '1082', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(85, '1083', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(86, '1084', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(87, '1085', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(88, '1086', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(89, '1087', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(90, '1088', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(91, '1089', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(92, '1090', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(93, '1091', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(94, '1092', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(95, '1093', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(96, '1094', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(97, '1095', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(98, '1096', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(99, '1097', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(100, '1098', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(101, '1099', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(102, '1100', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(103, '1101', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(104, '1102', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(105, '1103', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(106, '1104', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(107, '1105', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(108, '1106', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(109, '1107', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(110, '1108', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(111, '1109', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(112, '1110', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(113, '1111', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(114, '1112', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(115, '1113', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(116, '1114', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(117, '1115', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(118, '1116', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(119, '1117', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(120, '1118', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(121, '1119', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(122, '1120', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(123, '1121', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(124, '1122', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(125, '1123', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(126, '1124', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(127, '1125', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(128, '1126', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(129, '1127', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(130, '1128', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(131, '1129', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(132, '1130', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(133, '1131', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(134, '1132', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(135, '1133', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(136, '1134', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(137, '1135', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(138, '1136', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(139, '1137', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(140, '1138', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(141, '1139', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(142, '1140', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(143, '1141', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(144, '1142', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(145, '1143', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(146, '1144', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(147, '1145', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(148, '1146', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(149, '1147', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(150, '1148', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(151, '1149', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(152, '1150', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(153, '1151', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(154, '1152', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(155, '1153', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(156, '1154', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(157, '1155', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(158, '1156', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(159, '1157', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(160, '1158', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(161, '1159', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(162, '1160', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(163, '1161', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(164, '1162', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(165, '1163', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(166, '1164', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(167, '1165', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(168, '1166', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(169, '1167', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(170, '1168', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(171, '1169', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(172, '1170', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(173, '1171', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(174, '1172', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(175, '1173', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(176, '1174', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(177, '1175', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(178, '1176', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(179, '1177', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(180, '1178', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(181, '1179', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(182, '1180', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(183, '1181', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(184, '1182', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(185, '1183', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(186, '1184', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(187, '1185', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(188, '1186', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(189, '1187', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(190, '1188', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(191, '1189', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(192, '1190', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(193, '1191', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(194, '1192', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(195, '1193', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(196, '1194', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(197, '1195', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(198, '1196', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(199, '1197', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(200, '1198', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(201, '1199', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(202, '1200', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(203, '1201', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(204, '1202', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(205, '1203', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(206, '1204', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(207, '1205', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(208, '1206', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(209, '1207', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(210, '1208', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(211, '1209', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(212, '1210', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(213, '1211', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(214, '1212', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(215, '1213', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(216, '1214', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(217, '1215', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(218, '1216', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(219, '1217', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(220, '1218', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(221, '1219', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(222, '1220', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(223, '1221', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(224, '1222', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(225, '1223', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(226, '1224', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(227, '1225', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(228, '1226', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(229, '1227', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(230, '1228', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(231, '1229', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(232, '1230', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(233, '1231', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(234, '1232', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(235, '1233', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(236, '1234', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(237, '1235', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(238, '1236', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(239, '1237', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(240, '1238', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(241, '1239', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(242, '1240', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(243, '1241', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(244, '1242', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(245, '1243', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(246, '1244', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(247, '1245', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(248, '1246', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(249, '1247', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(250, '1248', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(251, '1249', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(252, '1250', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(253, '1251', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(254, '1252', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(255, '1253', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(256, '1254', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(257, '1255', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(258, '1256', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(259, '1257', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(260, '1258', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(261, '1259', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(262, '1260', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(263, '1261', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(264, '1262', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(265, '1263', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(266, '1264', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(267, '1265', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(268, '1266', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(269, '1267', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(270, '1268', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(271, '1269', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(272, '1270', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(273, '1271', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(274, '1272', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(275, '1273', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(276, '1274', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(277, '1275', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(278, '1276', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(279, '1277', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(280, '1278', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(281, '1279', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(282, '1280', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(283, '1281', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(284, '1282', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(285, '1283', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(286, '1284', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(287, '1285', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(288, '1286', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(289, '1287', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(290, '1288', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(291, '1289', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(292, '1290', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(293, '1291', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(294, '1292', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(295, '1293', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(296, '1294', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(297, '1295', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(298, '1296', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(299, '1297', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(300, '1298', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(301, '1299', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(302, '1300', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(303, '1301', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(304, '1302', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(305, '1303', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(306, '1304', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(307, '1305', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(308, '1306', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(309, '1307', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(310, '1308', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(311, '1309', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(312, '1310', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(313, '1311', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(314, '1312', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(315, '1313', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(316, '1314', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(317, '1315', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(318, '1316', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(319, '1317', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(320, '1318', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(321, '1319', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(322, '1320', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(323, '1321', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(324, '1322', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(325, '1323', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(326, '1324', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(327, '1325', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(328, '1326', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(329, '1327', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(330, '1328', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(331, '1329', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(332, '1330', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(333, '1331', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(334, '1332', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(335, '1333', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(336, '1334', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(337, '1335', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(338, '1336', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(339, '1337', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(340, '1338', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(341, '1339', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(342, '1340', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(343, '1341', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(344, '1342', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(345, '1343', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(346, '1344', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(347, '1345', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(348, '1346', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(349, '1347', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(350, '1348', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(351, '1349', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(352, '1350', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(353, '1351', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(354, '1352', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(355, '1353', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(356, '1354', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(357, '1355', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(358, '1356', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(359, '1357', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(360, '1358', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(361, '1359', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(362, '1360', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(363, '1361', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(364, '1362', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(365, '1363', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(366, '1364', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(367, '1365', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(368, '1366', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(369, '1367', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(370, '1368', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(371, '1369', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(372, '1370', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(373, '1371', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(374, '1372', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(375, '1373', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(376, '1374', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(377, '1375', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(378, '1376', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(379, '1377', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(380, '1378', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(381, '1379', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(382, '1380', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(383, '1381', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(384, '1382', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(385, '1383', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(386, '1384', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(387, '1385', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(388, '1386', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(389, '1387', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(390, '1388', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(391, '1389', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(392, '1390', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(393, '1391', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(394, '1392', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(395, '1393', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(396, '1394', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(397, '1395', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(398, '1396', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(399, '1397', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(400, '1398', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(401, '1399', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(402, '1400', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(403, '1401', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(404, '1402', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(405, '1403', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(406, '1404', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(407, '1405', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(408, '1406', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(409, '1407', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(410, '1408', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(411, '1409', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(412, '1410', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(413, '1411', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(414, '1412', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(415, '1413', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(416, '1414', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(417, '1415', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(418, '1416', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(419, '1417', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(420, '1418', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(421, '1419', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(422, '1420', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(423, '1421', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(424, '1422', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(425, '1423', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(426, '1424', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(427, '1425', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(428, '1426', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(429, '1427', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(430, '1428', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(431, '1429', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(432, '1430', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(433, '1431', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(434, '1432', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(435, '1433', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(436, '1434', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(437, '1435', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(438, '1436', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(439, '1437', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(440, '1438', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(441, '1439', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(442, '1440', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(443, '1441', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(444, '1442', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(445, '1443', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(446, '1444', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(447, '1445', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(448, '1446', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(449, '1447', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(450, '1448', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(451, '1449', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(452, '1450', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(453, '1451', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(454, '1452', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(455, '1453', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(456, '1454', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(457, '1455', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(458, '1456', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(459, '1457', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(460, '1458', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(461, '1459', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(462, '1460', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(463, '1461', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(464, '1462', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(465, '1463', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(466, '1464', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(467, '1465', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(468, '1466', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(469, '1467', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(470, '1468', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(471, '1469', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(472, '1470', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(473, '1471', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(474, '1472', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(475, '1473', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(476, '1474', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(477, '1475', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(478, '1476', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(479, '1477', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(480, '1478', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(481, '1479', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(482, '1480', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(483, '1481', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(484, '1482', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(485, '1483', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(486, '1484', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(487, '1485', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(488, '1486', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(489, '1487', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(490, '1488', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(491, '1489', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(492, '1490', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(493, '1491', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(494, '1492', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(495, '1493', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(496, '1494', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(497, '1495', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(498, '1496', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(499, '1497', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(500, '1498', 'CAPITAL FEDERAL C.A.B.A. ', 'AR', NULL, NULL),
(501, '1499', '', 'AR', NULL, NULL),
(502, '1601', 'ISLA MARTIN GARCIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(503, '1602', 'FLORIDA - VICENTE LOPEZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(504, '1603', 'VILLA MARTELLI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(505, '1604', 'FLORIDA OESTE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(506, '1605', 'MUNRO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(507, '1606', 'CARAPACHAY , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(508, '1607', 'VILLA ADELINA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(509, '1608', 'TRONCOS DEL TALAR TIGRE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(510, '1609', 'BOULOGNE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(511, '1610', 'RICARDO ROJAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(512, '1611', 'DON TORCUATO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(513, '1612', 'ADOLFO SOURDEAUX , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(514, '1613', 'LOS POLVORINES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(515, '1614', 'VILLA DE MAYO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(516, '1615', 'PABLO NOGUES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(517, '1616', 'PABLO NOGUES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(518, '1617', 'GENERAL PACHECO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(519, '1618', 'EL TALAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(520, '1619', 'GARIN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(521, '1620', 'MAQUINISTA SAVIO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(522, '1621', 'BENAVIDEZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(523, '1622', 'DIQUE LUJAN TIGRE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(524, '1623', 'INGENIERO MASCHWITZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(525, '1624', 'RINCON DE MILBERG TIGRE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(526, '1625', 'ESCOBAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(527, '1627', 'MATHEU , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(528, '1628', 'MARTIN CORONADO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(529, '1629', 'PILAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(530, '1630', 'PILAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(531, '1631', 'VILLA ROSA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(532, '1632', 'MANZANARES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(533, '1633', 'FATIMA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(534, '1634', 'VICENTE LOPEZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(535, '1635', 'DERQUI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(536, '1636', 'OLIVOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(537, '1637', 'LA LUCILA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(538, '1638', 'VICENTE LOPEZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(539, '1640', 'MARTINEZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(540, '1641', 'ACASSUSO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(541, '1642', 'SAN ISIDRO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(542, '1643', 'BECCAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(543, '1644', 'VICTORIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(544, '1645', 'VIRREYES - SAN FERNANDO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(545, '1646', 'SAN FERNANDO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(546, '1647', 'ARROYO EL TORO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(547, '1648', 'TIGRE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(548, '1649', 'ARROYO ABRA VIEJA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(549, '1650', 'SAN MARTIN - PBA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(550, '1651', 'SAN ANDRES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(551, '1653', 'VILLA BALLESTER , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(552, '1655', 'JOSE LEON SUAREZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(553, '1657', 'LOMA HERMOSA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(554, '1659', 'CAMPO DE MAYO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(555, '1660', 'JOSE C. PAZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(556, '1661', 'BELLA VISTA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(557, '1662', 'MUÑIZ, PARTIDO DE SAN MIGUEL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(558, '1663', 'SAN MIGUEL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(559, '1664', 'PILAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(560, '1665', 'JOSE C. PAZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(561, '1666', 'JOSE C. PAZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(562, '1667', 'TORTUGUITAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(563, '1669', 'DEL VISO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(564, '1670', 'NORDELTA, TIGRE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(565, '1672', 'VILLA LYNCH , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(566, '1674', 'VILLA SAENZ PEÑA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(567, '1675', 'VILLA RAFFO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(568, '1676', 'VILLA SANTOS LUGARES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(569, '1678', 'CASEROS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(570, '1681', 'WILLIAM MORRIS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(571, '1682', 'VILLA BOSCH , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(572, '1683', 'MARTIN CORONADO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(573, '1684', 'EL PALOMAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(574, '1685', 'EL PALOMAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(575, '1686', 'HURLINGHAM , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(576, '1687', 'PABLO PODESTA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(577, '1688', 'VILLA SANTOS TESEI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(578, '1692', 'EL LIBERTADOR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(579, '1702', 'CIUDADELA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(580, '1703', 'JOSE INGENIEROS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(581, '1704', 'RAMOS MEJIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(582, '1706', 'HAEDO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(583, '1707', 'VILLA SARMIENTO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(584, '1708', 'MORON , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(585, '1711', 'VILLA CELINA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(586, '1712', 'CASTELAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(587, '1713', 'PARQUE LELOIR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(588, '1714', 'ITUZAINGO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(589, '1715', 'BARRIO PARQUE LELOIR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(590, '1716', 'LIBERTAD , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(591, '1718', 'SAN ANTONIO DE PADUA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(592, '1721', 'PQUE SAN MARTIN - MERLO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(593, '1722', 'MERLO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(594, '1723', 'MARIANO ACOSTA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(595, '1727', 'MARCOS PAZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(596, '1731', 'VILLARS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(597, '1733', 'PLOMER , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(598, '1735', 'EL DURAZNO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(599, '1736', 'TRUJUI MORENO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(600, '1737', 'KM. 77,LA CHOZA,PTDO.GRAL LAS HERAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(601, '1738', 'LA REJA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(602, '1739', 'GENERAL HORNOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(603, '1740', 'CUARTEL V , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(604, '1741', 'GRAL LAS HERAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(605, '1742', 'PASO DEL REY , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(606, '1743', 'MORENO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(607, '1744', 'MORENO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(608, '1745', 'LA REJA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(609, '1746', 'FRANCISCO ALVAREZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(610, '1748', 'GENERAL RODRIGUEZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(611, '1749', 'GENERAL RODRIGUEZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(612, '1751', 'VILLA MADERO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(613, '1752', 'LOMAS DEL MIRADOR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(614, '1753', 'VILLA LUZURIAGA, SAN JUSTO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(615, '1754', 'SAN JUSTO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(616, '1755', 'RAFAEL CASTILLO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(617, '1757', 'LAFERRERE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(618, '1758', 'GONZALEZ CATAN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(619, '1759', 'GONZALEZ CATAN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(620, '1761', 'MERLO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(621, '1763', 'VIRREY DEL PINO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(622, '1764', 'VIRREY DEL PINO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(623, '1765', 'ISIDRO CASANOVA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(624, '1766', 'TABLADA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(625, '1768', 'CUIDAD MADERO, LA MATANZA, BS AS LA MATANZA, PBA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(626, '1770', 'TAPIALES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(627, '1771', 'TAPIALES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(628, '1772', 'VILLA CELINA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(629, '1773', 'INGENIERO BUDGE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(630, '1774', 'TAPIALES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(631, '1776', '9 DE ABRIL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(632, '1778', 'CIUDAD EVITA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(633, '1785', 'ALDO BONZI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(634, '1786', '20 DE JUNIO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(635, '1802', 'AEROPUERTO EZEIZA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(636, '1803', 'LA UNION - EZEIZA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(637, '1804', 'EZEIZA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(638, '1805', 'EL JAG?EL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(639, '1806', 'TRISTAN SUAREZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(640, '1807', 'CANNING , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(641, '1808', 'ALEJANDRO PETION ,APEADERO FCGR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(642, '1812', 'CARLOS SPEGAZZINI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(643, '1814', 'CAÑUELAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(644, '1815', 'URIBELARREA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(645, '1816', 'COLONIA SANTA ROSA ,PARTIDO CAÑUELA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(646, '1820', 'LANUS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(647, '1821', 'VILLA CENTENARIO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(648, '1822', 'VALENTIN ALSINA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(649, '1823', 'GERLI - LANUS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(650, '1824', 'LANUS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(651, '1825', 'MONTE CHINGOLO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(652, '1826', 'REMEDIOS DE ESCALADA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(653, '1827', 'INGENIERO BUDGE LOMAS DE ZAMORA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(654, '1828', 'BANFIELD , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(655, '1829', 'VILLA FIORITO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(656, '1832', 'LOMAS DE ZAMORA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(657, '1833', 'TURDERA LOMAS DE ZAMORA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(658, '1834', 'TEMPERLEY , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(659, '1836', 'LLAVALLOL LOMAS DE ZAMORA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(660, '1837', 'SOURIGUES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(661, '1838', 'LUIS GUILLON , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(662, '1839', '9 DE ABRIL ESTEBAN ECHEVERRIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(663, '1840', 'EZPELETA OESTE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(664, '1842', 'MONTE GRANDE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(665, '1844', 'SAN JOSE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(666, '1845', 'JOSE MARMOL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(667, '1846', 'ADROGUE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(668, '1847', 'RAFAEL CALZADA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(669, '1848', 'MINISTRO RIVADAVIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(670, '1849', 'CLAYPOLE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(671, '1851', 'MALVINAS ARGENTINAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(672, '1852', 'BURZACO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(673, '1853', 'VILLA VATTEONE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(674, '1854', 'LONGCHAMPS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(675, '1855', 'VILLA LA FLORIDA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(676, '1856', 'GLEW , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(677, '1858', 'LA BICHA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(678, '1862', 'GUERNICA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(679, '1864', 'ALEJANDRO KORN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(680, '1865', 'SAN VICENTE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(681, '1868', 'PIÑEYRO - AVELLANEDA AVELLANEDA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(682, '1869', 'GERLI', 'AR', NULL, NULL),
(683, '1870', 'AVELLANEDA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(684, '1871', 'DOCK SUD , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(685, '1872', 'SARANDI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(686, '1873', 'AVELLANEDA AVELLANEDA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(687, '1874', 'VILLA DOMINICO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(688, '1875', 'WILDE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(689, '1876', 'BERNAL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(690, '1877', 'DON BOSCO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(691, '1878', 'QUILMES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(692, '1879', 'QUILMES OESTE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(693, '1880', 'BERAZATEGUI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(694, '1881', 'SAN FRANCISCO SOLANO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(695, '1882', 'EZPELETA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(696, '1883', 'BERNAL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(697, '1884', 'BERAZATEGUI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(698, '1885', 'HUDSON , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(699, '1886', 'RANELAGH , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(700, '1887', 'FLORENCIO VARELA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(701, '1888', 'FLORENCIO VARELA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(702, '1889', 'BOSQUES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(703, '1890', 'JUAN M. GUTIERREZ - BERAZATEGUI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(704, '1891', 'INGENIERO ALLAN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(705, '1893', 'CENTRO AGRICOLA EL PATO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(706, '1894', 'VILLA ELISA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(707, '1895', 'ARTURO SEGUI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(708, '1896', 'CITY BELL LA PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(709, '1897', 'MANUEL B. GONNET , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(710, '1900', 'LA PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(711, '1901', 'RINGUELET , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(712, '1902', 'LA PLATA LA PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(713, '1903', 'MELCHOR ROMERO, LA PLATA LA PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(714, '1904', 'LA PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(715, '1905', 'JOSE FERRARI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(716, '1906', 'TOLOSA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(717, '1907', 'EL CARMEN ,PARTIDO LA PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(718, '1909', 'ARANA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(719, '1910', 'LOS HORNOS - LA PLATA', 'AR', NULL, NULL),
(720, '1911', 'BARTOLOME BAVIO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(721, '1912', 'LA PLATA LA PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(722, '1913', 'MAGDALENA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(723, '1914', 'LA PLATA LA PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(724, '1915', 'ARBUCO ,DESVIO FCGR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(725, '1917', 'VERONICA - PUNTA INDIO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(726, '1919', 'BASE AERONAVAL DE PUNTA INDIO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(727, '1921', 'PIPINAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(728, '1923', 'BERISSO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(729, '1925', 'ENSENADA LA PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(730, '1927', 'ESCUELA NAVAL MILITAR RIO SANTIAGO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(731, '1929', 'BASE NAVAL RIO SANTIAGO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(732, '1931', 'BALNEARIO PUNTA LARA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(733, '1932', 'CABA C.A.B.A. C.A.B.A.', 'AR', NULL, NULL),
(734, '1978', 'CANCHA DEL POLLO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(735, '1980', 'CORONEL BRANDSEN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(736, '1981', 'GOBERNADOR OBLIGADO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(737, '1983', 'GOMEZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(738, '1984', 'DOMSELAAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(739, '1986', 'JEPPENER , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(740, '1987', 'RANCHOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(741, '2000', 'ROSARIO', 'AR', NULL, NULL),
(742, '2001', 'ROSARIO - SANTA FE', 'AR', NULL, NULL),
(743, '2002', 'ROSARIO', 'AR', NULL, NULL),
(744, '2003', 'ROSARIO', 'AR', NULL, NULL),
(745, '2004', 'ROSARIO', 'AR', NULL, NULL),
(746, '2005', 'ROSARIO', 'AR', NULL, NULL),
(747, '2006', 'ROSARIO', 'AR', NULL, NULL),
(748, '2007', 'ROSARIO', 'AR', NULL, NULL),
(749, '2008', 'ROSARIO', 'AR', NULL, NULL),
(750, '2009', 'ROSARIO', 'AR', NULL, NULL),
(751, '2010', 'ROSARIO', 'AR', NULL, NULL),
(752, '2011', 'ROSARIO', 'AR', NULL, NULL),
(753, '2012', 'ROSARIO', 'AR', NULL, NULL),
(754, '2013', 'ROSARIO', 'AR', NULL, NULL),
(755, '2100', 'CHARIGUE', 'AR', NULL, NULL),
(756, '2101', 'ALBARELLOS', 'AR', NULL, NULL),
(757, '2103', 'COLONIA ESCRIBANO', 'AR', NULL, NULL),
(758, '2105', 'URANGA', 'AR', NULL, NULL),
(759, '2107', 'ALVAREZ', 'AR', NULL, NULL),
(760, '2109', 'ACEBAL', 'AR', NULL, NULL),
(761, '2110', 'SANTA FE', 'AR', NULL, NULL),
(762, '2111', 'SANTA TERESA', 'AR', NULL, NULL),
(763, '2113', 'PEYRANO', 'AR', NULL, NULL),
(764, '2115', 'ALCORTA - SANTA FE', 'AR', NULL, NULL),
(765, '2117', 'ALCORTA, DEPTO. CONSTITUCION', 'AR', NULL, NULL),
(766, '2119', 'ARMINDA', 'AR', NULL, NULL),
(767, '2121', 'PEREZ', 'AR', NULL, NULL),
(768, '2123', 'CORONEL ARNOLD', 'AR', NULL, NULL),
(769, '2124', 'VILLA GOBERNADOR GALVEZ', 'AR', NULL, NULL),
(770, '2126', 'ALVEAR', 'AR', NULL, NULL),
(771, '2128', 'ARROYO SECO', 'AR', NULL, NULL),
(772, '2130', 'ALVEAR', 'AR', NULL, NULL),
(773, '2132', 'FUNES', 'AR', NULL, NULL),
(774, '2134', 'ROLDAN', 'AR', NULL, NULL),
(775, '2136', 'SAN GERONIMO', 'AR', NULL, NULL),
(776, '2138', 'CARCARAÑA', 'AR', NULL, NULL),
(777, '2142', 'IBERLUCEA', 'AR', NULL, NULL),
(778, '2143', 'IBARLUCEA', 'AR', NULL, NULL),
(779, '2144', 'TOTORAS', 'AR', NULL, NULL),
(780, '2145', 'MARIA JUANA', 'AR', NULL, NULL),
(781, '2146', 'SAN GENARO', 'AR', NULL, NULL);
INSERT INTO `GLO_POSTAL_CODE` (`POSTAL_ID`, `POSTAL_CODE`, `DESCR`, `COUNTRY`, `DISABLED`, `DISABLED_DT`) VALUES
(782, '2147', 'SAN GENARO NORTE', 'AR', NULL, NULL),
(783, '2148', 'CENTENO', 'AR', NULL, NULL),
(784, '2152', 'GRANADERO BAIGORRIA', 'AR', NULL, NULL),
(785, '2154', 'CAPITAN BERMUDEZ', 'AR', NULL, NULL),
(786, '2156', 'FRAY LUIS BELTRAN', 'AR', NULL, NULL),
(787, '2170', 'CASILDA', 'AR', NULL, NULL),
(788, '2173', 'CHABAS', 'AR', NULL, NULL),
(789, '2174', 'SANFORD', 'AR', NULL, NULL),
(790, '2175', 'BARLETT', 'AR', NULL, NULL),
(791, '2177', 'BIGAND', 'AR', NULL, NULL),
(792, '2179', 'BOMBAL', 'AR', NULL, NULL),
(793, '2181', 'LOS MOLINOS', 'AR', NULL, NULL),
(794, '2183', 'AREQUITO', 'AR', NULL, NULL),
(795, '2185', 'SAN JOSE DE LA ESQUINA', 'AR', NULL, NULL),
(796, '2187', 'ARTEAGA', 'AR', NULL, NULL),
(797, '2189', 'CRUZ ALTA CORDOBA CORDOBA', 'AR', NULL, NULL),
(798, '2200', 'SAN LORENZO', 'AR', NULL, NULL),
(799, '2201', 'RICARDONE', 'AR', NULL, NULL),
(800, '2202', 'PUERTO GENERAL SAN MARTIN', 'AR', NULL, NULL),
(801, '2204', 'JESUS MARIA', 'AR', NULL, NULL),
(802, '2206', 'OLIVEROS', 'AR', NULL, NULL),
(803, '2208', 'GABOTO', 'AR', NULL, NULL),
(804, '2209', 'MACIEL', 'AR', NULL, NULL),
(805, '2212', 'CAMPO GALLOSO', 'AR', NULL, NULL),
(806, '2214', 'ALDAO', 'AR', NULL, NULL),
(807, '2215', 'PUEBLO ANDINO', 'AR', NULL, NULL),
(808, '2216', 'CAMPO RAFFO', 'AR', NULL, NULL),
(809, '2218', 'CARRIZALES', 'AR', NULL, NULL),
(810, '2222', 'CAMPO MANSILLA', 'AR', NULL, NULL),
(811, '2240', 'CORONDA', 'AR', NULL, NULL),
(812, '2241', 'LARRECHEA, DEPTO. SAN JERONIMO', 'AR', NULL, NULL),
(813, '2242', 'ARIJON', 'AR', NULL, NULL),
(814, '2246', 'BARRANCAS', 'AR', NULL, NULL),
(815, '2248', 'BERNARDO DE IRIGOYEN', 'AR', NULL, NULL),
(816, '2252', 'GALVEZ', 'AR', NULL, NULL),
(817, '2253', 'CAMPO GIMENEZ', 'AR', NULL, NULL),
(818, '2255', 'CAMPO RODRIGUEZ', 'AR', NULL, NULL),
(819, '2257', 'COLONIA BELGRANO', 'AR', NULL, NULL),
(820, '2258', 'SANTA CLARA DE BUENA VISTA', 'AR', NULL, NULL),
(821, '2300', 'RAFAELA', 'AR', NULL, NULL),
(822, '2301', 'CASTELLANOS', 'AR', NULL, NULL),
(823, '2303', 'ANGELICA', 'AR', NULL, NULL),
(824, '2305', 'LEHMANN', 'AR', NULL, NULL),
(825, '2307', 'ATALIVA', 'AR', NULL, NULL),
(826, '2309', 'HUMBERTO PRIMERO', 'AR', NULL, NULL),
(827, '2311', 'ADOLFO ALSINA', 'AR', NULL, NULL),
(828, '2313', 'COLONIA BERLIN', 'AR', NULL, NULL),
(829, '2315', 'ESTACION SAGUIER', 'AR', NULL, NULL),
(830, '2317', 'CASTELLANOS', 'AR', NULL, NULL),
(831, '2318', 'AURELIA', 'AR', NULL, NULL),
(832, '2322', 'SUNCHALES', 'AR', NULL, NULL),
(833, '2324', 'COLONIA TACURALES', 'AR', NULL, NULL),
(834, '2326', 'BEALISTOCK', 'AR', NULL, NULL),
(835, '2340', 'CERES', 'AR', NULL, NULL),
(836, '2341', 'AROMITO CORDOBA', 'AR', NULL, NULL),
(837, '2342', 'CAMPO EL MATACO', 'AR', NULL, NULL),
(838, '2344', 'ARRUFO', 'AR', NULL, NULL),
(839, '2345', 'CAMPO BOTTO', 'AR', NULL, NULL),
(840, '2347', 'SAN GUILLERMO', 'AR', NULL, NULL),
(841, '2349', 'SUARDI', 'AR', NULL, NULL),
(842, '2352', 'HERSILIA', 'AR', NULL, NULL),
(843, '2354', 'ARGENTINA, DEPTO. AGUIRRE', 'AR', NULL, NULL),
(844, '2356', 'PINTO (VILLA GENERAL MITRE)', 'AR', NULL, NULL),
(845, '2357', 'COLONIA SANTA ROSA AGUIRRE', 'AR', NULL, NULL),
(846, '2400', 'SAN FRANCISCO CORDOBA CORDOBA', 'AR', NULL, NULL),
(847, '2401', 'PLAZA SAN FRANCISCO CORDOBA', 'AR', NULL, NULL),
(848, '2403', 'BAUER Y SIGEL', 'AR', NULL, NULL),
(849, '2405', 'SANTA CLARA DE SAGUIER', 'AR', NULL, NULL),
(850, '2407', 'CAMPO CLUCELLAS', 'AR', NULL, NULL),
(851, '2409', 'ESTRADA', 'AR', NULL, NULL),
(852, '2411', 'COLONIA SANTA RITA, LUXARDO, S.JUST CORDOBA', 'AR', NULL, NULL),
(853, '2413', 'FREYRE CORDOBA CORDOBA', 'AR', NULL, NULL),
(854, '2415', 'CAPILLA SANTA ROSA CORDOBA', 'AR', NULL, NULL),
(855, '2417', 'ALTOS DE CHIPION CORDOBA', 'AR', NULL, NULL),
(856, '2419', 'BRINKMANN CORDOBA', 'AR', NULL, NULL),
(857, '2421', 'MONTEROS CORDOBA CORDOBA', 'AR', NULL, NULL),
(858, '2423', 'CAMPO CALVO CORDOBA', 'AR', NULL, NULL),
(859, '2424', 'DEVOTO CORDOBA CORDOBA', 'AR', NULL, NULL),
(860, '2426', 'CAMPO BOERO CORDOBA', 'AR', NULL, NULL),
(861, '2428', 'COLONIA DEL BANCO NACION CORDOBA', 'AR', NULL, NULL),
(862, '2432', 'EL TIO CORDOBA CORDOBA', 'AR', NULL, NULL),
(863, '2433', 'COLONIA POZO DEL CHAJA CORDOBA', 'AR', NULL, NULL),
(864, '2434', 'ARROYITO CORDOBA', 'AR', NULL, NULL),
(865, '2435', 'COLONIA COYUNDA CORDOBA', 'AR', NULL, NULL),
(866, '2436', 'TRANSITO CORDOBA CORDOBA', 'AR', NULL, NULL),
(867, '2438', 'FRONTERA', 'AR', NULL, NULL),
(868, '2440', 'SASTRE', 'AR', NULL, NULL),
(869, '2441', 'CRISPI', 'AR', NULL, NULL),
(870, '2443', 'COLONIA MARGARITA', 'AR', NULL, NULL),
(871, '2445', 'MARIA JUANA', 'AR', NULL, NULL),
(872, '2447', 'SAN VICENTE', 'AR', NULL, NULL),
(873, '2449', 'AVENA', 'AR', NULL, NULL),
(874, '2451', 'SAN JORGE', 'AR', NULL, NULL),
(875, '2452', 'SAN JORGE', 'AR', NULL, NULL),
(876, '2453', 'CARLOS PELLEGRINI', 'AR', NULL, NULL),
(877, '2454', 'CAÑADA ROSQUIN', 'AR', NULL, NULL),
(878, '2456', 'ESMERALDA', 'AR', NULL, NULL),
(879, '2471', 'SALTO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(880, '2500', 'CAÑADA DE GOMEZ', 'AR', NULL, NULL),
(881, '2501', 'BERRETTA', 'AR', NULL, NULL),
(882, '2503', 'VILLA ELOISA', 'AR', NULL, NULL),
(883, '2505', 'LAS PAREJAS', 'AR', NULL, NULL),
(884, '2506', 'CORREA', 'AR', NULL, NULL),
(885, '2508', 'ARMSTRONG', 'AR', NULL, NULL),
(886, '2512', 'TORTUGAS', 'AR', NULL, NULL),
(887, '2520', 'LAS ROSAS', 'AR', NULL, NULL),
(888, '2521', 'MONTES DE OCA', 'AR', NULL, NULL),
(889, '2523', 'BOUQUET', 'AR', NULL, NULL),
(890, '2525', 'SAIRA CORDOBA CORDOBA', 'AR', NULL, NULL),
(891, '2527', 'MARIA SUSANA', 'AR', NULL, NULL),
(892, '2529', 'PIAMONTE', 'AR', NULL, NULL),
(893, '2531', 'LANDETA', 'AR', NULL, NULL),
(894, '2533', 'LOS CARDOS', 'AR', NULL, NULL),
(895, '2535', 'EL TREBOL', 'AR', NULL, NULL),
(896, '2550', 'BELL VILLE CORDOBA CORDOBA', 'AR', NULL, NULL),
(897, '2551', '4 CAMINOS CORDOBA', 'AR', NULL, NULL),
(898, '2553', 'JUSTINIANO POSSE CORDOBA', 'AR', NULL, NULL),
(899, '2555', 'CAMPO GENERAL PAZ CORDOBA', 'AR', NULL, NULL),
(900, '2557', 'IDIAZABAL CORDOBA', 'AR', NULL, NULL),
(901, '2559', 'SAN ANTONIO DE LITIN CORDOBA CORDOBA', 'AR', NULL, NULL),
(902, '2561', 'CHILIBROSTE CORDOBA', 'AR', NULL, NULL),
(903, '2563', 'EL OVERO CORDOBA', 'AR', NULL, NULL),
(904, '2564', 'MONTE LEÑA CORDOBA', 'AR', NULL, NULL),
(905, '2566', 'SAN MARCOS CORDOBA', 'AR', NULL, NULL),
(906, '2568', 'LAS LAGUNITAS CORDOBA', 'AR', NULL, NULL),
(907, '2572', 'BALLESTEROS SUD CORDOBA CORDOBA', 'AR', NULL, NULL),
(908, '2580', 'MARCOS JUAREZ CORDOBA CORDOBA', 'AR', NULL, NULL),
(909, '2581', 'COLONIA 25, LOS SURGENTES CORDOBA', 'AR', NULL, NULL),
(910, '2583', 'GENERAL BALDISSERA CORDOBA', 'AR', NULL, NULL),
(911, '2585', 'CAMILO ALDAO CORDOBA', 'AR', NULL, NULL),
(912, '2587', 'INRIVILLE CORDOBA CORDOBA', 'AR', NULL, NULL),
(913, '2589', 'MONTE BUEY CORDOBA', 'AR', NULL, NULL),
(914, '2592', 'GENERAL ROCA CORDOBA CORDOBA', 'AR', NULL, NULL),
(915, '2594', 'LEONES CORDOBA CORDOBA', 'AR', NULL, NULL),
(916, '2600', 'VENADO TUERTO', 'AR', NULL, NULL),
(917, '2601', 'MURPHY', 'AR', NULL, NULL),
(918, '2603', 'CHAPUY', 'AR', NULL, NULL),
(919, '2605', 'SANTA ISABEL', 'AR', NULL, NULL),
(920, '2607', 'VILLA CAÑAS', 'AR', NULL, NULL),
(921, '2609', 'COLONIA MORGAN', 'AR', NULL, NULL),
(922, '2611', 'ESTACION CHRISTOPHERSEN', 'AR', NULL, NULL),
(923, '2613', 'SAN GREGORIO', 'AR', NULL, NULL),
(924, '2615', 'LA GAMA', 'AR', NULL, NULL),
(925, '2617', 'SANCTI SPIRITU', 'AR', NULL, NULL),
(926, '2618', 'CARMEN', 'AR', NULL, NULL),
(927, '2619', 'KILOMETRO 57 CORDOBA', 'AR', NULL, NULL),
(928, '2622', 'MAGGIOLO', 'AR', NULL, NULL),
(929, '2624', 'ARIAS CORDOBA', 'AR', NULL, NULL),
(930, '2625', 'CAVANAGH CORDOBA', 'AR', NULL, NULL),
(931, '2627', 'GUATIMOZIN CORDOBA', 'AR', NULL, NULL),
(932, '2630', 'FIRMAT', 'AR', NULL, NULL),
(933, '2631', 'MIGUEL TORRES', 'AR', NULL, NULL),
(934, '2633', 'CHOVET', 'AR', NULL, NULL),
(935, '2635', 'CAÑADA DEL UCLE', 'AR', NULL, NULL),
(936, '2637', 'LOS QUIRQUINCHOS', 'AR', NULL, NULL),
(937, '2639', 'BERABEVU', 'AR', NULL, NULL),
(938, '2640', 'GODEKEN', 'AR', NULL, NULL),
(939, '2643', 'CHAÑAR LADEADO', 'AR', NULL, NULL),
(940, '2645', 'CORRAL DE BUSTOS CORDOBA CORDOBA', 'AR', NULL, NULL),
(941, '2650', 'CANALS CORDOBA', 'AR', NULL, NULL),
(942, '2651', 'ALDEA SANTA MARIA CORDOBA', 'AR', NULL, NULL),
(943, '2655', 'WENCESLAO ESCALANTE CORDOBA', 'AR', NULL, NULL),
(944, '2657', 'LABORDE CORDOBA', 'AR', NULL, NULL),
(945, '2659', 'MONTE MAIZ CORDOBA CORDOBA', 'AR', NULL, NULL),
(946, '2661', 'ISLA VERDE CORDOBA CORDOBA', 'AR', NULL, NULL),
(947, '2662', 'ALEJO LEDESMA CORDOBA', 'AR', NULL, NULL),
(948, '2664', 'BENJAMIN GOULD CORDOBA', 'AR', NULL, NULL),
(949, '2670', 'LA CARLOTA CORDOBA CORDOBA', 'AR', NULL, NULL),
(950, '2671', 'ASSUNTA CORDOBA', 'AR', NULL, NULL),
(951, '2675', 'CHAZON CORDOBA', 'AR', NULL, NULL),
(952, '2677', 'UCACHA CORDOBA', 'AR', NULL, NULL),
(953, '2679', 'PASCANAS CORDOBA CORDOBA', 'AR', NULL, NULL),
(954, '2681', 'ETRURIA CORDOBA', 'AR', NULL, NULL),
(955, '2684', 'COLONIA MAIPU CORDOBA', 'AR', NULL, NULL),
(956, '2686', 'ALEJANDRO ROCA CORDOBA CORDOBA', 'AR', NULL, NULL),
(957, '2700', 'PERGAMINO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(958, '2701', 'AGUAS CORRIENTES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(959, '2702', 'PERGAMINO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(960, '2703', 'CARABELAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(961, '2705', 'ROJAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(962, '2707', '4 DE NOVIEMBRE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(963, '2709', 'LOS INDIOS ,PTDO. ROJAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(964, '2711', 'ALMACEN PIATTI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(965, '2713', 'MANUEL OCAMPO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(966, '2715', 'EL SOCORRO PERGAMINO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(967, '2717', 'GUERRICO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(968, '2718', 'LIERRA ADJEMIRO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(969, '2720', 'COLON , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(970, '2721', 'EL ARBOLITO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(971, '2722', 'WHEELWRIGHT', 'AR', NULL, NULL),
(972, '2723', 'JUNCAL', 'AR', NULL, NULL),
(973, '2725', 'HUGHES', 'AR', NULL, NULL),
(974, '2726', 'LABORDEBOY', 'AR', NULL, NULL),
(975, '2728', 'BALNEARIO MELINCUE', 'AR', NULL, NULL),
(976, '2729', 'CARRERAS', 'AR', NULL, NULL),
(977, '2732', 'ELORTONDO', 'AR', NULL, NULL),
(978, '2740', 'ARRECIFES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(979, '2741', 'SALTO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(980, '2743', 'ARROYO DULCE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(981, '2745', 'GAHAN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(982, '2747', 'CORONEL ISLEÑO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(983, '2751', 'LA VIOLETA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(984, '2752', 'CAPITAN SARMIENTO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(985, '2754', 'CAMPO CRISOL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(986, '2760', 'SAN ANTONIO DE ARECO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(987, '2761', 'VILLA LIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(988, '2763', 'FLAMENCO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(989, '2764', 'DUGGAN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(990, '2800', 'ZARATE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(991, '2801', 'ALTO VERDE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(992, '2802', 'INGENIERO ROMULO OTAMENDI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(993, '2804', 'CAMPANA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(994, '2805', 'ARROYO ALELI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(995, '2806', 'LIMA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(996, '2808', 'ATUCHA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(997, '2812', 'CAPILLA DEL SEÑOR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(998, '2813', 'ARROYO DE LA CRUZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(999, '2814', 'LOS CARDALES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1000, '2820', 'GUALEGUAYCHU', 'AR', NULL, NULL),
(1001, '2821', 'GRAL. BELGRANO', 'AR', NULL, NULL),
(1002, '2822', 'GUALEGUAYCHU', 'AR', NULL, NULL),
(1003, '2823', 'VILLA PARANACITO', 'AR', NULL, NULL),
(1004, '2824', 'ALMADA', 'AR', NULL, NULL),
(1005, '2826', 'URDINARRAIN', 'AR', NULL, NULL),
(1006, '2828', 'COLONIA NUEVA MONTEVIDEO', 'AR', NULL, NULL),
(1007, '2840', 'GUALEGUAY', 'AR', NULL, NULL),
(1008, '2841', 'ALDEA ASUNCION', 'AR', NULL, NULL),
(1009, '2843', 'GALARZA', 'AR', NULL, NULL),
(1010, '2845', 'COLONIA DUPORTAL', 'AR', NULL, NULL),
(1011, '2846', 'IBICUY', 'AR', NULL, NULL),
(1012, '2848', 'KM. 340, PARADA FCGU', 'AR', NULL, NULL),
(1013, '2852', 'ALARCON', 'AR', NULL, NULL),
(1014, '2854', 'LARROQUE', 'AR', NULL, NULL),
(1015, '2900', 'SAN NICOLAS DE LOS ARROYOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1016, '2901', 'SAN NICOLAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1017, '2902', 'SAN NICOLAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1018, '2903', 'CAMPOS SALLES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1019, '2905', 'GENERAL ROJO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1020, '2907', 'CONESA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1021, '2909', 'ESTANCIAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1022, '2912', 'LA QUERENCIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1023, '2914', 'VILLA RAMALLO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1024, '2915', 'RAMALLO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1025, '2916', 'EL JUPITER , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1026, '2918', 'EMPALME VILLA CONSTITUCION', 'AR', NULL, NULL),
(1027, '2919', 'VILLA CONSTITUCION', 'AR', NULL, NULL),
(1028, '2921', 'GODOY', 'AR', NULL, NULL),
(1029, '2930', 'SAN PEDRO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1030, '2931', 'ISLA LOS LAURELES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1031, '2933', 'PEREZ MILLAN - RAMALLO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1032, '2935', 'DOYLE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1033, '2938', 'ALSINA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1034, '2942', 'BARADERO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1035, '2943', 'IRENEO PORTELA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1036, '2944', 'RIO TALA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1037, '2946', 'EL ESPINILLO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(1038, '3000', 'SANTA FE', 'AR', NULL, NULL),
(1039, '3001', 'SANTA ROSA DE CALCHINES', 'AR', NULL, NULL),
(1040, '3002', 'SANTA FE', 'AR', NULL, NULL),
(1041, '3003', 'HELVECIA', 'AR', NULL, NULL),
(1042, '3004', 'SANTA FE', 'AR', NULL, NULL),
(1043, '3005', 'SAN JAVIER', 'AR', NULL, NULL),
(1044, '3006', 'SANTA FE', 'AR', NULL, NULL),
(1045, '3007', 'EMPALME SAN CARLOS', 'AR', NULL, NULL),
(1046, '3008', 'SANTA FE', 'AR', NULL, NULL),
(1047, '3009', 'FRANCK', 'AR', NULL, NULL),
(1048, '3011', 'SAN JERONIMO NORTE', 'AR', NULL, NULL),
(1049, '3013', 'SAN CARLOS CENTRO', 'AR', NULL, NULL),
(1050, '3014', 'MONTE VERA', 'AR', NULL, NULL),
(1051, '3015', 'SAN JERONIMO NORTE', 'AR', NULL, NULL),
(1052, '3016', 'SANTO TOME', 'AR', NULL, NULL),
(1053, '3017', 'SAUCE VIEJO', 'AR', NULL, NULL),
(1054, '3018', 'CANDIOTI', 'AR', NULL, NULL),
(1055, '3020', 'LAGUNA PAIVA', 'AR', NULL, NULL),
(1056, '3021', 'CAMPO ANDINO', 'AR', NULL, NULL),
(1057, '3023', 'SARMIENTO', 'AR', NULL, NULL),
(1058, '3025', 'COLONIA CLARA', 'AR', NULL, NULL),
(1059, '3027', 'LA PELADA', 'AR', NULL, NULL),
(1060, '3029', 'ELISA', 'AR', NULL, NULL),
(1061, '3032', 'NELSON', 'AR', NULL, NULL),
(1062, '3036', 'AROMOS', 'AR', NULL, NULL),
(1063, '3038', 'CAYASTASIO', 'AR', NULL, NULL),
(1064, '3040', 'SAN JUSTO  SF', 'AR', NULL, NULL),
(1065, '3041', 'CACIQUE ARIACAIQUIN', 'AR', NULL, NULL),
(1066, '3042', 'MARCELINO ESCALADA', 'AR', NULL, NULL),
(1067, '3044', 'GDOR.CRESPO - DEPTO. SAN JUSTO -', 'AR', NULL, NULL),
(1068, '3045', 'COLONIA LA PENCA', 'AR', NULL, NULL),
(1069, '3046', 'ARRASCAETA, APEADERO FCGB', 'AR', NULL, NULL),
(1070, '3048', 'VIDELA', 'AR', NULL, NULL),
(1071, '3050', 'CALCHAQUI', 'AR', NULL, NULL),
(1072, '3051', 'ALEJANDRA', 'AR', NULL, NULL),
(1073, '3052', 'LA CRIOLLA', 'AR', NULL, NULL),
(1074, '3054', 'COLONIA LA NEGRA', 'AR', NULL, NULL),
(1075, '3056', 'ESPIN', 'AR', NULL, NULL),
(1076, '3057', 'ESTANCIA LAS GAMAS', 'AR', NULL, NULL),
(1077, '3060', 'TOSTADO', 'AR', NULL, NULL),
(1078, '3061', 'SANTA MARGARITA', 'AR', NULL, NULL),
(1079, '3062', 'CAMPO BELGRANO', 'AR', NULL, NULL),
(1080, '3064', 'BANDERA', 'AR', NULL, NULL),
(1081, '3066', 'CAMPO GARAY', 'AR', NULL, NULL),
(1082, '3070', 'SAN CRISTOBAL', 'AR', NULL, NULL),
(1083, '3071', 'AGUARA GRANDE', 'AR', NULL, NULL),
(1084, '3072', 'LA LUCILA', 'AR', NULL, NULL),
(1085, '3074', 'AGUARA', 'AR', NULL, NULL),
(1086, '3076', 'HUANQUEROS', 'AR', NULL, NULL),
(1087, '3080', 'ESPERANZA', 'AR', NULL, NULL),
(1088, '3081', 'CAVOUR', 'AR', NULL, NULL),
(1089, '3083', 'GRUTLY', 'AR', NULL, NULL),
(1090, '3085', 'PILAR', 'AR', NULL, NULL),
(1091, '3087', 'FELICIA', 'AR', NULL, NULL),
(1092, '3092', 'EMILIA', 'AR', NULL, NULL),
(1093, '3100', 'PARANA', 'AR', NULL, NULL),
(1094, '3101', 'ORO VERDE', 'AR', NULL, NULL),
(1095, '3102', 'PARANA', 'AR', NULL, NULL),
(1096, '3103', 'LIBERTADOR SAN MARTIN', 'AR', NULL, NULL),
(1097, '3104', 'PARANA', 'AR', NULL, NULL),
(1098, '3105', 'DIAMANTE', 'AR', NULL, NULL),
(1099, '3106', 'PARANA', 'AR', NULL, NULL),
(1100, '3107', 'SAN BENITO', 'AR', NULL, NULL),
(1101, '3109', 'VIALE', 'AR', NULL, NULL),
(1102, '3111', 'ALMACEN CRISTIAN SCHUBERT', 'AR', NULL, NULL),
(1103, '3112', 'COLONIA LOMA NEGRA', 'AR', NULL, NULL),
(1104, '3113', 'COLONIA CELINA', 'AR', NULL, NULL),
(1105, '3114', 'EST.GRAL. RACEDO - FEDERACION', 'AR', NULL, NULL),
(1106, '3116', 'CRESPO - ENTRE RIOS', 'AR', NULL, NULL),
(1107, '3117', 'SEGUI', 'AR', NULL, NULL),
(1108, '3118', 'CENTRO COMUNITARIO COLONIA NUEVA', 'AR', NULL, NULL),
(1109, '3122', 'COLONIA CERRITO', 'AR', NULL, NULL),
(1110, '3123', 'ALDEA SANTA MARIA', 'AR', NULL, NULL),
(1111, '3125', 'ANTONIO TOMAS', 'AR', NULL, NULL),
(1112, '3127', 'HERNANDARIAS', 'AR', NULL, NULL),
(1113, '3129', 'COLONIA HERNANDARIAS', 'AR', NULL, NULL),
(1114, '3130', 'OMBUCITO', 'AR', NULL, NULL),
(1115, '3132', 'EL PINGO', 'AR', NULL, NULL),
(1116, '3133', 'MARIA GRANDE', 'AR', NULL, NULL),
(1117, '3134', 'HASENKAMP', 'AR', NULL, NULL),
(1118, '3136', 'ALCARAZ NORTE', 'AR', NULL, NULL),
(1119, '3137', 'ALCARAZ SUD', 'AR', NULL, NULL),
(1120, '3138', 'ALCARAZ', 'AR', NULL, NULL),
(1121, '3142', 'BOVRIL', 'AR', NULL, NULL),
(1122, '3144', 'ALCARAZ 1°', 'AR', NULL, NULL),
(1123, '3150', 'NOGOYA', 'AR', NULL, NULL),
(1124, '3151', 'ANTELO', 'AR', NULL, NULL),
(1125, '3153', 'VICTORIA', 'AR', NULL, NULL),
(1126, '3155', 'COSTA DEL NOGOYA', 'AR', NULL, NULL),
(1127, '3156', 'BETBEDER', 'AR', NULL, NULL),
(1128, '3158', 'LUCAS GONZALEZ (NOGOYA)', 'AR', NULL, NULL),
(1129, '3162', 'ARANGUREN', 'AR', NULL, NULL),
(1130, '3164', 'GENERAL RAMIREZ', 'AR', NULL, NULL),
(1131, '3170', 'BASAVILBASO', 'AR', NULL, NULL),
(1132, '3172', 'ROCAMORA', 'AR', NULL, NULL),
(1133, '3174', 'ROSARIO DEL TALA', 'AR', NULL, NULL),
(1134, '3176', 'KM. 183, APEADERO FCGU', 'AR', NULL, NULL),
(1135, '3177', 'MACIA', 'AR', NULL, NULL),
(1136, '3180', 'FEDERAL', 'AR', NULL, NULL),
(1137, '3181', 'ARROYO MOREIRA', 'AR', NULL, NULL),
(1138, '3183', 'ALBARIÑO', 'AR', NULL, NULL),
(1139, '3185', 'ARROYO GARAY', 'AR', NULL, NULL),
(1140, '3187', 'SAN JOSE DE FELICIANO', 'AR', NULL, NULL),
(1141, '3188', 'ALDEA SAN ISIDRO', 'AR', NULL, NULL),
(1142, '3190', 'LA PAZ', 'AR', NULL, NULL),
(1143, '3191', 'ARROYO CEIBO', 'AR', NULL, NULL),
(1144, '3192', 'SANTA ELENA', 'AR', NULL, NULL),
(1145, '3194', '3 BOCAS,GUAYQUIRARO, DEPTO. ESQUIN', 'AR', NULL, NULL),
(1146, '3196', 'ESQUINA', 'AR', NULL, NULL),
(1147, '3197', 'ABRA GUAZU', 'AR', NULL, NULL),
(1148, '3199', 'LOS LAURELES, DEPTO. ESQUINA', 'AR', NULL, NULL),
(1149, '3200', 'CONCORDIA', 'AR', NULL, NULL),
(1150, '3201', 'COLONIA ADELA', 'AR', NULL, NULL),
(1151, '3202', 'CONCORDIA', 'AR', NULL, NULL),
(1152, '3203', 'PEDERNAL', 'AR', NULL, NULL),
(1153, '3204', 'AYUI, PARADA EMBARCADERO FCGU', 'AR', NULL, NULL),
(1154, '3206', 'FEDERACION', 'AR', NULL, NULL),
(1155, '3208', 'COLONIA ENSANCHE SAUCE', 'AR', NULL, NULL),
(1156, '3212', 'ARROYO EL MOCHO', 'AR', NULL, NULL),
(1157, '3214', 'ESTACION YERUA', 'AR', NULL, NULL),
(1158, '3216', 'GENERAL CAMPOS', 'AR', NULL, NULL),
(1159, '3218', 'SAN SALVADOR', 'AR', NULL, NULL),
(1160, '3220', 'MONTE CASEROS', 'AR', NULL, NULL),
(1161, '3222', 'CAMBACUA', 'AR', NULL, NULL),
(1162, '3224', 'COLONIA LIBERTAD', 'AR', NULL, NULL),
(1163, '3226', 'MOCORETA', 'AR', NULL, NULL),
(1164, '3228', 'CHAJARI', 'AR', NULL, NULL),
(1165, '3229', 'VILLA DEL ROSARIO', 'AR', NULL, NULL),
(1166, '3230', 'PASO DE LOS LIBRES', 'AR', NULL, NULL),
(1167, '3231', 'COLONIA AROCENA INA', 'AR', NULL, NULL),
(1168, '3232', 'YAPEYU', 'AR', NULL, NULL),
(1169, '3234', 'PASO DE LOS LIBRES', 'AR', NULL, NULL),
(1170, '3240', 'VILLAGUAY', 'AR', NULL, NULL),
(1171, '3241', 'COLONIA VILLAGUYCITO', 'AR', NULL, NULL),
(1172, '3244', 'COLONIA BELGA AMERICANA', 'AR', NULL, NULL),
(1173, '3246', 'ACHIRAS', 'AR', NULL, NULL),
(1174, '3248', 'CARAGUATA', 'AR', NULL, NULL),
(1175, '3252', 'ALDEA SAN JORGE', 'AR', NULL, NULL),
(1176, '3254', 'COLONIA LA BLANQUITA', 'AR', NULL, NULL),
(1177, '3260', 'CONCEPCION DEL URUGUAY', 'AR', NULL, NULL),
(1178, '3261', 'COLONIA ELIA', 'AR', NULL, NULL),
(1179, '3262', 'CASEROS', 'AR', NULL, NULL),
(1180, '3263', 'PRONUNCIAMIENTO', 'AR', NULL, NULL),
(1181, '3264', 'CONCEPCION DEL URUGUAY', 'AR', NULL, NULL),
(1182, '3265', 'VILLA ELISA', 'AR', NULL, NULL),
(1183, '3267', 'CAÑADA DE LAS OVEJAS', 'AR', NULL, NULL),
(1184, '3269', 'ARROYO BARU', 'AR', NULL, NULL),
(1185, '3272', 'ESTANCIA BELLA VISTA', 'AR', NULL, NULL),
(1186, '3280', 'COLON', 'AR', NULL, NULL),
(1187, '3281', 'CALERA', 'AR', NULL, NULL),
(1188, '3282', 'EJIDO COLON', 'AR', NULL, NULL),
(1189, '3283', 'SAN JOSE', 'AR', NULL, NULL),
(1190, '3285', 'JUAN JORGE', 'AR', NULL, NULL),
(1191, '3286', 'BERDUC', 'AR', NULL, NULL),
(1192, '3287', 'ARROYO CONCEPCION', 'AR', NULL, NULL),
(1193, '3300', 'POSADAS', 'AR', NULL, NULL),
(1194, '3301', 'POSADAS', 'AR', NULL, NULL),
(1195, '3302', 'ITUZAINGO', 'AR', NULL, NULL),
(1196, '3303', 'POSADAS', 'AR', NULL, NULL),
(1197, '3304', 'GARUPA', 'AR', NULL, NULL),
(1198, '3306', 'SAN JOSE', 'AR', NULL, NULL),
(1199, '3307', 'SAN JOSE', 'AR', NULL, NULL),
(1200, '3308', 'CANDELARIA', 'AR', NULL, NULL),
(1201, '3309', 'ARROYO TOMAS', 'AR', NULL, NULL),
(1202, '3310', 'BRIGADIER GRAL J. M. DE PUEYRREDON', 'AR', NULL, NULL),
(1203, '3311', 'ARROYO ISABEL', 'AR', NULL, NULL),
(1204, '3313', 'CERRO AZUL', 'AR', NULL, NULL),
(1205, '3315', 'LEANDRO N. ALEM', 'AR', NULL, NULL),
(1206, '3316', 'SANTA ANA', 'AR', NULL, NULL),
(1207, '3317', 'ALMAFUERTE', 'AR', NULL, NULL),
(1208, '3318', 'BONPLAND NORTE', 'AR', NULL, NULL),
(1209, '3322', 'APARICIO CUE', 'AR', NULL, NULL),
(1210, '3324', 'GOBERNADOR ROCA', 'AR', NULL, NULL),
(1211, '3326', 'COLONIA LEIVA', 'AR', NULL, NULL),
(1212, '3327', 'COLONIA CORPUS', 'AR', NULL, NULL),
(1213, '3328', 'JARDIN AMERICA', 'AR', NULL, NULL),
(1214, '3330', 'RUIZ DE MONTOYA - B°DON LORENZO', 'AR', NULL, NULL),
(1215, '3332', 'CAPIOVI', 'AR', NULL, NULL),
(1216, '3334', 'PUERTO RICO', 'AR', NULL, NULL),
(1217, '3337', 'DOS DE MAYO NUCLEO II', 'AR', NULL, NULL),
(1218, '3340', 'SANTO TOME', 'AR', NULL, NULL),
(1219, '3342', 'GOB.ING. VAL.VIRASORO - SANTO TOME', 'AR', NULL, NULL),
(1220, '3344', 'ALVEAR', 'AR', NULL, NULL),
(1221, '3346', 'LA CRUZ', 'AR', NULL, NULL),
(1222, '3350', 'APOSTOLES', 'AR', NULL, NULL),
(1223, '3351', 'GARRUCHOS', 'AR', NULL, NULL),
(1224, '3352', 'SAN PEDRO', 'AR', NULL, NULL),
(1225, '3353', 'ARROYO SANTA MARIA', 'AR', NULL, NULL),
(1226, '3355', 'CONCEPCION DE LA SIERRA', 'AR', NULL, NULL),
(1227, '3356', 'SAN VICENTE', 'AR', NULL, NULL),
(1228, '3357', 'SAN JAVIER', 'AR', NULL, NULL),
(1229, '3358', 'COLONIA LIEBIG', 'AR', NULL, NULL),
(1230, '3360', 'OBERA', 'AR', NULL, NULL),
(1231, '3361', 'OBERA', 'AR', NULL, NULL),
(1232, '3362', 'CAMPO GRANDE', 'AR', NULL, NULL),
(1233, '3363', 'ALBA POSSE', 'AR', NULL, NULL),
(1234, '3364', 'SAN VICENTE', 'AR', NULL, NULL),
(1235, '3365', 'OBERA', 'AR', NULL, NULL),
(1236, '3366', 'SAN ANTONIO', 'AR', NULL, NULL),
(1237, '3370', 'PUERTO IGUAZU', 'AR', NULL, NULL),
(1238, '3371', 'CABURE I', 'AR', NULL, NULL),
(1239, '3372', 'CATARATAS DEL IGUAZU', 'AR', NULL, NULL),
(1240, '3374', 'PTO.IGUAZU', 'AR', NULL, NULL),
(1241, '3376', 'COLONIA WANDA', 'AR', NULL, NULL),
(1242, '3377', 'SANTA RITA', 'AR', NULL, NULL),
(1243, '3378', 'PUERTO ESPERANZA', 'AR', NULL, NULL),
(1244, '3380', 'ELDORADO', 'AR', NULL, NULL),
(1245, '3381', 'PUERTO PIRAY', 'AR', NULL, NULL),
(1246, '3382', 'COLONIA VICTORIA', 'AR', NULL, NULL),
(1247, '3384', 'DEPTO. MONTECARLO', 'AR', NULL, NULL),
(1248, '3385', 'COMANDANTE ANDRESITO', 'AR', NULL, NULL),
(1249, '3386', 'COLONIA CARAGUATAY', 'AR', NULL, NULL),
(1250, '3400', 'CORRIENTES', 'AR', NULL, NULL),
(1251, '3401', 'ARROYO PELON', 'AR', NULL, NULL),
(1252, '3402', 'CORRIENTES', 'AR', NULL, NULL),
(1253, '3403', 'SAN LUIS DEL PALMAR', 'AR', NULL, NULL),
(1254, '3405', 'ALGARROBAL,PUISOYE,DTO. GRAL. PAZ', 'AR', NULL, NULL),
(1255, '3407', 'NTRA SRA DEL ROS DE CAA CATI', 'AR', NULL, NULL),
(1256, '3408', 'CORRIENTES', 'AR', NULL, NULL),
(1257, '3409', 'ARROYO SAN JUAN', 'AR', NULL, NULL),
(1258, '3410', 'CORRIENTES', 'AR', NULL, NULL),
(1259, '3412', 'SAN COSME', 'AR', NULL, NULL),
(1260, '3414', 'ABRA, ITATI, DEPTO. ITATI', 'AR', NULL, NULL),
(1261, '3416', 'RIACHUELO', 'AR', NULL, NULL),
(1262, '3418', 'BERNACHEA', 'AR', NULL, NULL),
(1263, '3420', 'SALADAS', 'AR', NULL, NULL),
(1264, '3421', 'BAJO GUAZU', 'AR', NULL, NULL),
(1265, '3423', '3 HERMANAS', 'AR', NULL, NULL),
(1266, '3425', 'COSTA GRANDE,LOMA ALTA,DTO.EMPEDRAD', 'AR', NULL, NULL),
(1267, '3427', ' DEPTO. MBURUCUY ', 'AR', NULL, NULL),
(1268, '3428', 'ESTACION SALADAS', 'AR', NULL, NULL),
(1269, '3432', 'BELLA VISTA', 'AR', NULL, NULL),
(1270, '3433', 'CARRIZAL NORTE', 'AR', NULL, NULL),
(1271, '3440', 'SANTA LUCIA', 'AR', NULL, NULL),
(1272, '3441', 'ALGARROBO', 'AR', NULL, NULL),
(1273, '3443', 'COLONIA MENDEZ BAR', 'AR', NULL, NULL),
(1274, '3445', '9 DE JULIO', 'AR', NULL, NULL),
(1275, '3446', 'ARMONIA', 'AR', NULL, NULL),
(1276, '3448', 'SAN ROQUE', 'AR', NULL, NULL),
(1277, '3449', 'BOLICHE LATA', 'AR', NULL, NULL),
(1278, '3450', 'GOYA', 'AR', NULL, NULL),
(1279, '3451', 'BATELITO', 'AR', NULL, NULL),
(1280, '3453', 'IFRAN', 'AR', NULL, NULL),
(1281, '3454', '3 BOCAS,BUENA ESPERANZA,DEPTO. GOTA', 'AR', NULL, NULL),
(1282, '3460', 'CURUZU CUATIA', 'AR', NULL, NULL),
(1283, '3461', 'ABO NEZU', 'AR', NULL, NULL),
(1284, '3463', 'SAUCE', 'AR', NULL, NULL),
(1285, '3465', 'ARROYO CASCO', 'AR', NULL, NULL),
(1286, '3466', 'ABALO', 'AR', NULL, NULL),
(1287, '3470', 'MERCEDES', 'AR', NULL, NULL),
(1288, '3471', 'ALEN-CUE', 'AR', NULL, NULL),
(1289, '3472', 'CAA GUAZU', 'AR', NULL, NULL),
(1290, '3474', 'CHAVARRIA', 'AR', NULL, NULL),
(1291, '3476', 'MARIANO I. LOZA', 'AR', NULL, NULL),
(1292, '3480', 'ALGARROBAL,ITA IBATE,DTO. GRAL. PAZ', 'AR', NULL, NULL),
(1293, '3481', 'ANGOSTURA', 'AR', NULL, NULL),
(1294, '3483', 'ARROYO BALMACEDA', 'AR', NULL, NULL),
(1295, '3485', 'SAN MIGUEL', 'AR', NULL, NULL),
(1296, '3486', 'VILLA OLIVARI', 'AR', NULL, NULL),
(1297, '3487', 'PUESTO ISLA', 'AR', NULL, NULL),
(1298, '3495', 'CAFARREÑO', 'AR', NULL, NULL),
(1299, '3500', 'RESISTENCIA CHACO CHACO', 'AR', NULL, NULL),
(1300, '3501', 'CAMPO DE GALNASI CHACO', 'AR', NULL, NULL),
(1301, '3502', 'RESISTENCIA CHACO CHACO', 'AR', NULL, NULL),
(1302, '3503', 'BARRANQUERAS CHACO', 'AR', NULL, NULL),
(1303, '3504', 'RESISTENCIA - CHACO CHACO CHACO', 'AR', NULL, NULL),
(1304, '3505', 'MARGARITA BELEN CHACO CHACO', 'AR', NULL, NULL),
(1305, '3506', 'RESISTENCIA CHACO CHACO', 'AR', NULL, NULL),
(1306, '3507', 'LA EDUVIGES CHACO', 'AR', NULL, NULL),
(1307, '3508', 'RESISTENCIA CHACO CHACO', 'AR', NULL, NULL),
(1308, '3509', 'GENERAL JOSE DE SAN MARTIN CHACO CHACO', 'AR', NULL, NULL),
(1309, '3511', 'COLONIA CORONEL DORREGO CHACO', 'AR', NULL, NULL),
(1310, '3513', 'ARBOL SOLO CHACO', 'AR', NULL, NULL),
(1311, '3514', 'FONTANA CHACO CHACO', 'AR', NULL, NULL),
(1312, '3515', 'COLONIA ELISA CHACO CHACO', 'AR', NULL, NULL),
(1313, '3516', 'BASAIL CHACO', 'AR', NULL, NULL),
(1314, '3518', 'LAS PALMAS CHACO CHACO', 'AR', NULL, NULL),
(1315, '3522', 'EL RETIRO CHACO', 'AR', NULL, NULL),
(1316, '3523', 'LAS PALMAS CHACO CHACO', 'AR', NULL, NULL),
(1317, '3524', 'EL CAMPAMENTO CHACO', 'AR', NULL, NULL),
(1318, '3526', 'LUCIO MANSILLA', 'AR', NULL, NULL),
(1319, '3530', 'QUITILIPI CHACO CHACO', 'AR', NULL, NULL),
(1320, '3531', 'PAMPA DEL INDIO CHACO', 'AR', NULL, NULL),
(1321, '3532', 'CURANDU CHACO', 'AR', NULL, NULL),
(1322, '3534', 'MACHAGUI CHACO CHACO', 'AR', NULL, NULL),
(1323, '3535', 'MACHAGAI CHACO CHACO', 'AR', NULL, NULL),
(1324, '3536', 'PRESIDENCIA DE LA PLAZA CHACO CHACO', 'AR', NULL, NULL),
(1325, '3540', 'VILLA ANGELA CHACO CHACO', 'AR', NULL, NULL),
(1326, '3541', 'CORONEL DU GRATY CHACO CHACO', 'AR', NULL, NULL),
(1327, '3542', 'SANTA SYLVINA CHACO CHACO', 'AR', NULL, NULL),
(1328, '3543', 'COLONIA LOTE 3 CHACO', 'AR', NULL, NULL),
(1329, '3545', 'KM. 525, APEADERO FCGB CHACO', 'AR', NULL, NULL),
(1330, '3550', 'VERA', 'AR', NULL, NULL),
(1331, '3551', 'CAMPO MONTE LA VIRUELA', 'AR', NULL, NULL),
(1332, '3553', 'CAMPO DURAND', 'AR', NULL, NULL),
(1333, '3555', 'ROMANG', 'AR', NULL, NULL),
(1334, '3556', 'COLONIA CORONEL BRANDSEN CHACO', 'AR', NULL, NULL),
(1335, '3557', 'CARAGUATAY', 'AR', NULL, NULL),
(1336, '3560', 'RECONQUISTA', 'AR', NULL, NULL),
(1337, '3561', 'AVELLANEDA', 'AR', NULL, NULL),
(1338, '3563', 'BARRIO LA TOMA CHACO', 'AR', NULL, NULL),
(1339, '3565', 'ARROYO DEL REY', 'AR', NULL, NULL),
(1340, '3567', 'BARRIO AERONAUTICO RECONQUISTA', 'AR', NULL, NULL),
(1341, '3569', 'BERNA', 'AR', NULL, NULL),
(1342, '3572', 'MALABRIGO', 'AR', NULL, NULL),
(1343, '3574', 'GUADALUPE NORTE', 'AR', NULL, NULL),
(1344, '3575', 'ARROYO CEIBAL', 'AR', NULL, NULL),
(1345, '3580', 'VILLA OCAMPO', 'AR', NULL, NULL),
(1346, '3581', 'CAMPO REDONDO', 'AR', NULL, NULL),
(1347, '3583', 'VILLA ANA', 'AR', NULL, NULL),
(1348, '3585', 'EL SOMBRERITO', 'AR', NULL, NULL),
(1349, '3586', 'LAS TOSCAS', 'AR', NULL, NULL),
(1350, '3587', 'TACUARENDI', 'AR', NULL, NULL),
(1351, '3589', 'VILLA GUILLERMINA', 'AR', NULL, NULL),
(1352, '3592', 'CAMPO HARDY', 'AR', NULL, NULL),
(1353, '3600', 'FORMOSA', 'AR', NULL, NULL),
(1354, '3601', 'HERRADURA', 'AR', NULL, NULL),
(1355, '3603', 'EL COLORADO', 'AR', NULL, NULL),
(1356, '3604', 'GRAN GUARDIA', 'AR', NULL, NULL),
(1357, '3606', 'PIRANE', 'AR', NULL, NULL),
(1358, '3608', 'PALO SANTO', 'AR', NULL, NULL),
(1359, '3610', 'CLORINDA', 'AR', NULL, NULL),
(1360, '3611', '3 LAGUNAS (DEPARTAMENTO PILCOMAYO)', 'AR', NULL, NULL),
(1361, '3613', 'SIETE PALMAS', 'AR', NULL, NULL),
(1362, '3615', 'GRAL. MANUEL BELGRANO', 'AR', NULL, NULL),
(1363, '3620', 'ALTO ALEGRE', 'AR', NULL, NULL),
(1364, '3621', 'VILLA GENERAL GUEMES', 'AR', NULL, NULL),
(1365, '3622', 'BARTOLOME DE LAS CASAS', 'AR', NULL, NULL),
(1366, '3624', 'AGENTE FELIPE SANTIAGO IBAÑEZ', 'AR', NULL, NULL),
(1367, '3626', '3 POZOS', 'AR', NULL, NULL),
(1368, '3628', 'POZO DEL TIGRE', 'AR', NULL, NULL),
(1369, '3630', 'LAS LOMITAS', 'AR', NULL, NULL),
(1370, '3632', 'CHIRIGUANOS', 'AR', NULL, NULL),
(1371, '3634', 'LAGUNA YEMA', 'AR', NULL, NULL),
(1372, '3636', 'ING. JUAREZ', 'AR', NULL, NULL),
(1373, '3700', 'PRESIDENCIA ROQUE SAENZ PEÑA CHACO CHACO', 'AR', NULL, NULL),
(1374, '3701', 'SAN BERNARDO CHACO CHACO', 'AR', NULL, NULL),
(1375, '3703', 'TRES ISLETAS CHACO CHACO', 'AR', NULL, NULL),
(1376, '3705', 'JUAN JOSE CASTELLI CHACO CHACO', 'AR', NULL, NULL),
(1377, '3706', 'AVIA TERAI CHACO', 'AR', NULL, NULL),
(1378, '3708', 'CONCEPCION DEL BERMEJO CHACO', 'AR', NULL, NULL),
(1379, '3712', 'LOS FRENTONES CHACO', 'AR', NULL, NULL),
(1380, '3713', 'SANTA ELVIRA CHACO', 'AR', NULL, NULL),
(1381, '3714', 'MONTE QUEMADO', 'AR', NULL, NULL),
(1382, '3716', 'CAMPO LARGO CHACO', 'AR', NULL, NULL),
(1383, '3718', 'CORZUELA CHACO CHACO', 'AR', NULL, NULL),
(1384, '3721', 'PAMPA DEL INFIERNO CHACO CHACO', 'AR', NULL, NULL),
(1385, '3722', 'LAS BREÑAS CHACO CHACO', 'AR', NULL, NULL),
(1386, '3724', 'LAS BREÑAS CHACO CHACO', 'AR', NULL, NULL),
(1387, '3726', 'SAN BERNARDO CHACO CHACO', 'AR', NULL, NULL),
(1388, '3730', 'CHARATA CHACO CHACO', 'AR', NULL, NULL),
(1389, '3731', 'MESON DE FIERRO CHACO', 'AR', NULL, NULL),
(1390, '3732', 'GENERAL PINEDO CHACO CHACO', 'AR', NULL, NULL),
(1391, '3733', 'HERMOSO CAMPO CHACO CHACO', 'AR', NULL, NULL),
(1392, '3734', 'CAMPO MORENO CHACO', 'AR', NULL, NULL),
(1393, '3736', 'AGUA SALADA', 'AR', NULL, NULL),
(1394, '3740', 'QUIMILI', 'AR', NULL, NULL),
(1395, '3741', 'AEROLITO', 'AR', NULL, NULL),
(1396, '3743', 'TINTINA', 'AR', NULL, NULL),
(1397, '3745', 'CENTRAL DOLORES', 'AR', NULL, NULL),
(1398, '3747', 'CAMPO GALLO', 'AR', NULL, NULL),
(1399, '3749', 'AGUA BLANCA,SANTA ROSA,DTO. ALBERDI', 'AR', NULL, NULL),
(1400, '3752', 'KILOMETRO 499, APEADERO FCGB', 'AR', NULL, NULL),
(1401, '3760', 'AÑATUYA', 'AR', NULL, NULL),
(1402, '3761', 'EL MALACARA', 'AR', NULL, NULL),
(1403, '3763', 'KILOMETRO 450', 'AR', NULL, NULL),
(1404, '3765', 'EL CUADRADO', 'AR', NULL, NULL),
(1405, '3766', 'AGUA DULCE', 'AR', NULL, NULL),
(1406, '4000', 'SAN MIGUEL DE TUCUMAN', 'AR', NULL, NULL),
(1407, '4001', 'S. M. DE TUCUMAN', 'AR', NULL, NULL),
(1408, '4002', 'S M DE TUCUMAN', 'AR', NULL, NULL),
(1409, '4011', 'SANTA MARIA', 'AR', NULL, NULL),
(1410, '4101', 'TAFI VIEJO', 'AR', NULL, NULL),
(1411, '4103', 'TAFI VIEJO', 'AR', NULL, NULL),
(1412, '4105', 'CEBIL REDONDO', 'AR', NULL, NULL),
(1413, '4107', 'YERBA BUENA', 'AR', NULL, NULL),
(1414, '4109', 'BANDA DEL RIO SALI', 'AR', NULL, NULL),
(1415, '4111', 'LOS SUELDOS', 'AR', NULL, NULL),
(1416, '4113', 'ACOSTILLA', 'AR', NULL, NULL),
(1417, '4115', 'AGUA AZUL', 'AR', NULL, NULL),
(1418, '4117', 'ALABAMA', 'AR', NULL, NULL),
(1419, '4119', 'ANTILLAS', 'AR', NULL, NULL),
(1420, '4122', 'ALIZAL', 'AR', NULL, NULL),
(1421, '4124', 'TRANCAS', 'AR', NULL, NULL),
(1422, '4126', 'EL TALA', 'AR', NULL, NULL),
(1423, '4128', 'LULES', 'AR', NULL, NULL),
(1424, '4129', 'LULES', 'AR', NULL, NULL),
(1425, '4132', 'FAMAILLA', 'AR', NULL, NULL),
(1426, '4133', 'LA BANDA, PADILLA, DEPTO. FAMAILLA', 'AR', NULL, NULL),
(1427, '4134', 'ARENILLA', 'AR', NULL, NULL),
(1428, '4135', 'CASPICHANGO', 'AR', NULL, NULL),
(1429, '4137', 'TAFI DEL VALLE', 'AR', NULL, NULL),
(1430, '4139', 'SANTA MARIA', 'AR', NULL, NULL),
(1431, '4141', 'EL PUESTO, FUERTE QUEMADO, PARTIDO', 'AR', NULL, NULL),
(1432, '4142', 'MONTEROS', 'AR', NULL, NULL),
(1433, '4143', 'INTENIO SANTA ROSA', 'AR', NULL, NULL),
(1434, '4144', 'AMBERES', 'AR', NULL, NULL),
(1435, '4145', 'INGENIO LA PROVIDENCIA', 'AR', NULL, NULL),
(1436, '4146', 'CONCEPCION', 'AR', NULL, NULL),
(1437, '4147', 'ARCADIA', 'AR', NULL, NULL),
(1438, '4149', 'ALPACHIRI', 'AR', NULL, NULL),
(1439, '4151', 'BAJO DE LOS SUELDOS', 'AR', NULL, NULL),
(1440, '4152', 'AGUILARES', 'AR', NULL, NULL),
(1441, '4153', 'ALTO VERDE', 'AR', NULL, NULL),
(1442, '4155', 'SANTA ANA', 'AR', NULL, NULL),
(1443, '4157', 'ARROYO MAL PASO', 'AR', NULL, NULL),
(1444, '4158', 'JUAN B. ALBERDI', 'AR', NULL, NULL),
(1445, '4159', 'ALTO EL PUESTO', 'AR', NULL, NULL),
(1446, '4161', 'J. B. ALBERDI', 'AR', NULL, NULL),
(1447, '4162', 'LA COCHA', 'AR', NULL, NULL),
(1448, '4163', 'HUASA PAMPA NORTE, DEPTO. GRANEROS', 'AR', NULL, NULL),
(1449, '4164', 'RUMI PUNCO', 'AR', NULL, NULL),
(1450, '4166', 'MANUEL GARCIA FERNANDEZ', 'AR', NULL, NULL),
(1451, '4168', 'BELLA VISTA', 'AR', NULL, NULL),
(1452, '4172', 'SIMOCA', 'AR', NULL, NULL),
(1453, '4174', 'YERBA BUENA', 'AR', NULL, NULL),
(1454, '4176', 'ACOS', 'AR', NULL, NULL),
(1455, '4178', 'RANCHILLOS', 'AR', NULL, NULL),
(1456, '4182', 'CAMPO LA FLOR,LOS RALOS,CRUZ ALTA', 'AR', NULL, NULL),
(1457, '4184', 'ANIMAS', 'AR', NULL, NULL),
(1458, '4186', 'EL PALOMAR, DEPTO. JIMENEZ', 'AR', NULL, NULL),
(1459, '4187', 'ARENALES', 'AR', NULL, NULL),
(1460, '4189', 'AGUA AZUL', 'AR', NULL, NULL),
(1461, '4190', 'ROSARIO DE LA FRONTERA', 'AR', NULL, NULL),
(1462, '4191', 'EL NARANJO, ROSARIO DE LA FRONTERA', 'AR', NULL, NULL),
(1463, '4193', 'ALMIRANTE BROWN', 'AR', NULL, NULL),
(1464, '4195', 'EL REMATE', 'AR', NULL, NULL),
(1465, '4196', 'LA PALATA', 'AR', NULL, NULL),
(1466, '4197', 'NUEVA ESPERANZA', 'AR', NULL, NULL),
(1467, '4198', 'ARENAL, DTO. ROSARIO DE LA FRONTERA', 'AR', NULL, NULL),
(1468, '4200', 'SANTIAGO DEL ESTERO', 'AR', NULL, NULL),
(1469, '4201', 'ABRITA CHICA', 'AR', NULL, NULL),
(1470, '4202', 'SANTIAGO DEL ESTERO', 'AR', NULL, NULL),
(1471, '4203', 'ALTA GRACIA', 'AR', NULL, NULL),
(1472, '4204', 'SGO DEL ESTERO', 'AR', NULL, NULL),
(1473, '4205', 'ARBOL SOLO, LAPRIDA, DEPTO. CHOYA', 'AR', NULL, NULL),
(1474, '4206', 'ABRITA', 'AR', NULL, NULL),
(1475, '4208', 'LORETO', 'AR', NULL, NULL),
(1476, '4212', 'GUANACO SOMBRIANA', 'AR', NULL, NULL),
(1477, '4220', 'TERMAS DE RIO HONDO', 'AR', NULL, NULL),
(1478, '4221', 'LA DONOSA', 'AR', NULL, NULL),
(1479, '4223', 'AMAPOLA', 'AR', NULL, NULL),
(1480, '4225', 'ABRA DE LA CRUZ', 'AR', NULL, NULL),
(1481, '4230', 'FRIAS', 'AR', NULL, NULL),
(1482, '4231', 'ALBIGASTA', 'AR', NULL, NULL),
(1483, '4233', 'ABRAS DEL MEDIO', 'AR', NULL, NULL),
(1484, '4234', 'ACHALCO', 'AR', NULL, NULL),
(1485, '4235', 'BARRANQUITAS', 'AR', NULL, NULL),
(1486, '4237', 'CORTADERAS, PARTIDO SANTA ROSA', 'AR', NULL, NULL),
(1487, '4238', 'ABRA DE QUIMIL', 'AR', NULL, NULL),
(1488, '4242', 'BELTRAN', 'AR', NULL, NULL),
(1489, '4300', 'LA BANDA', 'AR', NULL, NULL),
(1490, '4301', 'AGUAS COLORADAS', 'AR', NULL, NULL),
(1491, '4302', 'ACOSTA', 'AR', NULL, NULL),
(1492, '4303', 'BELTRAN', 'AR', NULL, NULL),
(1493, '4304', 'ALGARROBALES', 'AR', NULL, NULL),
(1494, '4306', 'BOCA DEL TIGRE', 'AR', NULL, NULL),
(1495, '4308', 'BELTRAN, DEPTO. ROBLES', 'AR', NULL, NULL),
(1496, '4312', 'FORRES', 'AR', NULL, NULL),
(1497, '4313', 'ANCHORIGA', 'AR', NULL, NULL),
(1498, '4315', 'ATAMISQUI', 'AR', NULL, NULL),
(1499, '4317', 'BURRO POZO', 'AR', NULL, NULL),
(1500, '4319', 'BARRANCAS, DEPTO. SALAVINA', 'AR', NULL, NULL),
(1501, '4321', 'LOS TELARES', 'AR', NULL, NULL),
(1502, '4322', 'FERNANDEZ', 'AR', NULL, NULL),
(1503, '4324', 'BLANCA', 'AR', NULL, NULL),
(1504, '4326', 'AVE MARIA', 'AR', NULL, NULL),
(1505, '4328', 'BREALOJ', 'AR', NULL, NULL),
(1506, '4332', 'BLANCA POZO', 'AR', NULL, NULL),
(1507, '4334', 'ICAÑO', 'AR', NULL, NULL),
(1508, '4336', 'ABRA CORO', 'AR', NULL, NULL),
(1509, '4338', 'CLODOMIRA, DEPTO. BANDA', 'AR', NULL, NULL),
(1510, '4339', 'KILOMETRO 645, APEADERO FCGB', 'AR', NULL, NULL),
(1511, '4350', 'SUNCHO CORRAL', 'AR', NULL, NULL),
(1512, '4351', 'CAMPO VERDE, DEPTO. MORENO', 'AR', NULL, NULL),
(1513, '4352', 'UTURUNCO', 'AR', NULL, NULL),
(1514, '4353', 'AIBAL,VILLA FIGUEROA,DTO. FIGUEROA', 'AR', NULL, NULL),
(1515, '4354', 'ARBOLITOS, LA TAPA, DEPTO. FIGUEROA', 'AR', NULL, NULL),
(1516, '4356', 'CASA ALTA', 'AR', NULL, NULL),
(1517, '4400', 'SALTA', 'AR', NULL, NULL),
(1518, '4401', 'VILLA SAN LORENZO', 'AR', NULL, NULL),
(1519, '4402', 'SALTA', 'AR', NULL, NULL),
(1520, '4403', 'CERRILLOS', 'AR', NULL, NULL),
(1521, '4404', 'SALTA', 'AR', NULL, NULL),
(1522, '4405', 'ROSARIO DE LERMA', 'AR', NULL, NULL),
(1523, '4406', 'SALTA', 'AR', NULL, NULL),
(1524, '4407', 'CAMPO QUIJANO', 'AR', NULL, NULL),
(1525, '4408', 'SALTA', 'AR', NULL, NULL),
(1526, '4409', 'CACHIÑAL', 'AR', NULL, NULL),
(1527, '4411', 'SAN ANTONIO DE LOS COBRES', 'AR', NULL, NULL),
(1528, '4412', 'SALTA', 'AR', NULL, NULL),
(1529, '4413', 'CATUA', 'AR', NULL, NULL),
(1530, '4415', 'AGUA NEGRA', 'AR', NULL, NULL),
(1531, '4417', 'CACHI', 'AR', NULL, NULL),
(1532, '4419', 'ANGOSTURA', 'AR', NULL, NULL),
(1533, '4421', 'EL CARRIL', 'AR', NULL, NULL),
(1534, '4422', 'LA MERCED', 'AR', NULL, NULL),
(1535, '4423', 'BELLA VISTA, DEPTO. CHICOANA', 'AR', NULL, NULL),
(1536, '4425', 'ACOSTA', 'AR', NULL, NULL),
(1537, '4427', 'CAFAYATE', 'AR', NULL, NULL),
(1538, '4430', 'GENERAL G?EMES', 'AR', NULL, NULL),
(1539, '4431', 'AGUAS CALIENTES, DEPARTAMENTO EL CA', 'AR', NULL, NULL),
(1540, '4432', 'CAMPO SANTO', 'AR', NULL, NULL),
(1541, '4434', 'ACHARAS', 'AR', NULL, NULL),
(1542, '4440', 'METAN', 'AR', NULL, NULL),
(1543, '4441', 'METAN VIEJO', 'AR', NULL, NULL),
(1544, '4444', 'EL GALPON', 'AR', NULL, NULL),
(1545, '4446', 'ALGARROBAL, CHAÑAR MUYO, DTO. ANTA', 'AR', NULL, NULL),
(1546, '4448', 'JOAQUIN V GONZALEZ', 'AR', NULL, NULL),
(1547, '4449', 'APOLINARIO SARAVIA', 'AR', NULL, NULL),
(1548, '4452', 'QUEBRACHAL', 'AR', NULL, NULL),
(1549, '4500', 'SAN PEDRO', 'AR', NULL, NULL),
(1550, '4501', 'ABRA DEL TRIGO', 'AR', NULL, NULL),
(1551, '4502', 'SAN PEDRO - JUJUY', 'AR', NULL, NULL),
(1552, '4503', 'SAN PEDRO', 'AR', NULL, NULL),
(1553, '4504', 'CHALICAN', 'AR', NULL, NULL),
(1554, '4506', 'FRAILE PINTADO', 'AR', NULL, NULL),
(1555, '4512', 'LIBERTADOR GRAL.SAN MARTIN', 'AR', NULL, NULL),
(1556, '4513', 'ALTO CALILEGUA', 'AR', NULL, NULL),
(1557, '4514', 'CALILEGUA', 'AR', NULL, NULL),
(1558, '4516', 'CAIMANCITO', 'AR', NULL, NULL),
(1559, '4518', 'YUTO', 'AR', NULL, NULL),
(1560, '4522', 'BARRO NEGRO', 'AR', NULL, NULL),
(1561, '4530', 'ORAN', 'AR', NULL, NULL),
(1562, '4531', 'COLONIA SANTA ROSA', 'AR', NULL, NULL),
(1563, '4533', 'ANGELICA', 'AR', NULL, NULL),
(1564, '4534', 'ALGARROBAL, PICHANAL, DEPTO. ORAN', 'AR', NULL, NULL),
(1565, '4535', 'AGUAS MUERTAS', 'AR', NULL, NULL),
(1566, '4536', 'VILLA MATARA', 'AR', NULL, NULL),
(1567, '4537', 'CHAGUARAL', 'AR', NULL, NULL),
(1568, '4538', 'EL DESMONTE', 'AR', NULL, NULL),
(1569, '4542', 'EL TALAR', 'AR', NULL, NULL),
(1570, '4550', 'EMBARCACION', 'AR', NULL, NULL),
(1571, '4552', 'ANTONIO QUIJARRO, APEADERO FCGB', 'AR', NULL, NULL),
(1572, '4554', 'CORONEL JUAN SOLA (MORILLO)', 'AR', NULL, NULL),
(1573, '4558', 'FINCA LA TOMA', 'AR', NULL, NULL),
(1574, '4560', 'TARTAGAL', 'AR', NULL, NULL),
(1575, '4561', 'ALTO DE LA SIERRA', 'AR', NULL, NULL),
(1576, '4562', 'GRAL. ENRIQUE MOSCONI', 'AR', NULL, NULL),
(1577, '4563', 'GENERAL MOSCONI', 'AR', NULL, NULL),
(1578, '4564', 'KILOMETRO 1448, APEADERO FCGB', 'AR', NULL, NULL),
(1579, '4566', 'AGUARAY', 'AR', NULL, NULL),
(1580, '4568', 'SALVADOR MAZZA', 'AR', NULL, NULL),
(1581, '4600', 'SAN SALVADOR', 'AR', NULL, NULL),
(1582, '4601', 'CORRAL DE PIEDRAS', 'AR', NULL, NULL),
(1583, '4602', 'S S DE JUJUY', 'AR', NULL, NULL),
(1584, '4603', 'PERICO DEL CARMEN', 'AR', NULL, NULL),
(1585, '4604', 'S S DE JUJUY', 'AR', NULL, NULL),
(1586, '4605', 'ALISOS DE ABAJO', 'AR', NULL, NULL),
(1587, '4606', 'COLONIA LOS LAPACHOS', 'AR', NULL, NULL),
(1588, '4607', ' S. S. DE JUJUY', 'AR', NULL, NULL),
(1589, '4608', 'PERICO', 'AR', NULL, NULL),
(1590, '4610', 'PERICO', 'AR', NULL, NULL),
(1591, '4612', 'PALPALA', 'AR', NULL, NULL),
(1592, '4613', 'PALPAL?', 'AR', NULL, NULL),
(1593, '4616', 'YALA', 'AR', NULL, NULL),
(1594, '4618', 'PUNMAMARCA', 'AR', NULL, NULL),
(1595, '4622', 'BELLA VISTA, DEPARTAMENTO TILCARA', 'AR', NULL, NULL),
(1596, '4624', 'TILCARA', 'AR', NULL, NULL),
(1597, '4626', 'ANGOSTO DE PERCHEL', 'AR', NULL, NULL),
(1598, '4630', 'HUMAUACA', 'AR', NULL, NULL),
(1599, '4631', 'CASPALA', 'AR', NULL, NULL),
(1600, '4632', 'ANTUMPA', 'AR', NULL, NULL),
(1601, '4633', 'ASTILERO', 'AR', NULL, NULL),
(1602, '4634', 'ABRA PAMPA', 'AR', NULL, NULL),
(1603, '4640', 'ABRA PAMPA', 'AR', NULL, NULL),
(1604, '4641', 'ABDON CASTRO TOLAY', 'AR', NULL, NULL),
(1605, '4643', 'SOYSOLAITE', 'AR', NULL, NULL),
(1606, '4644', 'CANGREJILLOS', 'AR', NULL, NULL),
(1607, '4650', 'LA QUIACA', 'AR', NULL, NULL),
(1608, '4651', 'CAJAS', 'AR', NULL, NULL),
(1609, '4653', 'CARAYOC', 'AR', NULL, NULL),
(1610, '4655', 'CABRERIA', 'AR', NULL, NULL),
(1611, '4700', 'SAN FDO DEL VALLE', 'AR', NULL, NULL),
(1612, '4701', 'ACOSTILLA', 'AR', NULL, NULL),
(1613, '4702', 'S Fdo Del Valle De Catamarca', 'AR', NULL, NULL),
(1614, '4703', 'SAN FERNANDO DEL VALLE DE CATAMARCA', 'AR', NULL, NULL),
(1615, '4704', 'SAN FERNANDO DEL VALLE DE CATAMARCA', 'AR', NULL, NULL),
(1616, '4705', 'ANTAPOCA', 'AR', NULL, NULL),
(1617, '4707', 'VALLE VIEJO', 'AR', NULL, NULL),
(1618, '4709', 'PIEDRA BLANCA', 'AR', NULL, NULL),
(1619, '4711', 'AMBATO', 'AR', NULL, NULL),
(1620, '4713', 'LAS PIRQUITAS', 'AR', NULL, NULL),
(1621, '4715', 'AGUA VERDE', 'AR', NULL, NULL),
(1622, '4716', 'AMADORES', 'AR', NULL, NULL),
(1623, '4718', 'LA MERCED', 'AR', NULL, NULL),
(1624, '4719', 'BALCOSNA', 'AR', NULL, NULL),
(1625, '4722', 'EL DURAZNILLO', 'AR', NULL, NULL),
(1626, '4723', 'ALIJILAN', 'AR', NULL, NULL),
(1627, '4724', 'AGUA COLORADA, PARTIDO VALLE VIEJO', 'AR', NULL, NULL),
(1628, '4726', 'CAPAYAN', 'AR', NULL, NULL),
(1629, '4728', 'CHUMBICHA', 'AR', NULL, NULL),
(1630, '4740', 'ANDALGALA', 'AR', NULL, NULL),
(1631, '4741', 'AGUA DE LAS PALOMAS', 'AR', NULL, NULL),
(1632, '4743', 'ACONQUIJA', 'AR', NULL, NULL),
(1633, '4748', 'EL ESPINILLO', 'AR', NULL, NULL),
(1634, '4750', 'BELEN', 'AR', NULL, NULL),
(1635, '4751', 'BELEN', 'AR', NULL, NULL),
(1636, '4753', 'CORRALITO, LONDRES, PARTIDO BELEN', 'AR', NULL, NULL),
(1637, '5000', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1638, '5001', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1639, '5002', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1640, '5003', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1641, '5004', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1642, '5006', 'CORDOBA CORDOBA', 'AR', NULL, NULL),
(1643, '5008', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1644, '5009', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1645, '5010', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1646, '5011', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1647, '5012', 'CORDOBA CORDOBA', 'AR', NULL, NULL),
(1648, '5013', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1649, '5014', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1650, '5016', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1651, '5017', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1652, '5018', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1653, '5019', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1654, '5020', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1655, '5021', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1656, '5022', 'CORDOBA, B° LOS BOULEVARES CORDOBA CORDOBA', 'AR', NULL, NULL),
(1657, '5101', 'HEREDADES CORDOBA CORDOBA', 'AR', NULL, NULL),
(1658, '5103', 'BARRIO AMEGHINO CORDOBA', 'AR', NULL, NULL),
(1659, '5105', 'VILLA ALLENDE CORDOBA CORDOBA', 'AR', NULL, NULL),
(1660, '5107', 'TALAR DE MENDIOLAZA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1661, '5108', 'MENDIOLAZA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1662, '5109', 'CABANA CORDOBA', 'AR', NULL, NULL),
(1663, '5110', 'MALAGUEÑO CORDOBA CORDOBA', 'AR', NULL, NULL),
(1664, '5111', 'RIO CEBALLOS CORDOBA CORDOBA', 'AR', NULL, NULL),
(1665, '5113', 'SALSIPUEDES CORDOBA', 'AR', NULL, NULL),
(1666, '5115', 'LA GRANJA CORDOBA', 'AR', NULL, NULL),
(1667, '5117', 'ALTO FRESCO CORDOBA', 'AR', NULL, NULL),
(1668, '5119', 'RAFAEL GARCIA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1669, '5121', 'DESPEÑADEROS CORDOBA CORDOBA', 'AR', NULL, NULL),
(1670, '5123', 'FERREYRA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1671, '5125', 'MONTE CRISTO CORDOBA CORDOBA', 'AR', NULL, NULL),
(1672, '5126', 'MALVINAS ARGENTINAS CORDOBA CORDOBA', 'AR', NULL, NULL),
(1673, '5127', 'RIO PRIMERO CORDOBA CORDOBA', 'AR', NULL, NULL),
(1674, '5129', 'CAPILLA LA ESPERANZA CORDOBA', 'AR', NULL, NULL),
(1675, '5131', 'CAPILLA DE ESPERANZA CORDOBA', 'AR', NULL, NULL),
(1676, '5133', 'VILLA SANTA ROSA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1677, '5135', 'BUEY MUERTO CORDOBA', 'AR', NULL, NULL),
(1678, '5137', 'BALNEARIO GUGLIERI CORDOBA', 'AR', NULL, NULL),
(1679, '5139', 'CAMPO COYUNDA CORDOBA', 'AR', NULL, NULL),
(1680, '5141', 'BALNEARIA CORDOBA', 'AR', NULL, NULL),
(1681, '5143', 'BARRIO MULLER CORDOBA', 'AR', NULL, NULL),
(1682, '5145', 'JUAREZ CELMAN CORDOBA CORDOBA', 'AR', NULL, NULL),
(1683, '5147', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1684, '5149', 'LOMAS DE LA CAROLINA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1685, '5151', 'VILLA DEL LAGO CORDOBA CORDOBA', 'AR', NULL, NULL),
(1686, '5152', 'VILLA CARLOS PAZ CORDOBA', 'AR', NULL, NULL),
(1687, '5153', 'PUNILLA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1688, '5154', 'VILLA CARLOS PAZ CORDOBA CORDOBA', 'AR', NULL, NULL),
(1689, '5155', 'TANTI CORDOBA CORDOBA', 'AR', NULL, NULL),
(1690, '5156', 'VILLA SUIZA ARGENTINA CORDOBA', 'AR', NULL, NULL),
(1691, '5158', 'BIALET MASSE CORDOBA', 'AR', NULL, NULL),
(1692, '5162', 'CASA GRANDE CORDOBA', 'AR', NULL, NULL),
(1693, '5164', 'SANTA MARIA DE PUNILLA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1694, '5165', 'HOSPITAL FAMILIA DOMINGO FUNES CORDOBA', 'AR', NULL, NULL),
(1695, '5166', 'COSQUIN - DEPARTAMENTO PUNILLA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1696, '5168', 'VALLE HERMOSO CORDOBA CORDOBA', 'AR', NULL, NULL),
(1697, '5172', 'LA FALDA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1698, '5174', 'HUERTA GRANDE CORDOBA CORDOBA', 'AR', NULL, NULL),
(1699, '5175', 'CASA SERRANA CORDOBA', 'AR', NULL, NULL),
(1700, '5176', 'VILLA GIARDINO CORDOBA CORDOBA', 'AR', NULL, NULL),
(1701, '5178', '70 PIES CORDOBA', 'AR', NULL, NULL),
(1702, '5180', 'LA CUMBRE - PUNILLA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1703, '5182', 'SAUCE ARRIBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1704, '5184', 'CAPILLA DEL MONTE CORDOBA CORDOBA', 'AR', NULL, NULL),
(1705, '5186', 'SANTA MARIA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1706, '5187', 'BOSQUE ALEGRE CORDOBA', 'AR', NULL, NULL),
(1707, '5189', '2 ARROYOS CORDOBA', 'AR', NULL, NULL),
(1708, '5191', 'CALMAYO CORDOBA', 'AR', NULL, NULL),
(1709, '5192', 'DIQUE LOS MOLINOS CORDOBA', 'AR', NULL, NULL),
(1710, '5194', 'VILLA GENERAL BELGRANO CORDOBA CORDOBA', 'AR', NULL, NULL),
(1711, '5196', 'SANTA ROSA DE CALAMUCHITA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1712, '5197', 'EL CARMEN, YACANTO, DEPARTAMENTO CA CORDOBA', 'AR', NULL, NULL),
(1713, '5199', 'AMBOY CORDOBA', 'AR', NULL, NULL),
(1714, '5200', 'DEAN FUNES CORDOBA CORDOBA', 'AR', NULL, NULL),
(1715, '5201', 'CALASUYA CORDOBA', 'AR', NULL, NULL),
(1716, '5203', 'ALTA FLORES CORDOBA', 'AR', NULL, NULL),
(1717, '5205', 'ALTO VERDE CORDOBA', 'AR', NULL, NULL),
(1718, '5209', 'AGUADA DEL MONTE CORDOBA', 'AR', NULL, NULL),
(1719, '5211', 'CRUZ MAJADA CORDOBA', 'AR', NULL, NULL),
(1720, '5212', 'AGUA PINTADA CORDOBA', 'AR', NULL, NULL),
(1721, '5214', 'EL 25 CORDOBA', 'AR', NULL, NULL),
(1722, '5216', 'ACOLLARADO CORDOBA', 'AR', NULL, NULL),
(1723, '5218', 'CAÑADA DE MAYO CORDOBA', 'AR', NULL, NULL),
(1724, '5220', 'JESUS MARIA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1725, '5221', 'AGUA DE LAS PIEDRAS CORDOBA', 'AR', NULL, NULL),
(1726, '5223', 'COLONIA CAROYA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1727, '5225', 'ATAHONA CORDOBA', 'AR', NULL, NULL),
(1728, '5227', 'CAÑADA HONDA, DEPARTAMENTO RIO 1° CORDOBA', 'AR', NULL, NULL),
(1729, '5229', 'CABEZA DE BUEY CORDOBA', 'AR', NULL, NULL),
(1730, '5231', 'SEBASTIAN ELCANO CORDOBA CORDOBA', 'AR', NULL, NULL),
(1731, '5233', 'CANDELARIA SUD CORDOBA', 'AR', NULL, NULL);
INSERT INTO `GLO_POSTAL_CODE` (`POSTAL_ID`, `POSTAL_CODE`, `DESCR`, `COUNTRY`, `DISABLED`, `DISABLED_DT`) VALUES
(1732, '5235', 'CANDELARIA NORTE CORDOBA', 'AR', NULL, NULL),
(1733, '5236', 'VILLA DEL TOTORAL CORDOBA CORDOBA', 'AR', NULL, NULL),
(1734, '5238', 'CANTERAS LOS MORALES CORDOBA', 'AR', NULL, NULL),
(1735, '5242', 'CHACRAS VIEJAS CORDOBA', 'AR', NULL, NULL),
(1736, '5244', 'BEUCE CORDOBA', 'AR', NULL, NULL),
(1737, '5246', 'AGUADA ROJAS CORDOBA', 'AR', NULL, NULL),
(1738, '5248', 'VILLA DE MARIA DEL RIO SECO CORDOBA CORDOBA', 'AR', NULL, NULL),
(1739, '5249', 'BUENA VISTA, DEPARTAMENTO RIO SECO CORDOBA', 'AR', NULL, NULL),
(1740, '5250', 'OJO DE AGUA', 'AR', NULL, NULL),
(1741, '5251', 'AGUA CALIENTE', 'AR', NULL, NULL),
(1742, '5253', 'ARBOL SOLO, DEPTO. QUEBRACHOS', 'AR', NULL, NULL),
(1743, '5255', 'AMOLADERAS', 'AR', NULL, NULL),
(1744, '5257', 'CARDAJAL', 'AR', NULL, NULL),
(1745, '5258', 'CERRITO', 'AR', NULL, NULL),
(1746, '5260', 'RECREO, PARTIDO LA PAZ', 'AR', NULL, NULL),
(1747, '5261', 'AGUA DEL SIMBOL', 'AR', NULL, NULL),
(1748, '5263', 'ADOLFO E. CARRANZA', 'AR', NULL, NULL),
(1749, '5264', 'ANGELINA', 'AR', NULL, NULL),
(1750, '5265', 'ICAÑO', 'AR', NULL, NULL),
(1751, '5266', 'CHICHAGASTA', 'AR', NULL, NULL),
(1752, '5270', 'SERREZUELA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1753, '5271', 'LA PINTADA,PIEDRITA BLANCA,RIO SECO CORDOBA', 'AR', NULL, NULL),
(1754, '5272', '9 DE JULIO CORDOBA', 'AR', NULL, NULL),
(1755, '5274', 'MILAGRO', 'AR', NULL, NULL),
(1756, '5275', 'AGUA COLORADA,DEPTO. GRAL. OCAMPO', 'AR', NULL, NULL),
(1757, '5276', 'BALDES DE PACHECO', 'AR', NULL, NULL),
(1758, '5280', 'CRUZ DEL EJE CORDOBA CORDOBA', 'AR', NULL, NULL),
(1759, '5281', 'SAN ANTONIO CORDOBA CORDOBA', 'AR', NULL, NULL),
(1760, '5282', 'SAN MARCOS SIERRAS CORDOBA CORDOBA', 'AR', NULL, NULL),
(1761, '5284', 'AGUAS DE RAMON CORDOBA', 'AR', NULL, NULL),
(1762, '5285', '2 POZOS CORDOBA', 'AR', NULL, NULL),
(1763, '5287', '7 VUELTAS CORDOBA', 'AR', NULL, NULL),
(1764, '5289', 'CIENAGA DEL CORO CORDOBA', 'AR', NULL, NULL),
(1765, '5291', '3 ESQUINAS CORDOBA', 'AR', NULL, NULL),
(1766, '5293', 'CERRO BOLA CORDOBA', 'AR', NULL, NULL),
(1767, '5295', '3 CHAÑARES CORDOBA', 'AR', NULL, NULL),
(1768, '5297', '2 RIOS, CAÑADA DEL PUERTO, DEPARTAM CORDOBA', 'AR', NULL, NULL),
(1769, '5299', 'AMBUL CORDOBA', 'AR', NULL, NULL),
(1770, '5300', 'LA RIOJA', 'AR', NULL, NULL),
(1771, '5301', 'ANILLACO', 'AR', NULL, NULL),
(1772, '5302', 'LA RIOJA', 'AR', NULL, NULL),
(1773, '5303', 'ANJULION', 'AR', NULL, NULL),
(1774, '5304', 'LA TALA', 'AR', NULL, NULL),
(1775, '5305', 'LA RIOJA', 'AR', NULL, NULL),
(1776, '5310', 'AIMOGASTA', 'AR', NULL, NULL),
(1777, '5311', 'ARAUCO', 'AR', NULL, NULL),
(1778, '5313', 'ESTACION MAZAN', 'AR', NULL, NULL),
(1779, '5315', 'CALERA LA NORMA', 'AR', NULL, NULL),
(1780, '5317', 'MUTQUIN', 'AR', NULL, NULL),
(1781, '5319', 'COLPES', 'AR', NULL, NULL),
(1782, '5321', 'SAUJIL', 'AR', NULL, NULL),
(1783, '5325', 'ALPASINCHE', 'AR', NULL, NULL),
(1784, '5327', 'CHAUPIHUASI', 'AR', NULL, NULL),
(1785, '5329', 'AMUSCHINA', 'AR', NULL, NULL),
(1786, '5331', 'ANDALUCA', 'AR', NULL, NULL),
(1787, '5333', 'BANDA DE LUCERO', 'AR', NULL, NULL),
(1788, '5340', 'TINOGASTA', 'AR', NULL, NULL),
(1789, '5341', 'FIAMBALA', 'AR', NULL, NULL),
(1790, '5343', 'SANTA ROSA', 'AR', NULL, NULL),
(1791, '5345', 'FIAMBALA', 'AR', NULL, NULL),
(1792, '5350', 'VILLA UNION', 'AR', NULL, NULL),
(1793, '5351', 'BANDA FLORIDA', 'AR', NULL, NULL),
(1794, '5353', 'GUANDACOL', 'AR', NULL, NULL),
(1795, '5355', 'EL ALTILLO', 'AR', NULL, NULL),
(1796, '5357', 'VINCHINA', 'AR', NULL, NULL),
(1797, '5359', 'ALTO JAGUEL', 'AR', NULL, NULL),
(1798, '5360', 'CHILECITO', 'AR', NULL, NULL),
(1799, '5361', 'MALLIGASTA', 'AR', NULL, NULL),
(1800, '5363', 'ANGUINAN', 'AR', NULL, NULL),
(1801, '5365', 'EL JUMIAL', 'AR', NULL, NULL),
(1802, '5367', 'CACHIYUYAL', 'AR', NULL, NULL),
(1803, '5369', 'PAGANCILLO', 'AR', NULL, NULL),
(1804, '5372', 'NONOGASTA', 'AR', NULL, NULL),
(1805, '5374', 'VICHIGASTA', 'AR', NULL, NULL),
(1806, '5380', 'CHAMICAL', 'AR', NULL, NULL),
(1807, '5381', 'BELLA VISTA', 'AR', NULL, NULL),
(1808, '5383', 'AGUA COLORADA,DEPTO. GRAL. BELGRANO', 'AR', NULL, NULL),
(1809, '5384', 'PUNTA DE LOS LLANOS', 'AR', NULL, NULL),
(1810, '5385', 'AGUADITA', 'AR', NULL, NULL),
(1811, '5386', 'PATQUIA', 'AR', NULL, NULL),
(1812, '5400', 'SAN JUAN', 'AR', NULL, NULL),
(1813, '5401', 'COLON', 'AR', NULL, NULL),
(1814, '5402', 'CAUCETE', 'AR', NULL, NULL),
(1815, '5403', 'BARRIALITOS', 'AR', NULL, NULL),
(1816, '5405', 'BARREAL', 'AR', NULL, NULL),
(1817, '5406', 'RIVADAVIA', 'AR', NULL, NULL),
(1818, '5407', 'MARQUESADO', 'AR', NULL, NULL),
(1819, '5409', 'VILLA AURORA', 'AR', NULL, NULL),
(1820, '5411', 'SANTA LUCIA', 'AR', NULL, NULL),
(1821, '5413', 'CHIMBAS', 'AR', NULL, NULL),
(1822, '5415', 'ALAMITO', 'AR', NULL, NULL),
(1823, '5417', 'ANGACO SUD', 'AR', NULL, NULL),
(1824, '5419', 'ALBARDON', 'AR', NULL, NULL),
(1825, '5421', 'COLONIA CENTENARIO', 'AR', NULL, NULL),
(1826, '5423', 'VILLA RAWSON', 'AR', NULL, NULL),
(1827, '5424', 'VILLA LERGA', 'AR', NULL, NULL),
(1828, '5425', 'BARRIO RAWSON', 'AR', NULL, NULL),
(1829, '5426', 'COLONIA ZAPATA', 'AR', NULL, NULL),
(1830, '5427', 'SANCHEZ DE LORIA', 'AR', NULL, NULL),
(1831, '5429', 'POCITO', 'AR', NULL, NULL),
(1832, '5431', 'CAÑADA HONDA', 'AR', NULL, NULL),
(1833, '5433', 'ESTACION LA RINCONADA', 'AR', NULL, NULL),
(1834, '5435', 'PUESTO EL QUEMADO', 'AR', NULL, NULL),
(1835, '5436', 'LAS CHIMBAS, APEADERO FCGB', 'AR', NULL, NULL),
(1836, '5438', 'ALTO DE SIERRA', 'AR', NULL, NULL),
(1837, '5439', 'SAN MARTIN', 'AR', NULL, NULL),
(1838, '5442', 'CAUCETE', 'AR', NULL, NULL),
(1839, '5443', 'ALGARROBO VERDE', 'AR', NULL, NULL),
(1840, '5444', 'AMPACAMA', 'AR', NULL, NULL),
(1841, '5446', 'BALDE DE LUCERO', 'AR', NULL, NULL),
(1842, '5447', 'AGUA ESCONDIDA', 'AR', NULL, NULL),
(1843, '5449', 'VALLE FERTIL', 'AR', NULL, NULL),
(1844, '5460', 'JACHAL', 'AR', NULL, NULL),
(1845, '5461', 'AGUADA DE LA PEÑA', 'AR', NULL, NULL),
(1846, '5463', 'VILLA SAN MARTIN', 'AR', NULL, NULL),
(1847, '5465', 'BAÑOS CENTENARIO', 'AR', NULL, NULL),
(1848, '5467', 'ANGUALASTO', 'AR', NULL, NULL),
(1849, '5470', 'CHEPES', 'AR', NULL, NULL),
(1850, '5471', 'AGUA BLANCA,TOTORAL, DEPTO. ROSARIO', 'AR', NULL, NULL),
(1851, '5473', 'ULAPES', 'AR', NULL, NULL),
(1852, '5474', 'BARRANQUITAS', 'AR', NULL, NULL),
(1853, '5475', 'AGUA DE LA PIEDRA', 'AR', NULL, NULL),
(1854, '5500', 'MENDOZA', 'AR', NULL, NULL),
(1855, '5501', 'GODOY CRUZ', 'AR', NULL, NULL),
(1856, '5502', 'MENDOZA', 'AR', NULL, NULL),
(1857, '5503', 'SAN FRANCISCO DEL MONTE', 'AR', NULL, NULL),
(1858, '5504', 'GODOY CRUZ', 'AR', NULL, NULL),
(1859, '5505', 'CHACRAS DE CORIA', 'AR', NULL, NULL),
(1860, '5507', 'LUJAN DE CUYO', 'AR', NULL, NULL),
(1861, '5509', 'PERDRIEL', 'AR', NULL, NULL),
(1862, '5511', 'MAIPU', 'AR', NULL, NULL),
(1863, '5513', 'LUZURIAGA', 'AR', NULL, NULL),
(1864, '5515', 'MAIPU', 'AR', NULL, NULL),
(1865, '5516', 'LUZURIAGA', 'AR', NULL, NULL),
(1866, '5517', 'MAZA', 'AR', NULL, NULL),
(1867, '5519', 'SAN JOSE', 'AR', NULL, NULL),
(1868, '5521', 'VILLA NUEVA GUAYMALLEN', 'AR', NULL, NULL),
(1869, '5522', 'COQUIMBITO', 'AR', NULL, NULL),
(1870, '5523', 'JESUS NAZARENO - GUAYMALLEN', 'AR', NULL, NULL),
(1871, '5525', 'RODEO DE LA CRUZ', 'AR', NULL, NULL),
(1872, '5526', 'DORREGO', 'AR', NULL, NULL),
(1873, '5527', 'LOS CORRALITOS', 'AR', NULL, NULL),
(1874, '5528', 'CHACRAS DE CORIA', 'AR', NULL, NULL),
(1875, '5529', 'RODEO DEL MEDIO', 'AR', NULL, NULL),
(1876, '5531', 'FRAY LUIS BELTRAN', 'AR', NULL, NULL),
(1877, '5533', 'BERMEJO', 'AR', NULL, NULL),
(1878, '5535', 'COSTA DE ARAUJO', 'AR', NULL, NULL),
(1879, '5537', 'ALGARROBITO', 'AR', NULL, NULL),
(1880, '5539', 'LAS HERAS', 'AR', NULL, NULL),
(1881, '5540', 'LAS HERAS - MENDOZA', 'AR', NULL, NULL),
(1882, '5541', 'ALGARROBAL ABAJO', 'AR', NULL, NULL),
(1883, '5543', 'EL RESGUARDO', 'AR', NULL, NULL),
(1884, '5544', 'GOBERNADOR BENEGAS', 'AR', NULL, NULL),
(1885, '5545', 'LA CORTADERA', 'AR', NULL, NULL),
(1886, '5547', 'GODOY CRUZ', 'AR', NULL, NULL),
(1887, '5549', 'AGUA DE LOS MANANTIALES', 'AR', NULL, NULL),
(1888, '5551', 'ESTACION USPALLATA', 'AR', NULL, NULL),
(1889, '5553', 'EMPALME FRONTERA', 'AR', NULL, NULL),
(1890, '5555', 'PUENTE DEL INCA', 'AR', NULL, NULL),
(1891, '5557', 'CRISTO REDENTOR', 'AR', NULL, NULL),
(1892, '5560', 'TUNUYAN', 'AR', NULL, NULL),
(1893, '5561', 'TUPUNGATO', 'AR', NULL, NULL),
(1894, '5563', 'AGUA AMARGA', 'AR', NULL, NULL),
(1895, '5565', 'TUNUYAN', 'AR', NULL, NULL),
(1896, '5566', 'LA COLONIA - DEPTO. DE JUNIN', 'AR', NULL, NULL),
(1897, '5567', 'LA CONSULTA', 'AR', NULL, NULL),
(1898, '5569', 'EUGENIO BUSTOS', 'AR', NULL, NULL),
(1899, '5570', 'LIBERTADOR GRAL SAN MARTIN', 'AR', NULL, NULL),
(1900, '5571', 'CHIVILCOY', 'AR', NULL, NULL),
(1901, '5572', 'LA COLONIA', 'AR', NULL, NULL),
(1902, '5573', 'JUNIN', 'AR', NULL, NULL),
(1903, '5575', 'ANDRADE', 'AR', NULL, NULL),
(1904, '5577', 'RIVADAVIA', 'AR', NULL, NULL),
(1905, '5579', 'CAMPAMENTOS', 'AR', NULL, NULL),
(1906, '5582', 'ALGARROBO GRANDE', 'AR', NULL, NULL),
(1907, '5584', 'PALMIRA', 'AR', NULL, NULL),
(1908, '5585', 'LOS BARRIALES', 'AR', NULL, NULL),
(1909, '5587', 'BARCALA', 'AR', NULL, NULL),
(1910, '5589', 'CHAPANAY', 'AR', NULL, NULL),
(1911, '5590', 'LA PAZ', 'AR', NULL, NULL),
(1912, '5591', 'ALPATACAL', 'AR', NULL, NULL),
(1913, '5592', 'EL COLORADO', 'AR', NULL, NULL),
(1914, '5594', 'LAS CATITAS', 'AR', NULL, NULL),
(1915, '5595', 'CUPILES', 'AR', NULL, NULL),
(1916, '5596', 'MENDOZA', 'AR', NULL, NULL),
(1917, '5598', 'DESAGUADERO, DEPTO. LA PAZ', 'AR', NULL, NULL),
(1918, '5600', 'SAN RAFAEL', 'AR', NULL, NULL),
(1919, '5601', 'LAS PAREDES', 'AR', NULL, NULL),
(1920, '5602', 'SAN RAFAEL', 'AR', NULL, NULL),
(1921, '5603', 'RAMA CAIDA', 'AR', NULL, NULL),
(1922, '5605', 'BALLOFET', 'AR', NULL, NULL),
(1923, '5607', 'SAN RAFAEL', 'AR', NULL, NULL),
(1924, '5609', 'MONTE COMAN', 'AR', NULL, NULL),
(1925, '5611', 'BALDE EL SOSNEADO', 'AR', NULL, NULL),
(1926, '5613', 'MALARGUE', 'AR', NULL, NULL),
(1927, '5615', 'COLONIA PASCUAL IACARINI', 'AR', NULL, NULL),
(1928, '5620', 'GENERAL ALVEAR', 'AR', NULL, NULL),
(1929, '5621', 'AGUA DE TORRE, DEPARTAMENTO CHICAL', 'AR', NULL, NULL),
(1930, '5622', 'VIILLA ATUEL', 'AR', NULL, NULL),
(1931, '5623', 'ATUEL SUD', 'AR', NULL, NULL),
(1932, '5624', 'KILOMETRO 47,005, APEADERO FCGSM', 'AR', NULL, NULL),
(1933, '5626', 'CORONEL DORREGO', 'AR', NULL, NULL),
(1934, '5632', 'COLONIA ALVEAR, FCDFS', 'AR', NULL, NULL),
(1935, '5634', 'BOWEN', 'AR', NULL, NULL),
(1936, '5636', 'BAJADA NUEVA', 'AR', NULL, NULL),
(1937, '5637', 'CORRAL DE LORCA', 'AR', NULL, NULL),
(1938, '5665', 'VISTA FLORES', 'AR', NULL, NULL),
(1939, '5700', 'SAN LUIS', 'AR', NULL, NULL),
(1940, '5701', 'JUANA KOSLAY', 'AR', NULL, NULL),
(1941, '5702', 'SAN LUIS - CAP', 'AR', NULL, NULL),
(1942, '5703', 'AHI VEREMOS', 'AR', NULL, NULL),
(1943, '5705', 'SAN FRANCISCO DEL MONTE DE ORO', 'AR', NULL, NULL),
(1944, '5707', 'ALGARROBAL,BALDE DE PUERTAS,.ANTA', 'AR', NULL, NULL),
(1945, '5709', 'BAÑADITO VIEJO', 'AR', NULL, NULL),
(1946, '5710', 'LA PUNTA', 'AR', NULL, NULL),
(1947, '5711', 'QUINES', 'AR', NULL, NULL),
(1948, '5713', 'BALDECITO', 'AR', NULL, NULL),
(1949, '5715', 'BALDE DE LAS CAÑAS CORDOBA', 'AR', NULL, NULL),
(1950, '5717', 'EL CALDEN', 'AR', NULL, NULL),
(1951, '5719', 'AGUA AMARGA', 'AR', NULL, NULL),
(1952, '5721', 'BEAZLEY', 'AR', NULL, NULL),
(1953, '5722', 'ACASAPE', 'AR', NULL, NULL),
(1954, '5724', 'ALTO PENCOSO', 'AR', NULL, NULL),
(1955, '5728', 'COLONIA LA LUISA', 'AR', NULL, NULL),
(1956, '5730', 'VILLA MERCEDES', 'AR', NULL, NULL),
(1957, '5731', 'JUANTE', 'AR', NULL, NULL),
(1958, '5732', 'VILLA MERCEDES - SAN LUIS', 'AR', NULL, NULL),
(1959, '5733', 'VILLA REYNOLDS', 'AR', NULL, NULL),
(1960, '5735', 'COLONIA BELLA VISTA', 'AR', NULL, NULL),
(1961, '5736', 'COMANDANTE GRANVILLE', 'AR', NULL, NULL),
(1962, '5738', 'JUSTO DARACT', 'AR', NULL, NULL),
(1963, '5741', 'ALTO VERDE', 'AR', NULL, NULL),
(1964, '5743', 'LA ISABEL', 'AR', NULL, NULL),
(1965, '5750', 'LA TOMA', 'AR', NULL, NULL),
(1966, '5751', 'AGUA SALADA', 'AR', NULL, NULL),
(1967, '5753', 'AGUA LINDA', 'AR', NULL, NULL),
(1968, '5755', 'ALTO DEL MOLLE', 'AR', NULL, NULL),
(1969, '5757', 'CRUZ DE CAÑA,EL MANANTIAL ESCONDIDO', 'AR', NULL, NULL),
(1970, '5758', 'JUANA KASLAY', 'AR', NULL, NULL),
(1971, '5759', 'NASCHEL', 'AR', NULL, NULL),
(1972, '5763', 'GRAL. URQUIZA', 'AR', NULL, NULL),
(1973, '5770', 'CONCARAN', 'AR', NULL, NULL),
(1974, '5771', 'ALANICES', 'AR', NULL, NULL),
(1975, '5772', 'CAÑADA LA NEGRA CORDOBA', 'AR', NULL, NULL),
(1976, '5773', 'TILISARAO', 'AR', NULL, NULL),
(1977, '5775', 'ALGARROBAL,RENCA,DEPTO.CHACABUCO', 'AR', NULL, NULL),
(1978, '5777', 'SANTA ROSA DE CONLARA', 'AR', NULL, NULL),
(1979, '5779', 'LA CHILCA,DEPTO.JUNIN', 'AR', NULL, NULL),
(1980, '5800', 'RIO CUARTO CORDOBA CORDOBA', 'AR', NULL, NULL),
(1981, '5801', '4 VIENTOS CORDOBA', 'AR', NULL, NULL),
(1982, '5802', 'RIO CUARTO CORDOBA CORDOBA', 'AR', NULL, NULL),
(1983, '5803', 'LA CAÑADA GRANDE CORDOBA', 'AR', NULL, NULL),
(1984, '5804', 'RIO CUARTO CORDOBA CORDOBA', 'AR', NULL, NULL),
(1985, '5805', 'LAS HIGUERAS CORDOBA CORDOBA', 'AR', NULL, NULL),
(1986, '5806', 'RIO CUATRO CORDOBA CORDOBA', 'AR', NULL, NULL),
(1987, '5807', 'CHARRAS CORDOBA CORDOBA', 'AR', NULL, NULL),
(1988, '5808', 'RIO CUARTO', 'AR', NULL, NULL),
(1989, '5809', 'GRAL CABRERA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1990, '5811', 'CORONEL BAIGORRIA CORDOBA', 'AR', NULL, NULL),
(1991, '5813', 'ALCIRA ESTACION GIGENA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1992, '5815', 'ELENA CORDOBA', 'AR', NULL, NULL),
(1993, '5817', 'BERROTARAN CORDOBA', 'AR', NULL, NULL),
(1994, '5819', 'CARNERILLO CORDOBA CORDOBA', 'AR', NULL, NULL),
(1995, '5821', 'CAMPO SAN ANTONIO CORDOBA', 'AR', NULL, NULL),
(1996, '5823', 'LOS CONDORES CORDOBA CORDOBA', 'AR', NULL, NULL),
(1997, '5825', 'SANTA CATALINA CORDOBA CORDOBA', 'AR', NULL, NULL),
(1998, '5827', 'LAS VERTIENTES CORDOBA', 'AR', NULL, NULL),
(1999, '5829', 'CHAÑARITOS CORDOBA', 'AR', NULL, NULL),
(2000, '5831', 'CHACHAHUE CORDOBA', 'AR', NULL, NULL),
(2001, '5833', 'ACHIRAS, DEPARTAMENTO RIO 4° CORDOBA', 'AR', NULL, NULL),
(2002, '5835', 'VILLA DEL CARMEN', 'AR', NULL, NULL),
(2003, '5837', 'CHAJAN CORDOBA', 'AR', NULL, NULL),
(2004, '5839', 'ESTACION PUNTA DE AGUA CORDOBA', 'AR', NULL, NULL),
(2005, '5841', 'CAROLINA CORDOBA', 'AR', NULL, NULL),
(2006, '5843', 'ADELIA MARIA CORDOBA', 'AR', NULL, NULL),
(2007, '5845', 'BULNES CORDOBA', 'AR', NULL, NULL),
(2008, '5847', 'CNEL MOLDES CORDOBA CORDOBA', 'AR', NULL, NULL),
(2009, '5848', 'COLONIA RIPAMONTI CORDOBA', 'AR', NULL, NULL),
(2010, '5850', 'RIO TERCERO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2011, '5851', 'COLONIA SANTA CATALINA CORDOBA', 'AR', NULL, NULL),
(2012, '5853', 'CORRALITO CORDOBA', 'AR', NULL, NULL),
(2013, '5854', 'ALMAFUERTE CORDOBA', 'AR', NULL, NULL),
(2014, '5856', 'EMBALSE CORDOBA CORDOBA', 'AR', NULL, NULL),
(2015, '5857', '2¦ USINA CORDOBA', 'AR', NULL, NULL),
(2016, '5858', 'EMBALSE CORDOBA CORDOBA', 'AR', NULL, NULL),
(2017, '5859', 'ARROYO SAN ANTONIO CORDOBA', 'AR', NULL, NULL),
(2018, '5862', 'VILLA DEL DIQUE CORDOBA', 'AR', NULL, NULL),
(2019, '5864', 'EL TORREON CORDOBA', 'AR', NULL, NULL),
(2020, '5865', 'COLONIA VIDELA CORDOBA', 'AR', NULL, NULL),
(2021, '5870', 'VILLA DOLORES CORDOBA CORDOBA', 'AR', NULL, NULL),
(2022, '5871', 'ACOSTILLA CORDOBA', 'AR', NULL, NULL),
(2023, '5873', 'ARBOLES BLANCOS CORDOBA', 'AR', NULL, NULL),
(2024, '5875', 'ACHIRAS, DEPARTAMENTO SAN JAVIER CORDOBA', 'AR', NULL, NULL),
(2025, '5877', 'YACANTO CORDOBA', 'AR', NULL, NULL),
(2026, '5879', 'CORRALITO SAN JAVIER CORDOBA', 'AR', NULL, NULL),
(2027, '5881', 'MERLO', 'AR', NULL, NULL),
(2028, '5883', 'VILLA LARCA', 'AR', NULL, NULL),
(2029, '5885', 'VILLA DE LAS ROSAS CORDOBA CORDOBA', 'AR', NULL, NULL),
(2030, '5887', 'BAJO EL MOLINO CORDOBA', 'AR', NULL, NULL),
(2031, '5889', 'MINA CLAVERO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2032, '5891', 'SAN ALBERTO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2033, '5893', 'ALTO GRANDE CORDOBA', 'AR', NULL, NULL),
(2034, '5900', 'VILLA MARIA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2035, '5901', 'VILLA MARIA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2036, '5903', 'VILLA NUEVA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2037, '5905', 'ANA ZUMARAN CORDOBA', 'AR', NULL, NULL),
(2038, '5907', 'ALTO ALEGRE, DEPARTAMENTO UNION CORDOBA', 'AR', NULL, NULL),
(2039, '5909', 'ARROYO ALGODON CORDOBA', 'AR', NULL, NULL),
(2040, '5911', 'LA PLAYOSA CORDOBA', 'AR', NULL, NULL),
(2041, '5913', 'CORRAL DEL BAJO CORDOBA', 'AR', NULL, NULL),
(2042, '5915', 'CAMPO AMBROGGIO CORDOBA', 'AR', NULL, NULL),
(2043, '5917', 'ARROYO CABRAL CORDOBA', 'AR', NULL, NULL),
(2044, '5919', 'DALMACIO VELEZ SARSFIELD CORDOBA CORDOBA', 'AR', NULL, NULL),
(2045, '5921', 'LAS PERDICES CORDOBA', 'AR', NULL, NULL),
(2046, '5923', 'GENERAL DEHEZA CORDOBA', 'AR', NULL, NULL),
(2047, '5925', 'LA PALESTINA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2048, '5927', 'TICINO CORDOBA', 'AR', NULL, NULL),
(2049, '5929', 'HERNANDO CORDOBA', 'AR', NULL, NULL),
(2050, '5931', 'LAS ISLETILLAS CORDOBA', 'AR', NULL, NULL),
(2051, '5933', 'TANCHACA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2052, '5935', 'VILLA ASCASUBI CORDOBA', 'AR', NULL, NULL),
(2053, '5936', 'TIO PUJIO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2054, '5940', 'LAS VARILLAS CORDOBA CORDOBA', 'AR', NULL, NULL),
(2055, '5941', 'COLONIA ANGELITA CORDOBA', 'AR', NULL, NULL),
(2056, '5943', 'S.M.LASPIUR CORDOBA CORDOBA', 'AR', NULL, NULL),
(2057, '5945', 'COLONIA GENERAL DEHEZA CORDOBA', 'AR', NULL, NULL),
(2058, '5947', 'EL ARAÑADO CORDOBA', 'AR', NULL, NULL),
(2059, '5949', 'ALICIA CORDOBA', 'AR', NULL, NULL),
(2060, '5951', 'EL FLORENTINO CORDOBA', 'AR', NULL, NULL),
(2061, '5960', 'RIO 2° CORDOBA', 'AR', NULL, NULL),
(2062, '5961', 'BAJO DE GOMEZ CORDOBA', 'AR', NULL, NULL),
(2063, '5963', 'VILLA DEL ROSARIO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2064, '5965', 'COLAZO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2065, '5967', 'LUQUE CORDOBA CORDOBA', 'AR', NULL, NULL),
(2066, '5968', 'HERNANDO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2067, '5969', 'CALCHIN CORDOBA CORDOBA', 'AR', NULL, NULL),
(2068, '5972', 'PILAR CORDOBA CORDOBA', 'AR', NULL, NULL),
(2069, '5974', 'LAGUNA LARGA CORDOBA', 'AR', NULL, NULL),
(2070, '5980', 'OLIVA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2071, '5984', 'JAMES CRAIK CORDOBA', 'AR', NULL, NULL),
(2072, '5986', 'ONCATIVO CORDOBA', 'AR', NULL, NULL),
(2073, '5987', 'CAMPO ROSSIANO CORDOBA', 'AR', NULL, NULL),
(2074, '5988', 'INDEPENDENCIA CORDOBA', 'AR', NULL, NULL),
(2075, '5989', 'BAJO DEL CARMEN CORDOBA', 'AR', NULL, NULL),
(2076, '6000', 'JUNIN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2077, '6001', 'AGUSTINA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2078, '6002', 'JUNIN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2079, '6003', 'ASCENCION , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2080, '6005', 'ARENALES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2081, '6007', 'ARRIBEÑOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2082, '6009', 'SAN MARCELO', 'AR', NULL, NULL),
(2083, '6013', 'BAIGORRITA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2084, '6015', 'LOS TOLDOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2085, '6017', 'SAN EMILIO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2086, '6018', 'COLONIA LOS BOSQUES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2087, '6022', 'LA ORIENTAL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2088, '6030', 'VEDIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2089, '6031', 'DE BRUYN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2090, '6032', 'LEANDRO N. ALEM , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2091, '6034', 'ALBERDI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2092, '6036', 'DIEGO DE ALVEAR', 'AR', NULL, NULL),
(2093, '6039', 'CHRISTOPHERSEN', 'AR', NULL, NULL),
(2094, '6042', '2 HERMANOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2095, '6050', 'GENERAL PINTO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2096, '6051', 'INGENIERO BALBIN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2097, '6053', 'GERMANIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2098, '6058', 'PAZOS KANKI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2099, '6062', 'CORONEL GRANADA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2100, '6063', 'PORVENIR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2101, '6064', 'AMEGHINO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2102, '6065', 'BLAQUIER , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2103, '6070', 'LINCOLN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2104, '6071', 'BERMUDEZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2105, '6073', 'EL TRIUNFO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2106, '6075', 'ARENAZA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2107, '6077', 'PASTEUR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2108, '6078', 'BAYAUCA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2109, '6100', 'RUFINO', 'AR', NULL, NULL),
(2110, '6101', 'VILLA SABOYA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2111, '6103', 'AMENABAR', 'AR', NULL, NULL),
(2112, '6105', 'CAÑADA SECA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2113, '6106', 'AARON CASTELLANOS', 'AR', NULL, NULL),
(2114, '6120', 'LABOULAYE CORDOBA CORDOBA', 'AR', NULL, NULL),
(2115, '6121', 'COLONIA VALLE GRANDE CORDOBA', 'AR', NULL, NULL),
(2116, '6123', 'COLONIA SANTA ANA CORDOBA', 'AR', NULL, NULL),
(2117, '6125', 'SERRANO CORDOBA', 'AR', NULL, NULL),
(2118, '6127', 'JOVITA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2119, '6128', 'LEGUIZAMON CORDOBA', 'AR', NULL, NULL),
(2120, '6132', 'GENERAL LEVALLE CORDOBA CORDOBA', 'AR', NULL, NULL),
(2121, '6134', 'COLONIA LA PROVIDENCIA CORDOBA', 'AR', NULL, NULL),
(2122, '6140', 'VICUÑA MACKENNA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2123, '6141', 'COLONIA LA CARMENCITA CORDOBA', 'AR', NULL, NULL),
(2124, '6142', 'GENERAL SOLER CORDOBA', 'AR', NULL, NULL),
(2125, '6144', 'LAGUNA OSCURA CORDOBA', 'AR', NULL, NULL),
(2126, '6200', 'REALICO', 'AR', NULL, NULL),
(2127, '6201', 'CHANILAO', 'AR', NULL, NULL),
(2128, '6203', 'EL OLIVO', 'AR', NULL, NULL),
(2129, '6205', 'INGENIERO LUIGGI', 'AR', NULL, NULL),
(2130, '6207', 'ALTA ITALIA', 'AR', NULL, NULL),
(2131, '6212', 'ADOLFO VAN PRAET', 'AR', NULL, NULL),
(2132, '6213', 'PARERA', 'AR', NULL, NULL),
(2133, '6214', 'COLONIA LA MARGARITA', 'AR', NULL, NULL),
(2134, '6216', 'BAGUAL', 'AR', NULL, NULL),
(2135, '6220', 'BERNARDO LARROUDE', 'AR', NULL, NULL),
(2136, '6221', 'INTENDENTE ALVEAR', 'AR', NULL, NULL),
(2137, '6223', 'CORONEL CHARLONE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2138, '6225', 'BURMEISTER CORDOBA', 'AR', NULL, NULL),
(2139, '6227', 'ONAGOITY CORDOBA', 'AR', NULL, NULL),
(2140, '6228', 'CORONEL HILARIO LAGOS', 'AR', NULL, NULL),
(2141, '6230', 'GENERAL VILLEGAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2142, '6231', '3 ALGARROBOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2143, '6233', 'CONDARCO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2144, '6235', 'VILLA SAUZE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2145, '6237', 'AMERICA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2146, '6239', 'GONZALEZ MORENO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2147, '6241', 'EMILIO V. BUNGE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2148, '6242', 'DRABBLE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2149, '6244', 'BANDERALO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2150, '6269', 'LA COLINA', 'AR', NULL, NULL),
(2151, '6270', 'COLONIA BOERO CORDOBA', 'AR', NULL, NULL),
(2152, '6271', 'NICOLAS BRUZONE CORDOBA CORDOBA', 'AR', NULL, NULL),
(2153, '6273', 'EL PAMPERO, EMBARCADERO FCGSM CORDOBA', 'AR', NULL, NULL),
(2154, '6275', 'VILLA HUIDOBRO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2155, '6277', 'BUENA ESPERANZA', 'AR', NULL, NULL),
(2156, '6279', 'FORTIN DE LA PATRIA', 'AR', NULL, NULL),
(2157, '6300', 'SANTA ROSA', 'AR', NULL, NULL),
(2158, '6301', 'MIGUEL RIGLOS', 'AR', NULL, NULL),
(2159, '6302', 'SANTA ROSA', 'AR', NULL, NULL),
(2160, '6303', 'TOAY', 'AR', NULL, NULL),
(2161, '6304', 'SANTA ROSA - LA PAMPA', 'AR', NULL, NULL),
(2162, '6305', 'DOBLAS', 'AR', NULL, NULL),
(2163, '6307', 'MACACHIN', 'AR', NULL, NULL),
(2164, '6309', 'GENERAL MANUEL CAMPOS', 'AR', NULL, NULL),
(2165, '6311', 'GUATRACHE', 'AR', NULL, NULL),
(2166, '6312', 'RICARDO LAVALLE', 'AR', NULL, NULL),
(2167, '6313', 'BAJO DE LAS PALOMAS', 'AR', NULL, NULL),
(2168, '6315', 'COLONIA BARON', 'AR', NULL, NULL),
(2169, '6317', 'LA FLORENCIA', 'AR', NULL, NULL),
(2170, '6319', 'VICTORICA', 'AR', NULL, NULL),
(2171, '6321', 'CAICHUE', 'AR', NULL, NULL),
(2172, '6323', 'SANTA ISABEL', 'AR', NULL, NULL),
(2173, '6325', 'COLONIA DEVOTO', 'AR', NULL, NULL),
(2174, '6326', 'ANGUIL', 'AR', NULL, NULL),
(2175, '6330', 'CATRILO', 'AR', NULL, NULL),
(2176, '6331', 'COLONIA BEAUFORT', 'AR', NULL, NULL),
(2177, '6333', 'QUEMU QUEMU', 'AR', NULL, NULL),
(2178, '6335', 'GRACIARENA ,PARTIDO SALLIQUELO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2179, '6337', 'INGENIERO THOMPSON , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2180, '6338', 'LEUBUCO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2181, '6339', 'SALLIQUELO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2182, '6341', 'COLONIA MURATURE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2183, '6343', 'LOS GAUCHOS ,APEADERO FCDFS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2184, '6345', 'LA BILBAINA', 'AR', NULL, NULL),
(2185, '6346', 'PELLEGRINI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2186, '6348', 'BOCAYUVA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2187, '6352', 'LONQUIMAY', 'AR', NULL, NULL),
(2188, '6354', 'COLONIA LA GAVIOTA', 'AR', NULL, NULL),
(2189, '6360', 'GENERAL PICO', 'AR', NULL, NULL),
(2190, '6361', 'AGUSTONI', 'AR', NULL, NULL),
(2191, '6365', 'AZTEAZU', 'AR', NULL, NULL),
(2192, '6367', 'ARGENTINA BELVEDERE', 'AR', NULL, NULL),
(2193, '6369', 'TRENEL', 'AR', NULL, NULL),
(2194, '6380', 'EDUARDO CASTEX', 'AR', NULL, NULL),
(2195, '6381', 'CAMPO CARETTO', 'AR', NULL, NULL),
(2196, '6383', 'MONTE NIEVAS', 'AR', NULL, NULL),
(2197, '6385', 'PICHI HUINCA', 'AR', NULL, NULL),
(2198, '6387', 'CALEUFU', 'AR', NULL, NULL),
(2199, '6389', 'ARIZONA', 'AR', NULL, NULL),
(2200, '6400', 'TRENQUE LAUQUEN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2201, '6401', 'SUNDBLAD , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2202, '6403', 'FORTIN OLAVARRIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2203, '6405', '30 DE AGOSTO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2204, '6407', 'GIRODIAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2205, '6409', 'TRES LOMAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2206, '6411', 'BRAVO DEL 2 , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2207, '6417', 'CASBAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2208, '6422', '1¦ JUNTA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2209, '6424', 'BERUTTI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2210, '6430', 'CARUHE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2211, '6431', 'ESTACION LAGO EPECUEN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2212, '6433', 'ARTURO VATTEONE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2213, '6435', 'GUAMINI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2214, '6437', 'ALAMOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2215, '6438', 'MASUREL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2216, '6439', 'LAGUNA ALSINA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2217, '6441', 'COLONIA BARON HIRSCH , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2218, '6443', 'ARANO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2219, '6450', 'PEHUAJO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2220, '6451', 'ANCON , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2221, '6453', 'CARLOS SALAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2222, '6455', 'CARLOS TEJEDOR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2223, '6457', 'INGENIERO BEAUGEY , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2224, '6459', 'COLONIA SERE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2225, '6461', 'CAPITAN CASTRO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2226, '6463', 'ALAGON , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2227, '6465', 'HENDERSON , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2228, '6467', 'EL TRIO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2229, '6469', 'ASTURIAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2230, '6471', 'SALAZAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2231, '6472', 'FRANCISCO MADERO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2232, '6474', 'JUAN JOSE PASO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2233, '6475', 'ESTEBAN DE LUCA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2234, '6476', 'CHICLANA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2235, '6500', '9 DE JULIO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2236, '6501', '12 DE OCTUBRE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2237, '6503', 'DESVIO KM. 234 , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2238, '6505', 'DUDIGNAC , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2239, '6507', 'CORBETT , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2240, '6509', 'DEL VALLE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2241, '6511', 'HALE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2242, '6513', 'COLONIA LAS YESCAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2243, '6515', 'CARLOS MARIA NAON , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2244, '6516', 'AMALIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2245, '6530', 'CARLOS CASARES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2246, '6531', 'MOCTEZUMA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2247, '6533', 'QUIROGA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2248, '6535', 'BELLOCQ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2249, '6537', 'EL CAMOATI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2250, '6538', 'LA DORITA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2251, '6550', 'BOLIVAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2252, '6551', 'PIROVANO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2253, '6553', 'URDAMPILLETA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2254, '6555', 'DAIREAUX , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2255, '6557', 'ARBOLEDAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2256, '6559', 'RECALDE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2257, '6561', 'BLANCAGRANDE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2258, '6593', 'ARBOLEDAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2259, '6600', 'MERCEDES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2260, '6601', 'ALTAMIRA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2261, '6603', 'INGENIERO WILLIAMS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2262, '6605', 'NAVARRO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2263, '6607', 'ANASAGASTI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2264, '6608', 'AGOTE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2265, '6612', 'SUIPACHA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2266, '6614', 'FRANKLIN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2267, '6616', 'CASTILLA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2268, '6620', 'CHIVILCOY , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2269, '6621', 'ANDERSON , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2270, '6623', 'INDACOCHEA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2271, '6625', 'CAÑADA LA RICA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2272, '6627', 'ACHUPALLAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2273, '6628', 'COLONIA ZAMBUNGO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2274, '6632', 'BENITEZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2275, '6634', 'ALBERTI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2276, '6640', 'BRAGADO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2277, '6641', 'COMODORO PY , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2278, '6643', 'BAUDRIX , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2279, '6645', 'LA LIMPIA,PTDO. BRAGADO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2280, '6646', 'COLONIA SAN EDUARDO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2281, '6648', 'MECHITA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2282, '6652', 'OLASCOAGA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2283, '6660', '25 DE MAYO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2284, '6661', 'BLAS DURAÑONA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2285, '6663', 'NORBERTO DE LA RIESTRA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2286, '6665', 'PEDERNALES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2287, '6667', 'AGUSTIN MOSCONI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2288, '6700', 'LUJAN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2289, '6701', 'CARLOS KEEN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2290, '6702', 'LUJAN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2291, '6703', 'TORRES LUJAN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2292, '6705', 'VILLA RUIZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2293, '6706', 'JAUREGUI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2294, '6708', 'OPEN DOOR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2295, '6712', 'CORTINEZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2296, '6720', 'SAN ANDRES DE GILES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2297, '6721', 'AZCUENAGA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2298, '6723', 'VILLA ESPIL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2299, '6725', 'CARMEN DE ARECO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2300, '6727', 'GOUIN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2301, '6734', 'RAWSON , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2302, '6740', 'CHACABUCO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2303, '6743', 'COLIQUEO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2304, '6746', 'CUCHA CUCHA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2305, '6748', 'O HIGGINS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2306, '6753', 'EXALTACION DE LA CRUZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2307, '7000', 'TANDIL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2308, '7001', 'TANDIL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2309, '7003', 'MARIA IGNACIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2310, '7005', 'VILLA CACIQUE, BENITO JUAREZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2311, '7007', 'CAMINERA NAPALEOFU , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2312, '7009', 'IRAOLA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2313, '7011', 'JUAN NEPOMUCENO FERNANDEZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2314, '7013', 'DE LA CANAL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2315, '7020', 'BENITO JUAREZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2316, '7021', 'ALZAGA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2317, '7100', 'DOLORES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2318, '7101', 'GENERAL CONESA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2319, '7103', 'GENERAL LAVALLE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2320, '7105', 'SAN CLEMENTE DEL TUYU P. DE LA COSTA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2321, '7106', 'LAS TONINAS P. DE LA COSTA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2322, '7107', 'SANTA TERESITA P. DE LA COSTA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2323, '7108', 'MAR DEL TUYU P. DE LA COSTA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2324, '7109', 'MAR DE AJO DE LA COSTA - PBA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2325, '7110', 'PILA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2326, '7111', 'SAN BERNARDO DEL TUYU , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2327, '7112', 'COSTA AZUL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2328, '7113', 'LA LUCILA DEL MAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2329, '7114', 'CASTELLI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2330, '7116', 'LEZAMA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2331, '7118', 'GENERAL GUIDO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2332, '7119', 'CARI LARQUEA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2333, '7124', 'NUEVA ATLANTIS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2334, '7130', 'CHASCOMUS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2335, '7135', 'COMANDANTE GIRIBONE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2336, '7136', 'ADELA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2337, '7150', 'AYACUCHO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2338, '7151', 'LANGUEYU , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2339, '7153', 'CANGALLO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2340, '7160', 'MAIPU , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2341, '7161', 'LABARDEN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2342, '7163', 'GRAL. JUAN MADARIAGA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2343, '7165', 'VILLA GESELL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2344, '7167', 'PINAMAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2345, '7169', 'JUANCHO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2346, '7172', 'GENERAL PIRAN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2347, '7174', 'CORONEL VIDAL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2348, '7200', 'LAS FLORES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2349, '7201', 'COLMAN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2350, '7203', 'RAUCH , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2351, '7205', 'GUZMAN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2352, '7207', 'EL TRIGO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2353, '7208', 'CORONEL BOERR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2354, '7212', 'DOCTOR DOMINGO HAROSTAGUY , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2355, '7214', 'CACHARI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2356, '7220', 'SAN MIGUEL DEL MONTE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2357, '7221', 'FRANCISCO A. BERRA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2358, '7223', 'GENERAL BELGRANO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2359, '7225', 'VILLANUEVA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2360, '7226', 'GORCHS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2361, '7228', 'ABBOTT , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2362, '7240', 'LOBOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2363, '7241', 'LA PORTEÑA ,PTDO. LOBOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2364, '7243', 'JOSE SANTOS AREVALO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2365, '7245', 'ROQUE PEREZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2366, '7247', 'BARRIENTOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2367, '7249', 'EMPALME LOBOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2368, '7260', 'SALADILLO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2369, '7261', 'SALADILLO NORTE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2370, '7263', 'GENERAL ALVEAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2371, '7265', 'CAZON , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2372, '7267', 'ALVAREZ DE TOLEDO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2373, '7300', 'AZUL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2374, '7301', 'ARIEL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2375, '7303', 'TAPALQUE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2376, '7305', 'ANTONIO DE LOS HEROS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2377, '7307', 'CROTTO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2378, '7311', 'CHILLAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2379, '7313', 'BERNARDO VERA Y PINTADO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2380, '7316', 'FORTIN IRENE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2381, '7318', 'COLONIA HINOJO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2382, '7400', 'OLAVARRIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2383, '7401', 'CANTERAS DE GREGORINI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2384, '7403', 'COLONIA SAN MIGUEL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2385, '7404', 'FORTIN LAVALLE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2386, '7406', 'GENERAL LA MADRID , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2387, '7407', 'LIBANO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2388, '7408', 'LA COLINA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2389, '7412', 'LAS HERMANAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2390, '7414', 'LAPRIDA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2391, '7436', 'LOMA NEGRA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2392, '7500', 'TRES ARROYOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2393, '7501', 'INDIO RICO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2394, '7503', 'ORENSE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2395, '7505', 'BALNEARIO CLAROMECO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2396, '7507', 'EL BOMBERO- TRES ARROYOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2397, '7509', 'ORIENTE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2398, '7511', 'BALNEARIO OCEANO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2399, '7513', 'ADOLFO GONZALES CHAVES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2400, '7515', 'CLAUDIO C. MOLINA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2401, '7517', 'JUAN E. BARRA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2402, '7519', 'BARROW , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2403, '7521', 'SAN CAYETANO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2404, '7525', 'RETA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2405, '7530', 'CORONEL PRINGLES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2406, '7531', 'DESPEÑADEROS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2407, '7533', 'QUIÑIHUAL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2408, '7535', 'PONTAUT , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2409, '7536', 'ESTACION CORONEL PRINGLES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2410, '7540', 'CORONEL SUAREZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2411, '7541', 'SAN JOSE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2412, '7543', 'LA PRIMAVERA ,PTDO. CORONEL SUAREZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2413, '7545', 'HUANGUELEN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2414, '7547', 'CASCADA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2415, '7548', 'CURA MALAL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2416, '7600', 'MAR DEL PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2417, '7601', 'SIERRA DE LOS PADRES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2418, '7602', 'MAR DEL PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2419, '7603', 'MAR DEL PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2420, '7604', 'MAR DEL PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2421, '7605', 'MAR DEL PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2422, '7606', 'MAR DEL PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2423, '7607', 'MIRAMAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2424, '7608', 'MAR DEL PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2425, '7609', 'PLAYA CHAPADMALAL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2426, '7612', 'VIVORATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2427, '7613', 'CALFUCURA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2428, '7614', 'MAR DEL PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2429, '7620', 'BALCARCE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2430, '7621', 'LA SARA ,RAMOS OTERO, PTDO. BALCARC , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2431, '7623', 'CAMPO LA PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2432, '7630', 'NECOCHEA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2433, '7631', 'COSTA BONITA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2434, '7632', 'NECOCHEA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2435, '7633', 'MAORI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2436, '7635', 'LOBERIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2437, '7637', 'LA DULCE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2438, '7639', 'COOPER , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2439, '7641', 'EL PITO ,ENERGIA, PARTIDO NECOCHEA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2440, '8000', 'BAHIA BLANCA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2441, '8001', 'BAHIA BLANCA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2442, '8002', 'BAHIA BLANCA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2443, '8003', 'BAHIA BLANCA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2444, '8101', 'VILLA GENERAL ARIAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2445, '8103', 'ING. WHITE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2446, '8105', 'GENERAL DANIEL CERRI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2447, '8107', 'BASE AERONAVAL COMANDANTE ESPORA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2448, '8109', 'PUNTA ALTA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2449, '8111', 'ARROYO PAREJA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2450, '8113', 'BATERIAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2451, '8115', 'BAJO HONDO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2452, '8117', 'ALFEREZ SAN MARTIN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2453, '8118', 'CABILDO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2454, '8122', 'LA VITICOLA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2455, '8124', 'BERRAONDO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2456, '8126', 'VILLA IRIS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2457, '8127', 'ESTELA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2458, '8129', '17 DE AGOSTO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2459, '8132', 'MEDANOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2460, '8134', 'ARGERICH , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2461, '8136', 'ALGARROBO,PARTIDO VILLARINO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2462, '8138', 'RIO COLORADO', 'AR', NULL, NULL),
(2463, '8142', 'HILARIO ASCASUBI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2464, '8144', 'COLONIA MONTE LA PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2465, '8146', 'MAYOR BURATOVICH , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2466, '8148', 'PEDRO LURO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2467, '8150', 'CORONEL DORREGO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2468, '8151', 'GIL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2469, '8153', 'BALNEARIO MONTE HERMOSO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2470, '8154', 'CALVO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2471, '8156', 'EL PERDIDO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2472, '8158', 'APARICIO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2473, '8160', 'TORNQUIST , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2474, '8162', 'GARCIA DEL RIO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2475, '8163', 'VILLA VENTANA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2476, '8164', 'ARGUEDAS ,DESVIO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2477, '8166', 'SALDUNGARAY , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2478, '8168', 'SIERRA DE LA VENTANA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2479, '8170', 'PIGUE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2480, '8171', 'ESPARTILLAR ,PARTIDO SAAVEDRA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2481, '8172', 'ARROYO CORTO ,PARTIDO SAAVEDRA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2482, '8174', 'SAAVEDRA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2483, '8175', 'GOYENA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2484, '8180', 'PUAN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2485, '8181', 'ALTA VISTA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2486, '8183', 'DARREGUEIRA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2487, '8185', 'CAMPO DEL NORTE AMERICANO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2488, '8187', 'BORDENAVE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2489, '8200', 'GRAL ACHA', 'AR', NULL, NULL),
(2490, '8201', 'PUELEN', 'AR', NULL, NULL),
(2491, '8203', 'LA CHIRLANDIA', 'AR', NULL, NULL),
(2492, '8204', 'BERNASCONI', 'AR', NULL, NULL),
(2493, '8206', 'GENERAL SAN MARTIN', 'AR', NULL, NULL),
(2494, '8208', 'JACINTO ARAUZ', 'AR', NULL, NULL),
(2495, '8212', 'ABRAMO', 'AR', NULL, NULL),
(2496, '8214', 'COLONIA CAZAUX', 'AR', NULL, NULL),
(2497, '8217', 'EL RINCON CHUBUT', 'AR', NULL, NULL),
(2498, '8291', 'PUELCHES', 'AR', NULL, NULL),
(2499, '8300', 'NEUQUEN', 'AR', NULL, NULL),
(2500, '8301', 'COLONIA VALENTINA', 'AR', NULL, NULL),
(2501, '8302', 'NEUQUEN', 'AR', NULL, NULL),
(2502, '8303', '5 SALTOS', 'AR', NULL, NULL),
(2503, '8304', 'NEUQUEN', 'AR', NULL, NULL),
(2504, '8305', 'SAN PATRICIO DEL CHAÑAR', 'AR', NULL, NULL),
(2505, '8306', 'CHELFORO', 'AR', NULL, NULL),
(2506, '8307', 'CATRIEL', 'AR', NULL, NULL),
(2507, '8308', 'VILLA MANZANO', 'AR', NULL, NULL),
(2508, '8309', 'CENTENARIO', 'AR', NULL, NULL),
(2509, '8310', 'PLOTTIER', 'AR', NULL, NULL),
(2510, '8311', 'VILLA EL CHOCON', 'AR', NULL, NULL),
(2511, '8313', 'ARROYITO', 'AR', NULL, NULL),
(2512, '8315', 'PIEDRA DEL AGUILA', 'AR', NULL, NULL),
(2513, '8316', 'PLOTTIER', 'AR', NULL, NULL),
(2514, '8318', 'PLAZA HUINCUL', 'AR', NULL, NULL),
(2515, '8319', 'RINCON DE LOS SAUCES', 'AR', NULL, NULL),
(2516, '8320', 'SENILLOSA', 'AR', NULL, NULL),
(2517, '8322', 'CUTRAL CO', 'AR', NULL, NULL),
(2518, '8324', 'CIPOLLETTI', 'AR', NULL, NULL),
(2519, '8325', 'GENERAL FERNANDEZ ORO', 'AR', NULL, NULL),
(2520, '8326', 'CERVANTES', 'AR', NULL, NULL),
(2521, '8328', 'ALLEN', 'AR', NULL, NULL),
(2522, '8332', 'GENERAL ROCA', 'AR', NULL, NULL),
(2523, '8333', 'AGUADA GUZMAN', 'AR', NULL, NULL),
(2524, '8334', 'INGENIERO HUERGO', 'AR', NULL, NULL),
(2525, '8336', 'VILLA REGINA', 'AR', NULL, NULL),
(2526, '8340', 'ZAPALA', 'AR', NULL, NULL),
(2527, '8341', 'ARROYO QUILLEN', 'AR', NULL, NULL),
(2528, '8345', 'VILLA PEHUENIA', 'AR', NULL, NULL),
(2529, '8347', 'LAS LAJAS', 'AR', NULL, NULL),
(2530, '8349', 'EL HUECU', 'AR', NULL, NULL),
(2531, '8351', 'AGRIO BALSA', 'AR', NULL, NULL),
(2532, '8353', 'TRICAO MALAL', 'AR', NULL, NULL),
(2533, '8354', 'ANDACOLLO', 'AR', NULL, NULL),
(2534, '8355', 'LAS OVEJAS', 'AR', NULL, NULL),
(2535, '8360', 'CHOELE CHOEL', 'AR', NULL, NULL),
(2536, '8361', 'LUIS BELTRAN', 'AR', NULL, NULL),
(2537, '8363', 'LAMARQUE', 'AR', NULL, NULL),
(2538, '8364', 'CORONEL BELISLE', 'AR', NULL, NULL),
(2539, '8366', 'LA TEODOLINA', 'AR', NULL, NULL);
INSERT INTO `GLO_POSTAL_CODE` (`POSTAL_ID`, `POSTAL_CODE`, `DESCR`, `COUNTRY`, `DISABLED`, `DISABLED_DT`) VALUES
(2540, '8370', 'SAN MARTIN DE LOS ANDES', 'AR', NULL, NULL),
(2541, '8371', 'JUNIN DE LOS ANDES', 'AR', NULL, NULL),
(2542, '8373', 'ALIANZA', 'AR', NULL, NULL),
(2543, '8375', 'CAÑADON DEL INDIO', 'AR', NULL, NULL),
(2544, '8400', 'BARILOCHE', 'AR', NULL, NULL),
(2545, '8401', 'BARILOCHE', 'AR', NULL, NULL),
(2546, '8402', 'DINA HUAPI (PILCANIYEU)', 'AR', NULL, NULL),
(2547, '8403', 'BARILOCHE', 'AR', NULL, NULL),
(2548, '8407', 'VILLA LA ANGOSTURA', 'AR', NULL, NULL),
(2549, '8409', 'INCA HUE', 'AR', NULL, NULL),
(2550, '8411', 'LAGUNA FRIAS', 'AR', NULL, NULL),
(2551, '8412', 'CAÑADON DEL CORRAL', 'AR', NULL, NULL),
(2552, '8414', 'YUQUINCHE', 'AR', NULL, NULL),
(2553, '8415', 'AGUADA TRONCOSO', 'AR', NULL, NULL),
(2554, '8416', 'COMALLO', 'AR', NULL, NULL),
(2555, '8417', 'CANLLEQUIN', 'AR', NULL, NULL),
(2556, '8418', 'INGENIERO JACOBACCI', 'AR', NULL, NULL),
(2557, '8422', 'MAQUINCHAO', 'AR', NULL, NULL),
(2558, '8424', 'LOS MENUCOS', 'AR', NULL, NULL),
(2559, '8430', 'EL BOLSON', 'AR', NULL, NULL),
(2560, '8431', 'LAGO PUELO CHUBUT CHUBUT', 'AR', NULL, NULL),
(2561, '8434', 'BUENZANIYEU', 'AR', NULL, NULL),
(2562, '8500', 'VIEDMA', 'AR', NULL, NULL),
(2563, '8501', 'BALNEARIO EL CONDOR', 'AR', NULL, NULL),
(2564, '8503', 'GENERAL CONESA', 'AR', NULL, NULL),
(2565, '8504', 'CARMEN DE PATAGONES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2566, '8505', 'GUARDIA MITRE', 'AR', NULL, NULL),
(2567, '8506', 'BAHIA SAN BLAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2568, '8507', 'BALNEARIO EL CONDOR', 'AR', NULL, NULL),
(2569, '8508', 'STROEDER , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2570, '8512', 'VILLALONGA - BAHIA BLANCA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2571, '8514', 'GRAL. LORENZO VINTTER', 'AR', NULL, NULL),
(2572, '8520', 'SAN ANTONIO OESTE', 'AR', NULL, NULL),
(2573, '8521', 'BALNEARIO LAS GRUTAS', 'AR', NULL, NULL),
(2574, '8532', 'SIERRA GRANDE', 'AR', NULL, NULL),
(2575, '8534', 'MINISTRO RAMOS MEXIA', 'AR', NULL, NULL),
(2576, '8536', 'VALCHETA', 'AR', NULL, NULL),
(2577, '9000', 'COMODORO RIVADAVIA CHUBUT CHUBUT', 'AR', NULL, NULL),
(2578, '9001', 'RADA TILLY CHUBUT CHUBUT', 'AR', NULL, NULL),
(2579, '9002', 'COMODORO RIVADAVIA CHUBUT CHUBUT', 'AR', NULL, NULL),
(2580, '9003', 'COMODORO RIVADAVIA CHUBUT CHUBUT', 'AR', NULL, NULL),
(2581, '9005', 'COMODORO RIVADAVIA CHUBUT CHUBUT', 'AR', NULL, NULL),
(2582, '9006', 'COMODORO RIVADAVIA CHUBUT CHUBUT', 'AR', NULL, NULL),
(2583, '9007', 'EL JAGUEL CHUBUT', 'AR', NULL, NULL),
(2584, '9008', 'COMODORO RIVADAVIA CHUBUT CHUBUT', 'AR', NULL, NULL),
(2585, '9009', 'COMODORO RIVADAVIA B° DIADEMA ARG. CHUBUT CHUBUT', 'AR', NULL, NULL),
(2586, '9010', 'COMODORO RIVADAVIA CHUBUT CHUBUT', 'AR', NULL, NULL),
(2587, '9011', 'CALETA OLIVIA', 'AR', NULL, NULL),
(2588, '9013', 'CAÑADON SECO', 'AR', NULL, NULL),
(2589, '9015', 'PICO TRUNCADO', 'AR', NULL, NULL),
(2590, '9017', 'LAS HERAS', 'AR', NULL, NULL),
(2591, '9019', 'FITZ ROY', 'AR', NULL, NULL),
(2592, '9020', 'SARMIENTO CHUBUT CHUBUT', 'AR', NULL, NULL),
(2593, '9021', 'COLHUE HUAPI CHUBUT', 'AR', NULL, NULL),
(2594, '9023', 'BUEN PASTO CHUBUT', 'AR', NULL, NULL),
(2595, '9030', 'PASO RIO MAYO CHUBUT', 'AR', NULL, NULL),
(2596, '9031', 'BAJO LA CANCHA CHUBUT', 'AR', NULL, NULL),
(2597, '9033', 'ALTO RIO SENGUER CHUBUT', 'AR', NULL, NULL),
(2598, '9035', 'ARROYO CHALIA CHUBUT', 'AR', NULL, NULL),
(2599, '9037', 'ALDEA BELEIRO CHUBUT', 'AR', NULL, NULL),
(2600, '9039', 'HITO 45 CHUBUT', 'AR', NULL, NULL),
(2601, '9040', 'PERITO MORENO', 'AR', NULL, NULL),
(2602, '9041', 'LOS ANTIGUOS', 'AR', NULL, NULL),
(2603, '9050', 'PUERTO DESEADO', 'AR', NULL, NULL),
(2604, '9051', 'CABO BLANCO', 'AR', NULL, NULL),
(2605, '9053', 'AGUADA GRANDE', 'AR', NULL, NULL),
(2606, '9100', 'TRELEW CHUBUT CHUBUT', 'AR', NULL, NULL),
(2607, '9101', 'ALTO DE LAS PLUMAS CHUBUT', 'AR', NULL, NULL),
(2608, '9102', 'TRELEW - CHUBUT CHUBUT CHUBUT', 'AR', NULL, NULL),
(2609, '9103', 'RAWSON CHUBUT CHUBUT', 'AR', NULL, NULL),
(2610, '9104', 'RAWSON CHUBUT CHUBUT', 'AR', NULL, NULL),
(2611, '9105', 'GAIMAN CHUBUT CHUBUT', 'AR', NULL, NULL),
(2612, '9107', 'DOLAVON CHUBUT CHUBUT', 'AR', NULL, NULL),
(2613, '9111', 'BAHIA BUSTAMANTE CHUBUT', 'AR', NULL, NULL),
(2614, '9113', 'FLORENTINO AMEGHINO CHUBUT', 'AR', NULL, NULL),
(2615, '9120', 'PUERTO MADRYN CHUBUT CHUBUT', 'AR', NULL, NULL),
(2616, '9121', 'GASTRE CHUBUT CHUBUT', 'AR', NULL, NULL),
(2617, '9123', 'AGUADA DULCE CHUBUT', 'AR', NULL, NULL),
(2618, '9200', 'ESQUEL CHUBUT CHUBUT', 'AR', NULL, NULL),
(2619, '9201', 'ARROYO LA PAZ CHUBUT', 'AR', NULL, NULL),
(2620, '9203', 'TREVELIN CHUBUT CHUBUT', 'AR', NULL, NULL),
(2621, '9207', 'ARROYO GUILLAIA CHUBUT', 'AR', NULL, NULL),
(2622, '9210', 'BOQUETA BOLSON CHUBUT', 'AR', NULL, NULL),
(2623, '9211', 'EPUYEN CHUBUT CHUBUT', 'AR', NULL, NULL),
(2624, '9213', 'CAÑADON CALIENTE CHUBUT', 'AR', NULL, NULL),
(2625, '9217', 'CHOLILA CHUBUT CHUBUT', 'AR', NULL, NULL),
(2626, '9219', 'EL CONDOR CHUBUT', 'AR', NULL, NULL),
(2627, '9220', 'CAÑADON LA MADERA CHUBUT', 'AR', NULL, NULL),
(2628, '9221', 'VALLE HONDO CHUBUT', 'AR', NULL, NULL),
(2629, '9223', 'GOBERNADOR COSTA CHUBUT', 'AR', NULL, NULL),
(2630, '9225', 'FRONTERA DE RIO PICO CHUBUT', 'AR', NULL, NULL),
(2631, '9227', 'CHILQUENILAHUE CHUBUT', 'AR', NULL, NULL),
(2632, '9300', 'PUERTO SANTA CRUZ', 'AR', NULL, NULL),
(2633, '9301', 'EL CHALTEN', 'AR', NULL, NULL),
(2634, '9303', 'CMTE LUIS PIEDRABUENA', 'AR', NULL, NULL),
(2635, '9305', 'CAÑADA DE LAS VACAS', 'AR', NULL, NULL),
(2636, '9310', 'PUERTO SAN JULIAN', 'AR', NULL, NULL),
(2637, '9311', 'GOB. GREGORES', 'AR', NULL, NULL),
(2638, '9313', 'CARA MALA', 'AR', NULL, NULL),
(2639, '9315', 'BAJO CARACOLES', 'AR', NULL, NULL),
(2640, '9398', 'ROSPENTEK -RIO TURBIO', 'AR', NULL, NULL),
(2641, '9400', 'RIO GALLEGOS', 'AR', NULL, NULL),
(2642, '9401', 'DIEGO E. RITCHIE', 'AR', NULL, NULL),
(2643, '9402', 'RIO GALLEGOS', 'AR', NULL, NULL),
(2644, '9403', 'RIO GALLEGOS', 'AR', NULL, NULL),
(2645, '9405', 'EL CALAFATE', 'AR', NULL, NULL),
(2646, '9407', 'RIO TURBIO', 'AR', NULL, NULL),
(2647, '9408', '28 DE NOVIEMBRE - GUER AIKE', 'AR', NULL, NULL),
(2648, '9409', 'ISLAS MALVINAS', 'AR', NULL, NULL),
(2649, '9410', 'USHUAIA', 'AR', NULL, NULL),
(2650, '9411', 'BAHIA LUNA', 'AR', NULL, NULL),
(2651, '9420', 'RIO GRANDE', 'AR', NULL, NULL),
(2652, '9421', 'FRIGORIFICO CAP - RIO GRANDE', 'AR', NULL, NULL),
(2653, 'E583', 'LA BARRANQUITA CORDOBA', 'AR', NULL, NULL),
(2654, '11100', 'MONTEVIDEO - URUGUAY', 'AR', NULL, NULL),
(2655, '90200', 'LAS PIDRAS - CANELONES URUGUAY CHICLAYO', 'AR', NULL, NULL),
(2656, 'A4407', 'LA SILLETA', 'AR', NULL, NULL),
(2657, 'A4421', 'LA MERCED', 'AR', NULL, NULL),
(2658, 'A4427', 'SAN CARLOS', 'AR', NULL, NULL),
(2659, 'A4449', 'LAS LAJITAS', 'AR', NULL, NULL),
(2660, 'A4530', 'SAN RAMON DE LA NUEVA ORAN', 'AR', NULL, NULL),
(2661, 'A4533', 'HIPOLITO YRIGOYEN', 'AR', NULL, NULL),
(2662, 'A4534', 'PICHANAL', 'AR', NULL, NULL),
(2663, 'B1506', 'BILLINGHURST , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2664, 'B1613', 'PABLO NOGUES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2665, 'B1615', 'GRAND BOURG , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2666, 'B1619', 'MAQUINISTA SAVIO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2667, 'B1623', 'DIQUE LUJAN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2668, 'B1627', 'ZELAYA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2669, 'B1628', 'LOMA VERDE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2670, 'B1633', 'EMPALME , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2671, 'B1635', 'LA LONJA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2672, 'B1646', 'VIRREYES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2673, 'B1650', 'VILLA LYNCH , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2674, 'B1657', 'PABLO PODESTA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2675, 'B1664', 'MANUEL ALBERTI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2676, 'B1667', 'AREA DE PROMOCION EL TRIANGULO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2677, 'B1669', 'LA LONJA - PILAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2678, 'B1682', 'MARTIN CORONADO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2679, 'B1684', 'CASEROS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2680, 'B1686', 'WILLIAMS MORRIS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2681, 'B1706', 'VILLA SARMIENTO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2682, 'B1713', 'UDAONDO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2683, 'B1742', 'PASO DEL REY , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2684, 'B1751', 'VILLA INSUPERABLE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2685, 'B1761', 'PONTEVEDRA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2686, 'B1768', 'VILLA CELINA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2687, 'B1774', 'ALDO BONZI , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2688, 'B1801', 'CANNING , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2689, 'B1804', 'CANNING , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2690, 'B1821', 'INGENIERO BUDGE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2691, 'B1824', 'GERLI LANUS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2692, 'B1834', 'TURDERA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2693, 'B1841', 'EL JAG?EL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2694, 'B1842', 'ESTEBAN ECHEVERRIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2695, 'B1843', 'SAN FRANCISCO SOLANO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2696, 'B1846', 'MALVINAS ARGENTINAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2697, 'B1849', 'SAN FRANCISCO SOLANO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2698, 'B1876', 'BON BOSCO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2699, 'B1882', 'GOBERNADOR COSTA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2700, 'B1884', 'VILLA ESPAÑA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2701, 'B1885', 'PLATANOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2702, 'B1886', 'SOURIGUES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2703, 'B1888', 'VILLA VATTEONE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2704, 'B1889', 'VILLA VATTEONE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2705, 'B1901', 'LISANDRO OLMOS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2706, 'B1903', 'ABASTO LA PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2707, 'B1913', 'ATALAYA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2708, 'B1926', 'ENSENADA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2709, 'B2812', 'EXALTACION DE LA CRUZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2710, 'B2901', 'LA EMILIA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2711, 'B2912', 'VILLA GENERAL SAVIO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2712, 'B2913', 'VILLA GENERAL SAVIO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2713, 'B6079', 'ROBERTS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2714, 'B6608', 'OLIVERA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2715, 'B7116', 'PILA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2716, 'B7165', 'MAR DE LAS PAMPAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2717, 'B7167', 'OSTENDE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2718, 'B7174', 'CORONEL VIDAL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2719, 'B7515', 'DE LA GAMA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2720, 'B7601', 'BATAN , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2721, 'B7609', 'MAR CHIQUITA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2722, 'B7637', 'NICANOR OLIVERA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2723, 'B8109', 'VILLA GENERAL ARIAS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2724, 'B8324', 'FERRI', 'AR', NULL, NULL),
(2725, 'B8368', 'CORONEL BELISLE', 'AR', NULL, NULL),
(2726, 'D5701', 'POTRERO DE LOS FUNES', 'AR', NULL, NULL),
(2727, 'D5755', 'LIBERTADOR GENERAL SAN MARTIN', 'AR', NULL, NULL),
(2728, 'D5871', 'LOS CAJONES', 'AR', NULL, NULL),
(2729, 'D5883', 'CARPINTERIA', 'AR', NULL, NULL),
(2730, 'D6216', 'UNION', 'AR', NULL, NULL),
(2731, 'E2826', 'ALDEA SAN ANTONIO', 'AR', NULL, NULL),
(2732, 'E3101', 'ALDEA BRASILERA', 'AR', NULL, NULL),
(2733, 'E3122', 'EL PALENQUE', 'AR', NULL, NULL),
(2734, 'E3134', 'HASENKAMP', 'AR', NULL, NULL),
(2735, 'E3144', 'SAUCE DE LUNA', 'AR', NULL, NULL),
(2736, 'E3201', 'COLONIA YERUA', 'AR', NULL, NULL),
(2737, 'E3202', 'COLONIA AYUI', 'AR', NULL, NULL),
(2738, 'E3212', 'LOS CHARRUAS', 'AR', NULL, NULL),
(2739, 'F5383', 'OLTA', 'AR', NULL, NULL),
(2740, 'G4313', 'BREA POZO', 'AR', NULL, NULL),
(2741, 'G4332', 'COLONIA DORA', 'AR', NULL, NULL),
(2742, 'G5250', 'OJO DE AGUA', 'AR', NULL, NULL),
(2743, 'G5253', 'SUMAMPA', 'AR', NULL, NULL),
(2744, 'H3503', 'PUERTO VILELAS CHACO CHACO', 'AR', NULL, NULL),
(2745, 'H3545', 'VILLA BERTHET CHACO CHACO', 'AR', NULL, NULL),
(2746, 'H3701', 'ALMIRANTE BROWN CHACO CHACO', 'AR', NULL, NULL),
(2747, 'H3733', 'ITIN CHACO CHACO', 'AR', NULL, NULL),
(2748, 'H3734', 'GANCEDO CHACO CHACO', 'AR', NULL, NULL),
(2749, 'J4531', 'AGUAS BLANCAS', 'AR', NULL, NULL),
(2750, 'J5403', 'CALINGASTA', 'AR', NULL, NULL),
(2751, 'J5407', 'RIVADAVIA', 'AR', NULL, NULL),
(2752, 'J5427', 'POCITO ABERASTAIN', 'AR', NULL, NULL),
(2753, 'J5435', 'LA CIENAGUITA', 'AR', NULL, NULL),
(2754, 'J5443', 'VILLA SANTA ROSA', 'AR', NULL, NULL),
(2755, 'J5465', 'RODEO', 'AR', NULL, NULL),
(2756, 'K4707', 'SAN ISIDRO', 'AR', NULL, NULL),
(2757, 'K4723', 'LOS ALTOS', 'AR', NULL, NULL),
(2758, 'K4724', 'COLONIA NUEVA CONETA', 'AR', NULL, NULL),
(2759, 'K4751', 'PUERTA DEL CORRAL QUEMADO', 'AR', NULL, NULL),
(2760, 'L6385', 'ARATA', 'AR', NULL, NULL),
(2761, 'L8201', '25 DE MAYO', 'AR', NULL, NULL),
(2762, 'L8214', 'COLONIA SANTA MARIA', 'AR', NULL, NULL),
(2763, 'M5505', 'CARRODILLA', 'AR', NULL, NULL),
(2764, 'M5509', 'VISTALBA', 'AR', NULL, NULL),
(2765, 'M5511', 'GENERAL GUTIERREZ', 'AR', NULL, NULL),
(2766, 'M5517', 'TRES ESQUINAS DE CRUZ DE PIEDRA', 'AR', NULL, NULL),
(2767, 'M5519', 'DORREGO', 'AR', NULL, NULL),
(2768, 'M5533', 'VILLA TULUMAYA', 'AR', NULL, NULL),
(2769, 'M5539', 'EL CHALLAO', 'AR', NULL, NULL),
(2770, 'M5545', 'USPALLATA', 'AR', NULL, NULL),
(2771, 'M5579', 'REDUCCION', 'AR', NULL, NULL),
(2772, 'M5585', 'MEDRANO', 'AR', NULL, NULL),
(2773, 'M5587', 'SAN ROQUE', 'AR', NULL, NULL),
(2774, 'M5603', 'CUADRO BENEGAS', 'AR', NULL, NULL),
(2775, 'M5664', 'VILLA TULUMAYA', 'AR', NULL, NULL),
(2776, 'N3322', 'SAN IGNACIO', 'AR', NULL, NULL),
(2777, 'N3326', 'SANTO PIPO', 'AR', NULL, NULL),
(2778, 'N3338', 'EL SOBERBIO', 'AR', NULL, NULL),
(2779, 'N3361', 'GUARANI', 'AR', NULL, NULL),
(2780, 'N3363', 'SANTA RITA', 'AR', NULL, NULL),
(2781, 'N3364', 'SAN VICENTE', 'AR', NULL, NULL),
(2782, 'N3366', 'BERNARDO DE IRIGOYEN', 'AR', NULL, NULL),
(2783, 'P3601', 'SAN FRANCISO DE LAISHI', 'AR', NULL, NULL),
(2784, 'P3609', 'MAYOR VILLAFAÑE', 'AR', NULL, NULL),
(2785, 'P3620', 'COMANDANTE FONTANA', 'AR', NULL, NULL),
(2786, 'P3621', 'FORTIN CABO 1° LUGONES', 'AR', NULL, NULL),
(2787, 'P3640', 'LAGUNA NAICK NECK', 'AR', NULL, NULL),
(2788, 'Q8305', 'AÑELO', 'AR', NULL, NULL),
(2789, 'Q8313', 'PICUN LEUFU', 'AR', NULL, NULL),
(2790, 'Q8345', 'ALUMINE', 'AR', NULL, NULL),
(2791, 'Q8349', 'LONCOPUE', 'AR', NULL, NULL),
(2792, 'Q8353', 'CHOS MALAL', 'AR', NULL, NULL),
(2793, 'Q8403', 'ALICURA', 'AR', NULL, NULL),
(2794, 'R8305', 'CAMPO GRANDE', 'AR', NULL, NULL),
(2795, 'R8326', 'CHICHINALES', 'AR', NULL, NULL),
(2796, 'R8336', 'GRAL. ENRIQUE GODOY', 'AR', NULL, NULL),
(2797, 'R8337', 'CHICHINALES', 'AR', NULL, NULL),
(2798, 'R8367', 'POMONA', 'AR', NULL, NULL),
(2799, 'R8406', 'DINA HUAPI', 'AR', NULL, NULL),
(2800, 'R8416', 'ANECON GRANDE', 'AR', NULL, NULL),
(2801, 'S2105', 'CORONEL DOMINGUEZ', 'AR', NULL, NULL),
(2802, 'S2115', 'MAXIMO PAZ', 'AR', NULL, NULL),
(2803, 'S2123', 'PUJATO', 'AR', NULL, NULL),
(2804, 'S2125', 'ZAVALLA', 'AR', NULL, NULL),
(2805, 'S2127', 'GENERAL LAGOS', 'AR', NULL, NULL),
(2806, 'S2175', 'VILLA MUGUETA', 'AR', NULL, NULL),
(2807, 'S2204', 'TIMBUES', 'AR', NULL, NULL),
(2808, 'S2212', 'MONJE', 'AR', NULL, NULL),
(2809, 'S2216', 'SERODINO', 'AR', NULL, NULL),
(2810, 'S2222', 'DIAZ', 'AR', NULL, NULL),
(2811, 'S2252', 'MONJE', 'AR', NULL, NULL),
(2812, 'S2255', 'LOPEZ', 'AR', NULL, NULL),
(2813, 'S2301', 'BELLA ITALIA', 'AR', NULL, NULL),
(2814, 'S2324', 'TACUARI', 'AR', NULL, NULL),
(2815, 'S2342', 'CURUPAITY', 'AR', NULL, NULL),
(2816, 'S2345', 'VILLA TRINIDAD', 'AR', NULL, NULL),
(2817, 'S2409', 'ZENON PEREYRA', 'AR', NULL, NULL),
(2818, 'S2449', 'SAN MARTIN DE LAS ESCOBAS', 'AR', NULL, NULL),
(2819, 'S2601', 'MURPHY', 'AR', NULL, NULL),
(2820, 'S2609', 'MARIA TERESA', 'AR', NULL, NULL),
(2821, 'S2639', 'GODEKEN', 'AR', NULL, NULL),
(2822, 'S2643', 'CAFFERATA', 'AR', NULL, NULL),
(2823, 'S3001', 'CAYASTA', 'AR', NULL, NULL),
(2824, 'S3011', 'SA PEREIRA', 'AR', NULL, NULL),
(2825, 'S3018', 'RECREO', 'AR', NULL, NULL),
(2826, 'S3044', 'GOBERNADOR CRESPO', 'AR', NULL, NULL),
(2827, 'S3056', 'MARGARITA', 'AR', NULL, NULL),
(2828, 'S3516', 'FLORENCIA', 'AR', NULL, NULL),
(2829, 'T4101', 'LOS POCITOS', 'AR', NULL, NULL),
(2830, 'T4105', 'EL MANANTIAL', 'AR', NULL, NULL),
(2831, 'T4111', 'VILLA LASTENIA', 'AR', NULL, NULL),
(2832, 'T4113', 'VILLA DE LEALES', 'AR', NULL, NULL),
(2833, 'T4117', 'DELFIN GALLO', 'AR', NULL, NULL),
(2834, 'T4129', 'SAN PABLO', 'AR', NULL, NULL),
(2835, 'T4176', 'LA MADRID', 'AR', NULL, NULL),
(2836, 'T4178', 'ALDERETES', 'AR', NULL, NULL),
(2837, 'T4179', 'RANCHILLOS', 'AR', NULL, NULL),
(2838, 'T4182', 'LOS RALOS', 'AR', NULL, NULL),
(2839, 'U9103', 'PLAYA UNION CHUBUT CHUBUT', 'AR', NULL, NULL),
(2840, 'U9201', 'TECKA CHUBUT CHUBUT', 'AR', NULL, NULL),
(2841, 'U9210', 'EL MAITEN CHUBUT CHUBUT', 'AR', NULL, NULL),
(2842, 'U9211', 'EL HOYO CHUBUT CHUBUT', 'AR', NULL, NULL),
(2843, 'U9220', 'JOSE DE SAN MARTIN CHUBUT CHUBUT', 'AR', NULL, NULL),
(2844, 'W3401', 'SANTA ANA DE LOS GUACARAS', 'AR', NULL, NULL),
(2845, 'W3409', 'PASO DE LA PATRIA', 'AR', NULL, NULL),
(2846, 'W3416', 'EL SOMBRERO', 'AR', NULL, NULL),
(2847, 'W3418', 'EMPEDRADO', 'AR', NULL, NULL),
(2848, 'W3421', 'SANTA ROSA', 'AR', NULL, NULL),
(2849, 'W3423', 'CONCEPCION', 'AR', NULL, NULL),
(2850, 'X2415', 'PORTEÑA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2851, 'X2435', 'COLONIA LA TORDILLA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2852, 'X2563', 'NOETINGER CORDOBA CORDOBA', 'AR', NULL, NULL),
(2853, 'X2568', 'MORRISON CORDOBA CORDOBA', 'AR', NULL, NULL),
(2854, 'X2592', 'GENERAL ROCA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2855, 'X2651', 'VIAMONTE CORDOBA CORDOBA', 'AR', NULL, NULL),
(2856, 'X2671', 'SANTA EUFEMIA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2857, 'X5012', 'VILLA ESQUIU CORDOBA CORDOBA', 'AR', NULL, NULL),
(2858, 'X5101', 'MALAGUEÑO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2859, 'X5107', 'AGUA DE ORO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2860, 'X5109', 'UNQUILLO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2861, 'X5119', 'BOUWER CORDOBA CORDOBA', 'AR', NULL, NULL),
(2862, 'X5124', 'SANTIAGO TEMPLE CORDOBA CORDOBA', 'AR', NULL, NULL),
(2863, 'X5137', 'LA PARA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2864, 'X5139', 'MARULL CORDOBA CORDOBA', 'AR', NULL, NULL),
(2865, 'X5149', 'SALDAN CORDOBA CORDOBA', 'AR', NULL, NULL),
(2866, 'X5151', 'LA CALERA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2867, 'X5152', 'VILLA SANTA CRUZ DEL LAGO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2868, 'X5153', 'SN ANTONIO DE ARREDONDO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2869, 'X5155', 'TANTI CORDOBA CORDOBA', 'AR', NULL, NULL),
(2870, 'X5182', 'LOS COCOS CORDOBA CORDOBA', 'AR', NULL, NULL),
(2871, 'X5186', 'ALTA GRACIA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2872, 'X5187', 'VILLA SAN NICOLAS CORDOBA CORDOBA', 'AR', NULL, NULL),
(2873, 'X5189', 'VILLA CIUDAD PARQUE CORDOBA CORDOBA', 'AR', NULL, NULL),
(2874, 'X5191', 'SAN AGUSTIN CORDOBA CORDOBA', 'AR', NULL, NULL),
(2875, 'X5194', 'LA CUMBRECITA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2876, 'X5197', 'VILLA YACANTO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2877, 'X5199', 'SAN IGNACIO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2878, 'X5212', 'SARMIENTO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2879, 'X5214', 'QUILINO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2880, 'X5238', 'LAS PEÑAS CORDOBA CORDOBA', 'AR', NULL, NULL),
(2881, 'X5284', 'VILLA DE SOTO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2882, 'X5813', 'ALCIRA GIGENA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2883, 'X5823', 'LAS PEÑAS CORDOBA CORDOBA', 'AR', NULL, NULL),
(2884, 'X5829', 'SAMPACHO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2885, 'X5841', 'SAN BASILIO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2886, 'X5864', 'VILLA RUMIPAL CORDOBA CORDOBA', 'AR', NULL, NULL),
(2887, 'X5867', 'LOS CERRILLOS CORDOBA CORDOBA', 'AR', NULL, NULL),
(2888, 'X5871', 'SAN JOSE CORDOBA CORDOBA', 'AR', NULL, NULL),
(2889, 'X5879', 'LA PAZ CORDOBA CORDOBA', 'AR', NULL, NULL),
(2890, 'X5885', 'LOS HORNILLOS CORDOBA CORDOBA', 'AR', NULL, NULL),
(2891, 'X5891', 'VILLA CURA BROCHERO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2892, 'X5901', 'LA LAGUNA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2893, 'X5913', 'POZO DEL MOLLE CORDOBA CORDOBA', 'AR', NULL, NULL),
(2894, 'X5931', 'PAMPAYASTA SUR CORDOBA CORDOBA', 'AR', NULL, NULL),
(2895, 'X5945', 'SACANTA CORDOBA CORDOBA', 'AR', NULL, NULL),
(2896, 'X5961', 'COSTA SACATE CORDOBA CORDOBA', 'AR', NULL, NULL),
(2897, 'X5965', 'LAS JUNTURAS CORDOBA CORDOBA', 'AR', NULL, NULL),
(2898, 'X5975', 'MATORRALES CORDOBA CORDOBA', 'AR', NULL, NULL),
(2899, 'X6144', 'WASHINGTON CORDOBA CORDOBA', 'AR', NULL, NULL),
(2900, 'X6270', 'HUINCA RENANCO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2901, 'X6271', 'DEL CAMPILLO CORDOBA CORDOBA', 'AR', NULL, NULL),
(2902, 'Y4601', 'RIO BLANCO', 'AR', NULL, NULL),
(2903, 'Y4603', 'EL CARMEN', 'AR', NULL, NULL),
(2904, 'B16HIG', 'AREA DE PROMOCION EL TRIANGULO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2905, '74002KMR', 'SAN MIGUEL DE TUCUMAN', 'AR', NULL, NULL),
(2906, '88066065', 'FLORIANOPOLIS - SANTA CATARINA', 'AR', NULL, NULL),
(2907, 'A4400EHQ', 'SALTA - ST', 'AR', NULL, NULL),
(2908, 'A4404BEF', 'SALTA', 'AR', NULL, NULL),
(2909, 'A4404CGQ', 'SALTA CAPITAL', 'AR', NULL, NULL),
(2910, 'A4406BDQ', 'SALTA', 'AR', NULL, NULL),
(2911, 'A4408GDL', 'SALTA', 'AR', NULL, NULL),
(2912, 'A4408KDB', 'SALTA', 'AR', NULL, NULL),
(2913, 'A4412BID', 'SALTA', 'AR', NULL, NULL),
(2914, 'B1606AQK', 'VILLA ADELINA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2915, 'B1606BMA', 'CARAPACHAY , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2916, 'B1615GWG', 'AREA DE PROMOCION EL TRIANGULO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2917, 'B1624BSI', 'RINCON DE MILBERG , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2918, 'B1624ESZ', 'TIGRE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2919, 'B1660ITZ', 'JOSE C. PAZ , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2920, 'B1683DBA', 'MARTIN CORONADO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2921, 'B1721GMG', 'Pque. SAN MARTIN - MERLO MERLO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2922, 'B1724CRD', 'MARIANO ACOSTA MERLO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2923, 'B1823COE', 'LANUS , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2924, 'B1869CQT', 'AVELLANEDA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2925, 'B1873BMG', 'AVELLANEDA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2926, 'B1873BPH', 'AVELLANEDA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2927, 'B1883ENP', 'BERNAL OESTE , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2928, 'B1900EFN', 'LA PLATA - LP , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2929, 'B1908ABG', 'LA PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2930, 'B1914KJR', 'LA PLATA - , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2931, 'B1914MOK', 'LA PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2932, 'B6230ACN', 'GENERAL VILLEGAS - , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2933, 'B6339ARF', 'SALLIQUELO , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2934, 'B6602AFX', 'MERCEDES , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2935, 'B6622BGJ', 'CHIVILCOY , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2936, 'B7165HCU', 'VILLA GESELL DE LA COSTA - PBA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2937, 'B7167AHU', 'PINAMAR , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2938, 'B7300FJN', 'AZUL , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2939, 'B7303AOD', 'TAPALQUE - , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2940, 'B7400DKA', 'Olavarria - PBA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2941, 'B7400FQH', 'OLAVARRIA - PBA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2942, 'B7540DKI', 'CORONEL SUAREZ - PBA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2943, 'B7602AYC', 'MAR DEL PLATA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2944, 'B7630CCS', 'NECOCHEA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2945, 'B8000JRJ', 'BAHIA BLANCA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2946, 'B8001HKR', 'BAHIA BLANCA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2947, 'B8504AGA', 'Carmen de Patagones - PBA , PROVINCIA DE BUENOS AIRES', 'AR', NULL, NULL),
(2948, 'C1070AAG', 'CAPITAL FEDERAL C.A.B.A. C.A.B.A.', 'AR', NULL, NULL),
(2949, 'C1092AAD', 'CAPITAL FEDERAL - C.A.B.A. C.A.B.A.', 'AR', NULL, NULL),
(2950, 'C1093ABC', 'MONSERRAT C.A.B.A. C.A.B.A.', 'AR', NULL, NULL),
(2951, 'C1223AAD', 'CAP C.A.B.A. C.A.B.A.', 'AR', NULL, NULL),
(2952, 'C1406ADH', 'Capital Federal C.A.B.A. C.A.B.A.', 'AR', NULL, NULL),
(2953, 'C1417AYU', 'CAPITAL FEDERAL C.A.B.A. C.A.B.A.', 'AR', NULL, NULL),
(2954, 'C1425AUK', 'CAP C.A.B.A. C.A.B.A.', 'AR', NULL, NULL),
(2955, 'C1425AVK', 'CAPITA FEDERAL C.A.B.A. C.A.B.A.', 'AR', NULL, NULL),
(2956, 'C1429DXC', 'CAPITAL FEDERAL - C.A.B.A. C.A.B.A.', 'AR', NULL, NULL),
(2957, 'C1431CGE', 'CAPITAL FEDERAL - C.A.B.A. C.A.B.A.', 'AR', NULL, NULL),
(2958, 'D5700ICR', 'SAN LUIS -', 'AR', NULL, NULL),
(2959, 'D5702FIE', 'SAN LUIS', 'AR', NULL, NULL),
(2960, 'D5702JRX', 'SAN LUIS', 'AR', NULL, NULL),
(2961, 'D5730CCE', 'MERCEDES - SAN LUIS', 'AR', NULL, NULL),
(2962, 'D5730EAE', 'VILLA MERCEDES -  SL', 'AR', NULL, NULL),
(2963, 'D5732ABQ', 'VILLA MERCEDES', 'AR', NULL, NULL),
(2964, 'D5732BPA', 'VILLA MERCEDES -', 'AR', NULL, NULL),
(2965, 'D5732JNC', 'VILLA MERCEDES', 'AR', NULL, NULL),
(2966, 'D5773BNC', 'TILISARAO', 'AR', NULL, NULL),
(2967, 'D5881XAF', 'EL RINCON', 'AR', NULL, NULL),
(2968, 'E2822DWI', 'GUALEGUAYCHU', 'AR', NULL, NULL),
(2969, 'E2822EZA', 'GUALEGUAYCHU', 'AR', NULL, NULL),
(2970, 'E3100FHR', 'PARANA -', 'AR', NULL, NULL),
(2971, 'E3100FXK', 'PARANA -', 'AR', NULL, NULL),
(2972, 'E3104KXA', 'PARANA', 'AR', NULL, NULL),
(2973, 'E3200AGH', 'CONCORDIA - ER', 'AR', NULL, NULL),
(2974, 'E3202FUB', 'CONCORDIA - ER', 'AR', NULL, NULL),
(2975, 'E3260AXE', 'CONCEPCION DEL URUGUAY - ER', 'AR', NULL, NULL),
(2976, 'E3264AMH', 'CONCEPCION DEL URUGUAY', 'AR', NULL, NULL),
(2977, 'E3264BBK', 'CONCEPCION DEL URUGUAY', 'AR', NULL, NULL),
(2978, 'E3264BTD', 'CONCEPCION DEL URUGUAY', 'AR', NULL, NULL),
(2979, 'E3264CHG', 'CONCEPCION DEL URUGUAY', 'AR', NULL, NULL),
(2980, 'E3264CJF', 'CONCEPCION DEL URUGUAY', 'AR', NULL, NULL),
(2981, 'E3264CJN', 'CONCEPCION DEL URUGUAY', 'AR', NULL, NULL),
(2982, 'E3264CTE', 'CONCEPCION DEL URUGUAY', 'AR', NULL, NULL),
(2983, 'E3264DID', 'CONCEPCION DEL URUGUAY', 'AR', NULL, NULL),
(2984, 'G3747XAK', 'CAMPO GALLO', 'AR', NULL, NULL),
(2985, 'G4202BYH', 'SANTIAGO DEL ESTERO', 'AR', NULL, NULL),
(2986, 'G4204DSA', 'SANTIAGO DEL ESTERO', 'AR', NULL, NULL),
(2987, 'H3500APM', 'RESISTENCIA - CHACO CHACO', 'AR', NULL, NULL),
(2988, 'H3502BPA', 'RESISTENCIA CHACO CHACO', 'AR', NULL, NULL),
(2989, 'H3504APD', 'RESISTENCIA CHACO CHACO', 'AR', NULL, NULL),
(2990, 'H3504APE', 'RESISTENCIA CHACO CHACO', 'AR', NULL, NULL),
(2991, 'H3504ELD', 'RESISTENCIA CHACO CHACO', 'AR', NULL, NULL),
(2992, 'H3508BAM', 'RESISTENCIA CHACO CHACO', 'AR', NULL, NULL),
(2993, 'H3508ENT', 'RESISTENCIA - CHC CHACO CHACO', 'AR', NULL, NULL),
(2994, 'H3700IDA', 'R. SAENZ PEÑA - CHC CHACO CHACO', 'AR', NULL, NULL),
(2995, 'H3700JQG', 'Presidencia Roque Saenz Pe¤a - CHC CHACO CHACO', 'AR', NULL, NULL),
(2996, 'J5402CWA', 'SAN JUAN', 'AR', NULL, NULL),
(2997, 'J5402DID', 'SAN JUAN', 'AR', NULL, NULL),
(2998, 'J5402ECJ', 'SAN JUAN', 'AR', NULL, NULL),
(2999, 'J5402ECP', 'SAN JUAN', 'AR', NULL, NULL),
(3000, 'J5402FTE', 'SAN JUAN - CAP.', 'AR', NULL, NULL),
(3001, 'J5402GAD', 'SAN JUAN', 'AR', NULL, NULL),
(3002, 'J5423IEV', 'RAWSON', 'AR', NULL, NULL),
(3003, 'J5425FMK', 'VILLA SAN DAMIAN - RAWSON', 'AR', NULL, NULL),
(3004, 'J5425GJB', 'VILLA KRAUSE - SAN JUAN', 'AR', NULL, NULL),
(3005, 'K4700BMJ', 'SAN FERNANDO DEL VALLE DE CATAMARCA', 'AR', NULL, NULL),
(3006, 'K4700EOD', 'SAN FERNANDO DEL VALLE', 'AR', NULL, NULL),
(3007, 'L6303BFK', 'TOAY -  LP', 'AR', NULL, NULL),
(3008, 'M5500EBU', 'MENDOZA -', 'AR', NULL, NULL),
(3009, 'M5502AXP', 'MENDOZA -', 'AR', NULL, NULL),
(3010, 'M5502BLQ', 'MENDOZA', 'AR', NULL, NULL),
(3011, 'M5502BUK', 'MENDOZA', 'AR', NULL, NULL),
(3012, 'M5504HCS', 'GODOY CRUZ', 'AR', NULL, NULL),
(3013, 'M5504HHJ', 'GODOY CRUZ - MENDOZA', 'AR', NULL, NULL),
(3014, 'M5505XAA', 'CARBOMETAL', 'AR', NULL, NULL),
(3015, 'M5577DCW', 'RIVADAVIA -', 'AR', NULL, NULL),
(3016, 'M5626EAT', 'DORREGO - GUAYMALLEN', 'AR', NULL, NULL),
(3017, 'N3300ABZ', 'Posadas -  MS', 'AR', NULL, NULL),
(3018, 'N3301BOX', 'POSADAS', 'AR', NULL, NULL),
(3019, 'N3328ACB', 'JARDIN AMERICA - MISIONES', 'AR', NULL, NULL),
(3020, 'N3361AQC', 'OBERA -', 'AR', NULL, NULL),
(3021, 'N3380EXE', 'ELDORADO - MISIONES', 'AR', NULL, NULL),
(3022, 'Q8300BKE', 'NEUQUEN - NEUQUEN', 'AR', NULL, NULL),
(3023, 'Q8304EFH', 'Neuquen - NQ', 'AR', NULL, NULL),
(3024, 'Q8370DMS', 'SAN MARTIN DE LOS ANDES', 'AR', NULL, NULL),
(3025, 'R8307DCB', 'Catriel -  RN', 'AR', NULL, NULL),
(3026, 'R8325BBJ', 'GRAL. FERNANDEZ ORO', 'AR', NULL, NULL),
(3027, 'R8328CZB', 'ALLEN - GRAL. ROCA', 'AR', NULL, NULL),
(3028, 'R8400BBA', 'SAN CARLOS DE BARILOCHE -', 'AR', NULL, NULL),
(3029, 'R8402AGP', 'SAN CARLOS DE BARILOCHE', 'AR', NULL, NULL),
(3030, 'R8500ASI', 'VIEDMA - RIO NEGRO', 'AR', NULL, NULL),
(3031, 'R8500BNH', 'VIEDMA', 'AR', NULL, NULL),
(3032, 'R8505XAD', 'BOCA DE LA TRAVESIA', 'AR', NULL, NULL),
(3033, 'R8507ALA', 'VIEDMA - RIO NEGRO', 'AR', NULL, NULL),
(3034, 'S2003DAA', 'ROSARIO', 'AR', NULL, NULL),
(3035, 'S2004GRA', 'ROSARIO', 'AR', NULL, NULL),
(3036, 'S2005LRF', 'ROSARIO', 'AR', NULL, NULL),
(3037, 'S2005PLB', 'ROSARIO', 'AR', NULL, NULL),
(3038, 'S2011DBD', 'ROSARIO', 'AR', NULL, NULL),
(3039, 'S2012GMP', 'ROSARIO', 'AR', NULL, NULL),
(3040, 'S3000AKC', 'SANTA FE', 'AR', NULL, NULL),
(3041, 'S3001XAO', 'COLASTINE NORTE', 'AR', NULL, NULL),
(3042, 'S3002AZC', 'SANTA FE - SF', 'AR', NULL, NULL),
(3043, 'S3002CFU', 'SANTA FE', 'AR', NULL, NULL),
(3044, 'S3002FTF', 'SANTA FE', 'AR', NULL, NULL),
(3045, 'S3004AVX', 'SANTA FE', 'AR', NULL, NULL),
(3046, 'S3004CAY', 'SANTA FE', 'AR', NULL, NULL),
(3047, 'S3004GSO', 'SANTA FE', 'AR', NULL, NULL),
(3048, 'S3004HDI', 'SANTA FE', 'AR', NULL, NULL),
(3049, 'S3004IKN', 'SANTA FE', 'AR', NULL, NULL),
(3050, 'S3004JIE', 'SANTA FE', 'AR', NULL, NULL),
(3051, 'S3004KJB', 'SANTA FE', 'AR', NULL, NULL),
(3052, 'S3004LPE', 'SANTA FE', 'AR', NULL, NULL),
(3053, 'S3004LSU', 'SANTA FE', 'AR', NULL, NULL),
(3054, 'S3013BXI', 'SAN CARLOS CENTRO', 'AR', NULL, NULL),
(3055, 'T4000CNR', 'SAN MIGUEL DE TUCUMAN -', 'AR', NULL, NULL),
(3056, 'T4000CNU', 'SAN MIGUEL DE TUCUMAN', 'AR', NULL, NULL),
(3057, 'T4000NYF', 'SAN MIGUEL DE TUCUMAN - TC', 'AR', NULL, NULL),
(3058, 'T4001ADO', 'TUCUMAN', 'AR', NULL, NULL),
(3059, 'T4001CID', 'SAN MIGUEL DE TUCUMAN', 'AR', NULL, NULL),
(3060, 'T4001FCD', 'SAN MIGUEL DE TUCUMAN', 'AR', NULL, NULL),
(3061, 'T4001GGN', 'S. M. DE TUCUMAN', 'AR', NULL, NULL),
(3062, 'T4001IKA', 'SAN MIGUEL DE TUCUMAN', 'AR', NULL, NULL),
(3063, 'T4001IYD', 'SAN MIGUEL DE TUCUMAN - TC', 'AR', NULL, NULL),
(3064, 'T4001JAB', 'SAN MIGUEL DE TUCUMAN', 'AR', NULL, NULL),
(3065, 'T4001JLP', 'SAN MIGUEL DE TUCUMAN', 'AR', NULL, NULL),
(3066, 'T4001JMH', 'SAN MIGUEL DE TUCUMAN', 'AR', NULL, NULL),
(3067, 'T4001JUF', 'TUCUMAN', 'AR', NULL, NULL),
(3068, 'T4001LVD', 'TUCUMAN', 'AR', NULL, NULL),
(3069, 'T4001MVF', 'S. M. DE TUCUMAN', 'AR', NULL, NULL),
(3070, 'T4001PEA', 'SAN MIGUEL DE TUCUMAN', 'AR', NULL, NULL),
(3071, 'T4002DVP', 'SAN MIGUEL DE TUCUMAN', 'AR', NULL, NULL),
(3072, 'T4002IVL', 'SAN MIGUEL DE TUCUMAN', 'AR', NULL, NULL),
(3073, 'T4002JZB', 'S. M. DE TUCUMAN', 'AR', NULL, NULL),
(3074, 'T4002KMR', 'SAN MIGUEL DE TUCUMAN', 'AR', NULL, NULL),
(3075, 'T4002PDT', 'SAN MIGUEL DE TUCUMAN -', 'AR', NULL, NULL),
(3076, 'T4146GIA', 'CONCEPCION - TC', 'AR', NULL, NULL),
(3077, 'T4146XAW', 'BRRIO. BELGRANO - TUCUMAN', 'AR', NULL, NULL),
(3078, 'T4149XAI', 'ALPACHIRI - TC', 'AR', NULL, NULL),
(3079, 'T4152AYU', 'AGUILARES - TC', 'AR', NULL, NULL),
(3080, 'T4158XBW', 'CASA DE PIEDRAS - TC', 'AR', NULL, NULL),
(3081, 'U9002EMI', 'COMODORO RIVADAVIA CHUBUT CHUBUT', 'AR', NULL, NULL),
(3082, 'U9002HHF', 'TRELEW CHUBUT CHUBUT', 'AR', NULL, NULL),
(3083, 'U9002JUJ', 'COMODORO RIVADAVIA ESCALANTE CHUBUT', 'AR', NULL, NULL),
(3084, 'U9002JWM', 'COMODORO RIVADAVIA CHUBUT CHUBUT', 'AR', NULL, NULL),
(3085, 'U9002KNL', 'COMODORO RIVADAVIA ESCALANTE CHUBUT', 'AR', NULL, NULL),
(3086, 'U9003LHZ', 'COMODORO RIVADAVIA CHUBUT CHUBUT', 'AR', NULL, NULL),
(3087, 'U9010AXA', 'COMODORO RIVADAVIA CHUBUT CHUBUT', 'AR', NULL, NULL),
(3088, 'U9010CDH', 'CIUDADELA - COMODORO RIVADAVIA CHUBUT CHUBUT', 'AR', NULL, NULL),
(3089, 'U9010CFD', 'COMODORO RIVADAVIA CHUBUT CHUBUT', 'AR', NULL, NULL),
(3090, 'U9010EAV', 'COMODORO RIVADAVIA ESCALANTE CHUBUT', 'AR', NULL, NULL),
(3091, 'U9020XAO', 'ARROYO QUILLA - SARMIENTO -CHUBUT CHUBUT CHUBUT', 'AR', NULL, NULL),
(3092, 'U9100GII', 'TRELEW - CHUBUT CHUBUT CHUBUT', 'AR', NULL, NULL),
(3093, 'U9102AHA', 'TRELEW CHUBUT CHUBUT', 'AR', NULL, NULL),
(3094, 'U9102BTH', 'TRELEW CHUBUT CHUBUT', 'AR', NULL, NULL),
(3095, 'U9102DTB', 'TRELEW CHUBUT CHUBUT', 'AR', NULL, NULL),
(3096, 'U9102DUQ', 'TRELEW - CHUBUT CHUBUT CHUBUT', 'AR', NULL, NULL),
(3097, 'U9102DZS', 'TRELEW CHUBUT CHUBUT', 'AR', NULL, NULL),
(3098, 'U9102FCC', 'TRELEW RAWSON CHUBUT', 'AR', NULL, NULL),
(3099, 'U9102GCA', 'TRELEW CHUBUT CHUBUT', 'AR', NULL, NULL),
(3100, 'U9102GIX', 'TRELEW CHUBUT CHUBUT', 'AR', NULL, NULL),
(3101, 'U9102HRA', 'TRELEW RAWSON CHUBUT', 'AR', NULL, NULL),
(3102, 'U9102IRA', 'TRELEW CHUBUT CHUBUT', 'AR', NULL, NULL),
(3103, 'U9102IYA', 'TRELEW CHUBUT CHUBUT', 'AR', NULL, NULL),
(3104, 'U9103JDB', 'RAWSON - CHUBUT CHUBUT', 'AR', NULL, NULL),
(3105, 'U9103XAA', 'PLAYA UNION - RAWSON CHUBUT CHUBUT', 'AR', NULL, NULL),
(3106, 'V9410KYM', 'USHUAIA - TF', 'AR', NULL, NULL),
(3107, 'V9420DGI', 'RIO GRANDE -', 'AR', NULL, NULL),
(3108, 'W3226AAE', 'MOCORETA - CR', 'AR', NULL, NULL),
(3109, 'W3230AWN', 'PASO DE LOS LIBRES', 'AR', NULL, NULL),
(3110, 'W3230AYO', 'PASO DE LOS LIBRES - CR', 'AR', NULL, NULL),
(3111, 'W3410AUA', 'CORRIENTES', 'AR', NULL, NULL),
(3112, 'W3410CCR', 'CORRIENTES', 'AR', NULL, NULL),
(3113, 'W3450EUP', 'Goya - CR', 'AR', NULL, NULL),
(3114, 'W3450GHO', 'GOYA - CORRIENTES', 'AR', NULL, NULL),
(3115, 'W3460ASE', 'Curuz£ Cuati  - CORRIENTES', 'AR', NULL, NULL),
(3116, 'X5001AYM', 'CORDOBA - CORDOBA CORDOBA', 'AR', NULL, NULL),
(3117, 'X5001GHO', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(3118, 'X5003BRO', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(3119, 'X5003DCQ', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(3120, 'X5004BAH', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(3121, 'X5008HOL', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(3122, 'X5010FVC', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(3123, 'X5016BMG', 'CORDOBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(3124, 'X5020HKA', 'BARRIO 25 DE MAYO - CBA CORDOBA CORDOBA', 'AR', NULL, NULL),
(3125, 'X5802AXE', 'RIO CUARTO CORDOBA CORDOBA', 'AR', NULL, NULL),
(3126, 'X5804GMN', 'RIO CUARTO CORDOBA CORDOBA', 'AR', NULL, NULL),
(3127, 'X5806CTS', 'RIO CUARTO CORDOBA CORDOBA', 'AR', NULL, NULL),
(3128, 'X5817BKP', 'RIO CUARTO CORDOBA CORDOBA', 'AR', NULL, NULL),
(3129, 'Y4500AID', 'San Pedro - Jujuy -', 'AR', NULL, NULL),
(3130, 'Y4500EVI', 'SAN PEDRO -  JJ', 'AR', NULL, NULL),
(3131, 'Y4502AAO', 'SAN PEDRO', 'AR', NULL, NULL),
(3132, 'Y4502BPB', 'SAN PEDRO -', 'AR', NULL, NULL),
(3133, 'Y4502FKJ', 'Brrio. Bernacchi - SAN PEDRO', 'AR', NULL, NULL),
(3134, 'Y4502GEE', 'SAN PEDRO', 'AR', NULL, NULL),
(3135, 'Y4600AFL', 'SAN SALVADOR DE JUJUY', 'AR', NULL, NULL),
(3136, 'Y4602CHN', 'SAN SALVADOR DE JUJUY', 'AR', NULL, NULL),
(3137, 'Y4602GXE', 'S.S.DE JUJUY', 'AR', NULL, NULL),
(3138, 'Y4604BBJ', 'SAN SALVADOR DE JUJUY', 'AR', NULL, NULL),
(3139, 'Y4604FVN', 'SAN SALVADOR DE JUJUY', 'AR', NULL, NULL),
(3140, 'Y4607AGD', 'JUJUY', 'AR', NULL, NULL),
(3141, 'Y4607HIE', 'SAN SALVADOR DE JUJUY', 'AR', NULL, NULL),
(3142, 'Y4607JHH', 'San Salvador de Jujuy', 'AR', NULL, NULL),
(3143, 'Y4608XAC', 'CNEL ARIAS', 'AR', NULL, NULL),
(3144, 'Y4608XAP', 'PERICO SAN JUAN', 'AR', NULL, NULL),
(3145, 'Y4609AUB', 'SAN SALVADOR DE JUJUY', 'AR', NULL, NULL),
(3146, 'Y4610BTH', 'PERICO - JUJUY', 'AR', NULL, NULL),
(3147, 'Y4613CII', 'PALPALA - JUJUY', 'AR', NULL, NULL),
(3148, 'Z9015CLK', 'Pico Truncado - SC', 'AR', NULL, NULL),
(3149, 'Z9015CLP', 'PICO TRUNCADO -', 'AR', NULL, NULL),
(3150, 'Z9050DRB', 'PUERTO DESEADO -', 'AR', NULL, NULL),
(3151, 'Z9310APP', 'PTO. SAN JULIAN (MAGALLANES)', 'AR', NULL, NULL),
(3152, 'Z9400ALI', 'RIO GALLEGOS - SANTA CRUZ', 'AR', NULL, NULL),
(3153, 'Z9400AZA', 'RIO GALLEGOS - GUER AIKE', 'AR', NULL, NULL),
(3154, 'Z9400BEF', 'RIO GALLEGOS -', 'AR', NULL, NULL),
(3155, 'Z9400DZJ', 'GUER-AIKE - RIO GALLEGOS', 'AR', NULL, NULL),
(3156, 'Z9400GBA', 'RIO GALLEGOS -', 'AR', NULL, NULL),
(3157, 'Z9400GSB', 'RIO GALLEGOS - SC', 'AR', NULL, NULL),
(3158, 'Z9400ICJ', 'Rio Gallegos -  SC', 'AR', NULL, NULL),
(3159, 'Z9400KOF', 'RIO GALLEGOS - SANTA CRUZ', 'AR', NULL, NULL),
(3160, 'Z9402AJF', 'RIO GALLEGOS', 'AR', NULL, NULL),
(3161, 'Z9402AXT', 'RIO GALLEGOS', 'AR', NULL, NULL),
(3162, 'Z9402BSA', 'RIO GALLEGOS', 'AR', NULL, NULL),
(3163, 'Z9402BSJ', 'RIO GALLEGOS', 'AR', NULL, NULL),
(3164, 'Z9402DID', 'RIO GALLEGOS', 'AR', NULL, NULL),
(3165, 'Z9403ADR', 'RIO GALLEGOS', 'AR', NULL, NULL),
(3166, 'Z9403CTD', 'RIO GALLEGOS', 'AR', NULL, NULL),
(3167, 'Z9403EPA', 'RIO GALLEGOS - SC', 'AR', NULL, NULL),
(3168, 'Z9407AOC', 'RIO TURBIO - SANTA CRUZ', 'AR', NULL, NULL),
(3169, 'Z9407FRF', 'Rio Turbio - SC', 'AR', NULL, NULL),
(3170, 'Z9408AHI', '28 DE NOVIEMBRE - GUER AIKE - SC', 'AR', NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_STK_ITEMS_MAIN`
--

CREATE TABLE `GLO_STK_ITEMS_MAIN` (
  `STK_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID REGISTRO',
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID SUCURSAL',
  `STK_CRM` char(1) NOT NULL COMMENT 'CRM',
  `STK_CODE` char(20) NOT NULL COMMENT 'CÓDIGO',
  `STK_PART_NUMBER` varchar(50) DEFAULT NULL COMMENT 'PROVEEDOR',
  `STK_BARCODE` varchar(50) DEFAULT NULL COMMENT 'CÓDIGO DE BARRAS',
  `STK_INVOICE_DESC` varchar(50) NOT NULL COMMENT 'DESCRIPCIÓN',
  `STK_LONG_DESC` varchar(150) DEFAULT NULL,
  `STK_QUANTITY` decimal(28,8) DEFAULT NULL,
  `STK_QTY_UNIT` bigint(20) UNSIGNED NOT NULL COMMENT 'UNIDAD DE MEDIDA',
  `STK_QTY_NOTES` varchar(30) DEFAULT NULL,
  `STK_PKG_QTY` decimal(19,0) DEFAULT NULL,
  `STK_MOVEMENTS_BY_PQG` char(1) DEFAULT '0',
  `STK_TAX_INFO` text NOT NULL COMMENT 'IMPUESTOS',
  `STK_TREE` bigint(20) DEFAULT NULL COMMENT 'COD.ARBOL',
  `STK_NOTES` tinytext DEFAULT NULL COMMENT 'NOTAS',
  `STK_COUNTRY_OF_ORIGIN` char(2) DEFAULT NULL COMMENT 'ORIGEN PAIS',
  `STK_SOURCE_COUNTRY` char(2) NOT NULL COMMENT 'PAIS PROCEDENCIA',
  `STK_NEGATIVE_ENABLED` char(1) NOT NULL DEFAULT '0',
  `STK_ZERO_PRICE` char(1) NOT NULL DEFAULT '0',
  `STK_PURCHASE_SUSPENDED` char(1) NOT NULL DEFAULT '0',
  `STK_DISABLED_KITS_MOVEMENTS` char(1) NOT NULL DEFAULT '0',
  `STK_STK_NOT_FOR_SALE_OR_BILLABLE` char(1) NOT NULL DEFAULT '0',
  `STK_CAN_NOT_MOVE_STOCK` char(1) DEFAULT NULL,
  `STK_NEEDS_WRITTEN_ORDER` char(1) NOT NULL COMMENT '0 DESABILITADO 1. CON PEDIDO SIN ADELANTO, 2 CON PEDIDO Y ADELANTO',
  `STK_ENABLED_PRICE_EDIT` char(1) NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='STOCK: BASE PPAL';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_STK_ITEMS_MORE`
--

CREATE TABLE `GLO_STK_ITEMS_MORE` (
  `STK_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID',
  `STKM_DIMENSIONS` text NOT NULL,
  `STKM_TOTAL_WETIGHT` decimal(25,5) DEFAULT NULL COMMENT 'PESO TOTAL',
  `STKM_TOTAL_WETIGHT_UOM` bigint(20) UNSIGNED NOT NULL COMMENT 'PT. UNID.',
  `STKM_PACKAGE_TOTAL_WETIGHT` decimal(25,5) NOT NULL COMMENT 'PESO TOTAL CON EMPAQUE',
  `STKM_PACKAGE_TOTAL_WETIGHT_UOM` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'UNID. MED',
  `STKM_SUPPLIERS` text DEFAULT NULL COMMENT 'PROVEEDORES',
  `STKM_CUSTOMS` varchar(20) DEFAULT NULL,
  `STKM_DISPATCH_NUMBER` varchar(20) DEFAULT NULL,
  `STKM_DISPATCH_NUMBER_DATE` date DEFAULT NULL,
  `STKM_SEAL_NUMBER` varchar(20) DEFAULT NULL,
  `STKM_ASOCIATED_ITEMS` text DEFAULT NULL,
  `STKM_LAST_MOVEMENT` text DEFAULT NULL,
  `STKM_WARRANTY` text NOT NULL,
  `STK_AUDIT_INFO` text DEFAULT NULL,
  `STK_ITEM_SOURCE` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='STOCK: DATOS ADICIONALES';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_STK_ITEMS_MOV`
--

CREATE TABLE `GLO_STK_ITEMS_MOV` (
  `RECORD_ID` bigint(20) UNSIGNED NOT NULL,
  `STK_ID` bigint(20) UNSIGNED NOT NULL,
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL,
  `QUANTITY` decimal(28,8) NOT NULL,
  `IN_OUT` char(1) NOT NULL,
  `MOV_TYPE` varchar(30) NOT NULL,
  `REFERENCE_TYPE` varchar(30) DEFAULT NULL,
  `REFERENCE_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `TRANSFER_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `MOV_DATE` timestamp NOT NULL DEFAULT current_timestamp(),
  `USER_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `MOV_NOTES` varchar(255) DEFAULT NULL,
  `MOV_REQUEST_ID` char(36) NOT NULL,
  `USERS_ID` bigint(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='STOCK:  MOVIMIENTOS DEL STOCK';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_STK_ITEMS_PX_BRANCH`
--

CREATE TABLE `GLO_STK_ITEMS_PX_BRANCH` (
  `STK_ID` bigint(20) UNSIGNED NOT NULL,
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'SUCURSAL ID',
  `STKBR_PRICE1_AMOUNT` decimal(25,5) NOT NULL DEFAULT 0.00000 COMMENT 'PRECIO',
  `STKBR_PRICE1_DATE` datetime DEFAULT NULL COMMENT 'FECHA PRECIO 1',
  `STKBR_PRICE1_CURRENCY` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'MONEDA 1',
  `STKBR_PRICE1_CUR_CPI` decimal(30,10) DEFAULT NULL COMMENT 'CER 1',
  `STKBR_PRICE1_TAX` text DEFAULT NULL COMMENT 'IMPUESTOS 1',
  `STKBR_PRICE1_NOTES` varchar(50) DEFAULT NULL,
  `STKBR_PRICE1_EXPIRE` char(1) DEFAULT NULL COMMENT 'HAB',
  `STKBR_PRICE1_EXPIRE_DATE` datetime DEFAULT NULL COMMENT 'FECHA',
  `STKBR_PRICE2_AMOUNT` decimal(25,5) NOT NULL DEFAULT 0.00000 COMMENT 'PRECIO',
  `STKBR_PRICE2_DATE` datetime DEFAULT NULL COMMENT 'FECHA PRECIO 2',
  `STKBR_PRICE2_CURRENCY` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'MONEDA 2',
  `STKBR_PRICE2_CUR_CPI` decimal(30,10) DEFAULT NULL COMMENT 'CER 2',
  `STKBR_PRICE2_TAX` text DEFAULT NULL COMMENT 'IMPUESTOS 1',
  `STKBR_PRICE2_NOTES` varchar(50) DEFAULT NULL,
  `STKBR_EXPIRE_PRICE2` char(1) DEFAULT NULL COMMENT 'HAB',
  `STKBR_EXPIRE_PRICE2_DATE` datetime DEFAULT NULL COMMENT 'FECHA',
  `STKBR_PRICE3_AMOUNT` decimal(25,5) NOT NULL DEFAULT 0.00000 COMMENT 'PRECIO',
  `STKBR_PRICE3_DATE` datetime DEFAULT NULL COMMENT 'FECHA PRECIO 1',
  `STKBR_PRICE3_CURRENCY` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'MONEDA 3',
  `STKBR_PRICE3_CUR_CPI` decimal(30,10) DEFAULT NULL COMMENT 'CER 3',
  `STKBR_PRICE3_TAX` text DEFAULT NULL COMMENT 'IMPUESTOS 1',
  `STKBR_PRICE3_NOTES` varchar(50) DEFAULT NULL,
  `STKBR_EXPIRE_PRICE3` char(1) DEFAULT NULL COMMENT 'HAB',
  `STKBR_EXPIRE_PRICE3_DATE` datetime DEFAULT NULL COMMENT 'FECHA',
  `STKBR_PRICE4_AMOUNT` decimal(25,5) NOT NULL DEFAULT 0.00000 COMMENT 'PRECIO',
  `STKBR_PRICE4_DATE` datetime DEFAULT NULL COMMENT 'FECHA PRECIO 1',
  `STKBR_PRICE4_CURRENCY` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'MONEDA 4',
  `STKBR_PRICE4_CUR_CPI` decimal(30,10) DEFAULT NULL COMMENT 'CER 4',
  `STKBR_PRICE4_TAX` text DEFAULT NULL COMMENT 'IMPUESTOS 1',
  `STKBR_PRICE4_NOTES` varchar(50) DEFAULT NULL,
  `STKBR_EXPIRE_PRICE4` char(1) DEFAULT NULL COMMENT 'HAB',
  `STKBR_EXPIRE_PRICE4_DATE` datetime DEFAULT NULL COMMENT 'FECHA'
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='STOCK: PRECIOS POR SUCURSAL';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_STK_ITEMS_STK_BRANCH`
--

CREATE TABLE `GLO_STK_ITEMS_STK_BRANCH` (
  `STK_ID` bigint(20) UNSIGNED NOT NULL,
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'SUCURSAL ID',
  `STKBR_COST_PRICE_FREE_TAX` decimal(25,5) DEFAULT NULL COMMENT 'COSTO SIN IMP',
  `STKBR_COST_PRICE_TAX_INCLUDED` decimal(25,5) DEFAULT NULL COMMENT 'COSTO CON IMP',
  `STKBR_COST_PRICE_DATE` datetime DEFAULT NULL COMMENT 'FECHA',
  `STKBR_COST_PRICE_CURRENCY` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'MONEDA',
  `STKBR_COST_PRICE_CUR_CPI` decimal(30,10) DEFAULT NULL COMMENT 'CER',
  `STKBR_COST_PRICE_TAX` text DEFAULT NULL COMMENT 'IMPUESTOS',
  `STKBR_COST_PRICE_NOTES` varchar(50) DEFAULT NULL COMMENT 'NOTAS',
  `STKBR_SUPPLIERS` text DEFAULT NULL COMMENT 'PROVEEDORES',
  `STKBR_AUTO_BUY` decimal(28,8) DEFAULT NULL,
  `STKBR_BUYING_POINT` decimal(28,8) DEFAULT NULL,
  `STKBR_MAX` decimal(28,8) DEFAULT NULL,
  `STKBR_MIN` decimal(28,8) DEFAULT NULL,
  `STKBR_OPTIMAL` decimal(28,8) DEFAULT NULL,
  `STKBR_RESTOCK_LIMIT` decimal(28,8) DEFAULT NULL,
  `STKBR_RESTOCK_LIM_DATE` datetime DEFAULT NULL,
  `STKBR_STOCKS_DATE` datetime DEFAULT NULL,
  `STKBR_AVAILABLE` decimal(28,8) DEFAULT NULL,
  `STKBR_AV_PLACE` varchar(30) DEFAULT NULL,
  `STKBR_DATE_AVAILABLE` datetime DEFAULT NULL,
  `STKBR_TOTAL` decimal(28,8) DEFAULT NULL,
  `STKBR_TOT_PLACE` varchar(30) DEFAULT NULL,
  `STKBR_DATE_TOTAL` datetime DEFAULT NULL,
  `STKBR_SCRAP` decimal(28,8) DEFAULT NULL,
  `STKBR_SCRAP_PLACE` varchar(30) DEFAULT NULL,
  `STKBR_DATE_SCRAP` datetime DEFAULT NULL,
  `STKBR_ALLOCATED_STOCK` decimal(28,8) DEFAULT NULL,
  `STKBR_ALLOCATED_STOCK_DATE` datetime DEFAULT NULL,
  `STKBR_ON_ORDER_STOCK` decimal(28,8) DEFAULT NULL,
  `STKBR_ON_ORDER_STOCK_DATE` datetime DEFAULT NULL,
  `STKBR_WAREHOUSE` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='STOCK: DATOS POR SUCURSAL';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_STK_ITEMS_TAX`
--

CREATE TABLE `GLO_STK_ITEMS_TAX` (
  `RECORD_ID` bigint(20) UNSIGNED NOT NULL,
  `STK_ID` bigint(20) UNSIGNED NOT NULL,
  `TAX_ID` bigint(20) UNSIGNED NOT NULL,
  `TAX_KIND` char(2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='STOCK: IMPUESTOS DEFINIDOS';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_STK_ITEMS_WEB`
--

CREATE TABLE `GLO_STK_ITEMS_WEB` (
  `STK_ID` bigint(20) UNSIGNED NOT NULL,
  `STKW_MARKETPLACE_CODES` text NOT NULL COMMENT 'CODIGOS AMAZON, MERCADOLIBRE, EBAY, WORDPRESS, ETC',
  `STKW_HOME_PAGE` char(1) DEFAULT NULL,
  `STKW_NEW` text DEFAULT NULL,
  `STKW_OFFER` text DEFAULT NULL,
  `STKW_WEB_WEIGHT` int(10) UNSIGNED DEFAULT NULL,
  `STKW_KEYWORDS` varchar(150) DEFAULT NULL,
  `STKW_DESCRIPTION` varchar(150) DEFAULT NULL,
  `STKW_PAGE` text DEFAULT NULL,
  `STKW_SHORT_INFO` text DEFAULT NULL,
  `STKW_PHOTOS` text DEFAULT NULL,
  `STKW_SEO` text DEFAULT NULL,
  `STKW_GOOGLE` text DEFAULT NULL,
  `STKW_SALES_INFO` text NOT NULL,
  `STKW_POST_ONLINE` char(1) DEFAULT NULL,
  `STKW_CONTACT_SALES_IF_ZERO` char(1) DEFAULT NULL,
  `STKW_POST_ONLINE_IF_ZERO` char(1) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='STOCK: DATOS WEB';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_TABLES`
--

CREATE TABLE `GLO_TABLES` (
  `TABLE_NAME` varchar(20) NOT NULL COMMENT 'NOMBRE DE LA TABLA',
  `TABLE_ID` varchar(20) NOT NULL COMMENT 'IDENTIFICADOR',
  `FIELDS_LENGTH` char(8) NOT NULL,
  `CONTENT_TYPE` varchar(20) NOT NULL COMMENT 'TEXT\r\nJSON\r\nINTEGER\r\nDECIMAL\r\nBOOLEAN\r\nDATE',
  `CONTENT` text NOT NULL COMMENT 'CONTENIDO',
  `ADITIONAL_DATA` text DEFAULT NULL COMMENT 'INFO ADICIONAL',
  `NOTES` tinytext DEFAULT NULL COMMENT 'NOTAS'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='TABLAS DE SISTEMA, VER SI LA VAMOS A UTIILZAR';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GLO_TREES`
--

CREATE TABLE `GLO_TREES` (
  `SYS_TREE_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID ARBOL',
  `SYS_TREE_TABLE` varchar(40) NOT NULL COMMENT 'TABLA',
  `SYS_TREE_CRM` char(1) NOT NULL COMMENT 'CRM',
  `SYS_TREE_PARENT` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'ID PADRE',
  `STK_TREE_DESC` varchar(100) NOT NULL COMMENT 'DESCRIP.',
  `STK_TREE_ABR` varchar(10) NOT NULL COMMENT 'ABREVIATURA.',
  `STK_TREE_DISABLED` char(1) NOT NULL DEFAULT '0' COMMENT 'DESAB.',
  `STK_TREE__UPD_DATE` timestamp NOT NULL DEFAULT current_timestamp() COMMENT 'FECHA'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='ARBOLES DEL SISTEMA, CONTACTS, STOCK, CHART OF ACCOUNTS COA';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SERVICE_CST_PAYM_TYPE`
--

CREATE TABLE `SERVICE_CST_PAYM_TYPE` (
  `CHAGE_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'TIPO CARGO',
  `CHARGE_CODE` varchar(10) NOT NULL,
  `DESCR` char(50) NOT NULL COMMENT 'DESCRIPCIÓN',
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL,
  `NOTES` text DEFAULT NULL COMMENT 'NOTAS',
  `DISABLED` char(1) DEFAULT NULL,
  `DISABLED_DT` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='SERVICE ORDENES: FORMA DE PAGO';

--
-- Volcado de datos para la tabla `SERVICE_CST_PAYM_TYPE`
--

INSERT INTO `SERVICE_CST_PAYM_TYPE` (`CHAGE_ID`, `CHARGE_CODE`, `DESCR`, `BRANCH_ID`, `NOTES`, `DISABLED`, `DISABLED_DT`) VALUES
(1, 'GARANTIA', 'Reparación en garantia', 1, '', NULL, NULL),
(2, 'C/CARGO', 'Reparación con cargo', 1, '', NULL, NULL),
(3, 'S/CARGO', 'Reparación sin cargo', 1, '', NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SERVICE_KIND`
--

CREATE TABLE `SERVICE_KIND` (
  `KIND_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID TIPO',
  `KIND_COD` char(12) NOT NULL COMMENT 'TIPO',
  `DESCR` varchar(50) NOT NULL COMMENT 'DESCRIPCIÒN',
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID SUCURSAL',
  `NOTES` text DEFAULT NULL COMMENT 'NOTAS',
  `DISABLED` char(1) DEFAULT NULL,
  `DISABLED_DT` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='SERVICE ORDENES: GARANTIA, PRESP, ETC';

--
-- Volcado de datos para la tabla `SERVICE_KIND`
--

INSERT INTO `SERVICE_KIND` (`KIND_ID`, `KIND_COD`, `DESCR`, `BRANCH_ID`, `NOTES`, `DISABLED`, `DISABLED_DT`) VALUES
(1, 'G A APROBAR', 'Garantía Epson a Aprobar ', 1, '', '', '2026-10-30 08:04:04'),
(2, 'G CMPRA', 'Garantía de Compra', 1, '', '', '2026-10-30 08:04:04'),
(3, 'G EPSON', 'Garantía  Epson ', 1, '', '', '2026-10-30 08:04:04'),
(4, 'G REPA', 'Garantía  de Reparación', 1, '', '', '2026-10-30 08:04:04'),
(5, 'PEDID', 'Solo pedido, no ingreso ningun equipo', 1, '', '', '2026-10-30 08:04:04'),
(6, 'PRESU', 'Presupuesto', 1, '', '', '2026-10-30 08:04:04'),
(7, 'S/GARAN', 'Sin Garantía', 1, '', '', '2026-10-30 08:04:04');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SERVICE_STATUS`
--

CREATE TABLE `SERVICE_STATUS` (
  `STATUS_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID ESTADO',
  `STATUS_COD` char(10) NOT NULL COMMENT 'ESTADO',
  `STATUS` char(50) NOT NULL COMMENT 'DESCIPCIÓN',
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID SUCURSAL',
  `NOTES` text DEFAULT NULL COMMENT 'NOTAS',
  `DISABLED` char(1) DEFAULT NULL,
  `DISABLED_DT` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='SERVICE ORDENES: ENREP, ENPRESP, ETC';

--
-- Volcado de datos para la tabla `SERVICE_STATUS`
--

INSERT INTO `SERVICE_STATUS` (`STATUS_ID`, `STATUS_COD`, `STATUS`, `BRANCH_ID`, `NOTES`, `DISABLED`, `DISABLED_DT`) VALUES
(1, 'ENPRE', 'EN PRESUPUESTO', 1, '', NULL, NULL),
(2, 'ENREP', 'EN REPRACIÒN', 1, '', NULL, NULL),
(3, 'RECHA', 'RECHAZADO POR EL CLIENTE', 1, '', NULL, NULL),
(4, 'REPAR', 'REPARADO', 1, '', NULL, NULL),
(5, 'REVOK', 'REVISIÒN OK', 1, '', NULL, NULL),
(6, 'SINRE', 'SIN REVISAR', 1, '', NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SERVICE_SVC_NOTES`
--

CREATE TABLE `SERVICE_SVC_NOTES` (
  `SVCN_RECORD_ID` bigint(20) UNSIGNED NOT NULL,
  `SVCN_ORDER_ID` bigint(20) UNSIGNED NOT NULL,
  `SVCN_USERS_ID` bigint(20) UNSIGNED NOT NULL,
  `SVCN_NOTE_TYPE` char(1) NOT NULL DEFAULT '0' COMMENT '0 PARA CLIENTE, 1 PRIVADA',
  `SVCN_CREATION_DATE` datetime NOT NULL,
  `SVCN_UPDATE_DATE` datetime NOT NULL,
  `SVCN_NOTE` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='SERVICE ORDENES: TEXTOS DE LAS ORDENES';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SERVICE_SVC_ORDERS`
--

CREATE TABLE `SERVICE_SVC_ORDERS` (
  `SVC_ORDER_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID INTERNO',
  `SVC_BRANCH_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID SUCURSAL',
  `SVC_CUST_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID.CLIENTE',
  `SVC_SERVICE_ORDER` char(20) NOT NULL COMMENT 'NÙMERO ORDEN',
  `SVC_SERIAL_NUMBER` char(30) DEFAULT NULL COMMENT 'NÙMERO DE SERIE',
  `SVC_MODEL` varchar(30) DEFAULT NULL COMMENT 'MODELO',
  `SVC_KIND` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'TIPO',
  `SVC_CST_ORDER_PAYMENT_TYPE` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'TIPO CARGO',
  `SVC_IN_USER` char(20) NOT NULL COMMENT 'USUARIO INGRESO',
  `SVC_IN_DATE` date NOT NULL COMMENT 'FECHA INGRESO',
  `SVC_IN_TIME` time NOT NULL COMMENT 'HORA INGRESO',
  `SVC_IN_WHO` varchar(50) DEFAULT NULL COMMENT 'INGRESADO POR',
  `SVC_BUDGET_DATE` date DEFAULT NULL COMMENT 'FECHA PRESUP',
  `SVC_BUDGET_AMOUNT` decimal(19,2) NOT NULL DEFAULT 0.00 COMMENT 'IMPORTE',
  `SVC_SEND_BUDGET_BY_EMAIL` timestamp NULL DEFAULT NULL COMMENT 'EMAIL PRESUP',
  `SVC_BUDGET_CURRENCY` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'MONEDA',
  `SVC_BUDGET_CURRENCY_CPI` decimal(24,11) DEFAULT NULL COMMENT 'VALOR AJUSTE CER',
  `SVC_STATUS_KIND` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'TIPO DE ESTADO',
  `SVC_REP_NO_ANSWER` char(1) NOT NULL DEFAULT '0' COMMENT 'SIN RESPUESTA',
  `SVC_REP_NO_ANSWER_DT` timestamp NULL DEFAULT NULL,
  `SVC_REP_ACCEPTED` char(1) NOT NULL DEFAULT '0' COMMENT 'ACEPTADA',
  `SVC_REP_ACCEPTED_DT` timestamp NULL DEFAULT NULL,
  `SVC_REP_COMPLETED` char(1) NOT NULL DEFAULT '0' COMMENT 'TERMINADA',
  `SVC_REP_COMPLETED_DT` timestamp NULL DEFAULT NULL COMMENT 'FECHA REP.',
  `SVC_SEND_COMPLETED_BY_EMAIL` timestamp NULL DEFAULT NULL COMMENT 'EMAIL TERM.',
  `SVC_REP_PICKUP_READY` char(1) DEFAULT '0' COMMENT 'LISTA RERIRAR',
  `SVC_REP_PICKUP_READY_DT` timestamp NULL DEFAULT NULL COMMENT 'FECHA LISTA RETIRAR',
  `SVC_REP_REJECTED` char(1) NOT NULL DEFAULT '0' COMMENT 'RECHAZADA',
  `SVC_REP_REJECTED_DT` timestamp NULL DEFAULT NULL COMMENT 'FECHA RECHAZO',
  `SVC_REP_CONTACT` varchar(100) DEFAULT NULL COMMENT 'INFO CONTACTO',
  `SVC_OUT_USER` char(20) DEFAULT NULL COMMENT 'USUARIO EGRESO',
  `SVC_OUT_DATE` date DEFAULT NULL COMMENT 'FECHA EGRESO',
  `SVC_OUT_TIME` time DEFAULT NULL COMMENT 'HORA EGRESO',
  `SVC_OUT_WHO` varchar(50) DEFAULT NULL COMMENT 'RETIRADO POR',
  `SVC_NUM_PARTS` int(11) DEFAULT NULL COMMENT 'CANT.REPU.',
  `SVC_TOTAL_PARTS` decimal(19,0) NOT NULL DEFAULT 0 COMMENT 'IMPORTE DE LAS PARTES',
  `SVC_SCRAP_COMPLETED` char(1) NOT NULL DEFAULT '0' COMMENT 'SCRAP OK',
  `SVC_SCRAP_COMPLETED_DT` timestamp NULL DEFAULT NULL COMMENT 'SCRAP OK FECHA',
  `SVC_SCRAP_RECEIP` varchar(20) DEFAULT NULL,
  `SVC_TECHNICIAN` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'TÈCNICO',
  `SVC_WORKING_PERIOD` date DEFAULT NULL,
  `SVC_WORKING_PERIOD_PAYED` char(1) DEFAULT NULL COMMENT 'PAGO TEC APROB',
  `SVC_WORKING_PERIOD_PAYED_RECEIP` varchar(60) DEFAULT NULL,
  `SVC_WORKING_PERIOD_PAYED_DATE` timestamp NULL DEFAULT NULL COMMENT 'PAG.TECN HECHO',
  `SVC_INVOICED_DONE` char(1) DEFAULT NULL COMMENT 'FACTURADA',
  `SVC_INVOICED_RECEIP` varchar(60) DEFAULT NULL,
  `SVC_INVOICED_DATETIME` timestamp NULL DEFAULT NULL COMMENT 'FECHA FACTURA',
  `SVC_INVOICED_CURRENCY` bigint(20) DEFAULT NULL,
  `SVC_INVS_COLLECTED` char(1) DEFAULT NULL,
  `SVC_INVS_COLLECTED_DATE` date DEFAULT NULL,
  `SVC_INVS_COLLECTED_RECEIP` varchar(20) DEFAULT NULL,
  `SVC_INVS_COLLECTED_INFO` varchar(40) DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY` char(1) DEFAULT NULL COMMENT '0=REP PROPIA, 1=GTIA EPSON',
  `SVC_THIRD_PARTY_WARRANTY_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY_AUTH` varchar(60) DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY_RECEIP` varchar(60) DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY_COLLECTED` char(1) DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY_COLLECTD_RECEIP` varchar(60) DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY_COLLECTED_DT` date DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY_COLLECTED_CURRENCY` bigint(20) DEFAULT NULL,
  `SVC_THIRD_PARTY_WARRANTY_COLLECTED_INFO` varchar(60) NOT NULL,
  `SVC_SEND_TO_THIRD_PARTY` char(1) DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_QUOTE` decimal(30,0) DEFAULT NULL COMMENT 'PRESUPUESTO TEREROS',
  `SVC_SEND_TO_THIRD_PARTY_CURRENCY` bigint(20) DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_APPROVED` char(1) DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_APP_DATE` date DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_SENDED` date DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_PICKEDUP` date DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_PAYED_RECEIP` varchar(60) DEFAULT NULL COMMENT 'DATOS REP ',
  `SVC_SEND_TO_THIRD_PARTY_PAYED_DT` date DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_RECEIP` varchar(60) DEFAULT NULL,
  `SVC_SEND_TO_THIRD_PARTY_PAYED_INFO` varchar(80) NOT NULL,
  `SVC_WHERE_IS` varchar(60) DEFAULT NULL,
  `SVC_WHERE_IS_DATE` date DEFAULT NULL,
  `SVC_DISABLED` char(1) NOT NULL DEFAULT '0' COMMENT 'DESHABLITADA',
  `SVC_DISABLED_DT` datetime DEFAULT NULL COMMENT 'DESABILITADA FECHA'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='SERVICE ORDENES: DATOS PRINCIPALES DE LAS ORDENES';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SERVICE_SVC_PARTS`
--

CREATE TABLE `SERVICE_SVC_PARTS` (
  `RECORD_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID REGISTRO',
  `SVCP_ORDER_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'NÚMERO DE ORDEN',
  `SVCP_STK_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'CÓDIGO DE STOCK',
  `SVCP_BRANCH_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID SUCURSAL',
  `SVCP_QUANTITY` decimal(19,0) NOT NULL DEFAULT 0 COMMENT 'CANTIDAD',
  `SVCP_DATE` timestamp NOT NULL DEFAULT current_timestamp() COMMENT 'FECHA',
  `SVCP_OUT_OF_STOCK` char(1) NOT NULL DEFAULT '0' COMMENT 'FALTANTE',
  `SVCP_OUT_OF_STOCK_DT` date DEFAULT NULL,
  `SVCP_COMPLETED` char(1) NOT NULL DEFAULT '0' COMMENT 'COMPLETADA',
  `SVCP_COMPLETED_DT` timestamp NULL DEFAULT NULL COMMENT 'COMP. FECHA',
  `SVCP_SCRAP_OK` char(1) NOT NULL DEFAULT '0' COMMENT 'SCRAP OK',
  `SVCP_SCRAP_DT` timestamp NULL DEFAULT NULL COMMENT 'SCRAP FECHA',
  `SVCP_SCRAP_RECEIP` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='SERVICE ORDENES: PARTES UTILIZADAS';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SERVICE_SVC_TEXTS`
--

CREATE TABLE `SERVICE_SVC_TEXTS` (
  `SVCT_RECORD_ID` bigint(20) UNSIGNED NOT NULL,
  `SVCT_ORDER_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID INTERNO ORIGEN',
  `SVCT_IN_FAIL` text NOT NULL COMMENT 'TEXTO INGRESO',
  `SVCT_IN_ACCESORIES` text NOT NULL COMMENT 'ACCESORIOS',
  `SVCT_BUDGET_TEXT` text DEFAULT NULL COMMENT 'PRESUPUESTO',
  `SVCT_SCRAP_INFO` tinytext DEFAULT NULL COMMENT 'SCRAP INFO',
  `SVCT_CUSTOMER_COMMENTS` text DEFAULT NULL COMMENT 'COMENTARIOS AL CLIENTE'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='SERVICE ORDENES: TEXTOS DE LAS ORDENES';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SERVICE_TXT_IN`
--

CREATE TABLE `SERVICE_TXT_IN` (
  `RECORD_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID',
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID SUCURSAL',
  `ABBREVIATION` char(20) NOT NULL,
  `DEFTEXT` text NOT NULL COMMENT 'TEXTO',
  `NOTES` text DEFAULT NULL COMMENT 'NOTAS',
  `DISABLED` char(1) DEFAULT NULL,
  `DISABLED_DT` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='SERVICE ORDENES: TEXTOS DE INGRESO';

--
-- Volcado de datos para la tabla `SERVICE_TXT_IN`
--

INSERT INTO `SERVICE_TXT_IN` (`RECORD_ID`, `BRANCH_ID`, `ABBREVIATION`, `DEFTEXT`, `NOTES`, `DISABLED`, `DISABLED_DT`) VALUES
(1, 1, 'INGRESO GENERAL', '// A PARTIR DEL SEGUNDO    DIA HABIL DEBE LLAMARNOS AL 4371-1028    (DE 10HS A 13HS ) PARA EL PRESUPUESTO. VIGENCIA DEL PRESUPUESTO 30 DIAS. UNA VEZ ACEPTADO SE MANTIENE EL PRECIO HASTA FINALIZAR LA REPARACION Y UNA VEZ TERMINADA EL PRECIO TIENE UNA VIGENCIA DE 30 DIAS. LUEGO DE ESE PERIODO SE DESARMARA LA REPARACION  HECHA Y PASARA NUEVAMENTE A PRESUPUESTO.  SIN ACCESORIOS NI CABLES NI CAJAS. LAS REPARACIONES NO INCLUYEN CONSUMIBLES. NI BIEN SE TERMINE LE AVISAMOS X EMAIL (REVISE SU SPAM). DURANTE EL PROCESO DE REVISION DEL EQUIPO SE PUEDE ALTERAR EL ESTADO DEL MISMO POR LO QUE NO SE PUEDE ASEGURAR CONSERVAR LOS DATOS O EL ESTADO INICIAL DEL MISMO.', '', NULL, NULL),
(2, 1, 'INGRESO PROYECTORES', 'PROYECTORES NOTEBOOKS:\r\nMARCA: SERIE: MODELO:  SIN FUENTE. SIN CONTROL\r\nFALLA: \r\n// A PARTIR DEL SEGUNDO    DIA HABIL DEBE LLAMARNOS AL 4371-1028    (DE 10HS A 13HS ) PARA EL PRESUPUESTO.\r\nVIGENCIA DEL PRESUPUESTO 30 DIAS. UNA VEZ ACEPTADO SE MANTIENE EL PRECIO HASTA FINALIZAR LA REPARCION Y UNA VEZ TERMINADA EL PRECIO TIENE UNA VIGENCIA DE 30 DIAS. LUEGO DE ESE PERIODO SE DESARMARA LA REPACION HECHA Y PASARA NUEVAMENTE A PRESUPUESTO.  SIN ACCESORIOS NI CABLES NI CAJAS. LAS REPARACIONES NO INCLUYEN CONSUMIBLES. NI BIEN SE TERMINE LE AVISAMOS X EMAIL (REVISE SU SPAM)DURANTE EL PROCESO DE REVISION DEL EQUIPO SE PUEDE ALTERAR EL ESTADO DEL MISMO POR LO QUE NO SE PUEDE ASEGURAR CONSERVAR LOS DATOS O EL ESTADO INICIAL DEL MISMO.\r\n', '', NULL, NULL),
(3, 1, 'INGRESO_EPSON', 'CASO EPSON:       SINTOMA: \r\nEPSON 0800-288-37766 . NI BIEN SE TERMINE LE AVISAMOS X EMAIL (REVISE SU SPAM).// SIN ACCESORIOS NI CABLES NI CAJAS.EN TODOS LOS MODELOS. SE REALIZA UN TEST TLC DE USO DE TINTAS NO ORIGINALES DE DAR POSITIVO SE PRESUPUESTA LA REPARACIÓN TINTAS/CARTUCHOS A VERIFICAR. DURANTE EL PROCESO DE REVISION DEL EQUIPO SE PUEDE ALTERAR EL ESTADO DEL MISMO POR LO QUE NO SE PUEDE ASEGURAR CONSERVAR LOS DATOS O EL ESTADO INICIAL DEL MISMO.\r\n', 'PARA LAS GARANTÍAS EPSON', NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SERVICE_TXT_OBSERV`
--

CREATE TABLE `SERVICE_TXT_OBSERV` (
  `RECORD_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID',
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID SUCURSAL',
  `ABBREVIATION` char(20) NOT NULL COMMENT 'ABREVIATURA',
  `DEFTEXT` text NOT NULL COMMENT 'TEXTO',
  `NOTES` text DEFAULT NULL COMMENT 'NOTAS',
  `DISABLED` char(1) DEFAULT NULL,
  `DISABLED_DT` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='SERVICE ORDENES: TEXTOS DE OBSERVACIONES';

--
-- Volcado de datos para la tabla `SERVICE_TXT_OBSERV`
--

INSERT INTO `SERVICE_TXT_OBSERV` (`RECORD_ID`, `BRANCH_ID`, `ABBREVIATION`, `DEFTEXT`, `NOTES`, `DISABLED`, `DISABLED_DT`) VALUES
(1, 1, 'ADELANTO', 'PARA COMENZAR LA REPARACION SE NECESITA UN ADELANTO DEL 40%', '', NULL, NULL),
(2, 1, 'OBSERV 100', 'ACLARACION:!!!!!!LA REPARACION SE REALIZARA SI SE DESTAPA 100% EL CABEZAL. SINO SE ENTREGARA SIN REPARACION Y NO TENDRA COSTO', '', NULL, NULL),
(3, 1, 'OBSERV__CONSUMIBLES', 'SE RECOMIENDA EL USO DE INSUMOS ORIGINALES. REALIZAR UNA LIMPIEZA DE CABEZAL UNA VEZ REINSTALADA LA IMPRESORA, ANTES DE COMENZAR A UTILIZARLA. UNA VEZ TERMINADA LA REPARACION, TIENE UN PERIODO DE 30 DIAS PARA RETIRAR LA MISMA. PASADO ESE TIEMPO, Y NO EXISTIENDO COMUNICACION DE SU PARTE, SE DESARMARA LA REPARACION Y PASARA A PRESUPUESTO NUEVAMENTE, SIN EXCEPCION\r\nLA REPARACION TIENE UNA GARANTIA DE TRES MESES', '', NULL, NULL),
(4, 1, 'OBSERV__GARANTIAS', 'DURANTE EL TIEMPO DE GARANTIA SOLO SE PUEDEN USAR INSUMOS ORIGINALES. \r\nREALIZAR UNA LIMPIEZA DE CABEZAL UNA VEZ REINSTALADA LA IMPRESORA, ANTES DE COMENZAR A UTILIZARL', '', NULL, NULL),
(5, 1, 'OBSERV__ORIGINALES', 'SE DEBEN USAR INSUMOS ORIGINALES. REALIZAR UNA LIMPIEZA DE CABEZAL UNA VEZ REINSTALADA LA IMPRESORA, ANTES DE COMENZAR A UTILIZARLA. UNA VEZ TERMINADA LA REPARACION, TIENE UN PERIODO DE 30 DIAS PARA RETIRAR LA MISMA. PASADO ESE TIEMPO, Y NO EXISTIENDO COMUNICACION DE SU PARTE, SE DESARMARA LA REPARACION Y PASARA A PRESUPUESTO NUEVAMENTE, SIN EXCEPCION', '', NULL, NULL),
(6, 1, 'OBSERV_TINTA_MALA', 'SE CAMBIO EL CABEZAL EN GARANTIA Y LA TINTA NEGRA, YA QUE LA CALIDAD DE ESTA MODIFICABA LA IMPRESION Y DAÑABA EL CABEZAL. EN CASO DE PERSISTIR CON EL USO DE LAS MISMAS, NO SE CUBRIRA LA REPARACION POR GARANTIA ', '', NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SERVICE_TXT_PRESUP`
--

CREATE TABLE `SERVICE_TXT_PRESUP` (
  `RECORD_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID',
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID SUCURSAL',
  `ABBREVIATION` char(20) NOT NULL COMMENT 'ABREVIATURA',
  `AMOUNT` decimal(19,2) NOT NULL COMMENT 'IMPORTE',
  `DEFTEXT` text NOT NULL COMMENT 'TEXTO',
  `NOTES` text DEFAULT NULL COMMENT 'NOTAS',
  `DISABLED` char(1) DEFAULT NULL,
  `DISABLED_DT` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='SERVICE ORDENES: TEXTOS DE PRESUPUESTOS';

--
-- Volcado de datos para la tabla `SERVICE_TXT_PRESUP`
--

INSERT INTO `SERVICE_TXT_PRESUP` (`RECORD_ID`, `BRANCH_ID`, `ABBREVIATION`, `AMOUNT`, `DEFTEXT`, `NOTES`, `DISABLED`, `DISABLED_DT`) VALUES
(1, 1, 'PRESUP_BANDEJA', 205150.00, 'LIMPIEZA PROFUNDA, CAMBIO BANDEJA AUTOMATICA DE PAPEL, CAMBIO DE PAD DE DESCARGA, CAMBIO DE KIT DE BOMBA, LUBRICACION Y TESTEOS.', '', NULL, NULL),
(2, 1, 'PRESUP_BOMBA', 215150.00, 'LIMPIEZA PROFUNDA, CAMBIO DE CABEZAL, CAMBIO DE PAD DE DESCARGA, CAMBIO DE KIT DE BOMBA, LUBRICACION Y TESTEOS.', '', NULL, NULL),
(3, 1, 'PRESUP_CABEZAL', 225150.00, 'LIMPIEZA PROFUNDA, CAMBIO DE CABEZAL, CAMBIO DE PAD DE DESCARGA, CAMBIO DE KIT DE BOMBA, LUBRICACION Y TESTEOS.', '', NULL, NULL),
(4, 1, 'PRESUP_MANTENIMIENTO', 205150.00, 'LIMPIEZA PROFUNDA, LIMPIEZA DE CABEZALES X ULTRASONIDO, CAMBIO DE PAD DE DESCARGA, CAMBIO DE KIT DE BOMBA, REINICIO A VALORES DE FABRICA, LUBRICACION Y TESTEOS.', '', NULL, NULL),
(5, 1, 'PRESUP_PLACA', 215150.00, 'LIMPIEZA PROFUNDA, CAMBIO DE PLACA, CAMBIO DE PAD DE DESCARGA, CAMBIO DE KIT DE BOMBA, LUBRICACION Y TESTEOS.', '', NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_ADMIN_RECOVERY_CODES`
--

CREATE TABLE `SYS_ADMIN_RECOVERY_CODES` (
  `RECOVERY_CODE_ID` bigint(20) UNSIGNED NOT NULL,
  `SET_ID` bigint(20) UNSIGNED NOT NULL,
  `CODE_HASH` varchar(255) NOT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT current_timestamp(),
  `USED_AT` timestamp NULL DEFAULT NULL,
  `USED_FOR_USERS_ID` bigint(20) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='CODIGOS DE RECUPERACION DE CLAVE DE GLOBAL ADMIN';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_ADMIN_RECOVERY_SETS`
--

CREATE TABLE `SYS_ADMIN_RECOVERY_SETS` (
  `SET_ID` bigint(20) UNSIGNED NOT NULL,
  `SET_STATUS` char(1) NOT NULL DEFAULT 'A' COMMENT 'A activo, I invalidado, U utilizado',
  `CREATED_AT` timestamp NOT NULL DEFAULT current_timestamp(),
  `CREATED_BY_USERS_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `CONFIRMED_BY_USERS_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `INVALIDATED_AT` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='CODIGOS DE RECUPERACION DE CLAVE DE GLOBAL ADMIN';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_AUDIT_LOGS`
--

CREATE TABLE `SYS_AUDIT_LOGS` (
  `AUDIT_ID` bigint(20) UNSIGNED NOT NULL,
  `BRANCH_ID` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'Sucursal afectada; NULL para acciones globales',
  `AUDIT_DT` timestamp NOT NULL DEFAULT current_timestamp(),
  `AUDIT_APP` varchar(10) NOT NULL COMMENT 'COMMON, SERVICE o SALES',
  `AUDIT_ACTION` varchar(80) NOT NULL,
  `AUDIT_TYPE` varchar(30) NOT NULL,
  `AUDIT_TABLE` varchar(64) DEFAULT NULL,
  `AUDIT_USER` varchar(50) DEFAULT NULL,
  `AUDIT_ROLE` varchar(40) DEFAULT NULL,
  `AUDIT_INFO` text DEFAULT NULL,
  `AUDIT_RESULT` varchar(20) NOT NULL DEFAULT 'SUCCESS',
  `AUDIT_REQUEST_ID` char(36) DEFAULT NULL,
  `AUDIT_IP` varchar(45) DEFAULT NULL,
  `AUDIT_URI` varchar(255) DEFAULT NULL,
  `AUDIT_METHOD` varchar(10) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='REGISTROS DE AUDITORIA';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_CONFIG`
--

CREATE TABLE `SYS_CONFIG` (
  `CONFIG_ID` char(40) NOT NULL COMMENT 'IDENTIFICADOR',
  `CONTENT` text NOT NULL COMMENT 'CONTENIDO',
  `NOTES` tinytext DEFAULT NULL COMMENT 'NOTAS'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='CONFIGURACION DEL SISTEMA';

--
-- Volcado de datos para la tabla `SYS_CONFIG`
--

INSERT INTO `SYS_CONFIG` (`CONFIG_ID`, `CONTENT`, `NOTES`) VALUES
('', '', ''),
('ACCOUNTING_CMR_MODE', '0', '0-DISABLED\r\n1-TODO UNA EMPRESA.\r\n2-LOS HQ FUNCIONAN COMO EMPRESAS INDEPENDIENTES.\r\n'),
('BACKUP_PART_SIZE_MIB', '256', 'Tamaño máximo de cada parte del backup'),
('BACKUP_RETENTION', '5', 'Días de retención para GLOBAL_BACKUP y PURGE_BACKUP'),
('COMPANY_________LOGO', 'images/logo.png', NULL),
('CUSTOMER__COUNTER:10', '1000000', '12345678901234567890\r\nCUSTOMER__COUNTER:01\r\nCUSTOMER__COUNTER:+CTC_TYPE \r\nCTC_TYPE SON 2 BYTES'),
('CUSTOMER__COUNTER:11', '10000', NULL),
('CUSTOMER__COUNTER:12', '20000', NULL),
('CUSTOMER__COUNTER:20', '1000000', NULL),
('CUSTOMER__COUNTER:21', '10000', NULL),
('CUSTOMER__COUNTER:22', '20000', NULL),
('DEFAULT_PU_IV______1', '', 'IV AES-256 almacenado en Base64'),
('DEFAULT_PU_KEY_____1', '4a8e2c1b9f3d7e5a0c6b8d4f2e1a3b5c7d9e0f2a4b6c8d0e1f3a5b7c9d1e3f5a', ''),
('GLOBAL_BACKUP_KEY', '', 'Clave cifrada para GLOBAL_BACKUP'),
('LAST_BACKUP_DATE', '', 'Fecha del último GLOBAL_BACKUP exitoso'),
('MAIL_ALT_HOST', '', 'Servidor SMTP alternativo'),
('MAIL_ALT_PASS', '', 'Contraseña SMTP alternativa cifrada'),
('MAIL_ALT_PORT', '465', 'Puerto SMTP alternativo'),
('MAIL_ALT_SECURE', 'ssl', 'Seguridad SMTP alternativa SSL/TLS'),
('MAIL_ALT_USER', '', 'Usuario SMTP alternativo'),
('MAIL_ENABLED', '0', '0=deshabilitado, 1=habilitado'),
('MAIL_PRIMARY_HOST', '', 'Servidor SMTP principal'),
('MAIL_PRIMARY_PASS', '', 'Contraseña SMTP principal cifrada'),
('MAIL_PRIMARY_PORT', '465', 'Puerto SMTP principal'),
('MAIL_PRIMARY_SECURE', 'ssl', 'Seguridad SMTP principal SSL/TLS'),
('MAIL_PRIMARY_USER', '', 'Usuario SMTP principal'),
('PALETTE_BLUE', '{\"color_primario\":\"#1F4E79\",\"color_secundario\":\"#2F75B5\",\"color_acento\":\"#5B9BD5\",\"fondo_general\":\"#F4F6F8\",\"fondo_contenido\":\"#FFFFFF\",\"fondo_tarjetas\":\"#FFFFFF\",\"texto_principal\":\"#000000\",\"texto_secundario\":\"#52606D\",\"bordes_separadores\":\"#D9E2EC\",\"exito\":\"#2E7D32\",\"advertencia\":\"#F9A825\",\"error\":\"#C62828\",\"informacion\":\"#1565C0\",\"elemento_deshabilitado\":\"#9AA5B1\",\"texto_fondo_oscuro\":\"#FFFFFF\",\"texto_fondo_claro\":\"#000000\"}', 'Paleta corporativa azul predeterminada'),
('PALETTE_DEFAULT', 'PALETTE_BLUE', 'Paleta global predeterminada de CRM'),
('PALETTE_EMERALD', '{\"color_primario\":\"#087F5B\",\"color_secundario\":\"#12B886\",\"color_acento\":\"#63E6BE\",\"fondo_general\":\"#F1F8F5\",\"fondo_contenido\":\"#FFFFFF\",\"fondo_tarjetas\":\"#E6FCF5\",\"texto_principal\":\"#000000\",\"texto_secundario\":\"#526B63\",\"bordes_separadores\":\"#CDE8DE\",\"exito\":\"#2B8A3E\",\"advertencia\":\"#E67700\",\"error\":\"#C92A2A\",\"informacion\":\"#1971C2\",\"elemento_deshabilitado\":\"#A9BDB5\",\"texto_fondo_oscuro\":\"#FFFFFF\",\"texto_fondo_claro\":\"#000000\"}', 'Paleta esmeralda aprobada'),
('PALETTE_GRAPHITE', '{\"color_primario\":\"#263238\",\"color_secundario\":\"#455A64\",\"color_acento\":\"#90CAF9\",\"fondo_general\":\"#F5F7F8\",\"fondo_contenido\":\"#FFFFFF\",\"fondo_tarjetas\":\"#ECEFF1\",\"texto_principal\":\"#000000\",\"texto_secundario\":\"#607078\",\"bordes_separadores\":\"#CFD8DC\",\"exito\":\"#388E3C\",\"advertencia\":\"#F57C00\",\"error\":\"#D32F2F\",\"informacion\":\"#1976D2\",\"elemento_deshabilitado\":\"#AAB4B8\",\"texto_fondo_oscuro\":\"#FFFFFF\",\"texto_fondo_claro\":\"#000000\"}', 'Paleta grafito aprobada'),
('PALETTE_ORANGE_MODERN', '{\"color_primario\":\"#C2410C\",\"color_secundario\":\"#EA580C\",\"color_acento\":\"#FDBA74\",\"fondo_general\":\"#FFF7ED\",\"fondo_contenido\":\"#FFFFFF\",\"fondo_tarjetas\":\"#FFEDD5\",\"texto_principal\":\"#000000\",\"texto_secundario\":\"#5B6470\",\"bordes_separadores\":\"#FED7AA\",\"exito\":\"#2F855A\",\"advertencia\":\"#B45309\",\"error\":\"#B91C1C\",\"informacion\":\"#2563EB\",\"elemento_deshabilitado\":\"#B6A69A\",\"texto_fondo_oscuro\":\"#FFFFFF\",\"texto_fondo_claro\":\"#000000\"}', 'Paleta naranja moderna aprobada'),
('PALETTE_TEAL_MODERN', '{\"color_primario\":\"#0F4C5C\",\"color_secundario\":\"#2C7A7B\",\"color_acento\":\"#81E6D9\",\"fondo_general\":\"#F0F7F8\",\"fondo_contenido\":\"#FFFFFF\",\"fondo_tarjetas\":\"#E6FFFA\",\"texto_principal\":\"#000000\",\"texto_secundario\":\"#526A70\",\"bordes_separadores\":\"#C7E1E4\",\"exito\":\"#2F855A\",\"advertencia\":\"#C05621\",\"error\":\"#C53030\",\"informacion\":\"#2B6CB0\",\"elemento_deshabilitado\":\"#A0B8BC\",\"texto_fondo_oscuro\":\"#FFFFFF\",\"texto_fondo_claro\":\"#000000\"}', 'Paleta verde azulado moderna aprobada'),
('PALETTE_USER_CHANGE', '0', '0=solo GLOBAL_ADMIN puede cambiar la paleta; 1=usuarios comunes habilitados'),
('PALETTE_VIOLET_MODERN', '{\"color_primario\":\"#4C1D95\",\"color_secundario\":\"#7C3AED\",\"color_acento\":\"#C4B5FD\",\"fondo_general\":\"#F7F5FF\",\"fondo_contenido\":\"#FFFFFF\",\"fondo_tarjetas\":\"#F3F0FF\",\"texto_principal\":\"#000000\",\"texto_secundario\":\"#625A75\",\"bordes_separadores\":\"#DDD6FE\",\"exito\":\"#2F855A\",\"advertencia\":\"#C05621\",\"error\":\"#C53030\",\"informacion\":\"#2563EB\",\"elemento_deshabilitado\":\"#AAA2BD\",\"texto_fondo_oscuro\":\"#FFFFFF\",\"texto_fondo_claro\":\"#000000\"}', 'Paleta violeta moderna aprobada'),
('PALETTE_WARM_MODERN', '{\"color_primario\":\"#8C3A2B\",\"color_secundario\":\"#D97736\",\"color_acento\":\"#E6A15C\",\"fondo_general\":\"#F9F6F0\",\"fondo_contenido\":\"#FFFFFF\",\"fondo_tarjetas\":\"#F4EFE6\",\"texto_principal\":\"#000000\",\"texto_secundario\":\"#6E6562\",\"bordes_separadores\":\"#E0D7CD\",\"exito\":\"#387A5C\",\"advertencia\":\"#E09B12\",\"error\":\"#B83232\",\"informacion\":\"#2F6B9E\",\"elemento_deshabilitado\":\"#A89F9B\",\"texto_fondo_oscuro\":\"#FFFFFF\",\"texto_fondo_claro\":\"#000000\"}', 'Paleta calida moderna aprobada'),
('PROXY_ENABLED', '0', '0=sin proxy inverso, 1=con proxy inverso'),
('PROXY_TRUSTED_IPS', '', 'IP o rangos de proxies confiables'),
('PURGE_LAST_YEAR', '', 'Año de la última limpieza anual ejecutada'),
('SERVICE________IMAGE', 'images/service.jpg', NULL),
('STOCK______COUNTER:1', '1000000', NULL),
('STOCK______COUNTER:2', '1000000', NULL),
('TEMP_DB_ENABLED', '0', '0=no utilizar base temporal, 1=utilizarla'),
('TEMP_DB_NAME', '', 'Nombre de la base temporal'),
('TEMP_DB_PASS', '', 'Contraseña cifrada de la base temporal'),
('TEMP_DB_USER', '', 'Usuario cifrado de la base temporal');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_DISABLED_BEHAVIOR`
--

CREATE TABLE `SYS_DISABLED_BEHAVIOR` (
  `DISABLED_BEHAVIOR_ID` bigint(20) UNSIGNED NOT NULL,
  `TABLE_NAME` varchar(64) NOT NULL,
  `COLUMN_NAME` varchar(64) NOT NULL,
  `STATE_0_ACCESS` varchar(40) NOT NULL DEFAULT 'NORMAL_AUTHORIZATION' COMMENT '0 = habilitado bajo RBAC normal',
  `STATE_1_ACCESS` varchar(40) NOT NULL DEFAULT 'BLOCK_ALL' COMMENT '1 = bloqueado para todos',
  `STATE_2_ACCESS` varchar(40) NOT NULL DEFAULT 'GLOBAL_ADMIN_ONLY' COMMENT '2 = permitido únicamente a GLOBAL_ADMIN',
  `CONFIRMATION_REQUIRED` char(1) NOT NULL DEFAULT '1' COMMENT '1 = exige confirmación explícita',
  `IS_ACTIVE` char(1) NOT NULL DEFAULT '1' COMMENT '1 = regla activa, 0 = regla inactiva',
  `NOTES` varchar(255) DEFAULT NULL,
  `CREATED_AT` datetime(6) DEFAULT NULL,
  `UPDATED_AT` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='Comportamiento centralizado de estados DISABLED';

--
-- Volcado de datos para la tabla `SYS_DISABLED_BEHAVIOR`
--

INSERT INTO `SYS_DISABLED_BEHAVIOR` (`DISABLED_BEHAVIOR_ID`, `TABLE_NAME`, `COLUMN_NAME`, `STATE_0_ACCESS`, `STATE_1_ACCESS`, `STATE_2_ACCESS`, `CONFIRMATION_REQUIRED`, `IS_ACTIVE`, `NOTES`, `CREATED_AT`, `UPDATED_AT`) VALUES
(1, 'GLO_BRANCHS', 'BCH_DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Sucursales CRM Servicio', NULL, NULL),
(2, 'GLO_BRANCH_TABLES', 'DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Configuración por sucursal', NULL, NULL),
(3, 'GLO_CONTACTS_MAIN', 'CTC_DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Contactos principales', NULL, NULL),
(4, 'GLO_CURRENCY', 'CCY_DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Monedas globales', NULL, NULL),
(5, 'GLO_CURRENCY_BCH', 'DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Monedas por sucursal', NULL, NULL),
(6, 'GLO_INVS_HEADER', 'INVS_DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Encabezados de comprobantes', NULL, NULL),
(7, 'GLO_MEASURE_UNITS', 'UOM_DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Unidades de medida', NULL, NULL),
(8, 'GLO_POSTAL_CODE', 'DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Códigos postales', NULL, NULL),
(9, 'GLO_TREES', 'STK_TREE_DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Árboles de stock', NULL, NULL),
(10, 'SERVICE_CST_PAYM_TYPE', 'DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Tipos de pago de servicio', NULL, NULL),
(11, 'SERVICE_KIND', 'DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Tipos de servicio', NULL, NULL),
(12, 'SERVICE_STATUS', 'DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Estados de servicio', NULL, NULL),
(13, 'SERVICE_SVC_ORDERS', 'SVC_DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Órdenes de servicio', NULL, NULL),
(14, 'SERVICE_TXT_IN', 'DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Textos de ingreso', NULL, NULL),
(15, 'SERVICE_TXT_OBSERV', 'DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Textos de observaciones', NULL, NULL),
(16, 'SERVICE_TXT_PRESUP', 'DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Textos de presupuestos', NULL, NULL),
(17, 'SYS_GROUPS', 'GROUP_DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Grupos de usuarios', NULL, NULL),
(18, 'SYS_USERS', 'USER_DISABLED', 'NORMAL_AUTHORIZATION', 'BLOCK_ALL', 'GLOBAL_ADMIN_ONLY', '1', '1', 'Usuarios del sistema', NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_DRAFTS`
--

CREATE TABLE `SYS_DRAFTS` (
  `DRAFT_ID` bigint(20) UNSIGNED NOT NULL,
  `USERS_ID` bigint(20) UNSIGNED NOT NULL,
  `BRANCH_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `DRAFT_TYPE` varchar(80) NOT NULL,
  `DRAFT_STATUS` varchar(20) NOT NULL DEFAULT 'OPEN',
  `DRAFT_DATA` longtext NOT NULL,
  `SESSION_ID` varchar(255) DEFAULT NULL,
  `DRAFT_VERSION` bigint(20) UNSIGNED NOT NULL DEFAULT 1,
  `CREATED_AT` timestamp NOT NULL DEFAULT current_timestamp(),
  `UPDATED_AT` timestamp NOT NULL DEFAULT current_timestamp(),
  `EXPIRES_AT` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='BORRADORES';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_EMAILS_LOG`
--

CREATE TABLE `SYS_EMAILS_LOG` (
  `EM_LOG_RECORD_ID` bigint(20) UNSIGNED NOT NULL,
  `EM_LOG_USERS_ID` bigint(20) UNSIGNED NOT NULL,
  `EM_LOG_MODULE` varchar(80) NOT NULL,
  `EM_LOG_DATE` datetime NOT NULL DEFAULT current_timestamp(),
  `EM_LOG_SENDED` char(1) NOT NULL,
  `EM_LOG_TO` tinytext NOT NULL,
  `EM_LOG_FORM` tinytext NOT NULL,
  `EM_LOG_SUBJECT` tinytext NOT NULL,
  `EM_LOG_BODY` longtext NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='REGISTRO DE LOS EMAILS';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_ERRORLOG`
--

CREATE TABLE `SYS_ERRORLOG` (
  `ER_ID` bigint(20) UNSIGNED NOT NULL,
  `BRANCH_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `ER_DT` timestamp NOT NULL DEFAULT current_timestamp(),
  `ER_CODE` varchar(30) NOT NULL,
  `ER_LEVEL` decimal(2,0) NOT NULL DEFAULT 1,
  `ER_TYPE` varchar(30) NOT NULL,
  `ER_ACTION` varchar(80) DEFAULT NULL,
  `ER_TABLE` varchar(64) DEFAULT NULL,
  `ER_USER` varchar(50) DEFAULT NULL,
  `ER_MESSAGE` varchar(255) NOT NULL,
  `ER_INFO` text DEFAULT NULL,
  `ER_REQUEST_ID` char(36) DEFAULT NULL,
  `ER_IP` varchar(45) DEFAULT NULL,
  `ER_URI` varchar(255) DEFAULT NULL,
  `ER_METHOD` varchar(10) DEFAULT NULL,
  `ER_RESOLVED` char(1) NOT NULL DEFAULT '0',
  `ER_RESOLVED_DT` timestamp NULL DEFAULT NULL,
  `ER_RESOLVED_BY` varchar(50) DEFAULT NULL,
  `ER_CRM` varchar(10) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='REGISTRO DE ERRORES DEL SISTEMA';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_GROUPS`
--

CREATE TABLE `SYS_GROUPS` (
  `GROUP_ID` bigint(20) UNSIGNED NOT NULL,
  `GROUP_NAME` varchar(60) NOT NULL,
  `GROUP_CODE` varchar(60) NOT NULL,
  `GROUP_DESCRIPTION` varchar(255) DEFAULT NULL,
  `GROUP_DISABLED` char(1) NOT NULL DEFAULT '0',
  `GROUP_VERSION` bigint(20) UNSIGNED NOT NULL DEFAULT 1,
  `CREATED_AT` datetime(6) DEFAULT NULL,
  `UPDATED_AT` datetime(6) DEFAULT NULL,
  `GROUP_INFO` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='GRUPOS DE USUARIOS';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_GROUP_PERMISSIONS`
--

CREATE TABLE `SYS_GROUP_PERMISSIONS` (
  `GROUP_PERMISSION_ID` bigint(20) UNSIGNED NOT NULL,
  `GROUP_ID` bigint(20) UNSIGNED NOT NULL,
  `RESOURCE` varchar(128) NOT NULL,
  `ACTION` varchar(16) NOT NULL,
  `EFFECT` varchar(5) NOT NULL,
  `SCOPE` varchar(10) NOT NULL,
  `BRANCH_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `VALID_FROM` datetime(6) DEFAULT NULL,
  `VALID_UNTIL` datetime(6) DEFAULT NULL,
  `CONDITIONS_JSON` longtext DEFAULT NULL,
  `CREATED_BY_USERS_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `CREATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6),
  `UPDATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6)
) ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_SESSIONS`
--

CREATE TABLE `SYS_SESSIONS` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` bigint(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='REGISTRO DE SESIONES';

--
-- Volcado de datos para la tabla `SYS_SESSIONS`
--

INSERT INTO `SYS_SESSIONS` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('VTHeXqlZ7y1PaAQ1jvOae4rYnEw9oRMFR2wfL57k', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Microsoft Windows 10.0.19045; es-AR) PowerShell/7.6.5', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiVDVpZXBqWHh6Ujg1NG9yS3kzMU5rRUlMOU5tdDNYc3RxNnlrUkxNaiI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6Mjc6Imh0dHA6Ly8xMjcuMC4wLjE6ODA5OS9sb2dpbiI7czo1OiJyb3V0ZSI7czoxMDoibG9naW4uZm9ybSI7fXM6NjoiX2ZsYXNoIjthOjI6e3M6Mzoib2xkIjthOjA6e31zOjM6Im5ldyI7YTowOnt9fX0=', 1793382489);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_USERS`
--

CREATE TABLE `SYS_USERS` (
  `USERS_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'CÓD.USUARIO',
  `LOGIN_ID` varchar(32) NOT NULL COMMENT 'CÓD.USUARIO',
  `ROLE` varchar(40) NOT NULL,
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL COMMENT 'ID SUCURSAL\r\n',
  `NAME` char(50) NOT NULL COMMENT 'NOMBRE',
  `USER_PASS` varchar(256) NOT NULL COMMENT 'CLAVE',
  `PASSWORD_CHANGED_AT` datetime(6) DEFAULT NULL COMMENT 'Fecha UTC del último cambio de contraseña',
  `AUTH_FAILED_ATTEMPTS` tinyint(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Intentos fallidos consecutivos',
  `AUTH_LOCKED_UNTIL` datetime DEFAULT NULL COMMENT 'Fin del bloqueo automático',
  `AUTH_LOCK_STAGE` tinyint(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 normal, 1 bloqueo 15 minutos, 2 bloqueo 30 minutos',
  `AUTH_ADMIN_LOCKED` char(1) NOT NULL DEFAULT '0' COMMENT '1 requiere desbloqueo administrativo',
  `USR_EMAIL` varchar(150) NOT NULL COMMENT 'EMAIL ',
  `USER_DISABLED` char(1) NOT NULL DEFAULT '0',
  `SESSION_VERSION` bigint(20) UNSIGNED NOT NULL DEFAULT 1,
  `REQUIERES_PSW_CHANGE` char(1) NOT NULL DEFAULT '0',
  `PALETTE_ACTIVE` varchar(30) DEFAULT NULL,
  `PALETTE_USER_CHANGE` char(1) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='USUARIOS DEL SISTEMA';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_USER_BRANCHES`
--

CREATE TABLE `SYS_USER_BRANCHES` (
  `USER_BRANCH_ID` bigint(20) UNSIGNED NOT NULL,
  `USERS_ID` bigint(20) UNSIGNED NOT NULL,
  `BRANCH_ID` bigint(20) UNSIGNED NOT NULL,
  `ACTIVE` char(1) NOT NULL DEFAULT '1',
  `VALID_FROM` datetime(6) NOT NULL DEFAULT current_timestamp(6),
  `VALID_UNTIL` datetime(6) DEFAULT NULL,
  `ASSIGNED_BY_USERS_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `CREATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6),
  `UPDATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6)
) ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_USER_GROUPS`
--

CREATE TABLE `SYS_USER_GROUPS` (
  `USER_GROUP_ID` bigint(20) UNSIGNED NOT NULL,
  `USERS_ID` bigint(20) UNSIGNED NOT NULL,
  `GROUP_ID` bigint(20) UNSIGNED NOT NULL,
  `ACTIVE` char(1) NOT NULL DEFAULT '1',
  `VALID_FROM` datetime(6) NOT NULL DEFAULT current_timestamp(6),
  `VALID_UNTIL` datetime(6) DEFAULT NULL,
  `ASSIGNED_BY_USERS_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `CREATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6),
  `UPDATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6)
) ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_USER_SESSION_POLICY`
--

CREATE TABLE `SYS_USER_SESSION_POLICY` (
  `POLICY_ID` bigint(20) UNSIGNED NOT NULL,
  `USERS_ID` bigint(20) UNSIGNED NOT NULL,
  `ALLOW_CONCURRENT_LOGIN` char(1) NOT NULL DEFAULT '0',
  `NOTIFY_ADMIN` char(1) NOT NULL DEFAULT '0',
  `POLICY_ENABLED` char(1) NOT NULL DEFAULT '1',
  `CREATED_BY_USERS_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `CREATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6),
  `UPDATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='POLITICAS DE LAS SESIONES';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_USER_SESSION_POLICY_RECIPIENTS`
--

CREATE TABLE `SYS_USER_SESSION_POLICY_RECIPIENTS` (
  `POLICY_RECIPIENT_ID` bigint(20) UNSIGNED NOT NULL,
  `POLICY_ID` bigint(20) UNSIGNED NOT NULL,
  `ADMIN_USERS_ID` bigint(20) UNSIGNED NOT NULL,
  `CREATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='POLITICAS DE LAS SESIONES';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_USER_TASKS`
--

CREATE TABLE `SYS_USER_TASKS` (
  `TASK_ID` bigint(20) UNSIGNED NOT NULL,
  `ASSIGNED_TO_USERS_ID` bigint(20) UNSIGNED NOT NULL,
  `BRANCH_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `CREATOR_TYPE` varchar(16) NOT NULL DEFAULT 'SYSTEM',
  `CREATOR_COMPONENT` varchar(80) NOT NULL DEFAULT 'CRM',
  `CREATOR_EVENT` varchar(100) NOT NULL,
  `CREATOR_REQUEST_ID` char(36) DEFAULT NULL,
  `TASK_REQUEST_ID` char(36) NOT NULL,
  `TASK_TYPE` varchar(80) NOT NULL,
  `TASK_TITLE` varchar(180) NOT NULL,
  `TASK_DESCRIPTION` text DEFAULT NULL,
  `TASK_STATUS` varchar(20) NOT NULL DEFAULT 'PENDING',
  `TASK_PRIORITY` tinyint(3) UNSIGNED NOT NULL DEFAULT 3,
  `REFERENCE_TYPE` varchar(80) DEFAULT NULL,
  `REFERENCE_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `DUE_AT` datetime(6) DEFAULT NULL,
  `STARTED_AT` datetime(6) DEFAULT NULL,
  `COMPLETED_AT` datetime(6) DEFAULT NULL,
  `CANCELLED_AT` datetime(6) DEFAULT NULL,
  `TASK_DATA` longtext DEFAULT NULL,
  `CREATED_BY_USERS_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `CREATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6),
  `UPDATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='TARES (DEL SISTEMA)';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS_USER_TASK_EMAILS`
--

CREATE TABLE `SYS_USER_TASK_EMAILS` (
  `TASK_EMAIL_ID` bigint(20) UNSIGNED NOT NULL,
  `TASK_ID` bigint(20) UNSIGNED NOT NULL,
  `EMAIL_LOG_RECORD_ID` bigint(20) UNSIGNED DEFAULT NULL,
  `EMAIL_REQUEST_ID` char(36) NOT NULL,
  `RECIPIENT_EMAIL` varchar(150) NOT NULL,
  `EMAIL_STATUS` varchar(20) NOT NULL DEFAULT 'PENDING',
  `EMAIL_ATTEMPTS` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `EMAIL_LAST_ERROR` varchar(255) DEFAULT NULL,
  `EMAIL_NEXT_ATTEMPT_AT` datetime(6) DEFAULT NULL,
  `EMAIL_SENT_AT` datetime(6) DEFAULT NULL,
  `CREATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6),
  `UPDATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='EMAILS ENVIADOS POR TAREAS';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SYS__LOCK`
--

CREATE TABLE `SYS__LOCK` (
  `LOCK_ID` char(100) NOT NULL,
  `RLOCK` char(1) NOT NULL DEFAULT '0',
  `TSTAMP` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci COMMENT='BASE DE BLOQUEOS DE TABLAS';

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `GLO_ACCT_FISCAL_YEARS`
--
ALTER TABLE `GLO_ACCT_FISCAL_YEARS`
  ADD PRIMARY KEY (`TAX_YEAR_ID`);

--
-- Indices de la tabla `GLO_ACCT_PERIODS`
--
ALTER TABLE `GLO_ACCT_PERIODS`
  ADD PRIMARY KEY (`RECORD_ID`);

--
-- Indices de la tabla `GLO_ACCT_PMT_CLEARING_ACCT_DEF`
--
ALTER TABLE `GLO_ACCT_PMT_CLEARING_ACCT_DEF`
  ADD PRIMARY KEY (`PMT_ACCT_ID`),
  ADD UNIQUE KEY `BRANCH_ID` (`BRANCH_ID`,`CURRENCY_ID`,`SHORT_NAME`);

--
-- Indices de la tabla `GLO_ACCT_SALES_LEDGER`
--
ALTER TABLE `GLO_ACCT_SALES_LEDGER`
  ADD PRIMARY KEY (`RECORD_ID`),
  ADD KEY `idx_empresa_periodo` (`empresa_id`,`periodo_id`),
  ADD KEY `idx_tercero` (`tercero_id`),
  ADD KEY `idx_fecha_comprobante` (`fecha_comprobante`),
  ADD KEY `idx_estado` (`estado`);

--
-- Indices de la tabla `GLO_AR_CONCEPTS_INC`
--
ALTER TABLE `GLO_AR_CONCEPTS_INC`
  ADD PRIMARY KEY (`AR_CONC_INC_CODE`);

--
-- Indices de la tabla `GLO_AR_COUNTRIES`
--
ALTER TABLE `GLO_AR_COUNTRIES`
  ADD PRIMARY KEY (`CTRY_TWO_LETTERS`);

--
-- Indices de la tabla `GLO_AR_PROVINCES`
--
ALTER TABLE `GLO_AR_PROVINCES`
  ADD PRIMARY KEY (`AR_PROV_SHORT`);

--
-- Indices de la tabla `GLO_AR_RECEIPTS_CODES`
--
ALTER TABLE `GLO_AR_RECEIPTS_CODES`
  ADD PRIMARY KEY (`RCPTS_CODE`);

--
-- Indices de la tabla `GLO_AR_TAX_AUTHORITY_OTHER_CODE`
--
ALTER TABLE `GLO_AR_TAX_AUTHORITY_OTHER_CODE`
  ADD PRIMARY KEY (`AR_CODE`);

--
-- Indices de la tabla `GLO_AR_TAX_DEF`
--
ALTER TABLE `GLO_AR_TAX_DEF`
  ADD PRIMARY KEY (`TAX_ID`),
  ADD UNIQUE KEY `TAX_SHORT` (`TAX_SHORT`);

--
-- Indices de la tabla `GLO_AR_TAX_PAYER_TYPE`
--
ALTER TABLE `GLO_AR_TAX_PAYER_TYPE`
  ADD PRIMARY KEY (`PAYER_TYPE_ID`);

--
-- Indices de la tabla `GLO_AR_TIN`
--
ALTER TABLE `GLO_AR_TIN`
  ADD PRIMARY KEY (`TIN_CODE_ID`);

--
-- Indices de la tabla `GLO_BRANCHS`
--
ALTER TABLE `GLO_BRANCHS`
  ADD PRIMARY KEY (`BRANCH_ID`),
  ADD KEY `idx_glo_branchs_crm_disabled_hq` (`BCH_CRM`,`BCH_DISABLED`,`BCH_HQ`);

--
-- Indices de la tabla `GLO_BRANCH_CONFIG`
--
ALTER TABLE `GLO_BRANCH_CONFIG`
  ADD PRIMARY KEY (`CONFIG_ID`,`BRANCH_ID`),
  ADD KEY `IDX_GLO_BRANCH_CONFIG_BRANCH` (`BRANCH_ID`,`CONFIG_ID`);

--
-- Indices de la tabla `GLO_BRANCH_TABLES`
--
ALTER TABLE `GLO_BRANCH_TABLES`
  ADD PRIMARY KEY (`TABLE_ID`,`TABLE_NAME`,`BRANCH_ID`) USING BTREE,
  ADD KEY `IDX_GLO_BRANCH_TABLES_BRANCH` (`BRANCH_ID`,`TABLE_ID`,`TABLE_NAME`) USING BTREE;

--
-- Indices de la tabla `GLO_CONTACTS_BRANCH`
--
ALTER TABLE `GLO_CONTACTS_BRANCH`
  ADD PRIMARY KEY (`RECORD_ID`),
  ADD UNIQUE KEY `CTC_ID` (`CTC_ID`,`BRANCH_ID`,`CTCBR_BALANCE_CURRENCY`);

--
-- Indices de la tabla `GLO_CONTACTS_MAIN`
--
ALTER TABLE `GLO_CONTACTS_MAIN`
  ADD PRIMARY KEY (`CTC_ID`),
  ADD UNIQUE KEY `CTC_CODE` (`CTC_CODE`,`BCH_CRM`,`CTC_TYPE`) USING BTREE,
  ADD KEY `fk_glo_contats_main_branch` (`BRANCH_ID`),
  ADD KEY `CTC_ACCOUNT_NAME` (`CTC_ACCOUNT_NAME`);

--
-- Indices de la tabla `GLO_CONTACTS_MORE`
--
ALTER TABLE `GLO_CONTACTS_MORE`
  ADD PRIMARY KEY (`CTC_ID`);

--
-- Indices de la tabla `GLO_CURRENCY`
--
ALTER TABLE `GLO_CURRENCY`
  ADD PRIMARY KEY (`CURRENCY_ID`),
  ADD UNIQUE KEY `CURRENCY` (`CCY_CURRENCY_SHORT`);

--
-- Indices de la tabla `GLO_CURRENCY_BCH`
--
ALTER TABLE `GLO_CURRENCY_BCH`
  ADD PRIMARY KEY (`CURRENCY`,`BRANCH_ID`),
  ADD KEY `fk_glo_currency_bch_branch` (`BRANCH_ID`);

--
-- Indices de la tabla `GLO_ISSUED_DOCS_HEADER`
--
ALTER TABLE `GLO_ISSUED_DOCS_HEADER`
  ADD PRIMARY KEY (`INVOICE_ID`),
  ADD KEY `fk_service_invs_header_branch` (`BRANCH_ID`);

--
-- Indices de la tabla `GLO_ISSUED_DOCS_MORE`
--
ALTER TABLE `GLO_ISSUED_DOCS_MORE`
  ADD PRIMARY KEY (`INVOICE_ID`);

--
-- Indices de la tabla `GLO_MEASURE_UNITS`
--
ALTER TABLE `GLO_MEASURE_UNITS`
  ADD PRIMARY KEY (`UOM_ID`),
  ADD UNIQUE KEY `UOM_SHORT` (`UOM_SHORT`);

--
-- Indices de la tabla `GLO_POSTAL_CODE`
--
ALTER TABLE `GLO_POSTAL_CODE`
  ADD PRIMARY KEY (`POSTAL_ID`);

--
-- Indices de la tabla `GLO_STK_ITEMS_MAIN`
--
ALTER TABLE `GLO_STK_ITEMS_MAIN`
  ADD PRIMARY KEY (`STK_ID`),
  ADD UNIQUE KEY `STK_CODE` (`STK_CODE`,`STK_CRM`) USING BTREE,
  ADD KEY `STK_INVOICE_DESC` (`STK_INVOICE_DESC`),
  ADD KEY `fk_SYS_STK_ITEMS_branch` (`BRANCH_ID`);

--
-- Indices de la tabla `GLO_STK_ITEMS_MORE`
--
ALTER TABLE `GLO_STK_ITEMS_MORE`
  ADD PRIMARY KEY (`STK_ID`);

--
-- Indices de la tabla `GLO_STK_ITEMS_MOV`
--
ALTER TABLE `GLO_STK_ITEMS_MOV`
  ADD PRIMARY KEY (`RECORD_ID`),
  ADD UNIQUE KEY `MOV_REQUEST_ID` (`MOV_REQUEST_ID`),
  ADD KEY `idx_glo_stk_mov_stk_branch` (`STK_ID`,`BRANCH_ID`),
  ADD KEY `idx_glo_stk_mov_branch_date` (`BRANCH_ID`,`MOV_DATE`),
  ADD KEY `idx_glo_stk_mov_transfer` (`TRANSFER_ID`),
  ADD KEY `fk_glo_stk_mov_users` (`USERS_ID`);

--
-- Indices de la tabla `GLO_STK_ITEMS_PX_BRANCH`
--
ALTER TABLE `GLO_STK_ITEMS_PX_BRANCH`
  ADD PRIMARY KEY (`STK_ID`,`BRANCH_ID`) USING BTREE;

--
-- Indices de la tabla `GLO_STK_ITEMS_STK_BRANCH`
--
ALTER TABLE `GLO_STK_ITEMS_STK_BRANCH`
  ADD PRIMARY KEY (`STK_ID`,`BRANCH_ID`) USING BTREE;

--
-- Indices de la tabla `GLO_STK_ITEMS_TAX`
--
ALTER TABLE `GLO_STK_ITEMS_TAX`
  ADD PRIMARY KEY (`RECORD_ID`);

--
-- Indices de la tabla `GLO_STK_ITEMS_WEB`
--
ALTER TABLE `GLO_STK_ITEMS_WEB`
  ADD PRIMARY KEY (`STK_ID`);

--
-- Indices de la tabla `GLO_TABLES`
--
ALTER TABLE `GLO_TABLES`
  ADD PRIMARY KEY (`TABLE_ID`,`TABLE_NAME`) USING BTREE;

--
-- Indices de la tabla `GLO_TREES`
--
ALTER TABLE `GLO_TREES`
  ADD PRIMARY KEY (`SYS_TREE_ID`);

--
-- Indices de la tabla `SERVICE_CST_PAYM_TYPE`
--
ALTER TABLE `SERVICE_CST_PAYM_TYPE`
  ADD PRIMARY KEY (`CHAGE_ID`),
  ADD UNIQUE KEY `CHARGE_CODE` (`CHARGE_CODE`),
  ADD KEY `fk_service_charge_branch` (`BRANCH_ID`);

--
-- Indices de la tabla `SERVICE_KIND`
--
ALTER TABLE `SERVICE_KIND`
  ADD PRIMARY KEY (`KIND_ID`),
  ADD KEY `fk_service_kind_branch` (`BRANCH_ID`);

--
-- Indices de la tabla `SERVICE_STATUS`
--
ALTER TABLE `SERVICE_STATUS`
  ADD PRIMARY KEY (`STATUS_ID`),
  ADD KEY `fk_service_status_branch` (`BRANCH_ID`);

--
-- Indices de la tabla `SERVICE_SVC_NOTES`
--
ALTER TABLE `SERVICE_SVC_NOTES`
  ADD PRIMARY KEY (`SVCN_RECORD_ID`),
  ADD KEY `SVCN_ORDER_ID` (`SVCN_ORDER_ID`);

--
-- Indices de la tabla `SERVICE_SVC_ORDERS`
--
ALTER TABLE `SERVICE_SVC_ORDERS`
  ADD PRIMARY KEY (`SVC_ORDER_ID`),
  ADD UNIQUE KEY `SERVICE_ORDER` (`SVC_SERVICE_ORDER`),
  ADD KEY `SERIAL_NUMBER` (`SVC_SERIAL_NUMBER`),
  ADD KEY `fk_service_svc_orders_branch` (`SVC_BRANCH_ID`);

--
-- Indices de la tabla `SERVICE_SVC_PARTS`
--
ALTER TABLE `SERVICE_SVC_PARTS`
  ADD PRIMARY KEY (`RECORD_ID`),
  ADD KEY `FK_PARTS_ORDERS` (`SVCP_ORDER_ID`),
  ADD KEY `fk_service_svc_parts_branch` (`SVCP_BRANCH_ID`);

--
-- Indices de la tabla `SERVICE_SVC_TEXTS`
--
ALTER TABLE `SERVICE_SVC_TEXTS`
  ADD PRIMARY KEY (`SVCT_RECORD_ID`),
  ADD KEY `ORDER_ID` (`SVCT_ORDER_ID`);

--
-- Indices de la tabla `SERVICE_TXT_IN`
--
ALTER TABLE `SERVICE_TXT_IN`
  ADD PRIMARY KEY (`RECORD_ID`),
  ADD UNIQUE KEY `ABBREVIATION` (`ABBREVIATION`),
  ADD KEY `fk_service_txt_in_branch` (`BRANCH_ID`);

--
-- Indices de la tabla `SERVICE_TXT_OBSERV`
--
ALTER TABLE `SERVICE_TXT_OBSERV`
  ADD PRIMARY KEY (`RECORD_ID`),
  ADD UNIQUE KEY `ABBREVIATION` (`ABBREVIATION`),
  ADD KEY `fk_service_txt_observ_branch` (`BRANCH_ID`);

--
-- Indices de la tabla `SERVICE_TXT_PRESUP`
--
ALTER TABLE `SERVICE_TXT_PRESUP`
  ADD PRIMARY KEY (`RECORD_ID`),
  ADD UNIQUE KEY `ABBREVIATION` (`ABBREVIATION`),
  ADD KEY `fk_service_txt_presup_branch` (`BRANCH_ID`);

--
-- Indices de la tabla `SYS_ADMIN_RECOVERY_CODES`
--
ALTER TABLE `SYS_ADMIN_RECOVERY_CODES`
  ADD PRIMARY KEY (`RECOVERY_CODE_ID`),
  ADD UNIQUE KEY `uq_sys_admin_recovery_code_hash` (`CODE_HASH`),
  ADD KEY `idx_sys_admin_recovery_codes_set` (`SET_ID`),
  ADD KEY `fk_sys_admin_recovery_codes_used_for` (`USED_FOR_USERS_ID`),
  ADD KEY `idx_sys_recovery_codes_set_used` (`SET_ID`,`USED_AT`);

--
-- Indices de la tabla `SYS_ADMIN_RECOVERY_SETS`
--
ALTER TABLE `SYS_ADMIN_RECOVERY_SETS`
  ADD PRIMARY KEY (`SET_ID`),
  ADD KEY `idx_sys_admin_recovery_sets_status` (`SET_STATUS`),
  ADD KEY `fk_sys_admin_recovery_sets_created_by` (`CREATED_BY_USERS_ID`),
  ADD KEY `fk_sys_admin_recovery_sets_confirmed_by` (`CONFIRMED_BY_USERS_ID`),
  ADD KEY `idx_sys_recovery_sets_status_created` (`SET_STATUS`,`CREATED_AT`);

--
-- Indices de la tabla `SYS_AUDIT_LOGS`
--
ALTER TABLE `SYS_AUDIT_LOGS`
  ADD PRIMARY KEY (`AUDIT_ID`),
  ADD KEY `IDX_AUDIT_BRANCH_DT` (`BRANCH_ID`,`AUDIT_DT`),
  ADD KEY `IDX_AUDIT_APP_DT` (`AUDIT_APP`,`AUDIT_DT`),
  ADD KEY `IDX_AUDIT_USER_DT` (`AUDIT_USER`,`AUDIT_DT`),
  ADD KEY `IDX_AUDIT_RESULT_DT` (`AUDIT_RESULT`,`AUDIT_DT`);

--
-- Indices de la tabla `SYS_CONFIG`
--
ALTER TABLE `SYS_CONFIG`
  ADD PRIMARY KEY (`CONFIG_ID`);

--
-- Indices de la tabla `SYS_DISABLED_BEHAVIOR`
--
ALTER TABLE `SYS_DISABLED_BEHAVIOR`
  ADD PRIMARY KEY (`DISABLED_BEHAVIOR_ID`),
  ADD UNIQUE KEY `uq_sys_disabled_behavior_target` (`TABLE_NAME`,`COLUMN_NAME`),
  ADD KEY `idx_sys_disabled_behavior_active` (`IS_ACTIVE`),
  ADD KEY `idx_sys_disabled_behavior_column` (`COLUMN_NAME`);

--
-- Indices de la tabla `SYS_DRAFTS`
--
ALTER TABLE `SYS_DRAFTS`
  ADD PRIMARY KEY (`DRAFT_ID`),
  ADD KEY `idx_sys_drafts_user_status` (`USERS_ID`,`DRAFT_STATUS`),
  ADD KEY `idx_sys_drafts_branch_type` (`BRANCH_ID`,`DRAFT_TYPE`),
  ADD KEY `idx_sys_drafts_expiration` (`DRAFT_STATUS`,`EXPIRES_AT`),
  ADD KEY `idx_sys_drafts_session` (`SESSION_ID`);

--
-- Indices de la tabla `SYS_EMAILS_LOG`
--
ALTER TABLE `SYS_EMAILS_LOG`
  ADD PRIMARY KEY (`EM_LOG_RECORD_ID`);

--
-- Indices de la tabla `SYS_ERRORLOG`
--
ALTER TABLE `SYS_ERRORLOG`
  ADD PRIMARY KEY (`ER_ID`),
  ADD KEY `IDX_ERRORLOG_BRANCH_DT` (`BRANCH_ID`,`ER_DT`),
  ADD KEY `IDX_ERRORLOG_CODE_DT` (`ER_CODE`,`ER_DT`),
  ADD KEY `IDX_ERRORLOG_RESOLVED` (`ER_RESOLVED`);

--
-- Indices de la tabla `SYS_GROUPS`
--
ALTER TABLE `SYS_GROUPS`
  ADD PRIMARY KEY (`GROUP_ID`),
  ADD UNIQUE KEY `uq_sys_groups_code` (`GROUP_CODE`);

--
-- Indices de la tabla `SYS_GROUP_PERMISSIONS`
--
ALTER TABLE `SYS_GROUP_PERMISSIONS`
  ADD PRIMARY KEY (`GROUP_PERMISSION_ID`),
  ADD KEY `idx_sys_group_permissions_lookup` (`GROUP_ID`,`RESOURCE`,`ACTION`,`SCOPE`),
  ADD KEY `idx_sys_group_permissions_branch` (`BRANCH_ID`),
  ADD KEY `idx_sys_group_permissions_validity` (`VALID_FROM`,`VALID_UNTIL`),
  ADD KEY `fk_sys_group_permissions_created_by` (`CREATED_BY_USERS_ID`);

--
-- Indices de la tabla `SYS_SESSIONS`
--
ALTER TABLE `SYS_SESSIONS`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_sys_sessions_user_activity` (`user_id`,`last_activity`),
  ADD KEY `idx_sys_sessions_last_activity` (`last_activity`);

--
-- Indices de la tabla `SYS_USERS`
--
ALTER TABLE `SYS_USERS`
  ADD PRIMARY KEY (`USERS_ID`),
  ADD UNIQUE KEY `LOGIN_ID` (`LOGIN_ID`),
  ADD UNIQUE KEY `uq_sys_users_email` (`USR_EMAIL`),
  ADD KEY `fk_sys_users_branch` (`BRANCH_ID`),
  ADD KEY `idx_sys_users_login_disabled` (`LOGIN_ID`,`USER_DISABLED`),
  ADD KEY `idx_sys_users_branch_disabled` (`BRANCH_ID`,`USER_DISABLED`),
  ADD KEY `idx_sys_users_auth_lock` (`AUTH_ADMIN_LOCKED`,`AUTH_LOCKED_UNTIL`);

--
-- Indices de la tabla `SYS_USER_BRANCHES`
--
ALTER TABLE `SYS_USER_BRANCHES`
  ADD PRIMARY KEY (`USER_BRANCH_ID`),
  ADD UNIQUE KEY `uq_sys_user_branches_assignment` (`USERS_ID`,`BRANCH_ID`,`VALID_FROM`),
  ADD KEY `idx_sys_user_branches_user_active` (`USERS_ID`,`ACTIVE`),
  ADD KEY `idx_sys_user_branches_branch_active` (`BRANCH_ID`,`ACTIVE`),
  ADD KEY `idx_sys_user_branches_validity` (`VALID_FROM`,`VALID_UNTIL`),
  ADD KEY `fk_sys_user_branches_assigned_by` (`ASSIGNED_BY_USERS_ID`);

--
-- Indices de la tabla `SYS_USER_GROUPS`
--
ALTER TABLE `SYS_USER_GROUPS`
  ADD PRIMARY KEY (`USER_GROUP_ID`),
  ADD UNIQUE KEY `uq_sys_user_groups_assignment` (`USERS_ID`,`GROUP_ID`,`VALID_FROM`),
  ADD KEY `idx_sys_user_groups_group_active` (`GROUP_ID`,`ACTIVE`),
  ADD KEY `idx_sys_user_groups_validity` (`VALID_FROM`,`VALID_UNTIL`),
  ADD KEY `fk_sys_user_groups_assigned_by` (`ASSIGNED_BY_USERS_ID`);

--
-- Indices de la tabla `SYS_USER_SESSION_POLICY`
--
ALTER TABLE `SYS_USER_SESSION_POLICY`
  ADD PRIMARY KEY (`POLICY_ID`),
  ADD UNIQUE KEY `uq_session_policy_user` (`USERS_ID`),
  ADD KEY `fk_session_policy_created_by` (`CREATED_BY_USERS_ID`);

--
-- Indices de la tabla `SYS_USER_SESSION_POLICY_RECIPIENTS`
--
ALTER TABLE `SYS_USER_SESSION_POLICY_RECIPIENTS`
  ADD PRIMARY KEY (`POLICY_RECIPIENT_ID`),
  ADD UNIQUE KEY `uq_session_policy_recipient` (`POLICY_ID`,`ADMIN_USERS_ID`),
  ADD KEY `fk_policy_recipient_admin` (`ADMIN_USERS_ID`);

--
-- Indices de la tabla `SYS_USER_TASKS`
--
ALTER TABLE `SYS_USER_TASKS`
  ADD PRIMARY KEY (`TASK_ID`),
  ADD UNIQUE KEY `uq_sys_user_tasks_request` (`TASK_REQUEST_ID`),
  ADD KEY `idx_sys_user_tasks_assigned_status` (`ASSIGNED_TO_USERS_ID`,`TASK_STATUS`,`DUE_AT`),
  ADD KEY `idx_sys_user_tasks_branch_status` (`BRANCH_ID`,`TASK_STATUS`,`DUE_AT`),
  ADD KEY `idx_sys_user_tasks_creator` (`CREATOR_TYPE`,`CREATOR_COMPONENT`,`CREATOR_EVENT`),
  ADD KEY `idx_sys_user_tasks_reference` (`REFERENCE_TYPE`,`REFERENCE_ID`),
  ADD KEY `idx_sys_user_tasks_created_by` (`CREATED_BY_USERS_ID`);

--
-- Indices de la tabla `SYS_USER_TASK_EMAILS`
--
ALTER TABLE `SYS_USER_TASK_EMAILS`
  ADD PRIMARY KEY (`TASK_EMAIL_ID`),
  ADD UNIQUE KEY `uq_sys_user_task_email_request` (`EMAIL_REQUEST_ID`),
  ADD KEY `idx_sys_user_task_emails_task_status` (`TASK_ID`,`EMAIL_STATUS`),
  ADD KEY `idx_sys_user_task_emails_retry` (`EMAIL_STATUS`,`EMAIL_NEXT_ATTEMPT_AT`),
  ADD KEY `idx_sys_user_task_emails_log` (`EMAIL_LOG_RECORD_ID`);

--
-- Indices de la tabla `SYS__LOCK`
--
ALTER TABLE `SYS__LOCK`
  ADD PRIMARY KEY (`LOCK_ID`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `GLO_ACCT_FISCAL_YEARS`
--
ALTER TABLE `GLO_ACCT_FISCAL_YEARS`
  MODIFY `TAX_YEAR_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `GLO_ACCT_PERIODS`
--
ALTER TABLE `GLO_ACCT_PERIODS`
  MODIFY `RECORD_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `GLO_ACCT_PMT_CLEARING_ACCT_DEF`
--
ALTER TABLE `GLO_ACCT_PMT_CLEARING_ACCT_DEF`
  MODIFY `PMT_ACCT_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `GLO_AR_TAX_DEF`
--
ALTER TABLE `GLO_AR_TAX_DEF`
  MODIFY `TAX_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT de la tabla `GLO_AR_TAX_PAYER_TYPE`
--
ALTER TABLE `GLO_AR_TAX_PAYER_TYPE`
  MODIFY `PAYER_TYPE_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT de la tabla `GLO_AR_TIN`
--
ALTER TABLE `GLO_AR_TIN`
  MODIFY `TIN_CODE_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=42;

--
-- AUTO_INCREMENT de la tabla `GLO_BRANCHS`
--
ALTER TABLE `GLO_BRANCHS`
  MODIFY `BRANCH_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID INTERNA SUCURSAL', AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `GLO_CONTACTS_BRANCH`
--
ALTER TABLE `GLO_CONTACTS_BRANCH`
  MODIFY `RECORD_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `GLO_CONTACTS_MAIN`
--
ALTER TABLE `GLO_CONTACTS_MAIN`
  MODIFY `CTC_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'CÓDIGO INTERNO';

--
-- AUTO_INCREMENT de la tabla `GLO_CURRENCY`
--
ALTER TABLE `GLO_CURRENCY`
  MODIFY `CURRENCY_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID MONEDA', AUTO_INCREMENT=54;

--
-- AUTO_INCREMENT de la tabla `GLO_ISSUED_DOCS_HEADER`
--
ALTER TABLE `GLO_ISSUED_DOCS_HEADER`
  MODIFY `INVOICE_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID FACTURA';

--
-- AUTO_INCREMENT de la tabla `GLO_MEASURE_UNITS`
--
ALTER TABLE `GLO_MEASURE_UNITS`
  MODIFY `UOM_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID', AUTO_INCREMENT=262;

--
-- AUTO_INCREMENT de la tabla `GLO_POSTAL_CODE`
--
ALTER TABLE `GLO_POSTAL_CODE`
  MODIFY `POSTAL_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID POSTAL', AUTO_INCREMENT=3171;

--
-- AUTO_INCREMENT de la tabla `GLO_STK_ITEMS_MAIN`
--
ALTER TABLE `GLO_STK_ITEMS_MAIN`
  MODIFY `STK_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID REGISTRO';

--
-- AUTO_INCREMENT de la tabla `GLO_STK_ITEMS_MOV`
--
ALTER TABLE `GLO_STK_ITEMS_MOV`
  MODIFY `RECORD_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `GLO_STK_ITEMS_TAX`
--
ALTER TABLE `GLO_STK_ITEMS_TAX`
  MODIFY `RECORD_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SERVICE_CST_PAYM_TYPE`
--
ALTER TABLE `SERVICE_CST_PAYM_TYPE`
  MODIFY `CHAGE_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'TIPO CARGO', AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `SERVICE_KIND`
--
ALTER TABLE `SERVICE_KIND`
  MODIFY `KIND_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID TIPO', AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `SERVICE_STATUS`
--
ALTER TABLE `SERVICE_STATUS`
  MODIFY `STATUS_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID ESTADO', AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `SERVICE_SVC_NOTES`
--
ALTER TABLE `SERVICE_SVC_NOTES`
  MODIFY `SVCN_RECORD_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SERVICE_SVC_ORDERS`
--
ALTER TABLE `SERVICE_SVC_ORDERS`
  MODIFY `SVC_ORDER_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID INTERNO';

--
-- AUTO_INCREMENT de la tabla `SERVICE_SVC_PARTS`
--
ALTER TABLE `SERVICE_SVC_PARTS`
  MODIFY `RECORD_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID REGISTRO';

--
-- AUTO_INCREMENT de la tabla `SERVICE_TXT_IN`
--
ALTER TABLE `SERVICE_TXT_IN`
  MODIFY `RECORD_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID', AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `SERVICE_TXT_OBSERV`
--
ALTER TABLE `SERVICE_TXT_OBSERV`
  MODIFY `RECORD_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID', AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `SERVICE_TXT_PRESUP`
--
ALTER TABLE `SERVICE_TXT_PRESUP`
  MODIFY `RECORD_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'ID', AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `SYS_ADMIN_RECOVERY_CODES`
--
ALTER TABLE `SYS_ADMIN_RECOVERY_CODES`
  MODIFY `RECOVERY_CODE_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SYS_ADMIN_RECOVERY_SETS`
--
ALTER TABLE `SYS_ADMIN_RECOVERY_SETS`
  MODIFY `SET_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SYS_AUDIT_LOGS`
--
ALTER TABLE `SYS_AUDIT_LOGS`
  MODIFY `AUDIT_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SYS_DISABLED_BEHAVIOR`
--
ALTER TABLE `SYS_DISABLED_BEHAVIOR`
  MODIFY `DISABLED_BEHAVIOR_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT de la tabla `SYS_DRAFTS`
--
ALTER TABLE `SYS_DRAFTS`
  MODIFY `DRAFT_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SYS_EMAILS_LOG`
--
ALTER TABLE `SYS_EMAILS_LOG`
  MODIFY `EM_LOG_RECORD_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SYS_ERRORLOG`
--
ALTER TABLE `SYS_ERRORLOG`
  MODIFY `ER_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SYS_GROUPS`
--
ALTER TABLE `SYS_GROUPS`
  MODIFY `GROUP_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SYS_GROUP_PERMISSIONS`
--
ALTER TABLE `SYS_GROUP_PERMISSIONS`
  MODIFY `GROUP_PERMISSION_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SYS_USERS`
--
ALTER TABLE `SYS_USERS`
  MODIFY `USERS_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'CÓD.USUARIO', AUTO_INCREMENT=1768;

--
-- AUTO_INCREMENT de la tabla `SYS_USER_BRANCHES`
--
ALTER TABLE `SYS_USER_BRANCHES`
  MODIFY `USER_BRANCH_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SYS_USER_GROUPS`
--
ALTER TABLE `SYS_USER_GROUPS`
  MODIFY `USER_GROUP_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SYS_USER_SESSION_POLICY`
--
ALTER TABLE `SYS_USER_SESSION_POLICY`
  MODIFY `POLICY_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SYS_USER_SESSION_POLICY_RECIPIENTS`
--
ALTER TABLE `SYS_USER_SESSION_POLICY_RECIPIENTS`
  MODIFY `POLICY_RECIPIENT_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SYS_USER_TASKS`
--
ALTER TABLE `SYS_USER_TASKS`
  MODIFY `TASK_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SYS_USER_TASK_EMAILS`
--
ALTER TABLE `SYS_USER_TASK_EMAILS`
  MODIFY `TASK_EMAIL_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `GLO_BRANCH_CONFIG`
--
ALTER TABLE `GLO_BRANCH_CONFIG`
  ADD CONSTRAINT `fk_GLO_BRANCH_CONFIG_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `GLO_BRANCH_TABLES`
--
ALTER TABLE `GLO_BRANCH_TABLES`
  ADD CONSTRAINT `fk_GLO_BRANCH_TABLES_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `GLO_CONTACTS_MAIN`
--
ALTER TABLE `GLO_CONTACTS_MAIN`
  ADD CONSTRAINT `fk_glo_contats_main_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `GLO_CURRENCY_BCH`
--
ALTER TABLE `GLO_CURRENCY_BCH`
  ADD CONSTRAINT `fk_glo_currency_bch_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `GLO_ISSUED_DOCS_HEADER`
--
ALTER TABLE `GLO_ISSUED_DOCS_HEADER`
  ADD CONSTRAINT `fk_service_invs_header_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `GLO_STK_ITEMS_MAIN`
--
ALTER TABLE `GLO_STK_ITEMS_MAIN`
  ADD CONSTRAINT `fk_sys_stk_items_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `GLO_STK_ITEMS_MOV`
--
ALTER TABLE `GLO_STK_ITEMS_MOV`
  ADD CONSTRAINT `fk_glo_stk_mov_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`),
  ADD CONSTRAINT `fk_glo_stk_mov_item` FOREIGN KEY (`STK_ID`) REFERENCES `GLO_STK_ITEMS_MAIN` (`STK_ID`),
  ADD CONSTRAINT `fk_glo_stk_mov_users` FOREIGN KEY (`USERS_ID`) REFERENCES `SYS_USERS` (`USERS_ID`);

--
-- Filtros para la tabla `SERVICE_CST_PAYM_TYPE`
--
ALTER TABLE `SERVICE_CST_PAYM_TYPE`
  ADD CONSTRAINT `fk_service_charge_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `SERVICE_KIND`
--
ALTER TABLE `SERVICE_KIND`
  ADD CONSTRAINT `fk_service_kind_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `SERVICE_STATUS`
--
ALTER TABLE `SERVICE_STATUS`
  ADD CONSTRAINT `fk_service_status_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `SERVICE_SVC_ORDERS`
--
ALTER TABLE `SERVICE_SVC_ORDERS`
  ADD CONSTRAINT `fk_service_svc_orders_branch` FOREIGN KEY (`SVC_BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `SERVICE_SVC_PARTS`
--
ALTER TABLE `SERVICE_SVC_PARTS`
  ADD CONSTRAINT `fk_service_svc_parts_branch` FOREIGN KEY (`SVCP_BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`),
  ADD CONSTRAINT `fk_service_svc_parts_order` FOREIGN KEY (`SVCP_ORDER_ID`) REFERENCES `SERVICE_SVC_ORDERS` (`SVC_ORDER_ID`);

--
-- Filtros para la tabla `SERVICE_SVC_TEXTS`
--
ALTER TABLE `SERVICE_SVC_TEXTS`
  ADD CONSTRAINT `FK_TEXTS_ORDERS` FOREIGN KEY (`SVCT_ORDER_ID`) REFERENCES `SERVICE_SVC_ORDERS` (`SVC_ORDER_ID`);

--
-- Filtros para la tabla `SERVICE_TXT_IN`
--
ALTER TABLE `SERVICE_TXT_IN`
  ADD CONSTRAINT `fk_service_txt_in_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `SERVICE_TXT_OBSERV`
--
ALTER TABLE `SERVICE_TXT_OBSERV`
  ADD CONSTRAINT `fk_service_txt_observ_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `SERVICE_TXT_PRESUP`
--
ALTER TABLE `SERVICE_TXT_PRESUP`
  ADD CONSTRAINT `fk_service_txt_presup_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `SYS_ADMIN_RECOVERY_CODES`
--
ALTER TABLE `SYS_ADMIN_RECOVERY_CODES`
  ADD CONSTRAINT `fk_sys_admin_recovery_codes_set` FOREIGN KEY (`SET_ID`) REFERENCES `SYS_ADMIN_RECOVERY_SETS` (`SET_ID`),
  ADD CONSTRAINT `fk_sys_admin_recovery_codes_used_for` FOREIGN KEY (`USED_FOR_USERS_ID`) REFERENCES `SYS_USERS` (`USERS_ID`);

--
-- Filtros para la tabla `SYS_ADMIN_RECOVERY_SETS`
--
ALTER TABLE `SYS_ADMIN_RECOVERY_SETS`
  ADD CONSTRAINT `fk_sys_admin_recovery_sets_confirmed_by` FOREIGN KEY (`CONFIRMED_BY_USERS_ID`) REFERENCES `SYS_USERS` (`USERS_ID`),
  ADD CONSTRAINT `fk_sys_admin_recovery_sets_created_by` FOREIGN KEY (`CREATED_BY_USERS_ID`) REFERENCES `SYS_USERS` (`USERS_ID`);

--
-- Filtros para la tabla `SYS_AUDIT_LOGS`
--
ALTER TABLE `SYS_AUDIT_LOGS`
  ADD CONSTRAINT `fk_sys_audit_logs_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `SYS_DRAFTS`
--
ALTER TABLE `SYS_DRAFTS`
  ADD CONSTRAINT `fk_sys_drafts_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`),
  ADD CONSTRAINT `fk_sys_drafts_user` FOREIGN KEY (`USERS_ID`) REFERENCES `SYS_USERS` (`USERS_ID`);

--
-- Filtros para la tabla `SYS_ERRORLOG`
--
ALTER TABLE `SYS_ERRORLOG`
  ADD CONSTRAINT `fk_sys_errorlog_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `SYS_GROUP_PERMISSIONS`
--
ALTER TABLE `SYS_GROUP_PERMISSIONS`
  ADD CONSTRAINT `fk_sys_group_permissions_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`),
  ADD CONSTRAINT `fk_sys_group_permissions_created_by` FOREIGN KEY (`CREATED_BY_USERS_ID`) REFERENCES `SYS_USERS` (`USERS_ID`),
  ADD CONSTRAINT `fk_sys_group_permissions_group` FOREIGN KEY (`GROUP_ID`) REFERENCES `SYS_GROUPS` (`GROUP_ID`);

--
-- Filtros para la tabla `SYS_SESSIONS`
--
ALTER TABLE `SYS_SESSIONS`
  ADD CONSTRAINT `fk_sys_sessions_user` FOREIGN KEY (`user_id`) REFERENCES `SYS_USERS` (`USERS_ID`);

--
-- Filtros para la tabla `SYS_USERS`
--
ALTER TABLE `SYS_USERS`
  ADD CONSTRAINT `fk_sys_users_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`);

--
-- Filtros para la tabla `SYS_USER_BRANCHES`
--
ALTER TABLE `SYS_USER_BRANCHES`
  ADD CONSTRAINT `fk_sys_user_branches_assigned_by` FOREIGN KEY (`ASSIGNED_BY_USERS_ID`) REFERENCES `SYS_USERS` (`USERS_ID`),
  ADD CONSTRAINT `fk_sys_user_branches_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`),
  ADD CONSTRAINT `fk_sys_user_branches_user` FOREIGN KEY (`USERS_ID`) REFERENCES `SYS_USERS` (`USERS_ID`);

--
-- Filtros para la tabla `SYS_USER_GROUPS`
--
ALTER TABLE `SYS_USER_GROUPS`
  ADD CONSTRAINT `fk_sys_user_groups_assigned_by` FOREIGN KEY (`ASSIGNED_BY_USERS_ID`) REFERENCES `SYS_USERS` (`USERS_ID`),
  ADD CONSTRAINT `fk_sys_user_groups_group` FOREIGN KEY (`GROUP_ID`) REFERENCES `SYS_GROUPS` (`GROUP_ID`),
  ADD CONSTRAINT `fk_sys_user_groups_user` FOREIGN KEY (`USERS_ID`) REFERENCES `SYS_USERS` (`USERS_ID`);

--
-- Filtros para la tabla `SYS_USER_SESSION_POLICY`
--
ALTER TABLE `SYS_USER_SESSION_POLICY`
  ADD CONSTRAINT `fk_session_policy_created_by` FOREIGN KEY (`CREATED_BY_USERS_ID`) REFERENCES `SYS_USERS` (`USERS_ID`),
  ADD CONSTRAINT `fk_session_policy_user` FOREIGN KEY (`USERS_ID`) REFERENCES `SYS_USERS` (`USERS_ID`);

--
-- Filtros para la tabla `SYS_USER_SESSION_POLICY_RECIPIENTS`
--
ALTER TABLE `SYS_USER_SESSION_POLICY_RECIPIENTS`
  ADD CONSTRAINT `fk_policy_recipient_admin` FOREIGN KEY (`ADMIN_USERS_ID`) REFERENCES `SYS_USERS` (`USERS_ID`),
  ADD CONSTRAINT `fk_policy_recipient_policy` FOREIGN KEY (`POLICY_ID`) REFERENCES `SYS_USER_SESSION_POLICY` (`POLICY_ID`);

--
-- Filtros para la tabla `SYS_USER_TASKS`
--
ALTER TABLE `SYS_USER_TASKS`
  ADD CONSTRAINT `fk_sys_user_tasks_assigned_user` FOREIGN KEY (`ASSIGNED_TO_USERS_ID`) REFERENCES `SYS_USERS` (`USERS_ID`),
  ADD CONSTRAINT `fk_sys_user_tasks_branch` FOREIGN KEY (`BRANCH_ID`) REFERENCES `GLO_BRANCHS` (`BRANCH_ID`),
  ADD CONSTRAINT `fk_sys_user_tasks_created_by` FOREIGN KEY (`CREATED_BY_USERS_ID`) REFERENCES `SYS_USERS` (`USERS_ID`);

--
-- Filtros para la tabla `SYS_USER_TASK_EMAILS`
--
ALTER TABLE `SYS_USER_TASK_EMAILS`
  ADD CONSTRAINT `fk_sys_user_task_emails_log` FOREIGN KEY (`EMAIL_LOG_RECORD_ID`) REFERENCES `SYS_EMAILS_LOG` (`EM_LOG_RECORD_ID`),
  ADD CONSTRAINT `fk_sys_user_task_emails_task` FOREIGN KEY (`TASK_ID`) REFERENCES `SYS_USER_TASKS` (`TASK_ID`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
