-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Servidor: localhost:3306
-- Tiempo de generación: 10-11-2026 a las 06:34:52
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
-- Base de datos: `computacioncom_dbf`
--

DELIMITER $$
--
-- Procedimientos
--
CREATE DEFINER=`cpses_cojynpjkp9`@`localhost` PROCEDURE `sp_asientos_periodo_iva` (IN `p_empresa_id` INT UNSIGNED, IN `p_periodo` CHAR(6), IN `p_usuario_id` INT UNSIGNED, IN `p_contabilizar` TINYINT)   BEGIN
  DECLARE v_id BIGINT UNSIGNED;
  DECLARE v_asiento BIGINT UNSIGNED;
  DECLARE v_per INT UNSIGNED;
  DECLARE done TINYINT DEFAULT 0;
  DECLARE n_c INT DEFAULT 0;
  DECLARE n_v INT DEFAULT 0;

  DECLARE cur_c CURSOR FOR
    SELECT id FROM iva_compras
    WHERE periodo_id = v_per AND asiento_id IS NULL
    ORDER BY fecha_comprobante, id;
  DECLARE cur_v CURSOR FOR
    SELECT id FROM iva_ventas
    WHERE periodo_id = v_per AND asiento_id IS NULL AND estado = 'AUTORIZADO'
    ORDER BY fecha_comprobante, id;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

  SET v_per = (SELECT periodo_id FROM v_periodos WHERE empresa_id = p_empresa_id AND periodo = p_periodo);
  IF v_per IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No existe el periodo para esa empresa (crear el ejercicio con sp_crear_ejercicio)';
  END IF;

  OPEN cur_c;
  loop_c: LOOP
    FETCH cur_c INTO v_id;
    IF done = 1 THEN LEAVE loop_c; END IF;
    CALL sp_asiento_compra(v_id, NULL, NULL, p_usuario_id, p_contabilizar, v_asiento);
    SET done = 0;
    SET n_c = n_c + 1;
  END LOOP;
  CLOSE cur_c;

  SET done = 0;
  OPEN cur_v;
  loop_v: LOOP
    FETCH cur_v INTO v_id;
    IF done = 1 THEN LEAVE loop_v; END IF;
    CALL sp_asiento_venta(v_id, NULL, NULL, p_usuario_id, p_contabilizar, v_asiento);
    SET done = 0;
    SET n_v = n_v + 1;
  END LOOP;
  CLOSE cur_v;

  SELECT n_c AS compras_procesadas, n_v AS ventas_procesadas;
END$$

CREATE DEFINER=`cpses_cojynpjkp9`@`localhost` PROCEDURE `sp_asiento_compra` (IN `p_compra_id` BIGINT UNSIGNED, IN `p_cuenta_gasto_id` INT UNSIGNED, IN `p_cuenta_contra_id` INT UNSIGNED, IN `p_usuario_id` INT UNSIGNED, IN `p_contabilizar` TINYINT, OUT `p_asiento_id` BIGINT UNSIGNED)   BEGIN
  DECLARE v_empresa INT UNSIGNED;
  DECLARE v_per_id INT UNSIGNED;
  DECLARE v_prev BIGINT UNSIGNED;
  DECLARE v_fecha DATE;
  DECLARE v_tc DECIMAL(14,6);
  DECLARE v_nc TINYINT;
  DECLARE v_tipo VARCHAR(100);
  DECLARE v_pv SMALLINT UNSIGNED;
  DECLARE v_num BIGINT UNSIGNED;
  DECLARE v_prov INT UNSIGNED;
  DECLARE v_razon VARCHAR(150);
  DECLARE v_nograv, v_exento, v_pi, v_pn, v_pib, v_int, v_cf DECIMAL(15,2);
  DECLARE v_neto, v_iva DECIMAL(15,2);
  DECLARE a_gasto, a_cf, a_pi, a_pn, a_pib, a_total DECIMAL(15,2);
  DECLARE v_ars TINYINT UNSIGNED;
  DECLARE v_numero INT UNSIGNED;
  DECLARE c_gasto, c_contra, c_cf, c_pi, c_pn, c_pib INT UNSIGNED;

  IF NOT EXISTS (SELECT 1 FROM iva_compras WHERE id = p_compra_id) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No existe la compra indicada en iva_compras';
  END IF;

  SELECT c.empresa_id, c.periodo_id, c.asiento_id, c.fecha_comprobante, c.tipo_cambio,
         t.es_nota_credito, t.descripcion, c.punto_venta, c.numero_comprobante,
         c.proveedor_id, pr.razon_social,
         c.importe_no_gravado, c.importe_exento, c.percepcion_iva, c.percepcion_otros_nacionales,
         c.percepcion_iibb + c.percepcion_municipal, c.impuestos_internos + c.otros_tributos,
         c.credito_fiscal_computable
    INTO v_empresa, v_per_id, v_prev, v_fecha, v_tc,
         v_nc, v_tipo, v_pv, v_num,
         v_prov, v_razon,
         v_nograv, v_exento, v_pi, v_pn,
         v_pib, v_int,
         v_cf
    FROM iva_compras c
    JOIN cat_tipo_comprobante t ON t.codigo = c.tipo_comprobante
    JOIN terceros pr            ON pr.id = c.proveedor_id
   WHERE c.id = p_compra_id;

  IF v_prev IS NOT NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La compra ya tiene un asiento generado';
  END IF;

  SELECT IFNULL(SUM(neto_gravado),0), IFNULL(SUM(iva_liquidado),0)
    INTO v_neto, v_iva
    FROM iva_compras_alicuotas WHERE compra_id = p_compra_id;

  IF v_cf > v_iva THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El crédito fiscal computable supera el IVA liquidado';
  END IF;

  SET a_gasto = ROUND((v_neto + (v_iva - v_cf) + v_nograv + v_exento + v_int) * v_tc, 2);
  SET a_cf    = ROUND(v_cf  * v_tc, 2);
  SET a_pi    = ROUND(v_pi  * v_tc, 2);
  SET a_pn    = ROUND(v_pn  * v_tc, 2);
  SET a_pib   = ROUND(v_pib * v_tc, 2);
  SET a_total = a_gasto + a_cf + a_pi + a_pn + a_pib;
  IF a_total <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El comprobante tiene importe cero';
  END IF;

  IF p_cuenta_gasto_id  IS NULL THEN SET c_gasto  = fn_cuenta_iva(v_empresa,'GASTO_DEFECTO'); ELSE SET c_gasto  = p_cuenta_gasto_id;  END IF;
  IF p_cuenta_contra_id IS NULL THEN SET c_contra = fn_cuenta_iva(v_empresa,'PROVEEDORES');   ELSE SET c_contra = p_cuenta_contra_id; END IF;
  SET c_cf  = fn_cuenta_iva(v_empresa,'IVA_CREDITO');
  SET c_pi  = fn_cuenta_iva(v_empresa,'PERC_IVA_SUFRIDA');
  SET c_pn  = fn_cuenta_iva(v_empresa,'PERC_NAC_SUFRIDA');
  SET c_pib = fn_cuenta_iva(v_empresa,'PERC_IIBB_SUFRIDA');

  SET v_ars = (SELECT id FROM monedas WHERE codigo = 'ARS');
  IF v_ars IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Falta la moneda ARS en monedas';
  END IF;

  SET v_numero = (SELECT IFNULL(MAX(numero),0) + 1 FROM asientos WHERE empresa_id = v_empresa);
  INSERT INTO asientos (empresa_id, periodo_id, tipo_asiento_id, numero, fecha, glosa,
                        moneda_id, tipo_cambio, estado, usuario_id)
  VALUES (v_empresa, v_per_id, (SELECT id FROM tipos_asiento WHERE codigo = 'DIA'), v_numero, v_fecha,
          LEFT(CONCAT('Compra ', v_tipo, ' ', LPAD(v_pv,5,'0'), '-', LPAD(v_num,8,'0'), ' ', v_razon), 255),
          v_ars, 1, 'BORRADOR', p_usuario_id);
  SET p_asiento_id = LAST_INSERT_ID();

  INSERT INTO asiento_lineas (asiento_id, linea, cuenta_id, tercero_id, debe, haber)
  SELECT p_asiento_id, ROW_NUMBER() OVER (ORDER BY x.orden), x.cuenta_id, x.tercero_id,
         IF(v_nc = 1, x.h, x.d), IF(v_nc = 1, x.d, x.h)
  FROM (
    SELECT 1 AS orden, c_gasto AS cuenta_id, NULL AS tercero_id, a_gasto AS d, 0 AS h UNION ALL
    SELECT 2, c_cf,  NULL, a_cf,  0 UNION ALL
    SELECT 3, c_pi,  NULL, a_pi,  0 UNION ALL
    SELECT 4, c_pn,  NULL, a_pn,  0 UNION ALL
    SELECT 5, c_pib, NULL, a_pib, 0 UNION ALL
    SELECT 9, c_contra, v_prov, 0, a_total
  ) x
  WHERE x.d + x.h > 0;

  UPDATE iva_compras SET asiento_id = p_asiento_id WHERE id = p_compra_id;

  IF p_contabilizar = 1 THEN
    UPDATE asientos SET estado = 'CONTABILIZADO' WHERE id = p_asiento_id;
  END IF;
END$$

CREATE DEFINER=`cpses_cojynpjkp9`@`localhost` PROCEDURE `sp_asiento_venta` (IN `p_venta_id` BIGINT UNSIGNED, IN `p_cuenta_ventas_id` INT UNSIGNED, IN `p_cuenta_contra_id` INT UNSIGNED, IN `p_usuario_id` INT UNSIGNED, IN `p_contabilizar` TINYINT, OUT `p_asiento_id` BIGINT UNSIGNED)   BEGIN
  DECLARE v_empresa INT UNSIGNED;
  DECLARE v_per_id INT UNSIGNED;
  DECLARE v_prev BIGINT UNSIGNED;
  DECLARE v_fecha DATE;
  DECLARE v_tc DECIMAL(14,6);
  DECLARE v_nc TINYINT;
  DECLARE v_tipo VARCHAR(100);
  DECLARE v_pv SMALLINT UNSIGNED;
  DECLARE v_num BIGINT UNSIGNED;
  DECLARE v_tercero INT UNSIGNED;
  DECLARE v_razon VARCHAR(60);
  DECLARE v_estado VARCHAR(15);
  DECLARE v_nograv, v_exento, v_pib, v_pnac, v_int DECIMAL(15,2);
  DECLARE v_neto, v_iva DECIMAL(15,2);
  DECLARE a_ventas, a_iva, a_pib, a_otros, a_total DECIMAL(15,2);
  DECLARE v_ars TINYINT UNSIGNED;
  DECLARE v_numero INT UNSIGNED;
  DECLARE c_ventas, c_contra, c_iva, c_pib, c_otros INT UNSIGNED;

  IF NOT EXISTS (SELECT 1 FROM iva_ventas WHERE id = p_venta_id) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No existe el comprobante indicado en iva_ventas';
  END IF;

  SELECT c.empresa_id, c.periodo_id, c.asiento_id, c.fecha_comprobante, c.tipo_cambio,
         t.es_nota_credito, t.descripcion, pv.numero, c.numero_comprobante,
         c.tercero_id, c.comprador_denominacion, c.estado,
         c.importe_no_gravado, c.importe_exento,
         c.percepcion_iibb + c.percepcion_municipal,
         c.percepcion_no_categorizados + c.percepcion_nacionales,
         c.impuestos_internos + c.otros_tributos
    INTO v_empresa, v_per_id, v_prev, v_fecha, v_tc,
         v_nc, v_tipo, v_pv, v_num,
         v_tercero, v_razon, v_estado,
         v_nograv, v_exento,
         v_pib,
         v_pnac,
         v_int
    FROM iva_ventas c
    JOIN cat_tipo_comprobante t ON t.codigo = c.tipo_comprobante
    JOIN puntos_venta pv        ON pv.id = c.punto_venta_id
   WHERE c.id = p_venta_id;

  IF v_prev IS NOT NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El comprobante ya tiene un asiento generado';
  END IF;
  IF v_estado <> 'AUTORIZADO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se contabilizan comprobantes AUTORIZADOS';
  END IF;

  SELECT IFNULL(SUM(neto_gravado),0), IFNULL(SUM(iva_liquidado),0)
    INTO v_neto, v_iva
    FROM iva_ventas_alicuotas WHERE venta_id = p_venta_id;

  SET a_ventas = ROUND((v_neto + v_nograv + v_exento) * v_tc, 2);
  SET a_iva    = ROUND(v_iva * v_tc, 2);
  SET a_pib    = ROUND(v_pib * v_tc, 2);
  SET a_otros  = ROUND((v_pnac + v_int) * v_tc, 2);
  SET a_total  = a_ventas + a_iva + a_pib + a_otros;
  IF a_total <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El comprobante tiene importe cero';
  END IF;

  IF p_cuenta_ventas_id IS NULL THEN SET c_ventas = fn_cuenta_iva(v_empresa,'VENTAS');   ELSE SET c_ventas = p_cuenta_ventas_id; END IF;
  IF p_cuenta_contra_id IS NULL THEN SET c_contra = fn_cuenta_iva(v_empresa,'CLIENTES'); ELSE SET c_contra  = p_cuenta_contra_id; END IF;
  SET c_iva   = fn_cuenta_iva(v_empresa,'IVA_DEBITO');
  SET c_pib   = fn_cuenta_iva(v_empresa,'PERC_IIBB_PAGAR');
  SET c_otros = fn_cuenta_iva(v_empresa,'TRIBUTOS_PAGAR');

  SET v_ars = (SELECT id FROM monedas WHERE codigo = 'ARS');
  IF v_ars IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Falta la moneda ARS en monedas';
  END IF;

  SET v_numero = (SELECT IFNULL(MAX(numero),0) + 1 FROM asientos WHERE empresa_id = v_empresa);
  INSERT INTO asientos (empresa_id, periodo_id, tipo_asiento_id, numero, fecha, glosa,
                        moneda_id, tipo_cambio, estado, usuario_id)
  VALUES (v_empresa, v_per_id, (SELECT id FROM tipos_asiento WHERE codigo = 'DIA'), v_numero, v_fecha,
          LEFT(CONCAT('Venta ', v_tipo, ' ', LPAD(v_pv,5,'0'), '-', LPAD(v_num,8,'0'), ' ', v_razon), 255),
          v_ars, 1, 'BORRADOR', p_usuario_id);
  SET p_asiento_id = LAST_INSERT_ID();

  INSERT INTO asiento_lineas (asiento_id, linea, cuenta_id, tercero_id, debe, haber)
  SELECT p_asiento_id, ROW_NUMBER() OVER (ORDER BY x.orden), x.cuenta_id, x.tercero_id,
         IF(v_nc = 1, x.h, x.d), IF(v_nc = 1, x.d, x.h)
  FROM (
    SELECT 1 AS orden, c_contra AS cuenta_id, v_tercero AS tercero_id, a_total AS d, 0 AS h UNION ALL
    SELECT 5, c_ventas, NULL, 0, a_ventas UNION ALL
    SELECT 6, c_iva,    NULL, 0, a_iva    UNION ALL
    SELECT 7, c_pib,    NULL, 0, a_pib    UNION ALL
    SELECT 8, c_otros,  NULL, 0, a_otros
  ) x
  WHERE x.d + x.h > 0;

  UPDATE iva_ventas SET asiento_id = p_asiento_id WHERE id = p_venta_id;

  IF p_contabilizar = 1 THEN
    UPDATE asientos SET estado = 'CONTABILIZADO' WHERE id = p_asiento_id;
  END IF;
END$$

CREATE DEFINER=`cpses_cojynpjkp9`@`localhost` PROCEDURE `sp_copiar_plan_cuentas` (IN `p_origen` INT UNSIGNED, IN `p_destino` INT UNSIGNED)   BEGIN
  IF NOT EXISTS (SELECT 1 FROM empresas WHERE id = p_destino) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La empresa destino no existe';
  END IF;
  IF EXISTS (SELECT 1 FROM cuentas WHERE empresa_id = p_destino) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La empresa destino ya tiene plan de cuentas';
  END IF;

  INSERT INTO cuentas (empresa_id, codigo, nombre, tipo, naturaleza, nivel, imputable, activa)
  SELECT p_destino, codigo, nombre, tipo, naturaleza, nivel, imputable, activa
  FROM cuentas WHERE empresa_id = p_origen ORDER BY codigo;

  UPDATE cuentas c
  LEFT JOIN cuentas p ON p.empresa_id = c.empresa_id
   AND p.codigo = IF(LOCATE('.', c.codigo) = 0, NULL,
                     LEFT(c.codigo, CHAR_LENGTH(c.codigo) - LOCATE('.', REVERSE(c.codigo))))
  SET c.padre_id = p.id
  WHERE c.empresa_id = p_destino;

  INSERT INTO iva_config_cuentas (empresa_id, concepto, cuenta_id)
  SELECT p_destino, cfg.concepto, d.id
  FROM iva_config_cuentas cfg
  JOIN cuentas o ON o.id = cfg.cuenta_id
  JOIN cuentas d ON d.empresa_id = p_destino AND d.codigo = o.codigo
  WHERE cfg.empresa_id = p_origen;
END$$

CREATE DEFINER=`cpses_cojynpjkp9`@`localhost` PROCEDURE `sp_crear_ejercicio` (IN `p_empresa_id` INT UNSIGNED, IN `p_anio` SMALLINT UNSIGNED)   BEGIN
  DECLARE v_ej INT UNSIGNED;
  DECLARE v_ini DATE;
  SET v_ini = STR_TO_DATE(CONCAT(p_anio, '-01-01'), '%Y-%m-%d');
  INSERT INTO ejercicios (empresa_id, anio, fecha_inicio, fecha_fin)
  VALUES (p_empresa_id, p_anio, v_ini, STR_TO_DATE(CONCAT(p_anio, '-12-31'), '%Y-%m-%d'));
  SET v_ej = LAST_INSERT_ID();
  INSERT INTO periodos (ejercicio_id, numero, nombre, fecha_inicio, fecha_fin)
  SELECT v_ej, m.n,
         ELT(m.n,'Enero','Febrero','Marzo','Abril','Mayo','Junio','Julio',
                 'Agosto','Septiembre','Octubre','Noviembre','Diciembre'),
         DATE_ADD(v_ini, INTERVAL m.n - 1 MONTH),
         LAST_DAY(DATE_ADD(v_ini, INTERVAL m.n - 1 MONTH))
  FROM (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6
        UNION SELECT 7 UNION SELECT 8 UNION SELECT 9 UNION SELECT 10 UNION SELECT 11 UNION SELECT 12) m;
END$$

CREATE DEFINER=`cpses_cojynpjkp9`@`localhost` PROCEDURE `sp_liquidacion_iva` (IN `p_empresa_id` INT UNSIGNED, IN `p_periodo` CHAR(6), IN `p_usuario_id` INT UNSIGNED, IN `p_contabilizar` TINYINT)   BEGIN
  DECLARE v_per_id INT UNSIGNED;
  DECLARE v_ars TINYINT UNSIGNED;
  DECLARE v_numero INT UNSIGNED;
  DECLARE v_asiento BIGINT UNSIGNED;
  DECLARE v_fecha DATE;
  DECLARE v_deb, v_cred DECIMAL(18,2);
  DECLARE c_deb, c_cred, c_pagar, c_favor INT UNSIGNED;
  DECLARE v_glosa VARCHAR(255);

  SET v_glosa = CONCAT('Liquidación IVA ', p_periodo);
  IF EXISTS (SELECT 1 FROM asientos WHERE empresa_id = p_empresa_id AND glosa = v_glosa AND estado <> 'ANULADO') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe una liquidación de IVA para ese periodo';
  END IF;

  SET c_deb   = fn_cuenta_iva(p_empresa_id,'IVA_DEBITO');
  SET c_cred  = fn_cuenta_iva(p_empresa_id,'IVA_CREDITO');
  SET c_pagar = fn_cuenta_iva(p_empresa_id,'IVA_A_PAGAR');
  SET c_favor = fn_cuenta_iva(p_empresa_id,'IVA_SALDO_FAVOR');

  SET v_per_id = (SELECT periodo_id FROM v_periodos WHERE empresa_id = p_empresa_id AND periodo = p_periodo);
  IF v_per_id IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No existe el periodo para esa empresa';
  END IF;
  SET v_ars = (SELECT id FROM monedas WHERE codigo = 'ARS');
  SET v_fecha = LAST_DAY(STR_TO_DATE(CONCAT(p_periodo,'01'), '%Y%m%d'));

  SET v_deb = (SELECT IFNULL(SUM(l.haber - l.debe),0)
               FROM asiento_lineas l JOIN asientos a ON a.id = l.asiento_id
               WHERE a.empresa_id = p_empresa_id AND a.periodo_id = v_per_id
                 AND a.estado = 'CONTABILIZADO' AND l.cuenta_id = c_deb);
  SET v_cred = (SELECT IFNULL(SUM(l.debe - l.haber),0)
                FROM asiento_lineas l JOIN asientos a ON a.id = l.asiento_id
                WHERE a.empresa_id = p_empresa_id AND a.periodo_id = v_per_id
                  AND a.estado = 'CONTABILIZADO' AND l.cuenta_id = c_cred);
  IF v_deb <= 0 AND v_cred <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No hay movimientos de IVA contabilizados en el periodo';
  END IF;

  SET v_numero = (SELECT IFNULL(MAX(numero),0) + 1 FROM asientos WHERE empresa_id = p_empresa_id);
  INSERT INTO asientos (empresa_id, periodo_id, tipo_asiento_id, numero, fecha, glosa,
                        moneda_id, tipo_cambio, estado, usuario_id)
  VALUES (p_empresa_id, v_per_id, (SELECT id FROM tipos_asiento WHERE codigo = 'AJU'), v_numero, v_fecha,
          v_glosa, v_ars, 1, 'BORRADOR', p_usuario_id);
  SET v_asiento = LAST_INSERT_ID();

  INSERT INTO asiento_lineas (asiento_id, linea, cuenta_id, debe, haber)
  SELECT v_asiento, ROW_NUMBER() OVER (ORDER BY x.orden), x.cuenta_id, x.d, x.h
  FROM (
    SELECT 1 AS orden, c_deb AS cuenta_id, v_deb AS d, 0 AS h UNION ALL
    SELECT 2, c_cred, 0, v_cred UNION ALL
    SELECT 3, c_pagar, 0, GREATEST(v_deb - v_cred, 0) UNION ALL
    SELECT 4, c_favor, GREATEST(v_cred - v_deb, 0), 0
  ) x
  WHERE x.d + x.h > 0;

  IF p_contabilizar = 1 THEN
    UPDATE asientos SET estado = 'CONTABILIZADO' WHERE id = v_asiento;
  END IF;
  SELECT v_asiento AS asiento_id, v_deb AS debito_fiscal, v_cred AS credito_fiscal,
         GREATEST(v_deb - v_cred, 0) AS iva_a_pagar, GREATEST(v_cred - v_deb, 0) AS saldo_a_favor;
END$$

--
-- Funciones
--
CREATE DEFINER=`cpses_cojynpjkp9`@`localhost` FUNCTION `fn_cuenta_iva` (`p_empresa_id` INT UNSIGNED, `p_concepto` VARCHAR(30)) RETURNS INT(10) UNSIGNED READS SQL DATA BEGIN
  DECLARE v INT UNSIGNED;
  SET v = (SELECT cuenta_id FROM iva_config_cuentas
           WHERE empresa_id = p_empresa_id AND concepto = p_concepto);
  IF v IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Falta configurar el concepto en iva_config_cuentas';
  END IF;
  RETURN v;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `asientos`
--

CREATE TABLE `asientos` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `empresa_id` int(10) UNSIGNED NOT NULL,
  `periodo_id` int(10) UNSIGNED NOT NULL,
  `tipo_asiento_id` tinyint(3) UNSIGNED NOT NULL,
  `numero` int(10) UNSIGNED NOT NULL COMMENT 'Correlativo por empresa',
  `fecha` date NOT NULL,
  `glosa` varchar(255) NOT NULL,
  `moneda_id` tinyint(3) UNSIGNED NOT NULL,
  `tipo_cambio` decimal(14,6) NOT NULL DEFAULT 1.000000,
  `estado` enum('BORRADOR','CONTABILIZADO','ANULADO') NOT NULL DEFAULT 'BORRADOR',
  `asiento_reversa_id` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'Asiento que revierte a este',
  `usuario_id` int(10) UNSIGNED NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

--
-- Disparadores `asientos`
--
DELIMITER $$
CREATE TRIGGER `trg_asientos_bd` BEFORE DELETE ON `asientos` FOR EACH ROW BEGIN
  IF OLD.estado <> 'BORRADOR' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se pueden borrar asientos en BORRADOR';
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_asientos_bi` BEFORE INSERT ON `asientos` FOR EACH ROW BEGIN
  DECLARE v_emp INT UNSIGNED;
  SET v_emp = (SELECT e.empresa_id FROM periodos p JOIN ejercicios e ON e.id = p.ejercicio_id
               WHERE p.id = NEW.periodo_id);
  IF v_emp IS NULL OR v_emp <> NEW.empresa_id THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El periodo no pertenece a la empresa del asiento';
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_asientos_bu` BEFORE UPDATE ON `asientos` FOR EACH ROW BEGIN
  DECLARE v_debe DECIMAL(18,2);
  DECLARE v_haber DECIMAL(18,2);
  DECLARE v_per VARCHAR(10);

  IF OLD.estado = 'ANULADO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un asiento anulado no puede modificarse';
  END IF;
  IF OLD.estado = 'CONTABILIZADO' AND NEW.estado <> 'ANULADO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un asiento contabilizado solo puede anularse (use un asiento de reversa)';
  END IF;
  IF OLD.estado = 'BORRADOR' AND NEW.estado = 'CONTABILIZADO' THEN
    SELECT IFNULL(SUM(debe),0), IFNULL(SUM(haber),0) INTO v_debe, v_haber
      FROM asiento_lineas WHERE asiento_id = OLD.id;
    IF v_debe = 0 OR v_debe <> v_haber THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El asiento no cuadra: total debe debe ser igual a total haber y mayor que cero';
    END IF;
    SET v_per = (SELECT estado FROM periodos WHERE id = NEW.periodo_id);
    IF v_per <> 'ABIERTO' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El periodo contable está cerrado';
    END IF;
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `asiento_lineas`
--

CREATE TABLE `asiento_lineas` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `asiento_id` bigint(20) UNSIGNED NOT NULL,
  `linea` smallint(5) UNSIGNED NOT NULL,
  `cuenta_id` int(10) UNSIGNED NOT NULL,
  `tercero_id` int(10) UNSIGNED DEFAULT NULL,
  `centro_costo_id` int(10) UNSIGNED DEFAULT NULL,
  `glosa` varchar(255) DEFAULT NULL,
  `debe` decimal(18,2) NOT NULL DEFAULT 0.00,
  `haber` decimal(18,2) NOT NULL DEFAULT 0.00
) ;

--
-- Disparadores `asiento_lineas`
--
DELIMITER $$
CREATE TRIGGER `trg_lineas_bd` BEFORE DELETE ON `asiento_lineas` FOR EACH ROW BEGIN
  DECLARE v_estado VARCHAR(15);
  SET v_estado = (SELECT estado FROM asientos WHERE id = OLD.asiento_id);
  IF v_estado <> 'BORRADOR' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se pueden borrar líneas de un asiento contabilizado o anulado';
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_lineas_bi` BEFORE INSERT ON `asiento_lineas` FOR EACH ROW BEGIN
  DECLARE v_estado VARCHAR(15);
  DECLARE v_imp TINYINT;
  SET v_estado = (SELECT estado FROM asientos WHERE id = NEW.asiento_id);
  IF v_estado <> 'BORRADOR' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se pueden agregar líneas a asientos en BORRADOR';
  END IF;
  SET v_imp = (SELECT imputable FROM cuentas WHERE id = NEW.cuenta_id);
  IF v_imp = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cuenta no es imputable (es una cuenta de agrupación)';
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_lineas_bu` BEFORE UPDATE ON `asiento_lineas` FOR EACH ROW BEGIN
  DECLARE v_estado VARCHAR(15);
  DECLARE v_imp TINYINT;
  SET v_estado = (SELECT estado FROM asientos WHERE id = OLD.asiento_id);
  IF v_estado <> 'BORRADOR' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se pueden modificar líneas de un asiento contabilizado o anulado';
  END IF;
  SET v_imp = (SELECT imputable FROM cuentas WHERE id = NEW.cuenta_id);
  IF v_imp = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cuenta no es imputable (es una cuenta de agrupación)';
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auditoria`
--

CREATE TABLE `auditoria` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `usuario_id` int(10) UNSIGNED DEFAULT NULL,
  `tabla` varchar(64) NOT NULL,
  `registro_id` bigint(20) UNSIGNED NOT NULL,
  `accion` enum('INSERT','UPDATE','DELETE','CONTABILIZAR','ANULAR','CERRAR') NOT NULL,
  `detalle` text DEFAULT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Bitácora de acciones relevantes';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cat_alicuota_iva`
--

CREATE TABLE `cat_alicuota_iva` (
  `codigo` smallint(5) UNSIGNED NOT NULL COMMENT 'Código ARCA (5 = 21%, 4 = 10,5%, 6 = 27%...)',
  `descripcion` varchar(50) NOT NULL,
  `porcentaje` decimal(5,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Alícuotas de IVA';

--
-- Volcado de datos para la tabla `cat_alicuota_iva`
--

INSERT INTO `cat_alicuota_iva` (`codigo`, `descripcion`, `porcentaje`) VALUES
(3, '0%', 0.00),
(4, '10,5%', 10.50),
(5, '21%', 21.00),
(6, '27%', 27.00),
(8, '5%', 5.00),
(9, '2,5%', 2.50);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cat_codigo_operacion`
--

CREATE TABLE `cat_codigo_operacion` (
  `codigo` char(1) NOT NULL COMMENT 'Z, X, E o N',
  `descripcion_compra` varchar(100) NOT NULL,
  `descripcion_venta` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Código de operación cuando no hay IVA discriminado (compras y ventas)';

--
-- Volcado de datos para la tabla `cat_codigo_operacion`
--

INSERT INTO `cat_codigo_operacion` (`codigo`, `descripcion_compra`, `descripcion_venta`) VALUES
('E', 'Operaciones exentas', 'Operaciones exentas'),
('N', 'No gravado', 'No gravado'),
('X', 'Importaciones del exterior', 'Exportaciones al exterior'),
('Z', 'Importaciones de zona franca', 'Exportaciones a zona franca');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cat_condicion_iva`
--

CREATE TABLE `cat_condicion_iva` (
  `codigo` smallint(5) UNSIGNED NOT NULL COMMENT 'Código ARCA (1 = Responsable Inscripto, 5 = Consumidor Final...)',
  `descripcion` varchar(80) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Condición frente al IVA';

--
-- Volcado de datos para la tabla `cat_condicion_iva`
--

INSERT INTO `cat_condicion_iva` (`codigo`, `descripcion`) VALUES
(1, 'IVA Responsable Inscripto'),
(4, 'IVA Sujeto Exento'),
(5, 'Consumidor Final'),
(6, 'Responsable Monotributo'),
(7, 'Sujeto No Categorizado'),
(8, 'Proveedor del Exterior'),
(9, 'Cliente del Exterior'),
(10, 'IVA Liberado - Ley 19.640'),
(13, 'Monotributista Social'),
(15, 'IVA No Alcanzado'),
(16, 'Monotributo Trabajador Independiente Promovido');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cat_tipo_comprobante`
--

CREATE TABLE `cat_tipo_comprobante` (
  `codigo` smallint(5) UNSIGNED NOT NULL COMMENT 'Código ARCA (1 = Factura A, 6 = Factura B...)',
  `descripcion` varchar(100) NOT NULL,
  `letra` char(1) DEFAULT NULL COMMENT 'A, B, C, M, E. NULL si no aplica',
  `genera_credito` tinyint(1) NOT NULL DEFAULT 0 COMMENT '1 si discrimina IVA y puede generar crédito fiscal (A y M)',
  `es_nota_credito` tinyint(1) NOT NULL DEFAULT 0 COMMENT '1 = sus importes restan en el libro',
  `es_nota_debito` tinyint(1) NOT NULL DEFAULT 0 COMMENT '1 = nota de débito (requiere comprobante asociado)'
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Tipos de comprobante';

--
-- Volcado de datos para la tabla `cat_tipo_comprobante`
--

INSERT INTO `cat_tipo_comprobante` (`codigo`, `descripcion`, `letra`, `genera_credito`, `es_nota_credito`, `es_nota_debito`) VALUES
(1, 'Factura A', 'A', 1, 0, 0),
(2, 'Nota de Débito A', 'A', 1, 0, 1),
(3, 'Nota de Crédito A', 'A', 1, 1, 0),
(4, 'Recibo A', 'A', 1, 0, 0),
(5, 'Nota de Venta al Contado A', 'A', 1, 0, 0),
(6, 'Factura B', 'B', 0, 0, 0),
(7, 'Nota de Débito B', 'B', 0, 0, 1),
(8, 'Nota de Crédito B', 'B', 0, 1, 0),
(9, 'Recibo B', 'B', 0, 0, 0),
(10, 'Nota de Venta al Contado B', 'B', 0, 0, 0),
(11, 'Factura C', 'C', 0, 0, 0),
(12, 'Nota de Débito C', 'C', 0, 0, 1),
(13, 'Nota de Crédito C', 'C', 0, 1, 0),
(15, 'Recibo C', 'C', 0, 0, 0),
(16, 'Nota de Venta al Contado C', 'C', 0, 0, 0),
(19, 'Factura E', 'E', 0, 0, 0),
(20, 'Nota de Débito E', 'E', 0, 0, 1),
(21, 'Nota de Crédito E', 'E', 0, 1, 0),
(51, 'Factura M', 'M', 1, 0, 0),
(52, 'Nota de Débito M', 'M', 1, 0, 1),
(53, 'Nota de Crédito M', 'M', 1, 1, 0),
(63, 'Liquidación A', 'A', 1, 0, 0),
(64, 'Liquidación B', 'B', 0, 0, 0),
(66, 'Despacho de importación', NULL, 1, 0, 0),
(81, 'Tique Factura A', 'A', 1, 0, 0),
(82, 'Tique Factura B', 'B', 0, 0, 0),
(83, 'Tique', NULL, 0, 0, 0),
(99, 'Otros comprobantes', NULL, 0, 0, 0),
(111, 'Tique Factura C', 'C', 0, 0, 0),
(112, 'Tique Nota de Crédito A', 'A', 1, 1, 0),
(113, 'Tique Nota de Crédito B', 'B', 0, 1, 0),
(114, 'Tique Nota de Crédito C', 'C', 0, 1, 0),
(201, 'Factura de Crédito Electrónica MiPyMEs A', 'A', 1, 0, 0),
(202, 'Nota de Débito Electrónica MiPyMEs A', 'A', 1, 0, 1),
(203, 'Nota de Crédito Electrónica MiPyMEs A', 'A', 1, 1, 0),
(206, 'Factura de Crédito Electrónica MiPyMEs B', 'B', 0, 0, 0),
(207, 'Nota de Débito Electrónica MiPyMEs B', 'B', 0, 0, 1),
(208, 'Nota de Crédito Electrónica MiPyMEs B', 'B', 0, 1, 0),
(211, 'Factura de Crédito Electrónica MiPyMEs C', 'C', 0, 0, 0),
(212, 'Nota de Débito Electrónica MiPyMEs C', 'C', 0, 0, 1),
(213, 'Nota de Crédito Electrónica MiPyMEs C', 'C', 0, 1, 0);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cat_tipo_documento`
--

CREATE TABLE `cat_tipo_documento` (
  `codigo` smallint(5) UNSIGNED NOT NULL COMMENT 'Código ARCA (80 = CUIT, 96 = DNI...)',
  `descripcion` varchar(60) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Tipos de documento de identidad';

--
-- Volcado de datos para la tabla `cat_tipo_documento`
--

INSERT INTO `cat_tipo_documento` (`codigo`, `descripcion`) VALUES
(80, 'CUIT'),
(86, 'CUIL'),
(87, 'CDI'),
(89, 'LE'),
(90, 'LC'),
(91, 'CI Extranjera'),
(92, 'En trámite'),
(94, 'Pasaporte'),
(96, 'DNI'),
(99, 'Doc. (Otro)');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cat_tipo_tributo`
--

CREATE TABLE `cat_tipo_tributo` (
  `codigo` smallint(5) UNSIGNED NOT NULL COMMENT '1 nacionales, 2 provinciales, 3 municipales, 4 internos, 99 otros',
  `descripcion` varchar(60) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Tipos de tributo';

--
-- Volcado de datos para la tabla `cat_tipo_tributo`
--

INSERT INTO `cat_tipo_tributo` (`codigo`, `descripcion`) VALUES
(1, 'Impuestos nacionales'),
(2, 'Impuestos provinciales'),
(3, 'Impuestos municipales'),
(4, 'Impuestos internos'),
(99, 'Otros');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cat_unidad_medida`
--

CREATE TABLE `cat_unidad_medida` (
  `codigo` smallint(5) UNSIGNED NOT NULL COMMENT 'Código ARCA (7 = unidades, 1 = kilogramos...)',
  `descripcion` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Unidades de medida';

--
-- Volcado de datos para la tabla `cat_unidad_medida`
--

INSERT INTO `cat_unidad_medida` (`codigo`, `descripcion`) VALUES
(1, 'Kilogramos'),
(2, 'Metros'),
(5, 'Litros'),
(7, 'Unidades'),
(8, 'Pares'),
(9, 'Docenas'),
(14, 'Gramos'),
(98, 'Otras unidades');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `centros_costo`
--

CREATE TABLE `centros_costo` (
  `id` int(10) UNSIGNED NOT NULL,
  `empresa_id` int(10) UNSIGNED NOT NULL,
  `codigo` varchar(20) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Centros de costo (dimensión analítica)';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cuentas`
--

CREATE TABLE `cuentas` (
  `id` int(10) UNSIGNED NOT NULL,
  `empresa_id` int(10) UNSIGNED NOT NULL,
  `codigo` varchar(20) NOT NULL COMMENT 'Código jerárquico con puntos (1.1.01.001)',
  `nombre` varchar(150) NOT NULL,
  `tipo` enum('ACTIVO','PASIVO','PATRIMONIO','INGRESO','GASTO') NOT NULL,
  `naturaleza` enum('DEUDORA','ACREEDORA') NOT NULL COMMENT 'Lado en que la cuenta aumenta',
  `padre_id` int(10) UNSIGNED DEFAULT NULL,
  `nivel` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `imputable` tinyint(1) NOT NULL DEFAULT 0 COMMENT '1 = recibe movimientos (hoja)',
  `activa` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Plan de cuentas jerárquico';

--
-- Volcado de datos para la tabla `cuentas`
--

INSERT INTO `cuentas` (`id`, `empresa_id`, `codigo`, `nombre`, `tipo`, `naturaleza`, `padre_id`, `nivel`, `imputable`, `activa`) VALUES
(1, 1, '1', 'ACTIVO', 'ACTIVO', 'DEUDORA', NULL, 1, 0, 1),
(2, 1, '1.1', 'ACTIVO CORRIENTE', 'ACTIVO', 'DEUDORA', 1, 2, 0, 1),
(3, 1, '1.1.01', 'Caja y bancos', 'ACTIVO', 'DEUDORA', 2, 3, 0, 1),
(4, 1, '1.1.01.001', 'Caja en pesos', 'ACTIVO', 'DEUDORA', 3, 4, 1, 1),
(5, 1, '1.1.01.002', 'Caja en moneda extranjera', 'ACTIVO', 'DEUDORA', 3, 4, 1, 1),
(6, 1, '1.1.01.003', 'Fondo fijo', 'ACTIVO', 'DEUDORA', 3, 4, 1, 1),
(7, 1, '1.1.01.004', 'Banco cuenta corriente', 'ACTIVO', 'DEUDORA', 3, 4, 1, 1),
(8, 1, '1.1.01.005', 'Banco caja de ahorro', 'ACTIVO', 'DEUDORA', 3, 4, 1, 1),
(9, 1, '1.1.01.006', 'Valores a depositar', 'ACTIVO', 'DEUDORA', 3, 4, 1, 1),
(10, 1, '1.1.02', 'Inversiones corrientes', 'ACTIVO', 'DEUDORA', 2, 3, 0, 1),
(11, 1, '1.1.02.001', 'Plazos fijos', 'ACTIVO', 'DEUDORA', 10, 4, 1, 1),
(12, 1, '1.1.02.002', 'Fondos comunes de inversión', 'ACTIVO', 'DEUDORA', 10, 4, 1, 1),
(13, 1, '1.1.02.003', 'Títulos públicos y acciones', 'ACTIVO', 'DEUDORA', 10, 4, 1, 1),
(14, 1, '1.1.03', 'Créditos por ventas', 'ACTIVO', 'DEUDORA', 2, 3, 0, 1),
(15, 1, '1.1.03.001', 'Deudores por ventas', 'ACTIVO', 'DEUDORA', 14, 4, 1, 1),
(16, 1, '1.1.03.002', 'Documentos a cobrar', 'ACTIVO', 'DEUDORA', 14, 4, 1, 1),
(17, 1, '1.1.03.003', 'Tarjetas de crédito y débito a cobrar', 'ACTIVO', 'DEUDORA', 14, 4, 1, 1),
(18, 1, '1.1.03.004', 'Deudores en gestión judicial', 'ACTIVO', 'DEUDORA', 14, 4, 1, 1),
(19, 1, '1.1.03.005', 'Previsión para deudores incobrables', 'ACTIVO', 'ACREEDORA', 14, 4, 1, 1),
(20, 1, '1.1.04', 'Otros créditos', 'ACTIVO', 'DEUDORA', 2, 3, 0, 1),
(21, 1, '1.1.04.001', 'Anticipos a proveedores', 'ACTIVO', 'DEUDORA', 20, 4, 1, 1),
(22, 1, '1.1.04.002', 'Préstamos y anticipos al personal', 'ACTIVO', 'DEUDORA', 20, 4, 1, 1),
(23, 1, '1.1.04.003', 'Deudores varios', 'ACTIVO', 'DEUDORA', 20, 4, 1, 1),
(24, 1, '1.1.04.004', 'Gastos pagados por adelantado', 'ACTIVO', 'DEUDORA', 20, 4, 1, 1),
(25, 1, '1.1.04.005', 'Cuentas particulares de socios (deudoras)', 'ACTIVO', 'DEUDORA', 20, 4, 1, 1),
(26, 1, '1.1.05', 'Créditos fiscales', 'ACTIVO', 'DEUDORA', 2, 3, 0, 1),
(27, 1, '1.1.05.001', 'IVA Crédito Fiscal', 'ACTIVO', 'DEUDORA', 26, 4, 1, 1),
(28, 1, '1.1.05.002', 'IVA Saldo técnico a favor', 'ACTIVO', 'DEUDORA', 26, 4, 1, 1),
(29, 1, '1.1.05.003', 'Percepciones de IVA sufridas', 'ACTIVO', 'DEUDORA', 26, 4, 1, 1),
(30, 1, '1.1.05.004', 'Retenciones de IVA sufridas', 'ACTIVO', 'DEUDORA', 26, 4, 1, 1),
(31, 1, '1.1.05.005', 'Percepciones de Ingresos Brutos sufridas', 'ACTIVO', 'DEUDORA', 26, 4, 1, 1),
(32, 1, '1.1.05.006', 'Retenciones de Ingresos Brutos sufridas', 'ACTIVO', 'DEUDORA', 26, 4, 1, 1),
(33, 1, '1.1.05.007', 'Retenciones y anticipos de Ganancias', 'ACTIVO', 'DEUDORA', 26, 4, 1, 1),
(34, 1, '1.1.05.008', 'Otras percepciones nacionales sufridas', 'ACTIVO', 'DEUDORA', 26, 4, 1, 1),
(35, 1, '1.1.05.009', 'Saldo a favor de seguridad social (SUSS)', 'ACTIVO', 'DEUDORA', 26, 4, 1, 1),
(36, 1, '1.1.06', 'Bienes de cambio', 'ACTIVO', 'DEUDORA', 2, 3, 0, 1),
(37, 1, '1.1.06.001', 'Mercaderías', 'ACTIVO', 'DEUDORA', 36, 4, 1, 1),
(38, 1, '1.1.06.002', 'Materias primas', 'ACTIVO', 'DEUDORA', 36, 4, 1, 1),
(39, 1, '1.1.06.003', 'Productos en proceso', 'ACTIVO', 'DEUDORA', 36, 4, 1, 1),
(40, 1, '1.1.06.004', 'Productos terminados', 'ACTIVO', 'DEUDORA', 36, 4, 1, 1),
(41, 1, '1.1.06.005', 'Mercaderías en tránsito', 'ACTIVO', 'DEUDORA', 36, 4, 1, 1),
(42, 1, '1.2', 'ACTIVO NO CORRIENTE', 'ACTIVO', 'DEUDORA', 1, 2, 0, 1),
(43, 1, '1.2.01', 'Bienes de uso', 'ACTIVO', 'DEUDORA', 42, 3, 0, 1),
(44, 1, '1.2.01.001', 'Inmuebles', 'ACTIVO', 'DEUDORA', 43, 4, 1, 1),
(45, 1, '1.2.01.002', 'Rodados', 'ACTIVO', 'DEUDORA', 43, 4, 1, 1),
(46, 1, '1.2.01.003', 'Muebles y útiles', 'ACTIVO', 'DEUDORA', 43, 4, 1, 1),
(47, 1, '1.2.01.004', 'Equipos de computación', 'ACTIVO', 'DEUDORA', 43, 4, 1, 1),
(48, 1, '1.2.01.005', 'Instalaciones', 'ACTIVO', 'DEUDORA', 43, 4, 1, 1),
(49, 1, '1.2.01.006', 'Maquinarias y equipos', 'ACTIVO', 'DEUDORA', 43, 4, 1, 1),
(50, 1, '1.2.02', 'Amortizaciones acumuladas de bienes de uso', 'ACTIVO', 'DEUDORA', 42, 3, 0, 1),
(51, 1, '1.2.02.001', 'Amortización acumulada de inmuebles', 'ACTIVO', 'ACREEDORA', 50, 4, 1, 1),
(52, 1, '1.2.02.002', 'Amortización acumulada de rodados', 'ACTIVO', 'ACREEDORA', 50, 4, 1, 1),
(53, 1, '1.2.02.003', 'Amortización acumulada de muebles y útiles', 'ACTIVO', 'ACREEDORA', 50, 4, 1, 1),
(54, 1, '1.2.02.004', 'Amortización acumulada de equipos de computación', 'ACTIVO', 'ACREEDORA', 50, 4, 1, 1),
(55, 1, '1.2.02.005', 'Amortización acumulada de instalaciones', 'ACTIVO', 'ACREEDORA', 50, 4, 1, 1),
(56, 1, '1.2.02.006', 'Amortización acumulada de maquinarias y equipos', 'ACTIVO', 'ACREEDORA', 50, 4, 1, 1),
(57, 1, '1.2.03', 'Activos intangibles', 'ACTIVO', 'DEUDORA', 42, 3, 0, 1),
(58, 1, '1.2.03.001', 'Marcas y patentes', 'ACTIVO', 'DEUDORA', 57, 4, 1, 1),
(59, 1, '1.2.03.002', 'Software y licencias', 'ACTIVO', 'DEUDORA', 57, 4, 1, 1),
(60, 1, '1.2.03.003', 'Amortización acumulada de intangibles', 'ACTIVO', 'ACREEDORA', 57, 4, 1, 1),
(61, 1, '1.2.04', 'Inversiones no corrientes', 'ACTIVO', 'DEUDORA', 42, 3, 0, 1),
(62, 1, '1.2.04.001', 'Participaciones en otras sociedades', 'ACTIVO', 'DEUDORA', 61, 4, 1, 1),
(63, 1, '1.2.04.002', 'Otras inversiones permanentes', 'ACTIVO', 'DEUDORA', 61, 4, 1, 1),
(64, 1, '1.2.05', 'Otros créditos no corrientes', 'ACTIVO', 'DEUDORA', 42, 3, 0, 1),
(65, 1, '1.2.05.001', 'Depósitos en garantía', 'ACTIVO', 'DEUDORA', 64, 4, 1, 1),
(66, 1, '2', 'PASIVO', 'PASIVO', 'ACREEDORA', NULL, 1, 0, 1),
(67, 1, '2.1', 'PASIVO CORRIENTE', 'PASIVO', 'ACREEDORA', 66, 2, 0, 1),
(68, 1, '2.1.01', 'Deudas comerciales', 'PASIVO', 'ACREEDORA', 67, 3, 0, 1),
(69, 1, '2.1.01.001', 'Proveedores', 'PASIVO', 'ACREEDORA', 68, 4, 1, 1),
(70, 1, '2.1.01.002', 'Documentos a pagar', 'PASIVO', 'ACREEDORA', 68, 4, 1, 1),
(71, 1, '2.1.01.003', 'Acreedores varios', 'PASIVO', 'ACREEDORA', 68, 4, 1, 1),
(72, 1, '2.1.01.004', 'Anticipos de clientes', 'PASIVO', 'ACREEDORA', 68, 4, 1, 1),
(73, 1, '2.1.01.005', 'Comprobantes a recibir', 'PASIVO', 'ACREEDORA', 68, 4, 1, 1),
(74, 1, '2.1.02', 'Deudas bancarias y financieras', 'PASIVO', 'ACREEDORA', 67, 3, 0, 1),
(75, 1, '2.1.02.001', 'Préstamos bancarios a corto plazo', 'PASIVO', 'ACREEDORA', 74, 4, 1, 1),
(76, 1, '2.1.02.002', 'Adelantos en cuenta corriente', 'PASIVO', 'ACREEDORA', 74, 4, 1, 1),
(77, 1, '2.1.02.003', 'Tarjetas de crédito a pagar', 'PASIVO', 'ACREEDORA', 74, 4, 1, 1),
(78, 1, '2.1.03', 'Deudas fiscales', 'PASIVO', 'ACREEDORA', 67, 3, 0, 1),
(79, 1, '2.1.03.001', 'IVA Débito Fiscal', 'PASIVO', 'ACREEDORA', 78, 4, 1, 1),
(80, 1, '2.1.03.002', 'IVA a pagar', 'PASIVO', 'ACREEDORA', 78, 4, 1, 1),
(81, 1, '2.1.03.003', 'Ingresos Brutos a pagar', 'PASIVO', 'ACREEDORA', 78, 4, 1, 1),
(82, 1, '2.1.03.004', 'Impuesto a las ganancias a pagar', 'PASIVO', 'ACREEDORA', 78, 4, 1, 1),
(83, 1, '2.1.03.005', 'Retenciones y percepciones a depositar', 'PASIVO', 'ACREEDORA', 78, 4, 1, 1),
(84, 1, '2.1.03.006', 'Percepciones de Ingresos Brutos a depositar', 'PASIVO', 'ACREEDORA', 78, 4, 1, 1),
(85, 1, '2.1.03.007', 'Otros tributos y percepciones a depositar', 'PASIVO', 'ACREEDORA', 78, 4, 1, 1),
(86, 1, '2.1.03.008', 'Planes de pago de impuestos', 'PASIVO', 'ACREEDORA', 78, 4, 1, 1),
(87, 1, '2.1.03.009', 'Tasas e impuestos municipales a pagar', 'PASIVO', 'ACREEDORA', 78, 4, 1, 1),
(88, 1, '2.1.04', 'Deudas sociales y laborales', 'PASIVO', 'ACREEDORA', 67, 3, 0, 1),
(89, 1, '2.1.04.001', 'Sueldos y jornales a pagar', 'PASIVO', 'ACREEDORA', 88, 4, 1, 1),
(90, 1, '2.1.04.002', 'Cargas sociales a pagar', 'PASIVO', 'ACREEDORA', 88, 4, 1, 1),
(91, 1, '2.1.04.003', 'Provisión para sueldo anual complementario', 'PASIVO', 'ACREEDORA', 88, 4, 1, 1),
(92, 1, '2.1.04.004', 'Provisión para vacaciones', 'PASIVO', 'ACREEDORA', 88, 4, 1, 1),
(93, 1, '2.1.04.005', 'Retenciones sindicales y de obra social a depositar', 'PASIVO', 'ACREEDORA', 88, 4, 1, 1),
(94, 1, '2.1.05', 'Otras deudas', 'PASIVO', 'ACREEDORA', 67, 3, 0, 1),
(95, 1, '2.1.05.001', 'Dividendos a pagar', 'PASIVO', 'ACREEDORA', 94, 4, 1, 1),
(96, 1, '2.1.05.002', 'Cuentas particulares de socios (acreedoras)', 'PASIVO', 'ACREEDORA', 94, 4, 1, 1),
(97, 1, '2.1.05.003', 'Cobros anticipados', 'PASIVO', 'ACREEDORA', 94, 4, 1, 1),
(98, 1, '2.1.05.004', 'Provisiones varias', 'PASIVO', 'ACREEDORA', 94, 4, 1, 1),
(99, 1, '2.2', 'PASIVO NO CORRIENTE', 'PASIVO', 'ACREEDORA', 66, 2, 0, 1),
(100, 1, '2.2.01', 'Deudas a largo plazo', 'PASIVO', 'ACREEDORA', 99, 3, 0, 1),
(101, 1, '2.2.01.001', 'Préstamos bancarios a largo plazo', 'PASIVO', 'ACREEDORA', 100, 4, 1, 1),
(102, 1, '2.2.01.002', 'Deudas con socios a largo plazo', 'PASIVO', 'ACREEDORA', 100, 4, 1, 1),
(103, 1, '2.2.02', 'Previsiones', 'PASIVO', 'ACREEDORA', 99, 3, 0, 1),
(104, 1, '2.2.02.001', 'Previsión para contingencias', 'PASIVO', 'ACREEDORA', 103, 4, 1, 1),
(105, 1, '3', 'PATRIMONIO NETO', 'PATRIMONIO', 'ACREEDORA', NULL, 1, 0, 1),
(106, 1, '3.1', 'CAPITAL', 'PATRIMONIO', 'ACREEDORA', 105, 2, 0, 1),
(107, 1, '3.1.01', 'Capital social', 'PATRIMONIO', 'ACREEDORA', 106, 3, 0, 1),
(108, 1, '3.1.01.001', 'Capital suscripto', 'PATRIMONIO', 'ACREEDORA', 107, 4, 1, 1),
(109, 1, '3.1.01.002', 'Ajuste del capital', 'PATRIMONIO', 'ACREEDORA', 107, 4, 1, 1),
(110, 1, '3.1.01.003', 'Aportes irrevocables a cuenta de futuras suscripciones', 'PATRIMONIO', 'ACREEDORA', 107, 4, 1, 1),
(111, 1, '3.2', 'RESERVAS', 'PATRIMONIO', 'ACREEDORA', 105, 2, 0, 1),
(112, 1, '3.2.01', 'Reservas', 'PATRIMONIO', 'ACREEDORA', 111, 3, 0, 1),
(113, 1, '3.2.01.001', 'Reserva legal', 'PATRIMONIO', 'ACREEDORA', 112, 4, 1, 1),
(114, 1, '3.2.01.002', 'Reservas estatutarias', 'PATRIMONIO', 'ACREEDORA', 112, 4, 1, 1),
(115, 1, '3.2.01.003', 'Reservas facultativas', 'PATRIMONIO', 'ACREEDORA', 112, 4, 1, 1),
(116, 1, '3.3', 'RESULTADOS', 'PATRIMONIO', 'ACREEDORA', 105, 2, 0, 1),
(117, 1, '3.3.01', 'Resultados acumulados', 'PATRIMONIO', 'ACREEDORA', 116, 3, 0, 1),
(118, 1, '3.3.01.001', 'Resultados no asignados', 'PATRIMONIO', 'ACREEDORA', 117, 4, 1, 1),
(119, 1, '3.3.01.002', 'Resultado del ejercicio (cierre)', 'PATRIMONIO', 'ACREEDORA', 117, 4, 1, 1),
(120, 1, '3.3.01.003', 'Retiros a cuenta y dividendos anticipados', 'PATRIMONIO', 'DEUDORA', 117, 4, 1, 1),
(121, 1, '4', 'INGRESOS', 'INGRESO', 'ACREEDORA', NULL, 1, 0, 1),
(122, 1, '4.1', 'VENTAS', 'INGRESO', 'ACREEDORA', 121, 2, 0, 1),
(123, 1, '4.1.01', 'Ventas de bienes', 'INGRESO', 'ACREEDORA', 122, 3, 0, 1),
(124, 1, '4.1.01.001', 'Ventas de mercaderías', 'INGRESO', 'ACREEDORA', 123, 4, 1, 1),
(125, 1, '4.1.01.002', 'Ventas de productos', 'INGRESO', 'ACREEDORA', 123, 4, 1, 1),
(126, 1, '4.1.01.003', 'Exportaciones', 'INGRESO', 'ACREEDORA', 123, 4, 1, 1),
(127, 1, '4.1.02', 'Prestación de servicios', 'INGRESO', 'ACREEDORA', 122, 3, 0, 1),
(128, 1, '4.1.02.001', 'Servicios prestados', 'INGRESO', 'ACREEDORA', 127, 4, 1, 1),
(129, 1, '4.1.03', 'Ventas no gravadas y exentas', 'INGRESO', 'ACREEDORA', 122, 3, 0, 1),
(130, 1, '4.1.03.001', 'Ventas exentas o no gravadas', 'INGRESO', 'ACREEDORA', 129, 4, 1, 1),
(131, 1, '4.1.04', 'Devoluciones y bonificaciones sobre ventas', 'INGRESO', 'ACREEDORA', 122, 3, 0, 1),
(132, 1, '4.1.04.001', 'Devoluciones de ventas', 'INGRESO', 'DEUDORA', 131, 4, 1, 1),
(133, 1, '4.1.04.002', 'Bonificaciones y descuentos otorgados', 'INGRESO', 'DEUDORA', 131, 4, 1, 1),
(134, 1, '4.2', 'OTROS INGRESOS', 'INGRESO', 'ACREEDORA', 121, 2, 0, 1),
(135, 1, '4.2.01', 'Ingresos financieros', 'INGRESO', 'ACREEDORA', 134, 3, 0, 1),
(136, 1, '4.2.01.001', 'Intereses ganados', 'INGRESO', 'ACREEDORA', 135, 4, 1, 1),
(137, 1, '4.2.01.002', 'Diferencias de cambio positivas', 'INGRESO', 'ACREEDORA', 135, 4, 1, 1),
(138, 1, '4.2.01.003', 'Descuentos obtenidos', 'INGRESO', 'ACREEDORA', 135, 4, 1, 1),
(139, 1, '4.2.02', 'Ingresos diversos', 'INGRESO', 'ACREEDORA', 134, 3, 0, 1),
(140, 1, '4.2.02.001', 'Alquileres ganados', 'INGRESO', 'ACREEDORA', 139, 4, 1, 1),
(141, 1, '4.2.02.002', 'Resultado por venta de bienes de uso', 'INGRESO', 'ACREEDORA', 139, 4, 1, 1),
(142, 1, '4.2.02.003', 'Recupero de previsiones', 'INGRESO', 'ACREEDORA', 139, 4, 1, 1),
(143, 1, '4.2.02.004', 'Ingresos varios', 'INGRESO', 'ACREEDORA', 139, 4, 1, 1),
(144, 1, '5', 'COSTOS Y GASTOS', 'GASTO', 'DEUDORA', NULL, 1, 0, 1),
(145, 1, '5.1', 'COSTO DE VENTAS', 'GASTO', 'DEUDORA', 144, 2, 0, 1),
(146, 1, '5.1.01', 'Costo de mercaderías y servicios vendidos', 'GASTO', 'DEUDORA', 145, 3, 0, 1),
(147, 1, '5.1.01.001', 'Costo de mercaderías vendidas', 'GASTO', 'DEUDORA', 146, 4, 1, 1),
(148, 1, '5.1.01.002', 'Costo de servicios prestados', 'GASTO', 'DEUDORA', 146, 4, 1, 1),
(149, 1, '5.1.02', 'Compras', 'GASTO', 'DEUDORA', 145, 3, 0, 1),
(150, 1, '5.1.02.001', 'Compras de mercaderías', 'GASTO', 'DEUDORA', 149, 4, 1, 1),
(151, 1, '5.1.02.002', 'Devoluciones sobre compras', 'GASTO', 'ACREEDORA', 149, 4, 1, 1),
(152, 1, '5.1.02.003', 'Bonificaciones obtenidas sobre compras', 'GASTO', 'ACREEDORA', 149, 4, 1, 1),
(153, 1, '5.1.02.004', 'Gastos de importación y fletes sobre compras', 'GASTO', 'DEUDORA', 149, 4, 1, 1),
(154, 1, '5.1.03', 'Existencias', 'GASTO', 'DEUDORA', 145, 3, 0, 1),
(155, 1, '5.1.03.001', 'Variación de existencias', 'GASTO', 'DEUDORA', 154, 4, 1, 1),
(156, 1, '5.2', 'GASTOS DE ADMINISTRACIÓN', 'GASTO', 'DEUDORA', 144, 2, 0, 1),
(157, 1, '5.2.01', 'Remuneraciones y cargas sociales', 'GASTO', 'DEUDORA', 156, 3, 0, 1),
(158, 1, '5.2.01.001', 'Sueldos y jornales', 'GASTO', 'DEUDORA', 157, 4, 1, 1),
(159, 1, '5.2.01.002', 'Sueldo anual complementario', 'GASTO', 'DEUDORA', 157, 4, 1, 1),
(160, 1, '5.2.01.003', 'Vacaciones', 'GASTO', 'DEUDORA', 157, 4, 1, 1),
(161, 1, '5.2.01.004', 'Cargas sociales', 'GASTO', 'DEUDORA', 157, 4, 1, 1),
(162, 1, '5.2.01.005', 'Indemnizaciones', 'GASTO', 'DEUDORA', 157, 4, 1, 1),
(163, 1, '5.2.02', 'Servicios y honorarios', 'GASTO', 'DEUDORA', 156, 3, 0, 1),
(164, 1, '5.2.02.001', 'Honorarios profesionales', 'GASTO', 'DEUDORA', 163, 4, 1, 1),
(165, 1, '5.2.02.002', 'Alquileres', 'GASTO', 'DEUDORA', 163, 4, 1, 1),
(166, 1, '5.2.02.003', 'Luz, gas y agua', 'GASTO', 'DEUDORA', 163, 4, 1, 1),
(167, 1, '5.2.02.004', 'Teléfono e internet', 'GASTO', 'DEUDORA', 163, 4, 1, 1),
(168, 1, '5.2.02.005', 'Seguros', 'GASTO', 'DEUDORA', 163, 4, 1, 1),
(169, 1, '5.2.02.006', 'Servicios contratados', 'GASTO', 'DEUDORA', 163, 4, 1, 1),
(170, 1, '5.2.03', 'Gastos generales', 'GASTO', 'DEUDORA', 156, 3, 0, 1),
(171, 1, '5.2.03.001', 'Librería y papelería', 'GASTO', 'DEUDORA', 170, 4, 1, 1),
(172, 1, '5.2.03.002', 'Computación y sistemas', 'GASTO', 'DEUDORA', 170, 4, 1, 1),
(173, 1, '5.2.03.003', 'Mantenimiento y reparaciones', 'GASTO', 'DEUDORA', 170, 4, 1, 1),
(174, 1, '5.2.03.004', 'Limpieza y seguridad', 'GASTO', 'DEUDORA', 170, 4, 1, 1),
(175, 1, '5.2.03.005', 'Gastos varios', 'GASTO', 'DEUDORA', 170, 4, 1, 1),
(176, 1, '5.2.04', 'Impuestos, amortizaciones y gastos bancarios', 'GASTO', 'DEUDORA', 156, 3, 0, 1),
(177, 1, '5.2.04.001', 'Impuestos, tasas y contribuciones', 'GASTO', 'DEUDORA', 176, 4, 1, 1),
(178, 1, '5.2.04.002', 'Amortizaciones de bienes de uso', 'GASTO', 'DEUDORA', 176, 4, 1, 1),
(179, 1, '5.2.04.003', 'Amortizaciones de intangibles', 'GASTO', 'DEUDORA', 176, 4, 1, 1),
(180, 1, '5.2.04.004', 'Gastos bancarios', 'GASTO', 'DEUDORA', 176, 4, 1, 1),
(181, 1, '5.3', 'GASTOS DE COMERCIALIZACIÓN', 'GASTO', 'DEUDORA', 144, 2, 0, 1),
(182, 1, '5.3.01', 'Gastos de venta', 'GASTO', 'DEUDORA', 181, 3, 0, 1),
(183, 1, '5.3.01.001', 'Comisiones sobre ventas', 'GASTO', 'DEUDORA', 182, 4, 1, 1),
(184, 1, '5.3.01.002', 'Publicidad y propaganda', 'GASTO', 'DEUDORA', 182, 4, 1, 1),
(185, 1, '5.3.01.003', 'Fletes y acarreos sobre ventas', 'GASTO', 'DEUDORA', 182, 4, 1, 1),
(186, 1, '5.3.01.004', 'Viajes y movilidad', 'GASTO', 'DEUDORA', 182, 4, 1, 1),
(187, 1, '5.3.01.005', 'Comisiones por tarjetas de crédito', 'GASTO', 'DEUDORA', 182, 4, 1, 1),
(188, 1, '5.3.02', 'Impuestos y deudores incobrables', 'GASTO', 'DEUDORA', 181, 3, 0, 1),
(189, 1, '5.3.02.001', 'Impuesto sobre los Ingresos Brutos', 'GASTO', 'DEUDORA', 188, 4, 1, 1),
(190, 1, '5.3.02.002', 'Impuesto a los débitos y créditos bancarios', 'GASTO', 'DEUDORA', 188, 4, 1, 1),
(191, 1, '5.3.02.003', 'Deudores incobrables', 'GASTO', 'DEUDORA', 188, 4, 1, 1),
(192, 1, '5.4', 'RESULTADOS FINANCIEROS Y DE TENENCIA', 'GASTO', 'DEUDORA', 144, 2, 0, 1),
(193, 1, '5.4.01', 'Egresos financieros', 'GASTO', 'DEUDORA', 192, 3, 0, 1),
(194, 1, '5.4.01.001', 'Intereses perdidos', 'GASTO', 'DEUDORA', 193, 4, 1, 1),
(195, 1, '5.4.01.002', 'Diferencias de cambio negativas', 'GASTO', 'DEUDORA', 193, 4, 1, 1),
(196, 1, '5.4.01.003', 'Comisiones y gastos financieros', 'GASTO', 'DEUDORA', 193, 4, 1, 1),
(197, 1, '5.4.01.004', 'Resultado por exposición a la inflación (RECPAM)', 'GASTO', 'DEUDORA', 193, 4, 1, 1),
(198, 1, '5.5', 'OTROS EGRESOS', 'GASTO', 'DEUDORA', 144, 2, 0, 1),
(199, 1, '5.5.01', 'Otros egresos', 'GASTO', 'DEUDORA', 198, 3, 0, 1),
(200, 1, '5.5.01.001', 'Impuesto a las ganancias', 'GASTO', 'DEUDORA', 199, 4, 1, 1),
(201, 1, '5.5.01.002', 'Multas y recargos', 'GASTO', 'DEUDORA', 199, 4, 1, 1),
(202, 1, '5.5.01.003', 'Pérdida por venta de bienes de uso', 'GASTO', 'DEUDORA', 199, 4, 1, 1),
(203, 1, '5.5.01.004', 'Donaciones', 'GASTO', 'DEUDORA', 199, 4, 1, 1),
(204, 1, '5.5.01.005', 'Egresos varios', 'GASTO', 'DEUDORA', 199, 4, 1, 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ejercicios`
--

CREATE TABLE `ejercicios` (
  `id` int(10) UNSIGNED NOT NULL,
  `empresa_id` int(10) UNSIGNED NOT NULL,
  `anio` smallint(5) UNSIGNED NOT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin` date NOT NULL,
  `estado` enum('ABIERTO','CERRADO') NOT NULL DEFAULT 'ABIERTO'
) ;

--
-- Volcado de datos para la tabla `ejercicios`
--

INSERT INTO `ejercicios` (`id`, `empresa_id`, `anio`, `fecha_inicio`, `fecha_fin`, `estado`) VALUES
(1, 1, 2026, '2026-01-01', '2026-12-31', 'ABIERTO'),
(2, 1, 2027, '2027-01-01', '2027-12-31', 'ABIERTO');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `empresas`
--

CREATE TABLE `empresas` (
  `id` int(10) UNSIGNED NOT NULL,
  `razon_social` varchar(150) NOT NULL,
  `identificacion` varchar(30) NOT NULL COMMENT 'CUIT sin guiones',
  `condicion_iva_id` smallint(5) UNSIGNED DEFAULT NULL,
  `direccion` varchar(200) DEFAULT NULL,
  `moneda_id` tinyint(3) UNSIGNED NOT NULL COMMENT 'Moneda funcional',
  `activa` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Empresas que llevan contabilidad';

--
-- Volcado de datos para la tabla `empresas`
--

INSERT INTO `empresas` (`id`, `razon_social`, `identificacion`, `condicion_iva_id`, `direccion`, `moneda_id`, `activa`, `created_at`) VALUES
(1, 'Computacioncom (empresa de ejemplo)', '00000000000', 1, NULL, 1, 1, '2026-11-10 12:31:19');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `iva_compras`
--

CREATE TABLE `iva_compras` (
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
) ;

--
-- Disparadores `iva_compras`
--
DELIMITER $$
CREATE TRIGGER `trg_iva_compras_bd` BEFORE DELETE ON `iva_compras` FOR EACH ROW BEGIN
  DECLARE v_est VARCHAR(12);
  DECLARE v_as VARCHAR(15);
  SET v_est = (SELECT estado_iva FROM periodos WHERE id = OLD.periodo_id);
  IF v_est <> 'ABIERTO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede borrar: el periodo de IVA no está abierto';
  END IF;
  SET v_as = (SELECT estado FROM asientos WHERE id = OLD.asiento_id);
  IF v_as = 'CONTABILIZADO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede borrar: el comprobante tiene un asiento contabilizado';
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_iva_compras_bi` BEFORE INSERT ON `iva_compras` FOR EACH ROW BEGIN
  DECLARE v_emp INT UNSIGNED;
  DECLARE v_est VARCHAR(12);
  SET v_emp = (SELECT e.empresa_id FROM periodos p JOIN ejercicios e ON e.id = p.ejercicio_id WHERE p.id = NEW.periodo_id);
  SET v_est = (SELECT estado_iva FROM periodos WHERE id = NEW.periodo_id);
  IF v_emp IS NULL OR v_emp <> NEW.empresa_id THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El periodo no pertenece a la empresa del comprobante';
  END IF;
  IF v_est <> 'ABIERTO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El periodo de IVA no está abierto';
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `iva_compras_alicuotas`
--

CREATE TABLE `iva_compras_alicuotas` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `compra_id` bigint(20) UNSIGNED NOT NULL,
  `alicuota_codigo` smallint(5) UNSIGNED NOT NULL,
  `neto_gravado` decimal(15,2) NOT NULL DEFAULT 0.00,
  `iva_liquidado` decimal(15,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Libro IVA Compras: detalle por alícuota';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `iva_config_cuentas`
--

CREATE TABLE `iva_config_cuentas` (
  `id` int(10) UNSIGNED NOT NULL,
  `empresa_id` int(10) UNSIGNED NOT NULL,
  `concepto` varchar(30) NOT NULL COMMENT 'IVA_CREDITO, IVA_DEBITO, PROVEEDORES...',
  `cuenta_id` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Qué cuenta contable usa cada concepto de IVA';

--
-- Volcado de datos para la tabla `iva_config_cuentas`
--

INSERT INTO `iva_config_cuentas` (`id`, `empresa_id`, `concepto`, `cuenta_id`) VALUES
(1, 1, 'IVA_CREDITO', 27),
(2, 1, 'IVA_SALDO_FAVOR', 28),
(3, 1, 'PERC_IVA_SUFRIDA', 29),
(4, 1, 'PERC_IIBB_SUFRIDA', 31),
(5, 1, 'PERC_NAC_SUFRIDA', 34),
(6, 1, 'CLIENTES', 15),
(7, 1, 'PROVEEDORES', 69),
(8, 1, 'IVA_DEBITO', 79),
(9, 1, 'IVA_A_PAGAR', 80),
(10, 1, 'PERC_IIBB_PAGAR', 84),
(11, 1, 'TRIBUTOS_PAGAR', 85),
(12, 1, 'VENTAS', 124),
(13, 1, 'GASTO_DEFECTO', 150);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `iva_ventas`
--

CREATE TABLE `iva_ventas` (
  `id` bigint(20) UNSIGNED NOT NULL,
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
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

--
-- Disparadores `iva_ventas`
--
DELIMITER $$
CREATE TRIGGER `trg_iva_ventas_bd` BEFORE DELETE ON `iva_ventas` FOR EACH ROW BEGIN
  DECLARE v_est VARCHAR(12);
  DECLARE v_as VARCHAR(15);
  IF OLD.estado = 'AUTORIZADO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un comprobante AUTORIZADO no se borra: debe anularse';
  END IF;
  SET v_est = (SELECT estado_iva FROM periodos WHERE id = OLD.periodo_id);
  IF v_est <> 'ABIERTO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede borrar: el periodo de IVA no está abierto';
  END IF;
  SET v_as = (SELECT estado FROM asientos WHERE id = OLD.asiento_id);
  IF v_as = 'CONTABILIZADO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede borrar: el comprobante tiene un asiento contabilizado';
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_iva_ventas_bi` BEFORE INSERT ON `iva_ventas` FOR EACH ROW BEGIN
  DECLARE v_emp INT UNSIGNED;
  DECLARE v_est VARCHAR(12);
  DECLARE v_pv INT UNSIGNED;
  SET v_emp = (SELECT e.empresa_id FROM periodos p JOIN ejercicios e ON e.id = p.ejercicio_id WHERE p.id = NEW.periodo_id);
  SET v_est = (SELECT estado_iva FROM periodos WHERE id = NEW.periodo_id);
  SET v_pv  = (SELECT empresa_id FROM puntos_venta WHERE id = NEW.punto_venta_id);
  IF v_emp IS NULL OR v_emp <> NEW.empresa_id OR v_pv IS NULL OR v_pv <> NEW.empresa_id THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El periodo o el punto de venta no pertenecen a la empresa del comprobante';
  END IF;
  IF v_est <> 'ABIERTO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El periodo de IVA no está abierto';
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `iva_ventas_alicuotas`
--

CREATE TABLE `iva_ventas_alicuotas` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `venta_id` bigint(20) UNSIGNED NOT NULL,
  `alicuota_codigo` smallint(5) UNSIGNED NOT NULL,
  `neto_gravado` decimal(15,2) NOT NULL DEFAULT 0.00,
  `iva_liquidado` decimal(15,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Libro IVA Ventas: detalle por alícuota';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `iva_ventas_asociados`
--

CREATE TABLE `iva_ventas_asociados` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `venta_id` bigint(20) UNSIGNED NOT NULL COMMENT 'Nota de crédito/débito que referencia a otro comprobante',
  `venta_asociada_id` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'Comprobante asociado si está en esta base',
  `tipo_comprobante` smallint(5) UNSIGNED NOT NULL,
  `punto_venta` smallint(5) UNSIGNED NOT NULL,
  `numero_comprobante` bigint(20) UNSIGNED NOT NULL,
  `cuit_emisor` varchar(11) DEFAULT NULL,
  `fecha_comprobante` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Comprobantes asociados de notas de crédito y débito';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `iva_ventas_items`
--

CREATE TABLE `iva_ventas_items` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `venta_id` bigint(20) UNSIGNED NOT NULL,
  `nro_linea` smallint(5) UNSIGNED NOT NULL,
  `codigo_producto` varchar(30) DEFAULT NULL,
  `descripcion` varchar(255) NOT NULL,
  `cantidad` decimal(15,4) NOT NULL DEFAULT 1.0000,
  `unidad_medida` smallint(5) UNSIGNED NOT NULL DEFAULT 7,
  `precio_unitario` decimal(15,4) NOT NULL DEFAULT 0.0000 COMMENT 'Neto de IVA',
  `bonificacion_pct` decimal(5,2) NOT NULL DEFAULT 0.00,
  `alicuota_codigo` smallint(5) UNSIGNED NOT NULL,
  `importe_neto` decimal(15,2) NOT NULL DEFAULT 0.00,
  `importe_iva` decimal(15,2) NOT NULL DEFAULT 0.00,
  `importe_total` decimal(15,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Libro IVA Ventas: ítems facturados';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `iva_ventas_tributos`
--

CREATE TABLE `iva_ventas_tributos` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `venta_id` bigint(20) UNSIGNED NOT NULL,
  `tipo_tributo` smallint(5) UNSIGNED NOT NULL,
  `descripcion` varchar(80) DEFAULT NULL,
  `base_imponible` decimal(15,2) NOT NULL DEFAULT 0.00,
  `alicuota` decimal(7,4) NOT NULL DEFAULT 0.0000,
  `importe` decimal(15,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Libro IVA Ventas: detalle informativo de tributos y percepciones';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `monedas`
--

CREATE TABLE `monedas` (
  `id` tinyint(3) UNSIGNED NOT NULL,
  `codigo` char(3) NOT NULL COMMENT 'Código ISO 4217 (ARS, USD, EUR)',
  `codigo_arca` char(3) DEFAULT NULL COMMENT 'Código de moneda de ARCA (PES, DOL, 060)',
  `nombre` varchar(50) NOT NULL,
  `simbolo` varchar(5) NOT NULL,
  `decimales` tinyint(3) UNSIGNED NOT NULL DEFAULT 2
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Monedas (catálogo único: contabilidad y comprobantes)';

--
-- Volcado de datos para la tabla `monedas`
--

INSERT INTO `monedas` (`id`, `codigo`, `codigo_arca`, `nombre`, `simbolo`, `decimales`) VALUES
(1, 'ARS', 'PES', 'Peso argentino', '$', 2),
(2, 'USD', 'DOL', 'Dólar estadounidense', 'US$', 2),
(3, 'EUR', '060', 'Euro', '€', 2);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `periodos`
--

CREATE TABLE `periodos` (
  `id` int(10) UNSIGNED NOT NULL,
  `ejercicio_id` int(10) UNSIGNED NOT NULL,
  `numero` tinyint(3) UNSIGNED NOT NULL COMMENT '1 a 12',
  `nombre` varchar(30) NOT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin` date NOT NULL,
  `estado` enum('ABIERTO','CERRADO') NOT NULL DEFAULT 'ABIERTO' COMMENT 'Estado contable',
  `estado_iva` enum('ABIERTO','CERRADO','PRESENTADO') NOT NULL DEFAULT 'ABIERTO' COMMENT 'Estado del libro de IVA',
  `fecha_cierre` datetime DEFAULT NULL,
  `fecha_presentacion_iva` date DEFAULT NULL COMMENT 'Presentación del Libro IVA Digital / DDJJ',
  `observaciones` varchar(255) DEFAULT NULL
) ;

--
-- Volcado de datos para la tabla `periodos`
--

INSERT INTO `periodos` (`id`, `ejercicio_id`, `numero`, `nombre`, `fecha_inicio`, `fecha_fin`, `estado`, `estado_iva`, `fecha_cierre`, `fecha_presentacion_iva`, `observaciones`) VALUES
(1, 1, 1, 'Enero', '2026-01-01', '2026-01-31', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(2, 1, 2, 'Febrero', '2026-02-01', '2026-02-28', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(3, 1, 3, 'Marzo', '2026-03-01', '2026-03-31', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(4, 1, 4, 'Abril', '2026-04-01', '2026-04-30', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(5, 1, 5, 'Mayo', '2026-05-01', '2026-05-31', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(6, 1, 6, 'Junio', '2026-06-01', '2026-06-30', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(7, 1, 7, 'Julio', '2026-07-01', '2026-07-31', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(8, 1, 8, 'Agosto', '2026-08-01', '2026-08-31', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(9, 1, 9, 'Septiembre', '2026-09-01', '2026-09-30', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(10, 1, 10, 'Octubre', '2026-10-01', '2026-10-31', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(11, 1, 11, 'Noviembre', '2026-11-01', '2026-11-30', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(12, 1, 12, 'Diciembre', '2026-12-01', '2026-12-31', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(16, 2, 1, 'Enero', '2027-01-01', '2027-01-31', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(17, 2, 2, 'Febrero', '2027-02-01', '2027-02-28', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(18, 2, 3, 'Marzo', '2027-03-01', '2027-03-31', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(19, 2, 4, 'Abril', '2027-04-01', '2027-04-30', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(20, 2, 5, 'Mayo', '2027-05-01', '2027-05-31', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(21, 2, 6, 'Junio', '2027-06-01', '2027-06-30', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(22, 2, 7, 'Julio', '2027-07-01', '2027-07-31', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(23, 2, 8, 'Agosto', '2027-08-01', '2027-08-31', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(24, 2, 9, 'Septiembre', '2027-09-01', '2027-09-30', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(25, 2, 10, 'Octubre', '2027-10-01', '2027-10-31', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(26, 2, 11, 'Noviembre', '2027-11-01', '2027-11-30', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL),
(27, 2, 12, 'Diciembre', '2027-12-01', '2027-12-31', 'ABIERTO', 'ABIERTO', NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `puntos_venta`
--

CREATE TABLE `puntos_venta` (
  `id` int(10) UNSIGNED NOT NULL,
  `empresa_id` int(10) UNSIGNED NOT NULL,
  `numero` smallint(5) UNSIGNED NOT NULL COMMENT 'Número habilitado en ARCA (1 a 99998)',
  `descripcion` varchar(100) DEFAULT NULL,
  `sistema_facturacion` enum('WEB_SERVICE','COMPROBANTES_EN_LINEA','CONTROLADOR_FISCAL','OTRO') NOT NULL DEFAULT 'WEB_SERVICE',
  `domicilio` varchar(150) DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT 1
) ;

--
-- Volcado de datos para la tabla `puntos_venta`
--

INSERT INTO `puntos_venta` (`id`, `empresa_id`, `numero`, `descripcion`, `sistema_facturacion`, `domicilio`, `activo`) VALUES
(1, 1, 1, 'Casa central', 'WEB_SERVICE', NULL, 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `terceros`
--

CREATE TABLE `terceros` (
  `id` int(10) UNSIGNED NOT NULL,
  `empresa_id` int(10) UNSIGNED NOT NULL,
  `tipo_documento` smallint(5) UNSIGNED NOT NULL DEFAULT 80,
  `nro_documento` varchar(20) NOT NULL COMMENT 'CUIT/CUIL/DNI sin guiones',
  `razon_social` varchar(150) NOT NULL,
  `condicion_iva_id` smallint(5) UNSIGNED DEFAULT NULL,
  `es_cliente` tinyint(1) NOT NULL DEFAULT 0,
  `es_proveedor` tinyint(1) NOT NULL DEFAULT 0,
  `es_empleado` tinyint(1) NOT NULL DEFAULT 0,
  `domicilio` varchar(150) DEFAULT NULL,
  `localidad` varchar(80) DEFAULT NULL,
  `provincia` varchar(50) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `telefono` varchar(40) DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Clientes, proveedores, empleados y otros (un mismo tercero puede ser varios)';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tipos_asiento`
--

CREATE TABLE `tipos_asiento` (
  `id` tinyint(3) UNSIGNED NOT NULL,
  `codigo` varchar(10) NOT NULL,
  `nombre` varchar(60) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Tipos de asiento contable';

--
-- Volcado de datos para la tabla `tipos_asiento`
--

INSERT INTO `tipos_asiento` (`id`, `codigo`, `nombre`) VALUES
(1, 'APE', 'Asiento de apertura'),
(2, 'DIA', 'Asiento de diario'),
(3, 'AJU', 'Asiento de ajuste'),
(4, 'REV', 'Asiento de reversa'),
(5, 'CIE', 'Asiento de cierre');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id` int(10) UNSIGNED NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `rol` enum('ADMIN','CONTADOR','AUDITOR','CONSULTA') NOT NULL DEFAULT 'CONSULTA',
  `activo` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Usuarios del sistema';

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id`, `nombre`, `email`, `password_hash`, `rol`, `activo`, `created_at`) VALUES
(1, 'Administrador', 'admin@example.com', 'CAMBIAR_HASH', 'ADMIN', 1, '2026-11-10 12:31:19');

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_balance_comprobacion`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_balance_comprobacion` (
`empresa_id` int(10) unsigned
,`ejercicio_id` int(10) unsigned
,`codigo` varchar(20)
,`nombre` varchar(150)
,`tipo` enum('ACTIVO','PASIVO','PATRIMONIO','INGRESO','GASTO')
,`total_debe` decimal(40,2)
,`total_haber` decimal(40,2)
,`saldo_deudor` decimal(41,2)
,`saldo_acreedor` decimal(41,2)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_balance_general`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_balance_general` (
`empresa_id` int(10) unsigned
,`ejercicio_id` int(10) unsigned
,`tipo` varchar(10)
,`codigo` varchar(20)
,`nombre` varchar(150)
,`importe` decimal(63,2)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_control_iva_compras`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_control_iva_compras` (
`id` bigint(20) unsigned
,`empresa_id` int(10) unsigned
,`periodo` varchar(7)
,`tipo_comprobante` smallint(5) unsigned
,`punto_venta` smallint(5) unsigned
,`numero_comprobante` bigint(20) unsigned
,`importe_total` decimal(15,2)
,`total_calculado` decimal(46,2)
,`diferencia` decimal(47,2)
,`alicuotas_cargadas` bigint(21)
,`sin_alicuota_ni_codigo` int(1)
,`credito_excede_iva` int(1)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_control_iva_ventas`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_control_iva_ventas` (
`id` bigint(20) unsigned
,`empresa_id` int(10) unsigned
,`periodo` varchar(7)
,`tipo_comprobante` smallint(5) unsigned
,`punto_venta` smallint(5) unsigned
,`numero_comprobante` bigint(20) unsigned
,`importe_total` decimal(15,2)
,`total_calculado` decimal(46,2)
,`diferencia` decimal(47,2)
,`alicuotas_cargadas` bigint(21)
,`sin_alicuota_ni_codigo` int(1)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_ecuacion_contable`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_ecuacion_contable` (
`empresa_id` int(10) unsigned
,`ejercicio_id` int(10) unsigned
,`activo` decimal(65,2)
,`pasivo_patrimonio` decimal(65,2)
,`diferencia` decimal(65,2)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_estado_resultados`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_estado_resultados` (
`empresa_id` int(10) unsigned
,`ejercicio_id` int(10) unsigned
,`tipo` varchar(10)
,`codigo` varchar(20)
,`nombre` varchar(150)
,`importe` decimal(63,2)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_iva_conciliacion`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_iva_conciliacion` (
`empresa_id` int(10) unsigned
,`periodo` varchar(7)
,`debito_libro` decimal(65,2)
,`debito_contable` decimal(41,2)
,`dif_debito` decimal(65,2)
,`credito_libro` decimal(38,2)
,`credito_contable` decimal(41,2)
,`dif_credito` decimal(42,2)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_iva_sin_asiento`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_iva_sin_asiento` (
`origen` varchar(6)
,`id` bigint(20) unsigned
,`empresa_id` int(10) unsigned
,`periodo` varchar(7)
,`fecha_comprobante` date
,`tipo_comprobante` smallint(5) unsigned
,`punto_venta` smallint(5) unsigned
,`numero_comprobante` bigint(20) unsigned
,`importe_total` decimal(15,2)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_iva_ventas_sin_cae`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_iva_ventas_sin_cae` (
`id` bigint(20) unsigned
,`empresa_id` int(10) unsigned
,`periodo` varchar(7)
,`punto_venta` smallint(5) unsigned
,`tipo_comprobante` smallint(5) unsigned
,`numero_comprobante` bigint(20) unsigned
,`fecha_comprobante` date
,`importe_total` decimal(15,2)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_libro_iva_compras`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_libro_iva_compras` (
`empresa_id` int(10) unsigned
,`periodo_id` int(10) unsigned
,`periodo` varchar(7)
,`fecha_comprobante` date
,`tipo_comprobante` varchar(100)
,`punto_venta` varchar(5)
,`numero` varchar(8)
,`cuit_proveedor` varchar(20)
,`razon_social` varchar(150)
,`signo` int(2)
,`neto_21` decimal(38,2)
,`iva_21` decimal(38,2)
,`neto_105` decimal(38,2)
,`iva_105` decimal(38,2)
,`neto_27` decimal(38,2)
,`iva_27` decimal(38,2)
,`neto_otras_alicuotas` decimal(38,2)
,`iva_otras_alicuotas` decimal(38,2)
,`no_gravado` decimal(16,2)
,`exento` decimal(16,2)
,`percepciones_nacionales` decimal(17,2)
,`percepciones_prov_mun` decimal(17,2)
,`impuestos_internos` decimal(16,2)
,`otros_tributos` decimal(16,2)
,`credito_fiscal_computable` decimal(16,2)
,`total` decimal(16,2)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_libro_iva_ventas`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_libro_iva_ventas` (
`empresa_id` int(10) unsigned
,`periodo_id` int(10) unsigned
,`periodo` varchar(7)
,`fecha_comprobante` date
,`tipo_comprobante` varchar(100)
,`punto_venta` varchar(5)
,`numero` varchar(8)
,`cuit_comprador` varchar(20)
,`denominacion_comprador` varchar(60)
,`estado` enum('BORRADOR','AUTORIZADO','ANULADO')
,`neto_21` decimal(47,2)
,`iva_21` decimal(47,2)
,`neto_105` decimal(47,2)
,`iva_105` decimal(47,2)
,`neto_27` decimal(47,2)
,`iva_27` decimal(47,2)
,`neto_otras_alicuotas` decimal(47,2)
,`iva_otras_alicuotas` decimal(47,2)
,`no_gravado` decimal(25,2)
,`exento` decimal(25,2)
,`percepciones_nacionales` decimal(26,2)
,`percepciones_prov_mun` decimal(26,2)
,`impuestos_internos` decimal(25,2)
,`otros_tributos` decimal(25,2)
,`total` decimal(25,2)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_libro_mayor`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_libro_mayor` (
`empresa_id` int(10) unsigned
,`cuenta_id` int(10) unsigned
,`codigo` varchar(20)
,`cuenta` varchar(150)
,`fecha` date
,`asiento` int(10) unsigned
,`glosa` varchar(255)
,`debe` decimal(18,2)
,`haber` decimal(18,2)
,`saldo_acumulado` decimal(41,2)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_notas_sin_asociado`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_notas_sin_asociado` (
`id` bigint(20) unsigned
,`empresa_id` int(10) unsigned
,`periodo` varchar(7)
,`punto_venta` smallint(5) unsigned
,`tipo_comprobante` smallint(5) unsigned
,`numero_comprobante` bigint(20) unsigned
,`fecha_comprobante` date
,`importe_total` decimal(15,2)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_periodos`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_periodos` (
`periodo_id` int(10) unsigned
,`empresa_id` int(10) unsigned
,`ejercicio_id` int(10) unsigned
,`anio` smallint(5) unsigned
,`mes` tinyint(3) unsigned
,`periodo` varchar(7)
,`nombre` varchar(30)
,`fecha_inicio` date
,`fecha_fin` date
,`estado` enum('ABIERTO','CERRADO')
,`estado_iva` enum('ABIERTO','CERRADO','PRESENTADO')
,`fecha_cierre` datetime
,`fecha_presentacion_iva` date
,`observaciones` varchar(255)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_plan_cuentas`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_plan_cuentas` (
`empresa_id` int(10) unsigned
,`codigo` varchar(20)
,`cuenta` mediumtext
,`tipo` enum('ACTIVO','PASIVO','PATRIMONIO','INGRESO','GASTO')
,`naturaleza` enum('DEUDORA','ACREEDORA')
,`nivel` tinyint(3) unsigned
,`imputable` tinyint(1)
,`activa` tinyint(1)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_resumen_iva_ventas`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_resumen_iva_ventas` (
`empresa_id` int(10) unsigned
,`periodo` varchar(7)
,`cantidad_comprobantes` bigint(21)
,`neto_gravado_total` decimal(65,2)
,`debito_fiscal` decimal(65,2)
,`no_gravado` decimal(47,2)
,`exento` decimal(47,2)
,`percepciones` decimal(49,2)
,`total_facturado` decimal(47,2)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_saldos`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_saldos` (
`empresa_id` int(10) unsigned
,`ejercicio_id` int(10) unsigned
,`cuenta_id` int(10) unsigned
,`codigo` varchar(20)
,`nombre` varchar(150)
,`tipo` enum('ACTIVO','PASIVO','PATRIMONIO','INGRESO','GASTO')
,`naturaleza` enum('DEUDORA','ACREEDORA')
,`total_debe` decimal(40,2)
,`total_haber` decimal(40,2)
,`saldo` decimal(41,2)
);

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `asientos`
--
ALTER TABLE `asientos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_asiento_num` (`empresa_id`,`numero`),
  ADD KEY `ix_asientos_fecha` (`empresa_id`,`fecha`),
  ADD KEY `ix_asientos_periodo` (`periodo_id`),
  ADD KEY `fk_asientos_tipo` (`tipo_asiento_id`),
  ADD KEY `fk_asientos_moneda` (`moneda_id`),
  ADD KEY `fk_asientos_reversa` (`asiento_reversa_id`),
  ADD KEY `fk_asientos_usuario` (`usuario_id`);

--
-- Indices de la tabla `asiento_lineas`
--
ALTER TABLE `asiento_lineas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_linea` (`asiento_id`,`linea`),
  ADD KEY `ix_lineas_cuenta` (`cuenta_id`),
  ADD KEY `fk_lineas_tercero` (`tercero_id`),
  ADD KEY `fk_lineas_cc` (`centro_costo_id`);

--
-- Indices de la tabla `auditoria`
--
ALTER TABLE `auditoria`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_auditoria` (`tabla`,`registro_id`),
  ADD KEY `fk_auditoria_usuario` (`usuario_id`);

--
-- Indices de la tabla `cat_alicuota_iva`
--
ALTER TABLE `cat_alicuota_iva`
  ADD PRIMARY KEY (`codigo`);

--
-- Indices de la tabla `cat_codigo_operacion`
--
ALTER TABLE `cat_codigo_operacion`
  ADD PRIMARY KEY (`codigo`);

--
-- Indices de la tabla `cat_condicion_iva`
--
ALTER TABLE `cat_condicion_iva`
  ADD PRIMARY KEY (`codigo`);

--
-- Indices de la tabla `cat_tipo_comprobante`
--
ALTER TABLE `cat_tipo_comprobante`
  ADD PRIMARY KEY (`codigo`);

--
-- Indices de la tabla `cat_tipo_documento`
--
ALTER TABLE `cat_tipo_documento`
  ADD PRIMARY KEY (`codigo`);

--
-- Indices de la tabla `cat_tipo_tributo`
--
ALTER TABLE `cat_tipo_tributo`
  ADD PRIMARY KEY (`codigo`);

--
-- Indices de la tabla `cat_unidad_medida`
--
ALTER TABLE `cat_unidad_medida`
  ADD PRIMARY KEY (`codigo`);

--
-- Indices de la tabla `centros_costo`
--
ALTER TABLE `centros_costo`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_cc` (`empresa_id`,`codigo`);

--
-- Indices de la tabla `cuentas`
--
ALTER TABLE `cuentas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_cuenta` (`empresa_id`,`codigo`),
  ADD KEY `ix_cuentas_padre` (`padre_id`),
  ADD KEY `ix_cuentas_tipo` (`empresa_id`,`tipo`);

--
-- Indices de la tabla `ejercicios`
--
ALTER TABLE `ejercicios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_ejercicio` (`empresa_id`,`anio`);

--
-- Indices de la tabla `empresas`
--
ALTER TABLE `empresas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_empresas_ident` (`identificacion`),
  ADD KEY `fk_empresas_moneda` (`moneda_id`),
  ADD KEY `fk_empresas_condiva` (`condicion_iva_id`);

--
-- Indices de la tabla `iva_compras`
--
ALTER TABLE `iva_compras`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_ivac_comprobante` (`empresa_id`,`tipo_comprobante`,`punto_venta`,`numero_comprobante`,`proveedor_id`),
  ADD UNIQUE KEY `uq_ivac_asiento` (`asiento_id`),
  ADD KEY `ix_ivac_periodo` (`periodo_id`),
  ADD KEY `ix_ivac_fecha` (`fecha_comprobante`),
  ADD KEY `ix_ivac_proveedor` (`proveedor_id`),
  ADD KEY `fk_ivac_tipo` (`tipo_comprobante`),
  ADD KEY `fk_ivac_moneda` (`moneda_id`),
  ADD KEY `fk_ivac_codop` (`codigo_operacion`);

--
-- Indices de la tabla `iva_compras_alicuotas`
--
ALTER TABLE `iva_compras_alicuotas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_ivaca` (`compra_id`,`alicuota_codigo`),
  ADD KEY `fk_ivaca_alic` (`alicuota_codigo`);

--
-- Indices de la tabla `iva_config_cuentas`
--
ALTER TABLE `iva_config_cuentas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_iva_cfg` (`empresa_id`,`concepto`),
  ADD KEY `fk_ivacfg_cuenta` (`cuenta_id`);

--
-- Indices de la tabla `iva_ventas`
--
ALTER TABLE `iva_ventas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_ivav_comprobante` (`punto_venta_id`,`tipo_comprobante`,`numero_comprobante`),
  ADD UNIQUE KEY `uq_ivav_asiento` (`asiento_id`),
  ADD KEY `ix_ivav_periodo` (`periodo_id`),
  ADD KEY `ix_ivav_fecha` (`fecha_comprobante`),
  ADD KEY `ix_ivav_tercero` (`tercero_id`),
  ADD KEY `ix_ivav_cae` (`cae`),
  ADD KEY `fk_ivav_empresa` (`empresa_id`),
  ADD KEY `fk_ivav_tipo` (`tipo_comprobante`),
  ADD KEY `fk_ivav_tipodoc` (`comprador_tipo_documento`),
  ADD KEY `fk_ivav_condiva` (`comprador_condicion_iva`),
  ADD KEY `fk_ivav_moneda` (`moneda_id`),
  ADD KEY `fk_ivav_codop` (`codigo_operacion`);

--
-- Indices de la tabla `iva_ventas_alicuotas`
--
ALTER TABLE `iva_ventas_alicuotas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_ivava` (`venta_id`,`alicuota_codigo`),
  ADD KEY `fk_ivava_alic` (`alicuota_codigo`);

--
-- Indices de la tabla `iva_ventas_asociados`
--
ALTER TABLE `iva_ventas_asociados`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_ivavas_venta` (`venta_id`),
  ADD KEY `fk_ivavas_asoc` (`venta_asociada_id`),
  ADD KEY `fk_ivavas_tipo` (`tipo_comprobante`);

--
-- Indices de la tabla `iva_ventas_items`
--
ALTER TABLE `iva_ventas_items`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_ivavi` (`venta_id`,`nro_linea`),
  ADD KEY `fk_ivavi_alic` (`alicuota_codigo`),
  ADD KEY `fk_ivavi_um` (`unidad_medida`);

--
-- Indices de la tabla `iva_ventas_tributos`
--
ALTER TABLE `iva_ventas_tributos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_ivavt_venta` (`venta_id`),
  ADD KEY `fk_ivavt_tipo` (`tipo_tributo`);

--
-- Indices de la tabla `monedas`
--
ALTER TABLE `monedas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_monedas_codigo` (`codigo`),
  ADD UNIQUE KEY `uk_monedas_arca` (`codigo_arca`);

--
-- Indices de la tabla `periodos`
--
ALTER TABLE `periodos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_periodo` (`ejercicio_id`,`numero`);

--
-- Indices de la tabla `puntos_venta`
--
ALTER TABLE `puntos_venta`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_pv` (`empresa_id`,`numero`);

--
-- Indices de la tabla `terceros`
--
ALTER TABLE `terceros`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_tercero_doc` (`empresa_id`,`tipo_documento`,`nro_documento`),
  ADD KEY `fk_terceros_tipodoc` (`tipo_documento`),
  ADD KEY `fk_terceros_condiva` (`condicion_iva_id`);

--
-- Indices de la tabla `tipos_asiento`
--
ALTER TABLE `tipos_asiento`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_tipos_asiento` (`codigo`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_usuarios_email` (`email`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `asientos`
--
ALTER TABLE `asientos`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `asiento_lineas`
--
ALTER TABLE `asiento_lineas`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `auditoria`
--
ALTER TABLE `auditoria`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `centros_costo`
--
ALTER TABLE `centros_costo`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `cuentas`
--
ALTER TABLE `cuentas`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=256;

--
-- AUTO_INCREMENT de la tabla `ejercicios`
--
ALTER TABLE `ejercicios`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `empresas`
--
ALTER TABLE `empresas`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `iva_compras`
--
ALTER TABLE `iva_compras`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `iva_compras_alicuotas`
--
ALTER TABLE `iva_compras_alicuotas`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `iva_config_cuentas`
--
ALTER TABLE `iva_config_cuentas`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT de la tabla `iva_ventas`
--
ALTER TABLE `iva_ventas`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `iva_ventas_alicuotas`
--
ALTER TABLE `iva_ventas_alicuotas`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `iva_ventas_asociados`
--
ALTER TABLE `iva_ventas_asociados`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `iva_ventas_items`
--
ALTER TABLE `iva_ventas_items`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `iva_ventas_tributos`
--
ALTER TABLE `iva_ventas_tributos`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `monedas`
--
ALTER TABLE `monedas`
  MODIFY `id` tinyint(3) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `periodos`
--
ALTER TABLE `periodos`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `puntos_venta`
--
ALTER TABLE `puntos_venta`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `terceros`
--
ALTER TABLE `terceros`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `tipos_asiento`
--
ALTER TABLE `tipos_asiento`
  MODIFY `id` tinyint(3) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_balance_comprobacion`
--
DROP TABLE IF EXISTS `v_balance_comprobacion`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_balance_comprobacion`  AS SELECT `v_saldos`.`empresa_id` AS `empresa_id`, `v_saldos`.`ejercicio_id` AS `ejercicio_id`, `v_saldos`.`codigo` AS `codigo`, `v_saldos`.`nombre` AS `nombre`, `v_saldos`.`tipo` AS `tipo`, `v_saldos`.`total_debe` AS `total_debe`, `v_saldos`.`total_haber` AS `total_haber`, greatest(`v_saldos`.`total_debe` - `v_saldos`.`total_haber`,0) AS `saldo_deudor`, greatest(`v_saldos`.`total_haber` - `v_saldos`.`total_debe`,0) AS `saldo_acreedor` FROM `v_saldos` ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_balance_general`
--
DROP TABLE IF EXISTS `v_balance_general`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_balance_general`  AS SELECT `v_saldos`.`empresa_id` AS `empresa_id`, `v_saldos`.`ejercicio_id` AS `ejercicio_id`, `v_saldos`.`tipo` AS `tipo`, `v_saldos`.`codigo` AS `codigo`, `v_saldos`.`nombre` AS `nombre`, `v_saldos`.`saldo` AS `importe` FROM `v_saldos` WHERE `v_saldos`.`tipo` in ('ACTIVO','PASIVO','PATRIMONIO')union all select `v_saldos`.`empresa_id` AS `empresa_id`,`v_saldos`.`ejercicio_id` AS `ejercicio_id`,'PATRIMONIO' AS `PATRIMONIO`,'RES' AS `RES`,'Resultado del ejercicio' AS `Resultado del ejercicio`,sum(case `v_saldos`.`tipo` when 'INGRESO' then `v_saldos`.`saldo` when 'GASTO' then -`v_saldos`.`saldo` end) AS `Name_exp_6` from `v_saldos` where `v_saldos`.`tipo` in ('INGRESO','GASTO') group by `v_saldos`.`empresa_id`,`v_saldos`.`ejercicio_id`  ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_control_iva_compras`
--
DROP TABLE IF EXISTS `v_control_iva_compras`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_control_iva_compras`  AS SELECT `z`.`id` AS `id`, `z`.`empresa_id` AS `empresa_id`, `z`.`periodo` AS `periodo`, `z`.`tipo_comprobante` AS `tipo_comprobante`, `z`.`punto_venta` AS `punto_venta`, `z`.`numero_comprobante` AS `numero_comprobante`, `z`.`importe_total` AS `importe_total`, `z`.`total_calculado` AS `total_calculado`, `z`.`diferencia` AS `diferencia`, `z`.`alicuotas_cargadas` AS `alicuotas_cargadas`, `z`.`sin_alicuota_ni_codigo` AS `sin_alicuota_ni_codigo`, `z`.`credito_excede_iva` AS `credito_excede_iva` FROM (select `c`.`id` AS `id`,`c`.`empresa_id` AS `empresa_id`,`vp`.`periodo` AS `periodo`,`c`.`tipo_comprobante` AS `tipo_comprobante`,`c`.`punto_venta` AS `punto_venta`,`c`.`numero_comprobante` AS `numero_comprobante`,`c`.`importe_total` AS `importe_total`,ifnull(`a`.`gravado_iva`,0) + `c`.`importe_no_gravado` + `c`.`importe_exento` + `c`.`percepcion_iva` + `c`.`percepcion_otros_nacionales` + `c`.`percepcion_iibb` + `c`.`percepcion_municipal` + `c`.`impuestos_internos` + `c`.`otros_tributos` AS `total_calculado`,`c`.`importe_total` - (ifnull(`a`.`gravado_iva`,0) + `c`.`importe_no_gravado` + `c`.`importe_exento` + `c`.`percepcion_iva` + `c`.`percepcion_otros_nacionales` + `c`.`percepcion_iibb` + `c`.`percepcion_municipal` + `c`.`impuestos_internos` + `c`.`otros_tributos`) AS `diferencia`,ifnull(`a`.`cant`,0) AS `alicuotas_cargadas`,if(ifnull(`a`.`cant`,0) = 0 and `c`.`codigo_operacion` is null,1,0) AS `sin_alicuota_ni_codigo`,if(`c`.`credito_fiscal_computable` > ifnull(`a`.`iva`,0) + 0.01,1,0) AS `credito_excede_iva` from ((`iva_compras` `c` join `v_periodos` `vp` on(`vp`.`periodo_id` = `c`.`periodo_id`)) left join (select `iva_compras_alicuotas`.`compra_id` AS `compra_id`,count(0) AS `cant`,sum(`iva_compras_alicuotas`.`neto_gravado` + `iva_compras_alicuotas`.`iva_liquidado`) AS `gravado_iva`,sum(`iva_compras_alicuotas`.`iva_liquidado`) AS `iva` from `iva_compras_alicuotas` group by `iva_compras_alicuotas`.`compra_id`) `a` on(`a`.`compra_id` = `c`.`id`))) AS `z` WHERE abs(`z`.`diferencia`) > 0.01 OR `z`.`sin_alicuota_ni_codigo` = 1 OR `z`.`credito_excede_iva` = 1 ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_control_iva_ventas`
--
DROP TABLE IF EXISTS `v_control_iva_ventas`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_control_iva_ventas`  AS SELECT `z`.`id` AS `id`, `z`.`empresa_id` AS `empresa_id`, `z`.`periodo` AS `periodo`, `z`.`tipo_comprobante` AS `tipo_comprobante`, `z`.`punto_venta` AS `punto_venta`, `z`.`numero_comprobante` AS `numero_comprobante`, `z`.`importe_total` AS `importe_total`, `z`.`total_calculado` AS `total_calculado`, `z`.`diferencia` AS `diferencia`, `z`.`alicuotas_cargadas` AS `alicuotas_cargadas`, `z`.`sin_alicuota_ni_codigo` AS `sin_alicuota_ni_codigo` FROM (select `c`.`id` AS `id`,`c`.`empresa_id` AS `empresa_id`,`vp`.`periodo` AS `periodo`,`c`.`tipo_comprobante` AS `tipo_comprobante`,`pv`.`numero` AS `punto_venta`,`c`.`numero_comprobante` AS `numero_comprobante`,`c`.`importe_total` AS `importe_total`,ifnull(`a`.`gravado_iva`,0) + `c`.`importe_no_gravado` + `c`.`importe_exento` + `c`.`percepcion_no_categorizados` + `c`.`percepcion_nacionales` + `c`.`percepcion_iibb` + `c`.`percepcion_municipal` + `c`.`impuestos_internos` + `c`.`otros_tributos` AS `total_calculado`,`c`.`importe_total` - (ifnull(`a`.`gravado_iva`,0) + `c`.`importe_no_gravado` + `c`.`importe_exento` + `c`.`percepcion_no_categorizados` + `c`.`percepcion_nacionales` + `c`.`percepcion_iibb` + `c`.`percepcion_municipal` + `c`.`impuestos_internos` + `c`.`otros_tributos`) AS `diferencia`,ifnull(`a`.`cant`,0) AS `alicuotas_cargadas`,if(ifnull(`a`.`cant`,0) = 0 and `c`.`codigo_operacion` is null,1,0) AS `sin_alicuota_ni_codigo` from (((`iva_ventas` `c` join `v_periodos` `vp` on(`vp`.`periodo_id` = `c`.`periodo_id`)) join `puntos_venta` `pv` on(`pv`.`id` = `c`.`punto_venta_id`)) left join (select `iva_ventas_alicuotas`.`venta_id` AS `venta_id`,count(0) AS `cant`,sum(`iva_ventas_alicuotas`.`neto_gravado` + `iva_ventas_alicuotas`.`iva_liquidado`) AS `gravado_iva` from `iva_ventas_alicuotas` group by `iva_ventas_alicuotas`.`venta_id`) `a` on(`a`.`venta_id` = `c`.`id`)) where `c`.`estado` = 'AUTORIZADO') AS `z` WHERE abs(`z`.`diferencia`) > 0.01 OR `z`.`sin_alicuota_ni_codigo` = 1 ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_ecuacion_contable`
--
DROP TABLE IF EXISTS `v_ecuacion_contable`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_ecuacion_contable`  AS SELECT `v_balance_general`.`empresa_id` AS `empresa_id`, `v_balance_general`.`ejercicio_id` AS `ejercicio_id`, sum(case when `v_balance_general`.`tipo` = 'ACTIVO' then `v_balance_general`.`importe` else 0 end) AS `activo`, sum(case when `v_balance_general`.`tipo` in ('PASIVO','PATRIMONIO') then `v_balance_general`.`importe` else 0 end) AS `pasivo_patrimonio`, sum(case when `v_balance_general`.`tipo` = 'ACTIVO' then `v_balance_general`.`importe` else -`v_balance_general`.`importe` end) AS `diferencia` FROM `v_balance_general` GROUP BY `v_balance_general`.`empresa_id`, `v_balance_general`.`ejercicio_id` ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_estado_resultados`
--
DROP TABLE IF EXISTS `v_estado_resultados`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_estado_resultados`  AS SELECT `v_saldos`.`empresa_id` AS `empresa_id`, `v_saldos`.`ejercicio_id` AS `ejercicio_id`, `v_saldos`.`tipo` AS `tipo`, `v_saldos`.`codigo` AS `codigo`, `v_saldos`.`nombre` AS `nombre`, `v_saldos`.`saldo` AS `importe` FROM `v_saldos` WHERE `v_saldos`.`tipo` in ('INGRESO','GASTO')union all select `v_saldos`.`empresa_id` AS `empresa_id`,`v_saldos`.`ejercicio_id` AS `ejercicio_id`,'RESULTADO' AS `RESULTADO`,'RES' AS `RES`,'Utilidad (pérdida) del ejercicio' AS `Utilidad (pérdida) del ejercicio`,sum(case `v_saldos`.`tipo` when 'INGRESO' then `v_saldos`.`saldo` when 'GASTO' then -`v_saldos`.`saldo` end) AS `Name_exp_6` from `v_saldos` where `v_saldos`.`tipo` in ('INGRESO','GASTO') group by `v_saldos`.`empresa_id`,`v_saldos`.`ejercicio_id`  ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_iva_conciliacion`
--
DROP TABLE IF EXISTS `v_iva_conciliacion`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_iva_conciliacion`  AS SELECT `z`.`empresa_id` AS `empresa_id`, `z`.`periodo` AS `periodo`, `z`.`debito_libro` AS `debito_libro`, `z`.`debito_contable` AS `debito_contable`, `z`.`dif_debito` AS `dif_debito`, `z`.`credito_libro` AS `credito_libro`, `z`.`credito_contable` AS `credito_contable`, `z`.`dif_credito` AS `dif_credito` FROM (select `vp`.`empresa_id` AS `empresa_id`,`vp`.`periodo` AS `periodo`,ifnull(`lv`.`debito_libro`,0) AS `debito_libro`,ifnull(`m`.`debito_contable`,0) AS `debito_contable`,ifnull(`lv`.`debito_libro`,0) - ifnull(`m`.`debito_contable`,0) AS `dif_debito`,ifnull(`lc`.`credito_libro`,0) AS `credito_libro`,ifnull(`m`.`credito_contable`,0) AS `credito_contable`,ifnull(`lc`.`credito_libro`,0) - ifnull(`m`.`credito_contable`,0) AS `dif_credito` from (((`v_periodos` `vp` left join (select `a`.`periodo_id` AS `periodo_id`,sum(case when `cfg`.`concepto` = 'IVA_DEBITO' then `l`.`haber` - `l`.`debe` else 0 end) AS `debito_contable`,sum(case when `cfg`.`concepto` = 'IVA_CREDITO' then `l`.`debe` - `l`.`haber` else 0 end) AS `credito_contable` from (((`asiento_lineas` `l` join `asientos` `a` on(`a`.`id` = `l`.`asiento_id` and `a`.`estado` = 'CONTABILIZADO')) join `tipos_asiento` `ta` on(`ta`.`id` = `a`.`tipo_asiento_id` and `ta`.`codigo` = 'DIA')) join `iva_config_cuentas` `cfg` on(`cfg`.`cuenta_id` = `l`.`cuenta_id` and `cfg`.`empresa_id` = `a`.`empresa_id` and `cfg`.`concepto` in ('IVA_DEBITO','IVA_CREDITO'))) group by `a`.`periodo_id`) `m` on(`m`.`periodo_id` = `vp`.`periodo_id`)) left join (select `v_libro_iva_ventas`.`periodo_id` AS `periodo_id`,sum(`v_libro_iva_ventas`.`iva_21` + `v_libro_iva_ventas`.`iva_105` + `v_libro_iva_ventas`.`iva_27` + `v_libro_iva_ventas`.`iva_otras_alicuotas`) AS `debito_libro` from `v_libro_iva_ventas` group by `v_libro_iva_ventas`.`periodo_id`) `lv` on(`lv`.`periodo_id` = `vp`.`periodo_id`)) left join (select `v_libro_iva_compras`.`periodo_id` AS `periodo_id`,sum(`v_libro_iva_compras`.`credito_fiscal_computable`) AS `credito_libro` from `v_libro_iva_compras` group by `v_libro_iva_compras`.`periodo_id`) `lc` on(`lc`.`periodo_id` = `vp`.`periodo_id`))) AS `z` WHERE `z`.`debito_libro` <> 0 OR `z`.`debito_contable` <> 0 OR `z`.`credito_libro` <> 0 OR `z`.`credito_contable` <> 0 ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_iva_sin_asiento`
--
DROP TABLE IF EXISTS `v_iva_sin_asiento`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_iva_sin_asiento`  AS SELECT 'COMPRA' AS `origen`, `c`.`id` AS `id`, `c`.`empresa_id` AS `empresa_id`, `vp`.`periodo` AS `periodo`, `c`.`fecha_comprobante` AS `fecha_comprobante`, `c`.`tipo_comprobante` AS `tipo_comprobante`, `c`.`punto_venta` AS `punto_venta`, `c`.`numero_comprobante` AS `numero_comprobante`, `c`.`importe_total` AS `importe_total` FROM (`iva_compras` `c` join `v_periodos` `vp` on(`vp`.`periodo_id` = `c`.`periodo_id`)) WHERE `c`.`asiento_id` is nullunion allselect 'VENTA' AS `VENTA`,`c`.`id` AS `id`,`c`.`empresa_id` AS `empresa_id`,`vp`.`periodo` AS `periodo`,`c`.`fecha_comprobante` AS `fecha_comprobante`,`c`.`tipo_comprobante` AS `tipo_comprobante`,`pv`.`numero` AS `numero`,`c`.`numero_comprobante` AS `numero_comprobante`,`c`.`importe_total` AS `importe_total` from ((`iva_ventas` `c` join `v_periodos` `vp` on(`vp`.`periodo_id` = `c`.`periodo_id`)) join `puntos_venta` `pv` on(`pv`.`id` = `c`.`punto_venta_id`)) where `c`.`estado` = 'AUTORIZADO' and `c`.`asiento_id` is null  ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_iva_ventas_sin_cae`
--
DROP TABLE IF EXISTS `v_iva_ventas_sin_cae`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_iva_ventas_sin_cae`  AS SELECT `c`.`id` AS `id`, `c`.`empresa_id` AS `empresa_id`, `vp`.`periodo` AS `periodo`, `pv`.`numero` AS `punto_venta`, `c`.`tipo_comprobante` AS `tipo_comprobante`, `c`.`numero_comprobante` AS `numero_comprobante`, `c`.`fecha_comprobante` AS `fecha_comprobante`, `c`.`importe_total` AS `importe_total` FROM ((`iva_ventas` `c` join `v_periodos` `vp` on(`vp`.`periodo_id` = `c`.`periodo_id`)) join `puntos_venta` `pv` on(`pv`.`id` = `c`.`punto_venta_id`)) WHERE `c`.`estado` = 'AUTORIZADO' AND (`c`.`cae` is null OR `c`.`cae` = '') ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_libro_iva_compras`
--
DROP TABLE IF EXISTS `v_libro_iva_compras`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_libro_iva_compras`  AS SELECT `c`.`empresa_id` AS `empresa_id`, `c`.`periodo_id` AS `periodo_id`, `vp`.`periodo` AS `periodo`, `c`.`fecha_comprobante` AS `fecha_comprobante`, `t`.`descripcion` AS `tipo_comprobante`, lpad(`c`.`punto_venta`,5,'0') AS `punto_venta`, lpad(`c`.`numero_comprobante`,8,'0') AS `numero`, `pr`.`nro_documento` AS `cuit_proveedor`, `pr`.`razon_social` AS `razon_social`, if(`t`.`es_nota_credito` = 1,-1,1) AS `signo`, if(`t`.`es_nota_credito` = 1,-1,1) * coalesce(`x`.`neto_21`,0) AS `neto_21`, if(`t`.`es_nota_credito` = 1,-1,1) * coalesce(`x`.`iva_21`,0) AS `iva_21`, if(`t`.`es_nota_credito` = 1,-1,1) * coalesce(`x`.`neto_105`,0) AS `neto_105`, if(`t`.`es_nota_credito` = 1,-1,1) * coalesce(`x`.`iva_105`,0) AS `iva_105`, if(`t`.`es_nota_credito` = 1,-1,1) * coalesce(`x`.`neto_27`,0) AS `neto_27`, if(`t`.`es_nota_credito` = 1,-1,1) * coalesce(`x`.`iva_27`,0) AS `iva_27`, if(`t`.`es_nota_credito` = 1,-1,1) * coalesce(`x`.`neto_otras`,0) AS `neto_otras_alicuotas`, if(`t`.`es_nota_credito` = 1,-1,1) * coalesce(`x`.`iva_otras`,0) AS `iva_otras_alicuotas`, if(`t`.`es_nota_credito` = 1,-1,1) * `c`.`importe_no_gravado` AS `no_gravado`, if(`t`.`es_nota_credito` = 1,-1,1) * `c`.`importe_exento` AS `exento`, if(`t`.`es_nota_credito` = 1,-1,1) * (`c`.`percepcion_iva` + `c`.`percepcion_otros_nacionales`) AS `percepciones_nacionales`, if(`t`.`es_nota_credito` = 1,-1,1) * (`c`.`percepcion_iibb` + `c`.`percepcion_municipal`) AS `percepciones_prov_mun`, if(`t`.`es_nota_credito` = 1,-1,1) * `c`.`impuestos_internos` AS `impuestos_internos`, if(`t`.`es_nota_credito` = 1,-1,1) * `c`.`otros_tributos` AS `otros_tributos`, if(`t`.`es_nota_credito` = 1,-1,1) * `c`.`credito_fiscal_computable` AS `credito_fiscal_computable`, if(`t`.`es_nota_credito` = 1,-1,1) * `c`.`importe_total` AS `total` FROM ((((`iva_compras` `c` join `v_periodos` `vp` on(`vp`.`periodo_id` = `c`.`periodo_id`)) join `cat_tipo_comprobante` `t` on(`t`.`codigo` = `c`.`tipo_comprobante`)) join `terceros` `pr` on(`pr`.`id` = `c`.`proveedor_id`)) left join (select `iva_compras_alicuotas`.`compra_id` AS `compra_id`,sum(case when `iva_compras_alicuotas`.`alicuota_codigo` = 5 then `iva_compras_alicuotas`.`neto_gravado` else 0 end) AS `neto_21`,sum(case when `iva_compras_alicuotas`.`alicuota_codigo` = 5 then `iva_compras_alicuotas`.`iva_liquidado` else 0 end) AS `iva_21`,sum(case when `iva_compras_alicuotas`.`alicuota_codigo` = 4 then `iva_compras_alicuotas`.`neto_gravado` else 0 end) AS `neto_105`,sum(case when `iva_compras_alicuotas`.`alicuota_codigo` = 4 then `iva_compras_alicuotas`.`iva_liquidado` else 0 end) AS `iva_105`,sum(case when `iva_compras_alicuotas`.`alicuota_codigo` = 6 then `iva_compras_alicuotas`.`neto_gravado` else 0 end) AS `neto_27`,sum(case when `iva_compras_alicuotas`.`alicuota_codigo` = 6 then `iva_compras_alicuotas`.`iva_liquidado` else 0 end) AS `iva_27`,sum(case when `iva_compras_alicuotas`.`alicuota_codigo` not in (4,5,6) then `iva_compras_alicuotas`.`neto_gravado` else 0 end) AS `neto_otras`,sum(case when `iva_compras_alicuotas`.`alicuota_codigo` not in (4,5,6) then `iva_compras_alicuotas`.`iva_liquidado` else 0 end) AS `iva_otras` from `iva_compras_alicuotas` group by `iva_compras_alicuotas`.`compra_id`) `x` on(`x`.`compra_id` = `c`.`id`)) ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_libro_iva_ventas`
--
DROP TABLE IF EXISTS `v_libro_iva_ventas`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_libro_iva_ventas`  AS SELECT `b`.`empresa_id` AS `empresa_id`, `b`.`periodo_id` AS `periodo_id`, `b`.`periodo` AS `periodo`, `b`.`fecha_comprobante` AS `fecha_comprobante`, `b`.`tipo_comprobante` AS `tipo_comprobante`, `b`.`punto_venta` AS `punto_venta`, `b`.`numero` AS `numero`, `b`.`cuit_comprador` AS `cuit_comprador`, `b`.`denominacion_comprador` AS `denominacion_comprador`, `b`.`estado` AS `estado`, `b`.`factor`* `b`.`neto_21` AS `neto_21`, `b`.`factor`* `b`.`iva_21` AS `iva_21`, `b`.`factor`* `b`.`neto_105` AS `neto_105`, `b`.`factor`* `b`.`iva_105` AS `iva_105`, `b`.`factor`* `b`.`neto_27` AS `neto_27`, `b`.`factor`* `b`.`iva_27` AS `iva_27`, `b`.`factor`* `b`.`neto_otras` AS `neto_otras_alicuotas`, `b`.`factor`* `b`.`iva_otras` AS `iva_otras_alicuotas`, `b`.`factor`* `b`.`importe_no_gravado` AS `no_gravado`, `b`.`factor`* `b`.`importe_exento` AS `exento`, `b`.`factor`* `b`.`percepciones_nacionales` AS `percepciones_nacionales`, `b`.`factor`* `b`.`percepciones_prov_mun` AS `percepciones_prov_mun`, `b`.`factor`* `b`.`impuestos_internos` AS `impuestos_internos`, `b`.`factor`* `b`.`otros_tributos` AS `otros_tributos`, `b`.`factor`* `b`.`importe_total` AS `total` FROM (select `c`.`id` AS `id`,`c`.`empresa_id` AS `empresa_id`,`c`.`periodo_id` AS `periodo_id`,`vp`.`periodo` AS `periodo`,`c`.`fecha_comprobante` AS `fecha_comprobante`,`t`.`descripcion` AS `tipo_comprobante`,lpad(`pv`.`numero`,5,'0') AS `punto_venta`,lpad(`c`.`numero_comprobante`,8,'0') AS `numero`,`c`.`comprador_nro_documento` AS `cuit_comprador`,`c`.`comprador_denominacion` AS `denominacion_comprador`,`c`.`estado` AS `estado`,if(`t`.`es_nota_credito` = 1,-1,1) * if(`c`.`estado` = 'ANULADO',0,1) AS `factor`,coalesce(`x`.`neto_21`,0) AS `neto_21`,coalesce(`x`.`iva_21`,0) AS `iva_21`,coalesce(`x`.`neto_105`,0) AS `neto_105`,coalesce(`x`.`iva_105`,0) AS `iva_105`,coalesce(`x`.`neto_27`,0) AS `neto_27`,coalesce(`x`.`iva_27`,0) AS `iva_27`,coalesce(`x`.`neto_otras`,0) AS `neto_otras`,coalesce(`x`.`iva_otras`,0) AS `iva_otras`,`c`.`importe_no_gravado` AS `importe_no_gravado`,`c`.`importe_exento` AS `importe_exento`,`c`.`percepcion_no_categorizados` + `c`.`percepcion_nacionales` AS `percepciones_nacionales`,`c`.`percepcion_iibb` + `c`.`percepcion_municipal` AS `percepciones_prov_mun`,`c`.`impuestos_internos` AS `impuestos_internos`,`c`.`otros_tributos` AS `otros_tributos`,`c`.`importe_total` AS `importe_total` from ((((`iva_ventas` `c` join `v_periodos` `vp` on(`vp`.`periodo_id` = `c`.`periodo_id`)) join `puntos_venta` `pv` on(`pv`.`id` = `c`.`punto_venta_id`)) join `cat_tipo_comprobante` `t` on(`t`.`codigo` = `c`.`tipo_comprobante`)) left join (select `iva_ventas_alicuotas`.`venta_id` AS `venta_id`,sum(case when `iva_ventas_alicuotas`.`alicuota_codigo` = 5 then `iva_ventas_alicuotas`.`neto_gravado` else 0 end) AS `neto_21`,sum(case when `iva_ventas_alicuotas`.`alicuota_codigo` = 5 then `iva_ventas_alicuotas`.`iva_liquidado` else 0 end) AS `iva_21`,sum(case when `iva_ventas_alicuotas`.`alicuota_codigo` = 4 then `iva_ventas_alicuotas`.`neto_gravado` else 0 end) AS `neto_105`,sum(case when `iva_ventas_alicuotas`.`alicuota_codigo` = 4 then `iva_ventas_alicuotas`.`iva_liquidado` else 0 end) AS `iva_105`,sum(case when `iva_ventas_alicuotas`.`alicuota_codigo` = 6 then `iva_ventas_alicuotas`.`neto_gravado` else 0 end) AS `neto_27`,sum(case when `iva_ventas_alicuotas`.`alicuota_codigo` = 6 then `iva_ventas_alicuotas`.`iva_liquidado` else 0 end) AS `iva_27`,sum(case when `iva_ventas_alicuotas`.`alicuota_codigo` not in (4,5,6) then `iva_ventas_alicuotas`.`neto_gravado` else 0 end) AS `neto_otras`,sum(case when `iva_ventas_alicuotas`.`alicuota_codigo` not in (4,5,6) then `iva_ventas_alicuotas`.`iva_liquidado` else 0 end) AS `iva_otras` from `iva_ventas_alicuotas` group by `iva_ventas_alicuotas`.`venta_id`) `x` on(`x`.`venta_id` = `c`.`id`)) where `c`.`estado` in ('AUTORIZADO','ANULADO')) AS `b` ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_libro_mayor`
--
DROP TABLE IF EXISTS `v_libro_mayor`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_libro_mayor`  AS SELECT `a`.`empresa_id` AS `empresa_id`, `c`.`id` AS `cuenta_id`, `c`.`codigo` AS `codigo`, `c`.`nombre` AS `cuenta`, `a`.`fecha` AS `fecha`, `a`.`numero` AS `asiento`, `a`.`glosa` AS `glosa`, `l`.`debe` AS `debe`, `l`.`haber` AS `haber`, sum(case `c`.`naturaleza` when 'DEUDORA' then `l`.`debe` - `l`.`haber` else `l`.`haber` - `l`.`debe` end) over ( partition by `a`.`empresa_id`,`c`.`id` order by `a`.`fecha`,`a`.`id`,`l`.`linea`) AS `saldo_acumulado` FROM ((`asiento_lineas` `l` join `asientos` `a` on(`a`.`id` = `l`.`asiento_id` and `a`.`estado` = 'CONTABILIZADO')) join `cuentas` `c` on(`c`.`id` = `l`.`cuenta_id`)) ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_notas_sin_asociado`
--
DROP TABLE IF EXISTS `v_notas_sin_asociado`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_notas_sin_asociado`  AS SELECT `c`.`id` AS `id`, `c`.`empresa_id` AS `empresa_id`, `vp`.`periodo` AS `periodo`, `pv`.`numero` AS `punto_venta`, `c`.`tipo_comprobante` AS `tipo_comprobante`, `c`.`numero_comprobante` AS `numero_comprobante`, `c`.`fecha_comprobante` AS `fecha_comprobante`, `c`.`importe_total` AS `importe_total` FROM (((`iva_ventas` `c` join `v_periodos` `vp` on(`vp`.`periodo_id` = `c`.`periodo_id`)) join `puntos_venta` `pv` on(`pv`.`id` = `c`.`punto_venta_id`)) join `cat_tipo_comprobante` `t` on(`t`.`codigo` = `c`.`tipo_comprobante`)) WHERE `c`.`estado` = 'AUTORIZADO' AND (`t`.`es_nota_credito` = 1 OR `t`.`es_nota_debito` = 1) AND !exists(select 1 from `iva_ventas_asociados` `s` where `s`.`venta_id` = `c`.`id` limit 1) ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_periodos`
--
DROP TABLE IF EXISTS `v_periodos`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_periodos`  AS SELECT `p`.`id` AS `periodo_id`, `e`.`empresa_id` AS `empresa_id`, `e`.`id` AS `ejercicio_id`, `e`.`anio` AS `anio`, `p`.`numero` AS `mes`, concat(`e`.`anio`,lpad(`p`.`numero`,2,'0')) AS `periodo`, `p`.`nombre` AS `nombre`, `p`.`fecha_inicio` AS `fecha_inicio`, `p`.`fecha_fin` AS `fecha_fin`, `p`.`estado` AS `estado`, `p`.`estado_iva` AS `estado_iva`, `p`.`fecha_cierre` AS `fecha_cierre`, `p`.`fecha_presentacion_iva` AS `fecha_presentacion_iva`, `p`.`observaciones` AS `observaciones` FROM (`periodos` `p` join `ejercicios` `e` on(`e`.`id` = `p`.`ejercicio_id`)) ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_plan_cuentas`
--
DROP TABLE IF EXISTS `v_plan_cuentas`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_plan_cuentas`  AS SELECT `cuentas`.`empresa_id` AS `empresa_id`, `cuentas`.`codigo` AS `codigo`, concat(repeat('    ',`cuentas`.`nivel` - 1),`cuentas`.`nombre`) AS `cuenta`, `cuentas`.`tipo` AS `tipo`, `cuentas`.`naturaleza` AS `naturaleza`, `cuentas`.`nivel` AS `nivel`, `cuentas`.`imputable` AS `imputable`, `cuentas`.`activa` AS `activa` FROM `cuentas` ORDER BY `cuentas`.`empresa_id` ASC, `cuentas`.`codigo` ASC ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_resumen_iva_ventas`
--
DROP TABLE IF EXISTS `v_resumen_iva_ventas`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_resumen_iva_ventas`  AS SELECT `v_libro_iva_ventas`.`empresa_id` AS `empresa_id`, `v_libro_iva_ventas`.`periodo` AS `periodo`, count(0) AS `cantidad_comprobantes`, sum(`v_libro_iva_ventas`.`neto_21` + `v_libro_iva_ventas`.`neto_105` + `v_libro_iva_ventas`.`neto_27` + `v_libro_iva_ventas`.`neto_otras_alicuotas`) AS `neto_gravado_total`, sum(`v_libro_iva_ventas`.`iva_21` + `v_libro_iva_ventas`.`iva_105` + `v_libro_iva_ventas`.`iva_27` + `v_libro_iva_ventas`.`iva_otras_alicuotas`) AS `debito_fiscal`, sum(`v_libro_iva_ventas`.`no_gravado`) AS `no_gravado`, sum(`v_libro_iva_ventas`.`exento`) AS `exento`, sum(`v_libro_iva_ventas`.`percepciones_nacionales` + `v_libro_iva_ventas`.`percepciones_prov_mun`) AS `percepciones`, sum(`v_libro_iva_ventas`.`total`) AS `total_facturado` FROM `v_libro_iva_ventas` GROUP BY `v_libro_iva_ventas`.`empresa_id`, `v_libro_iva_ventas`.`periodo` ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_saldos`
--
DROP TABLE IF EXISTS `v_saldos`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_cojynpjkp9`@`localhost` SQL SECURITY DEFINER VIEW `v_saldos`  AS SELECT `a`.`empresa_id` AS `empresa_id`, `p`.`ejercicio_id` AS `ejercicio_id`, `c`.`id` AS `cuenta_id`, `c`.`codigo` AS `codigo`, `c`.`nombre` AS `nombre`, `c`.`tipo` AS `tipo`, `c`.`naturaleza` AS `naturaleza`, sum(`l`.`debe`) AS `total_debe`, sum(`l`.`haber`) AS `total_haber`, sum(case `c`.`naturaleza` when 'DEUDORA' then `l`.`debe` - `l`.`haber` else `l`.`haber` - `l`.`debe` end) AS `saldo` FROM (((`asiento_lineas` `l` join `asientos` `a` on(`a`.`id` = `l`.`asiento_id` and `a`.`estado` = 'CONTABILIZADO')) join `periodos` `p` on(`p`.`id` = `a`.`periodo_id`)) join `cuentas` `c` on(`c`.`id` = `l`.`cuenta_id`)) GROUP BY `a`.`empresa_id`, `p`.`ejercicio_id`, `c`.`id`, `c`.`codigo`, `c`.`nombre`, `c`.`tipo`, `c`.`naturaleza` ;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `asientos`
--
ALTER TABLE `asientos`
  ADD CONSTRAINT `fk_asientos_empresa` FOREIGN KEY (`empresa_id`) REFERENCES `empresas` (`id`),
  ADD CONSTRAINT `fk_asientos_moneda` FOREIGN KEY (`moneda_id`) REFERENCES `monedas` (`id`),
  ADD CONSTRAINT `fk_asientos_periodo` FOREIGN KEY (`periodo_id`) REFERENCES `periodos` (`id`),
  ADD CONSTRAINT `fk_asientos_reversa` FOREIGN KEY (`asiento_reversa_id`) REFERENCES `asientos` (`id`),
  ADD CONSTRAINT `fk_asientos_tipo` FOREIGN KEY (`tipo_asiento_id`) REFERENCES `tipos_asiento` (`id`),
  ADD CONSTRAINT `fk_asientos_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`);

--
-- Filtros para la tabla `asiento_lineas`
--
ALTER TABLE `asiento_lineas`
  ADD CONSTRAINT `fk_lineas_asiento` FOREIGN KEY (`asiento_id`) REFERENCES `asientos` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_lineas_cc` FOREIGN KEY (`centro_costo_id`) REFERENCES `centros_costo` (`id`),
  ADD CONSTRAINT `fk_lineas_cuenta` FOREIGN KEY (`cuenta_id`) REFERENCES `cuentas` (`id`),
  ADD CONSTRAINT `fk_lineas_tercero` FOREIGN KEY (`tercero_id`) REFERENCES `terceros` (`id`);

--
-- Filtros para la tabla `auditoria`
--
ALTER TABLE `auditoria`
  ADD CONSTRAINT `fk_auditoria_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`);

--
-- Filtros para la tabla `centros_costo`
--
ALTER TABLE `centros_costo`
  ADD CONSTRAINT `fk_cc_empresa` FOREIGN KEY (`empresa_id`) REFERENCES `empresas` (`id`);

--
-- Filtros para la tabla `cuentas`
--
ALTER TABLE `cuentas`
  ADD CONSTRAINT `fk_cuentas_empresa` FOREIGN KEY (`empresa_id`) REFERENCES `empresas` (`id`),
  ADD CONSTRAINT `fk_cuentas_padre` FOREIGN KEY (`padre_id`) REFERENCES `cuentas` (`id`);

--
-- Filtros para la tabla `ejercicios`
--
ALTER TABLE `ejercicios`
  ADD CONSTRAINT `fk_ejercicios_empresa` FOREIGN KEY (`empresa_id`) REFERENCES `empresas` (`id`);

--
-- Filtros para la tabla `empresas`
--
ALTER TABLE `empresas`
  ADD CONSTRAINT `fk_empresas_condiva` FOREIGN KEY (`condicion_iva_id`) REFERENCES `cat_condicion_iva` (`codigo`),
  ADD CONSTRAINT `fk_empresas_moneda` FOREIGN KEY (`moneda_id`) REFERENCES `monedas` (`id`);

--
-- Filtros para la tabla `iva_compras`
--
ALTER TABLE `iva_compras`
  ADD CONSTRAINT `fk_ivac_asiento` FOREIGN KEY (`asiento_id`) REFERENCES `asientos` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_ivac_codop` FOREIGN KEY (`codigo_operacion`) REFERENCES `cat_codigo_operacion` (`codigo`),
  ADD CONSTRAINT `fk_ivac_empresa` FOREIGN KEY (`empresa_id`) REFERENCES `empresas` (`id`),
  ADD CONSTRAINT `fk_ivac_moneda` FOREIGN KEY (`moneda_id`) REFERENCES `monedas` (`id`),
  ADD CONSTRAINT `fk_ivac_periodo` FOREIGN KEY (`periodo_id`) REFERENCES `periodos` (`id`),
  ADD CONSTRAINT `fk_ivac_proveedor` FOREIGN KEY (`proveedor_id`) REFERENCES `terceros` (`id`),
  ADD CONSTRAINT `fk_ivac_tipo` FOREIGN KEY (`tipo_comprobante`) REFERENCES `cat_tipo_comprobante` (`codigo`);

--
-- Filtros para la tabla `iva_compras_alicuotas`
--
ALTER TABLE `iva_compras_alicuotas`
  ADD CONSTRAINT `fk_ivaca_alic` FOREIGN KEY (`alicuota_codigo`) REFERENCES `cat_alicuota_iva` (`codigo`),
  ADD CONSTRAINT `fk_ivaca_compra` FOREIGN KEY (`compra_id`) REFERENCES `iva_compras` (`id`) ON DELETE CASCADE;

--
-- Filtros para la tabla `iva_config_cuentas`
--
ALTER TABLE `iva_config_cuentas`
  ADD CONSTRAINT `fk_ivacfg_cuenta` FOREIGN KEY (`cuenta_id`) REFERENCES `cuentas` (`id`),
  ADD CONSTRAINT `fk_ivacfg_empresa` FOREIGN KEY (`empresa_id`) REFERENCES `empresas` (`id`);

--
-- Filtros para la tabla `iva_ventas`
--
ALTER TABLE `iva_ventas`
  ADD CONSTRAINT `fk_ivav_asiento` FOREIGN KEY (`asiento_id`) REFERENCES `asientos` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_ivav_codop` FOREIGN KEY (`codigo_operacion`) REFERENCES `cat_codigo_operacion` (`codigo`),
  ADD CONSTRAINT `fk_ivav_condiva` FOREIGN KEY (`comprador_condicion_iva`) REFERENCES `cat_condicion_iva` (`codigo`),
  ADD CONSTRAINT `fk_ivav_empresa` FOREIGN KEY (`empresa_id`) REFERENCES `empresas` (`id`),
  ADD CONSTRAINT `fk_ivav_moneda` FOREIGN KEY (`moneda_id`) REFERENCES `monedas` (`id`),
  ADD CONSTRAINT `fk_ivav_periodo` FOREIGN KEY (`periodo_id`) REFERENCES `periodos` (`id`),
  ADD CONSTRAINT `fk_ivav_pv` FOREIGN KEY (`punto_venta_id`) REFERENCES `puntos_venta` (`id`),
  ADD CONSTRAINT `fk_ivav_tercero` FOREIGN KEY (`tercero_id`) REFERENCES `terceros` (`id`),
  ADD CONSTRAINT `fk_ivav_tipo` FOREIGN KEY (`tipo_comprobante`) REFERENCES `cat_tipo_comprobante` (`codigo`),
  ADD CONSTRAINT `fk_ivav_tipodoc` FOREIGN KEY (`comprador_tipo_documento`) REFERENCES `cat_tipo_documento` (`codigo`);

--
-- Filtros para la tabla `iva_ventas_alicuotas`
--
ALTER TABLE `iva_ventas_alicuotas`
  ADD CONSTRAINT `fk_ivava_alic` FOREIGN KEY (`alicuota_codigo`) REFERENCES `cat_alicuota_iva` (`codigo`),
  ADD CONSTRAINT `fk_ivava_venta` FOREIGN KEY (`venta_id`) REFERENCES `iva_ventas` (`id`) ON DELETE CASCADE;

--
-- Filtros para la tabla `iva_ventas_asociados`
--
ALTER TABLE `iva_ventas_asociados`
  ADD CONSTRAINT `fk_ivavas_asoc` FOREIGN KEY (`venta_asociada_id`) REFERENCES `iva_ventas` (`id`),
  ADD CONSTRAINT `fk_ivavas_tipo` FOREIGN KEY (`tipo_comprobante`) REFERENCES `cat_tipo_comprobante` (`codigo`),
  ADD CONSTRAINT `fk_ivavas_venta` FOREIGN KEY (`venta_id`) REFERENCES `iva_ventas` (`id`) ON DELETE CASCADE;

--
-- Filtros para la tabla `iva_ventas_items`
--
ALTER TABLE `iva_ventas_items`
  ADD CONSTRAINT `fk_ivavi_alic` FOREIGN KEY (`alicuota_codigo`) REFERENCES `cat_alicuota_iva` (`codigo`),
  ADD CONSTRAINT `fk_ivavi_um` FOREIGN KEY (`unidad_medida`) REFERENCES `cat_unidad_medida` (`codigo`),
  ADD CONSTRAINT `fk_ivavi_venta` FOREIGN KEY (`venta_id`) REFERENCES `iva_ventas` (`id`) ON DELETE CASCADE;

--
-- Filtros para la tabla `iva_ventas_tributos`
--
ALTER TABLE `iva_ventas_tributos`
  ADD CONSTRAINT `fk_ivavt_tipo` FOREIGN KEY (`tipo_tributo`) REFERENCES `cat_tipo_tributo` (`codigo`),
  ADD CONSTRAINT `fk_ivavt_venta` FOREIGN KEY (`venta_id`) REFERENCES `iva_ventas` (`id`) ON DELETE CASCADE;

--
-- Filtros para la tabla `periodos`
--
ALTER TABLE `periodos`
  ADD CONSTRAINT `fk_periodos_ejercicio` FOREIGN KEY (`ejercicio_id`) REFERENCES `ejercicios` (`id`);

--
-- Filtros para la tabla `puntos_venta`
--
ALTER TABLE `puntos_venta`
  ADD CONSTRAINT `fk_pv_empresa` FOREIGN KEY (`empresa_id`) REFERENCES `empresas` (`id`);

--
-- Filtros para la tabla `terceros`
--
ALTER TABLE `terceros`
  ADD CONSTRAINT `fk_terceros_condiva` FOREIGN KEY (`condicion_iva_id`) REFERENCES `cat_condicion_iva` (`codigo`),
  ADD CONSTRAINT `fk_terceros_empresa` FOREIGN KEY (`empresa_id`) REFERENCES `empresas` (`id`),
  ADD CONSTRAINT `fk_terceros_tipodoc` FOREIGN KEY (`tipo_documento`) REFERENCES `cat_tipo_documento` (`codigo`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
