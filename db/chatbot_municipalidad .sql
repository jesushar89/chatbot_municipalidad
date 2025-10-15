-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 16-10-2025 a las 00:55:43
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `chatbot_municipalidad`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auth_group`
--

CREATE TABLE `auth_group` (
  `id` int(11) NOT NULL,
  `name` varchar(150) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auth_group_permissions`
--

CREATE TABLE `auth_group_permissions` (
  `id` bigint(20) NOT NULL,
  `group_id` int(11) NOT NULL,
  `permission_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auth_permission`
--

CREATE TABLE `auth_permission` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `content_type_id` int(11) NOT NULL,
  `codename` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `auth_permission`
--

INSERT INTO `auth_permission` (`id`, `name`, `content_type_id`, `codename`) VALUES
(1, 'Can add log entry', 1, 'add_logentry'),
(2, 'Can change log entry', 1, 'change_logentry'),
(3, 'Can delete log entry', 1, 'delete_logentry'),
(4, 'Can view log entry', 1, 'view_logentry'),
(5, 'Can add permission', 2, 'add_permission'),
(6, 'Can change permission', 2, 'change_permission'),
(7, 'Can delete permission', 2, 'delete_permission'),
(8, 'Can view permission', 2, 'view_permission'),
(9, 'Can add group', 3, 'add_group'),
(10, 'Can change group', 3, 'change_group'),
(11, 'Can delete group', 3, 'delete_group'),
(12, 'Can view group', 3, 'view_group'),
(13, 'Can add user', 4, 'add_user'),
(14, 'Can change user', 4, 'change_user'),
(15, 'Can delete user', 4, 'delete_user'),
(16, 'Can view user', 4, 'view_user'),
(17, 'Can add content type', 5, 'add_contenttype'),
(18, 'Can change content type', 5, 'change_contenttype'),
(19, 'Can delete content type', 5, 'delete_contenttype'),
(20, 'Can view content type', 5, 'view_contenttype'),
(21, 'Can add session', 6, 'add_session'),
(22, 'Can change session', 6, 'change_session'),
(23, 'Can delete session', 6, 'delete_session'),
(24, 'Can view session', 6, 'view_session'),
(25, 'Can add conversation', 7, 'add_conversation'),
(26, 'Can change conversation', 7, 'change_conversation'),
(27, 'Can delete conversation', 7, 'delete_conversation'),
(28, 'Can view conversation', 7, 'view_conversation'),
(29, 'Can add message', 8, 'add_message'),
(30, 'Can change message', 8, 'change_message'),
(31, 'Can delete message', 8, 'delete_message'),
(32, 'Can view message', 8, 'view_message');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auth_user`
--

CREATE TABLE `auth_user` (
  `id` int(11) NOT NULL,
  `password` varchar(128) NOT NULL,
  `last_login` datetime(6) DEFAULT NULL,
  `is_superuser` tinyint(1) NOT NULL,
  `username` varchar(150) NOT NULL,
  `first_name` varchar(150) NOT NULL,
  `last_name` varchar(150) NOT NULL,
  `email` varchar(254) NOT NULL,
  `is_staff` tinyint(1) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `date_joined` datetime(6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `auth_user`
--

INSERT INTO `auth_user` (`id`, `password`, `last_login`, `is_superuser`, `username`, `first_name`, `last_name`, `email`, `is_staff`, `is_active`, `date_joined`) VALUES
(1, 'pbkdf2_sha256$390000$LBIcC1VBtWn1cXS3tuqa6W$EX+GLtpHV3IIqWoYGOc5T4DRVB1YU9MoSD//TLhgj+4=', NULL, 1, 'admin', '', '', '75047540@continental.edu.pe', 1, 1, '2025-10-11 05:54:26.110016');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auth_user_groups`
--

CREATE TABLE `auth_user_groups` (
  `id` bigint(20) NOT NULL,
  `user_id` int(11) NOT NULL,
  `group_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auth_user_user_permissions`
--

CREATE TABLE `auth_user_user_permissions` (
  `id` bigint(20) NOT NULL,
  `user_id` int(11) NOT NULL,
  `permission_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `chatbot_core_conversation`
--

CREATE TABLE `chatbot_core_conversation` (
  `id` bigint(20) NOT NULL,
  `title` varchar(255) NOT NULL,
  `session_key` varchar(64) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `is_active` tinyint(1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `chatbot_core_conversation`
--

INSERT INTO `chatbot_core_conversation` (`id`, `title`, `session_key`, `created_at`, `is_active`) VALUES
(1, '', NULL, '2025-10-11 05:55:12.025947', 1),
(2, 'Prueba Chat', 'abc123', '2025-10-13 23:38:54.252598', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `chatbot_core_message`
--

CREATE TABLE `chatbot_core_message` (
  `id` bigint(20) NOT NULL,
  `sender` varchar(10) NOT NULL,
  `text` longtext NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `conversation_id` bigint(20) NOT NULL,
  `cleaned_text` longtext DEFAULT NULL,
  `confidence` double NOT NULL,
  `intent_detected` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `chatbot_core_message`
--

INSERT INTO `chatbot_core_message` (`id`, `sender`, `text`, `created_at`, `conversation_id`, `cleaned_text`, `confidence`, `intent_detected`) VALUES
(1, 'user', 'hola', '2025-10-11 05:55:39.876301', 1, NULL, 0, NULL),
(2, 'bot', 'Lo siento, aún estoy aprendiendo. ¿Puedes reformular tu pregunta?', '2025-10-11 05:55:39.878303', 1, NULL, 0, NULL),
(3, 'user', 'hola como estas?', '2025-10-11 05:55:50.516917', 1, NULL, 0, NULL),
(4, 'bot', 'Lo siento, aún estoy aprendiendo. ¿Puedes reformular tu pregunta?', '2025-10-11 05:55:50.519916', 1, NULL, 0, NULL),
(5, 'user', 'hola', '2025-10-11 05:58:05.256341', 1, NULL, 0, NULL),
(6, 'bot', 'Lo siento, aún estoy aprendiendo. ¿Puedes reformular tu pregunta?', '2025-10-11 05:58:05.259341', 1, NULL, 0, NULL),
(7, 'user', 'Hola', '2025-10-13 23:38:54.273639', 2, NULL, 0, NULL),
(8, 'bot', '¡Hola! ¿En qué puedo ayudarte?', '2025-10-13 23:38:54.288767', 2, NULL, 0, NULL),
(9, 'user', 'hola', '2025-10-14 00:13:27.115675', 1, NULL, 0, NULL),
(10, 'user', 'hola', '2025-10-14 00:13:36.583617', 1, NULL, 0, NULL),
(11, 'user', 'hola', '2025-10-14 00:14:09.910406', 1, NULL, 0, NULL),
(12, 'user', 'hola', '2025-10-14 00:25:30.485345', 1, NULL, 0, NULL),
(13, 'bot', '¡Hola! 😊 ¿En qué puedo ayudarte hoy?', '2025-10-14 00:25:31.328926', 1, NULL, 0, NULL),
(14, 'user', 'que eres?', '2025-10-14 00:25:44.324094', 1, NULL, 0, NULL),
(15, 'bot', '¡De nada! 😊', '2025-10-14 00:25:44.333693', 1, NULL, 0, NULL),
(16, 'user', 'necesito ayuda', '2025-10-14 00:26:00.226976', 1, NULL, 0, NULL),
(17, 'bot', 'Claro, puedo orientarte con tu impuesto predial. ¿Qué necesitas saber?', '2025-10-14 00:26:00.232989', 1, NULL, 0, NULL),
(18, 'user', 'como hago mis pagos?', '2025-10-14 00:26:17.986340', 1, NULL, 0, NULL),
(19, 'bot', '¡De nada! 😊', '2025-10-14 00:26:17.991847', 1, NULL, 0, NULL),
(20, 'user', 'como pago mis impuestos', '2025-10-14 00:26:28.225685', 1, NULL, 0, NULL),
(21, 'bot', 'Puedes pagar tus arbitrios en la sección Pagos del portal municipal.', '2025-10-14 00:26:28.232196', 1, NULL, 0, NULL),
(22, 'user', 'gracias por la ayuda', '2025-10-14 00:26:45.394603', 1, NULL, 0, NULL),
(23, 'bot', '¡De nada! 😊', '2025-10-14 00:26:45.400609', 1, NULL, 0, NULL),
(24, 'user', 'hola', '2025-10-14 00:26:53.719318', 1, NULL, 0, NULL),
(25, 'bot', '¡Hola! 😊 ¿En qué puedo ayudarte hoy?', '2025-10-14 00:26:53.725381', 1, NULL, 0, NULL),
(26, 'user', 'ayuda', '2025-10-14 00:27:03.314182', 1, NULL, 0, NULL),
(27, 'bot', '¡De nada! 😊', '2025-10-14 00:27:03.321692', 1, NULL, 0, NULL),
(28, 'user', 'me ayudarias?', '2025-10-14 00:27:13.158409', 1, NULL, 0, NULL),
(29, 'bot', '¡De nada! 😊', '2025-10-14 00:27:13.166418', 1, NULL, 0, NULL),
(30, 'user', 'hola busco ayuda', '2025-10-14 00:27:25.102935', 1, NULL, 0, NULL),
(31, 'bot', '¡Hola! 😊 ¿En qué puedo ayudarte hoy?', '2025-10-14 00:27:25.109955', 1, NULL, 0, NULL),
(32, 'user', 'como pago mi predial?', '2025-10-14 00:27:42.146672', 1, NULL, 0, NULL),
(33, 'bot', 'Puedes pagar tus arbitrios en la sección Pagos del portal municipal.', '2025-10-14 00:27:42.153182', 1, NULL, 0, NULL),
(34, 'user', 'pagos', '2025-10-14 00:27:50.764675', 1, NULL, 0, NULL),
(35, 'bot', '¡De nada! 😊', '2025-10-14 00:27:50.773689', 1, NULL, 0, NULL),
(36, 'user', 'tramites', '2025-10-14 00:27:58.049970', 1, NULL, 0, NULL),
(37, 'bot', '¡De nada! 😊', '2025-10-14 00:27:58.057482', 1, NULL, 0, NULL),
(38, 'user', '¿Dónde queda el parque principal?', '2025-10-14 00:29:25.781652', 1, NULL, 0, NULL),
(39, 'bot', '¡De nada! 😊', '2025-10-14 00:29:25.788166', 1, NULL, 0, NULL),
(40, 'user', '¿Cuánto debo pagar de arbitrios?', '2025-10-14 00:33:02.773936', 1, NULL, 0, NULL),
(41, 'bot', '¡De nada! 😊', '2025-10-14 00:33:02.782090', 1, NULL, 0, NULL),
(42, 'user', 'qué hora atienden en rentas', '2025-10-14 00:33:28.577423', 1, NULL, 0, NULL),
(43, 'bot', 'Puedes realizar trámites de pagos, licencias y arbitrios.', '2025-10-14 00:33:28.583443', 1, NULL, 0, NULL),
(44, 'user', 'hola', '2025-10-14 03:33:18.203284', 1, NULL, 0, NULL),
(45, 'bot', 'Lo siento, aún estoy aprendiendo. ¿Podrías reformular tu pregunta?', '2025-10-14 03:33:18.262434', 1, NULL, 0, NULL),
(46, 'user', 'hola', '2025-10-14 22:54:10.895308', 1, NULL, 0, NULL),
(47, 'bot', '¡Buen día! ¿Qué trámite deseas realizar?', '2025-10-14 22:54:10.949418', 1, NULL, 0, NULL),
(48, 'user', 'quiero pagar arbitrios', '2025-10-14 22:54:24.675421', 1, NULL, 0, NULL),
(49, 'bot', 'Puedes revisar tus arbitrios pendientes desde la web municipal o presencialmente.', '2025-10-14 22:54:24.678420', 1, NULL, 0, NULL),
(50, 'user', 'cuál es el horario', '2025-10-14 22:54:35.298681', 1, NULL, 0, NULL),
(51, 'bot', 'Atendemos de lunes a viernes de 8:00 a.m. a 5:00 p.m.', '2025-10-14 22:54:35.303832', 1, NULL, 0, NULL),
(52, 'user', 'buenos días', '2025-10-15 02:51:52.830290', 1, NULL, 0, NULL),
(53, 'bot', '¡Buen día! ¿Qué trámite deseas realizar?', '2025-10-15 02:51:52.896293', 1, NULL, 0, NULL),
(54, 'user', 'cuál es el horario de atención', '2025-10-15 02:52:04.358354', 1, NULL, 0, NULL),
(55, 'bot', 'Atendemos de lunes a viernes de 8:00 a.m. a 5:00 p.m.', '2025-10-15 02:52:04.363356', 1, NULL, 0, NULL),
(56, 'user', 'dónde está ubicada la municipalidad', '2025-10-15 02:52:13.583120', 1, NULL, 0, NULL),
(57, 'bot', '¡Hola! 😊 ¿En qué puedo ayudarte hoy?', '2025-10-15 02:52:13.587120', 1, NULL, 0, NULL),
(58, 'user', 'donde esta la municipalidad', '2025-10-15 02:52:32.703851', 1, NULL, 0, NULL),
(59, 'bot', '¡Buen día! ¿Qué trámite deseas realizar?', '2025-10-15 02:52:32.713851', 1, NULL, 0, NULL),
(60, 'user', 'necesito un certificado de domicilio', '2025-10-15 02:52:45.807121', 1, NULL, 0, NULL),
(61, 'bot', 'Ingresa a la sección de trámites y selecciona \'Certificado de Domicilio\'.', '2025-10-15 02:52:45.811120', 1, NULL, 0, NULL),
(62, 'user', 'gracias', '2025-10-15 02:52:58.719287', 1, NULL, 0, NULL),
(63, 'bot', 'Gracias por usar el chatbot municipal. ¡Vuelve pronto!', '2025-10-15 02:52:58.723286', 1, NULL, 0, NULL),
(64, 'user', 'quiero pagar mis tributos', '2025-10-15 02:53:11.091513', 1, NULL, 0, NULL),
(65, 'bot', 'Los pagos se hacen en la sección de Pagos y Tributos del portal o directamente en la municipalidad.', '2025-10-15 02:53:11.096020', 1, NULL, 0, NULL),
(66, 'user', 'hola, quiero saber cuánto debo pagar de arbitrios', '2025-10-15 17:15:29.000000', 1, NULL, 0, NULL),
(67, 'bot', '¡Hola! 😊 Puedes consultar el monto de tus arbitrios en la Oficina de Rentas o en el portal municipal con tu DNI.', '2025-10-15 17:15:29.000000', 1, NULL, 0, NULL),
(68, 'user', 'cómo ingreso al portal?', '2025-10-15 17:15:29.000000', 1, NULL, 0, NULL),
(69, 'bot', 'Solo entra a www.municipalidad.gob.pe y selecciona la opción “Consulta de arbitrios”.', '2025-10-15 17:15:29.000000', 1, NULL, 0, NULL),
(70, 'user', 'quiero pagar mi impuesto predial', '2025-10-15 17:15:29.000000', 2, NULL, 0, NULL),
(71, 'bot', 'Puedes pagar tu impuesto predial en línea o en las cajas municipales. Solo necesitas tu número de partida o DNI.', '2025-10-15 17:15:29.000000', 2, NULL, 0, NULL),
(72, 'user', 'aceptan tarjeta?', '2025-10-15 17:15:29.000000', 2, NULL, 0, NULL),
(73, 'bot', 'Sí, aceptamos pagos con tarjeta de crédito o débito.', '2025-10-15 17:15:29.000000', 2, NULL, 0, NULL),
(74, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:45:29.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(75, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:45:29.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(76, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:45:29.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(77, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:45:29.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(78, 'user', 'a q hora abren los sabados?', '2025-10-15 17:45:29.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(79, 'bot', 'Atendemos los sábados de 8:00 am a 1:00 pm en horario corrido.', '2025-10-15 17:45:29.000000', 1, 'atendemos los sabados de 8:00 am a 1:00 pm en horario corrido.', 0.9, 'horario_atencion'),
(80, 'user', 'estan atendiendo feriados?', '2025-10-15 17:45:29.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(81, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:45:29.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(82, 'user', 'no an recogido la basura en mi calle', '2025-10-15 17:45:29.000000', 1, 'no an recogido la basura en mi calle', 0.9, 'reclamo'),
(83, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:45:29.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(84, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:45:29.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(85, 'bot', 'Reportaremos el problema al área de mantenimiento eléctrico. Gracias por avisar.', '2025-10-15 17:45:29.000000', 1, 'reportaremos el problema al area de mantenimiento electrico. gracias por avisar.', 0.9, 'reclamo'),
(86, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:45:29.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(87, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:45:29.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(88, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:45:29.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(89, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:45:29.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(90, 'user', 'hola', '2025-10-15 17:45:29.000000', 1, 'hola', 0.9, 'saludo'),
(91, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:45:29.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(92, 'user', 'gracias', '2025-10-15 17:45:29.000000', 1, 'gracias', 0.9, 'saludo'),
(93, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:45:29.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(94, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:45:29.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(95, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:45:29.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(96, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:45:29.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(97, 'user', 'estan atendiendo feriados?', '2025-10-15 17:45:29.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(98, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:45:29.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(99, 'user', 'hola', '2025-10-15 17:45:29.000000', 1, 'hola', 0.9, 'saludo'),
(100, 'user', 'gracias', '2025-10-15 17:45:29.000000', 1, 'gracias', 0.9, 'saludo'),
(101, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:45:29.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(102, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:45:29.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(103, 'user', 'hola', '2025-10-15 17:45:29.000000', 1, 'hola', 0.9, 'saludo'),
(104, 'user', 'no an recogido la basura en mi calle', '2025-10-15 17:45:29.000000', 1, 'no an recogido la basura en mi calle', 0.9, 'reclamo'),
(105, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:45:29.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(106, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:45:29.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(107, 'user', 'a q hora abren los sabados?', '2025-10-15 17:45:29.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(108, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:45:29.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(109, 'bot', 'Atendemos los sábados de 8:00 am a 1:00 pm en horario corrido.', '2025-10-15 17:45:29.000000', 1, 'atendemos los sabados de 8:00 am a 1:00 pm en horario corrido.', 0.9, 'horario_atencion'),
(110, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:45:29.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(111, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:45:29.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(112, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:45:29.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(113, 'bot', 'Reportaremos el problema al área de mantenimiento eléctrico. Gracias por avisar.', '2025-10-15 17:45:29.000000', 1, 'reportaremos el problema al area de mantenimiento electrico. gracias por avisar.', 0.9, 'reclamo'),
(114, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:45:29.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(115, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:45:29.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(116, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:45:29.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(117, 'bot', 'Reportaremos el problema al área de mantenimiento eléctrico. Gracias por avisar.', '2025-10-15 17:45:29.000000', 1, 'reportaremos el problema al area de mantenimiento electrico. gracias por avisar.', 0.9, 'reclamo'),
(118, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:45:29.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(119, 'user', 'a q hora abren los sabados?', '2025-10-15 17:45:29.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(120, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:45:29.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(121, 'user', 'gracias', '2025-10-15 17:45:29.000000', 1, 'gracias', 0.9, 'saludo'),
(122, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:45:29.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(123, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:45:29.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(124, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:45:29.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(125, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:45:29.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(126, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:45:29.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(127, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:45:29.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(128, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:45:29.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(129, 'user', 'a q hora abren los sabados?', '2025-10-15 17:45:29.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(130, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:45:29.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(131, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:45:29.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(132, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:45:29.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(133, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:45:29.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(134, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:45:29.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(135, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:45:29.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(136, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:45:29.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(137, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:45:29.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(138, 'user', 'a q hora abren los sabados?', '2025-10-15 17:45:29.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(139, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:45:29.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(140, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:45:29.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(141, 'bot', 'Reportaremos el problema al área de mantenimiento eléctrico. Gracias por avisar.', '2025-10-15 17:45:29.000000', 1, 'reportaremos el problema al area de mantenimiento electrico. gracias por avisar.', 0.9, 'reclamo'),
(142, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:45:29.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(143, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:45:29.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(144, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:45:29.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(145, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:45:29.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(146, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:45:29.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(147, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:45:29.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(148, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:45:29.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(149, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:45:29.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(150, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:45:29.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(151, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:45:29.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(152, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:45:29.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(153, 'user', 'gracias', '2025-10-15 17:45:29.000000', 1, 'gracias', 0.9, 'saludo'),
(154, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:45:29.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(155, 'user', 'hola', '2025-10-15 17:45:29.000000', 1, 'hola', 0.9, 'saludo'),
(156, 'user', 'no an recogido la basura en mi calle', '2025-10-15 17:45:29.000000', 1, 'no an recogido la basura en mi calle', 0.9, 'reclamo'),
(157, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:45:29.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(158, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:45:29.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(159, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:45:29.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(160, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:45:29.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(161, 'bot', 'Reportaremos el problema al área de mantenimiento eléctrico. Gracias por avisar.', '2025-10-15 17:45:29.000000', 1, 'reportaremos el problema al area de mantenimiento electrico. gracias por avisar.', 0.9, 'reclamo'),
(162, 'user', 'hola', '2025-10-15 17:45:29.000000', 1, 'hola', 0.9, 'saludo'),
(163, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:45:29.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(164, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:45:29.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(165, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:45:29.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(166, 'user', 'no an recogido la basura en mi calle', '2025-10-15 17:45:29.000000', 1, 'no an recogido la basura en mi calle', 0.9, 'reclamo'),
(167, 'user', 'estan atendiendo feriados?', '2025-10-15 17:45:29.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(168, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:45:29.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(169, 'user', 'no an recogido la basura en mi calle', '2025-10-15 17:45:29.000000', 1, 'no an recogido la basura en mi calle', 0.9, 'reclamo'),
(170, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:45:29.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(171, 'user', 'gracias', '2025-10-15 17:45:29.000000', 1, 'gracias', 0.9, 'saludo'),
(172, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:45:29.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(173, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:45:29.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(174, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:45:29.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(175, 'user', 'no an recogido la basura en mi calle', '2025-10-15 17:45:29.000000', 1, 'no an recogido la basura en mi calle', 0.9, 'reclamo'),
(176, 'user', 'hola', '2025-10-15 17:45:29.000000', 1, 'hola', 0.9, 'saludo'),
(177, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:45:29.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(178, 'user', 'estan atendiendo feriados?', '2025-10-15 17:45:29.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(179, 'user', 'estan atendiendo feriados?', '2025-10-15 17:45:29.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(180, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:45:29.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(181, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:45:29.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(182, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:45:29.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(183, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:45:29.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(184, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:45:29.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(185, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:45:29.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(186, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:45:29.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(187, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:45:29.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(188, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:45:29.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(189, 'user', 'a q hora abren los sabados?', '2025-10-15 17:45:29.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(190, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:45:29.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(191, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:45:29.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(192, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:45:29.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(193, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:45:29.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(194, 'user', 'a q hora abren los sabados?', '2025-10-15 17:45:29.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(195, 'user', 'a q hora abren los sabados?', '2025-10-15 17:45:29.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(196, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:45:29.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(197, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:45:29.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(198, 'user', 'a q hora abren los sabados?', '2025-10-15 17:45:29.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(199, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:45:29.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(200, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:45:29.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(201, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:45:29.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(202, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:45:29.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(203, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:45:29.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(204, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:45:29.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(205, 'user', 'a q hora abren los sabados?', '2025-10-15 17:45:29.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(206, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:45:29.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(207, 'bot', 'Reportaremos el problema al área de mantenimiento eléctrico. Gracias por avisar.', '2025-10-15 17:45:29.000000', 1, 'reportaremos el problema al area de mantenimiento electrico. gracias por avisar.', 0.9, 'reclamo'),
(208, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:45:29.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(209, 'user', 'estan atendiendo feriados?', '2025-10-15 17:45:29.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(210, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:45:29.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(211, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:45:29.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(212, 'user', 'hola', '2025-10-15 17:45:29.000000', 1, 'hola', 0.9, 'saludo'),
(213, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:45:29.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(214, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:45:29.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(215, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:45:29.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(216, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:45:29.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(217, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:45:29.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(218, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:45:29.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(219, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:45:29.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(220, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:45:29.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(221, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:45:29.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(222, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:45:29.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(223, 'user', 'hola', '2025-10-15 17:45:29.000000', 1, 'hola', 0.9, 'saludo'),
(224, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:45:29.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(225, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:45:29.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(226, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:45:29.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(227, 'user', 'gracias', '2025-10-15 17:45:29.000000', 1, 'gracias', 0.9, 'saludo'),
(228, 'user', 'hola', '2025-10-15 17:45:29.000000', 1, 'hola', 0.9, 'saludo'),
(229, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:45:29.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(230, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:45:29.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(231, 'user', 'hola', '2025-10-15 17:45:29.000000', 1, 'hola', 0.9, 'saludo'),
(232, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:45:29.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(233, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:45:29.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(234, 'user', 'hola', '2025-10-15 17:45:29.000000', 1, 'hola', 0.9, 'saludo'),
(235, 'bot', 'Atendemos los sábados de 8:00 am a 1:00 pm en horario corrido.', '2025-10-15 17:45:29.000000', 1, 'atendemos los sabados de 8:00 am a 1:00 pm en horario corrido.', 0.9, 'horario_atencion'),
(236, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:45:29.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(237, 'user', 'estan atendiendo feriados?', '2025-10-15 17:45:29.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(238, 'user', 'estan atendiendo feriados?', '2025-10-15 17:45:29.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(239, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:45:29.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(240, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:45:29.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(241, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:45:29.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(242, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:45:29.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(243, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:45:29.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(244, 'user', 'gracias', '2025-10-15 17:45:29.000000', 1, 'gracias', 0.9, 'saludo'),
(245, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:45:29.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(246, 'bot', 'Atendemos los sábados de 8:00 am a 1:00 pm en horario corrido.', '2025-10-15 17:45:29.000000', 1, 'atendemos los sabados de 8:00 am a 1:00 pm en horario corrido.', 0.9, 'horario_atencion'),
(247, 'user', 'no an recogido la basura en mi calle', '2025-10-15 17:45:29.000000', 1, 'no an recogido la basura en mi calle', 0.9, 'reclamo'),
(248, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:45:29.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(249, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:45:29.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(250, 'user', 'a q hora abren los sabados?', '2025-10-15 17:45:29.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(251, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:45:29.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(252, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:45:29.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(253, 'user', 'gracias', '2025-10-15 17:45:29.000000', 1, 'gracias', 0.9, 'saludo'),
(254, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:45:29.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(255, 'bot', 'Reportaremos el problema al área de mantenimiento eléctrico. Gracias por avisar.', '2025-10-15 17:45:29.000000', 1, 'reportaremos el problema al area de mantenimiento electrico. gracias por avisar.', 0.9, 'reclamo'),
(256, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:45:29.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(257, 'bot', 'Atendemos los sábados de 8:00 am a 1:00 pm en horario corrido.', '2025-10-15 17:45:29.000000', 1, 'atendemos los sabados de 8:00 am a 1:00 pm en horario corrido.', 0.9, 'horario_atencion'),
(258, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:45:29.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(259, 'user', 'gracias', '2025-10-15 17:45:29.000000', 1, 'gracias', 0.9, 'saludo'),
(260, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:45:29.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(261, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:45:29.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(262, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:45:29.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(263, 'user', 'a q hora abren los sabados?', '2025-10-15 17:45:29.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(264, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:45:29.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(265, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:45:29.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(266, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:45:29.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(267, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:45:29.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(268, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:45:29.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(269, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:45:29.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(270, 'user', 'estan atendiendo feriados?', '2025-10-15 17:45:29.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(271, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:45:29.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(272, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:45:29.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(273, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:45:29.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(274, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:48:10.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(275, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:48:10.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(276, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:48:10.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(277, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:48:10.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(278, 'user', 'a q hora abren los sabados?', '2025-10-15 17:48:10.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(279, 'bot', 'Atendemos los sábados de 8:00 am a 1:00 pm en horario corrido.', '2025-10-15 17:48:10.000000', 1, 'atendemos los sabados de 8:00 am a 1:00 pm en horario corrido.', 0.9, 'horario_atencion'),
(280, 'user', 'estan atendiendo feriados?', '2025-10-15 17:48:10.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(281, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:48:10.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(282, 'user', 'no an recogido la basura en mi calle', '2025-10-15 17:48:10.000000', 1, 'no an recogido la basura en mi calle', 0.9, 'reclamo'),
(283, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:48:10.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(284, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:48:10.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(285, 'bot', 'Reportaremos el problema al área de mantenimiento eléctrico. Gracias por avisar.', '2025-10-15 17:48:10.000000', 1, 'reportaremos el problema al area de mantenimiento electrico. gracias por avisar.', 0.9, 'reclamo'),
(286, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:48:10.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(287, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:48:10.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(288, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:48:10.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(289, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:48:10.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(290, 'user', 'hola', '2025-10-15 17:48:10.000000', 1, 'hola', 0.9, 'saludo'),
(291, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:48:10.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(292, 'user', 'gracias', '2025-10-15 17:48:10.000000', 1, 'gracias', 0.9, 'saludo'),
(293, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:48:10.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(294, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:48:10.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(295, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:48:10.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(296, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:48:10.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(297, 'user', 'estan atendiendo feriados?', '2025-10-15 17:48:10.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(298, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:48:10.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(299, 'user', 'hola', '2025-10-15 17:48:10.000000', 1, 'hola', 0.9, 'saludo'),
(300, 'user', 'gracias', '2025-10-15 17:48:10.000000', 1, 'gracias', 0.9, 'saludo'),
(301, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:48:10.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(302, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:48:10.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(303, 'user', 'hola', '2025-10-15 17:48:10.000000', 1, 'hola', 0.9, 'saludo'),
(304, 'user', 'no an recogido la basura en mi calle', '2025-10-15 17:48:10.000000', 1, 'no an recogido la basura en mi calle', 0.9, 'reclamo'),
(305, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:48:10.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(306, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:48:10.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(307, 'user', 'a q hora abren los sabados?', '2025-10-15 17:48:10.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(308, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:48:10.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(309, 'bot', 'Atendemos los sábados de 8:00 am a 1:00 pm en horario corrido.', '2025-10-15 17:48:10.000000', 1, 'atendemos los sabados de 8:00 am a 1:00 pm en horario corrido.', 0.9, 'horario_atencion'),
(310, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:48:10.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(311, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:48:10.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(312, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:48:10.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(313, 'bot', 'Reportaremos el problema al área de mantenimiento eléctrico. Gracias por avisar.', '2025-10-15 17:48:10.000000', 1, 'reportaremos el problema al area de mantenimiento electrico. gracias por avisar.', 0.9, 'reclamo'),
(314, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:48:10.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(315, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:48:10.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(316, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:48:10.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(317, 'bot', 'Reportaremos el problema al área de mantenimiento eléctrico. Gracias por avisar.', '2025-10-15 17:48:10.000000', 1, 'reportaremos el problema al area de mantenimiento electrico. gracias por avisar.', 0.9, 'reclamo'),
(318, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:48:10.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(319, 'user', 'a q hora abren los sabados?', '2025-10-15 17:48:10.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(320, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:48:10.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(321, 'user', 'gracias', '2025-10-15 17:48:10.000000', 1, 'gracias', 0.9, 'saludo'),
(322, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:48:10.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(323, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:48:10.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia');
INSERT INTO `chatbot_core_message` (`id`, `sender`, `text`, `created_at`, `conversation_id`, `cleaned_text`, `confidence`, `intent_detected`) VALUES
(324, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:48:10.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(325, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:48:10.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(326, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:48:10.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(327, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:48:10.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(328, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:48:10.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(329, 'user', 'a q hora abren los sabados?', '2025-10-15 17:48:10.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(330, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:48:10.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(331, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:48:10.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(332, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:48:10.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(333, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:48:10.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(334, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:48:10.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(335, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:48:10.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(336, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:48:10.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(337, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:48:10.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(338, 'user', 'a q hora abren los sabados?', '2025-10-15 17:48:10.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(339, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:48:10.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(340, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:48:10.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(341, 'bot', 'Reportaremos el problema al área de mantenimiento eléctrico. Gracias por avisar.', '2025-10-15 17:48:10.000000', 1, 'reportaremos el problema al area de mantenimiento electrico. gracias por avisar.', 0.9, 'reclamo'),
(342, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:48:10.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(343, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:48:10.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(344, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:48:10.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(345, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:48:10.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(346, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:48:10.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(347, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:48:10.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(348, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:48:10.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(349, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:48:10.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(350, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:48:10.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(351, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:48:10.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(352, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:48:10.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(353, 'user', 'gracias', '2025-10-15 17:48:10.000000', 1, 'gracias', 0.9, 'saludo'),
(354, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:48:10.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(355, 'user', 'hola', '2025-10-15 17:48:10.000000', 1, 'hola', 0.9, 'saludo'),
(356, 'user', 'no an recogido la basura en mi calle', '2025-10-15 17:48:10.000000', 1, 'no an recogido la basura en mi calle', 0.9, 'reclamo'),
(357, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:48:10.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(358, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:48:10.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(359, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:48:10.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(360, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:48:10.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(361, 'bot', 'Reportaremos el problema al área de mantenimiento eléctrico. Gracias por avisar.', '2025-10-15 17:48:10.000000', 1, 'reportaremos el problema al area de mantenimiento electrico. gracias por avisar.', 0.9, 'reclamo'),
(362, 'user', 'hola', '2025-10-15 17:48:10.000000', 1, 'hola', 0.9, 'saludo'),
(363, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:48:10.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(364, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:48:10.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(365, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:48:10.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(366, 'user', 'no an recogido la basura en mi calle', '2025-10-15 17:48:10.000000', 1, 'no an recogido la basura en mi calle', 0.9, 'reclamo'),
(367, 'user', 'estan atendiendo feriados?', '2025-10-15 17:48:10.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(368, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:48:10.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(369, 'user', 'no an recogido la basura en mi calle', '2025-10-15 17:48:10.000000', 1, 'no an recogido la basura en mi calle', 0.9, 'reclamo'),
(370, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:48:10.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(371, 'user', 'gracias', '2025-10-15 17:48:10.000000', 1, 'gracias', 0.9, 'saludo'),
(372, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:48:10.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(373, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:48:10.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(374, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:48:10.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(375, 'user', 'no an recogido la basura en mi calle', '2025-10-15 17:48:10.000000', 1, 'no an recogido la basura en mi calle', 0.9, 'reclamo'),
(376, 'user', 'hola', '2025-10-15 17:48:10.000000', 1, 'hola', 0.9, 'saludo'),
(377, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:48:10.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(378, 'user', 'estan atendiendo feriados?', '2025-10-15 17:48:10.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(379, 'user', 'estan atendiendo feriados?', '2025-10-15 17:48:10.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(380, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:48:10.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(381, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:48:10.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(382, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:48:10.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(383, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:48:10.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(384, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:48:10.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(385, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:48:10.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(386, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:48:10.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(387, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:48:10.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(388, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:48:10.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(389, 'user', 'a q hora abren los sabados?', '2025-10-15 17:48:10.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(390, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:48:10.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(391, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:48:10.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(392, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:48:10.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(393, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:48:10.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(394, 'user', 'a q hora abren los sabados?', '2025-10-15 17:48:10.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(395, 'user', 'a q hora abren los sabados?', '2025-10-15 17:48:10.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(396, 'user', 'kiero pagar mi impuesto predial pero no se como', '2025-10-15 17:48:10.000000', 1, 'kiero pagar mi impuesto predial pero no se como', 0.9, 'pago_predial'),
(397, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:48:10.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(398, 'user', 'a q hora abren los sabados?', '2025-10-15 17:48:10.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(399, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:48:10.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(400, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:48:10.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(401, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:48:10.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(402, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:48:10.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(403, 'bot', 'Puede pagar su impuesto predial en caja municipal o vía web desde el portal oficial.', '2025-10-15 17:48:10.000000', 1, 'puede pagar su impuesto predial en caja municipal o via web desde el portal oficial.', 0.9, 'pago_predial'),
(404, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:48:10.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(405, 'user', 'a q hora abren los sabados?', '2025-10-15 17:48:10.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(406, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:48:10.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(407, 'bot', 'Reportaremos el problema al área de mantenimiento eléctrico. Gracias por avisar.', '2025-10-15 17:48:10.000000', 1, 'reportaremos el problema al area de mantenimiento electrico. gracias por avisar.', 0.9, 'reclamo'),
(408, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:48:10.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(409, 'user', 'estan atendiendo feriados?', '2025-10-15 17:48:10.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(410, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:48:10.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(411, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:48:10.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(412, 'user', 'hola', '2025-10-15 17:48:10.000000', 1, 'hola', 0.9, 'saludo'),
(413, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:48:10.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(414, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:48:10.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(415, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:48:10.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(416, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:48:10.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(417, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:48:10.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(418, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:48:10.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(419, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:48:10.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia'),
(420, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:48:10.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(421, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:48:10.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(422, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:48:10.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(423, 'user', 'hola', '2025-10-15 17:48:10.000000', 1, 'hola', 0.9, 'saludo'),
(424, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:48:10.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(425, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:48:10.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(426, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:48:10.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(427, 'user', 'gracias', '2025-10-15 17:48:10.000000', 1, 'gracias', 0.9, 'saludo'),
(428, 'user', 'hola', '2025-10-15 17:48:10.000000', 1, 'hola', 0.9, 'saludo'),
(429, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:48:10.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(430, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:48:10.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(431, 'user', 'hola', '2025-10-15 17:48:10.000000', 1, 'hola', 0.9, 'saludo'),
(432, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:48:10.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(433, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:48:10.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(434, 'user', 'hola', '2025-10-15 17:48:10.000000', 1, 'hola', 0.9, 'saludo'),
(435, 'bot', 'Atendemos los sábados de 8:00 am a 1:00 pm en horario corrido.', '2025-10-15 17:48:10.000000', 1, 'atendemos los sabados de 8:00 am a 1:00 pm en horario corrido.', 0.9, 'horario_atencion'),
(436, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:48:10.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(437, 'user', 'estan atendiendo feriados?', '2025-10-15 17:48:10.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(438, 'user', 'estan atendiendo feriados?', '2025-10-15 17:48:10.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(439, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:48:10.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(440, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:48:10.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(441, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:48:10.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(442, 'user', 'cuanto debo pagar de arbitrios este mes?', '2025-10-15 17:48:10.000000', 1, 'cuanto debo pagar de arbitrios este mes?', 0.9, 'pago_predial'),
(443, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:48:10.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(444, 'user', 'gracias', '2025-10-15 17:48:10.000000', 1, 'gracias', 0.9, 'saludo'),
(445, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:48:10.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(446, 'bot', 'Atendemos los sábados de 8:00 am a 1:00 pm en horario corrido.', '2025-10-15 17:48:10.000000', 1, 'atendemos los sabados de 8:00 am a 1:00 pm en horario corrido.', 0.9, 'horario_atencion'),
(447, 'user', 'no an recogido la basura en mi calle', '2025-10-15 17:48:10.000000', 1, 'no an recogido la basura en mi calle', 0.9, 'reclamo'),
(448, 'bot', 'Puede consultar el monto en la sección \'Pagos y tributos\' ingresando su DNI o código de contribuyente.', '2025-10-15 17:48:10.000000', 1, 'puede consultar el monto en la seccion \'pagos y tributos\' ingresando su dni o codigo de contribuyente.', 0.9, 'pago_predial'),
(449, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:48:10.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(450, 'user', 'a q hora abren los sabados?', '2025-10-15 17:48:10.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(451, 'bot', 'Sí, requiere una licencia de obra menor. Puede gestionarla en la oficina de obras privadas.', '2025-10-15 17:48:10.000000', 1, 'si, requiere una licencia de obra menor. puede gestionarla en la oficina de obras privadas.', 0.9, 'tramite_licencia'),
(452, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:48:10.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(453, 'user', 'gracias', '2025-10-15 17:48:10.000000', 1, 'gracias', 0.9, 'saludo'),
(454, 'bot', 'Debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', '2025-10-15 17:48:10.000000', 1, 'debe presentar su solicitud en mesa de partes junto con los planos y documentos del predio.', 0.9, 'tramite_licencia'),
(455, 'bot', 'Reportaremos el problema al área de mantenimiento eléctrico. Gracias por avisar.', '2025-10-15 17:48:10.000000', 1, 'reportaremos el problema al area de mantenimiento electrico. gracias por avisar.', 0.9, 'reclamo'),
(456, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:48:10.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(457, 'bot', 'Atendemos los sábados de 8:00 am a 1:00 pm en horario corrido.', '2025-10-15 17:48:10.000000', 1, 'atendemos los sabados de 8:00 am a 1:00 pm en horario corrido.', 0.9, 'horario_atencion'),
(458, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:48:10.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(459, 'user', 'gracias', '2025-10-15 17:48:10.000000', 1, 'gracias', 0.9, 'saludo'),
(460, 'user', 'el alumbrado de mi calle no funciona', '2025-10-15 17:48:10.000000', 1, 'el alumbrado de mi calle no funciona', 0.9, 'reclamo'),
(461, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:48:10.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(462, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:48:10.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(463, 'user', 'a q hora abren los sabados?', '2025-10-15 17:48:10.000000', 1, 'a q hora abren los sabados?', 0.9, 'horario_atencion'),
(464, 'user', 'como saco licencia de contruccion?', '2025-10-15 17:48:10.000000', 1, 'como saco licencia de contruccion?', 0.9, 'tramite_licencia'),
(465, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:48:10.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(466, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:48:10.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(467, 'bot', 'Con gusto 😊 ¿Necesitas algo más?', '2025-10-15 17:48:10.000000', 1, 'con gusto 😊 ¿necesitas algo mas?', 0.9, 'saludo'),
(468, 'bot', 'No, los feriados no hay atención al público.', '2025-10-15 17:48:10.000000', 1, 'no, los feriados no hay atencion al publico.', 0.9, 'horario_atencion'),
(469, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:48:10.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(470, 'user', 'estan atendiendo feriados?', '2025-10-15 17:48:10.000000', 1, 'estan atendiendo feriados?', 0.9, 'horario_atencion'),
(471, 'bot', 'Lamentamos el inconveniente. Por favor indique su dirección para registrar el reclamo.', '2025-10-15 17:48:10.000000', 1, 'lamentamos el inconveniente. por favor indique su direccion para registrar el reclamo.', 0.9, 'reclamo'),
(472, 'bot', '¡Hola! ¿En qué puedo ayudarte hoy?', '2025-10-15 17:48:10.000000', 1, '¡hola! ¿en que puedo ayudarte hoy?', 0.9, 'saludo'),
(473, 'user', 'necesito permiso para remodelar mi casa', '2025-10-15 17:48:10.000000', 1, 'necesito permiso para remodelar mi casa', 0.9, 'tramite_licencia');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `django_admin_log`
--

CREATE TABLE `django_admin_log` (
  `id` int(11) NOT NULL,
  `action_time` datetime(6) NOT NULL,
  `object_id` longtext DEFAULT NULL,
  `object_repr` varchar(200) NOT NULL,
  `action_flag` smallint(5) UNSIGNED NOT NULL CHECK (`action_flag` >= 0),
  `change_message` longtext NOT NULL,
  `content_type_id` int(11) DEFAULT NULL,
  `user_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `django_content_type`
--

CREATE TABLE `django_content_type` (
  `id` int(11) NOT NULL,
  `app_label` varchar(100) NOT NULL,
  `model` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `django_content_type`
--

INSERT INTO `django_content_type` (`id`, `app_label`, `model`) VALUES
(1, 'admin', 'logentry'),
(3, 'auth', 'group'),
(2, 'auth', 'permission'),
(4, 'auth', 'user'),
(7, 'chatbot_core', 'conversation'),
(8, 'chatbot_core', 'message'),
(5, 'contenttypes', 'contenttype'),
(6, 'sessions', 'session');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `django_migrations`
--

CREATE TABLE `django_migrations` (
  `id` bigint(20) NOT NULL,
  `app` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `applied` datetime(6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `django_migrations`
--

INSERT INTO `django_migrations` (`id`, `app`, `name`, `applied`) VALUES
(1, 'contenttypes', '0001_initial', '2025-10-11 05:19:02.073916'),
(2, 'auth', '0001_initial', '2025-10-11 05:19:02.493419'),
(3, 'admin', '0001_initial', '2025-10-11 05:19:02.610445'),
(4, 'admin', '0002_logentry_remove_auto_add', '2025-10-11 05:19:02.616445'),
(5, 'admin', '0003_logentry_add_action_flag_choices', '2025-10-11 05:19:02.622952'),
(6, 'contenttypes', '0002_remove_content_type_name', '2025-10-11 05:19:02.667957'),
(7, 'auth', '0002_alter_permission_name_max_length', '2025-10-11 05:19:02.716965'),
(8, 'auth', '0003_alter_user_email_max_length', '2025-10-11 05:19:02.729474'),
(9, 'auth', '0004_alter_user_username_opts', '2025-10-11 05:19:02.735471'),
(10, 'auth', '0005_alter_user_last_login_null', '2025-10-11 05:19:02.770471'),
(11, 'auth', '0006_require_contenttypes_0002', '2025-10-11 05:19:02.774476'),
(12, 'auth', '0007_alter_validators_add_error_messages', '2025-10-11 05:19:02.781471'),
(13, 'auth', '0008_alter_user_username_max_length', '2025-10-11 05:19:02.791473'),
(14, 'auth', '0009_alter_user_last_name_max_length', '2025-10-11 05:19:02.801473'),
(15, 'auth', '0010_alter_group_name_max_length', '2025-10-11 05:19:02.811478'),
(16, 'auth', '0011_update_proxy_permissions', '2025-10-11 05:19:02.817479'),
(17, 'auth', '0012_alter_user_first_name_max_length', '2025-10-11 05:19:02.826991'),
(18, 'sessions', '0001_initial', '2025-10-11 05:19:02.850988'),
(19, 'chatbot_core', '0001_initial', '2025-10-11 05:53:05.481937'),
(20, 'chatbot_core', '0002_message_cleaned_text_message_confidence_and_more', '2025-10-15 03:22:23.196297');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `django_session`
--

CREATE TABLE `django_session` (
  `session_key` varchar(40) NOT NULL,
  `session_data` longtext NOT NULL,
  `expire_date` datetime(6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `django_session`
--

INSERT INTO `django_session` (`session_key`, `session_data`, `expire_date`) VALUES
('y6b19oix8e9xhhcrm2yrwla2wh97khte', 'eyJjaGF0X2NvbnZfaWQiOjF9:1v7SZU:hV9PfVbeTGtylmskcy2D1EA6-FUKHcvJ6whCxItCKPQ', '2025-10-25 05:55:12.039111');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `auth_group`
--
ALTER TABLE `auth_group`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indices de la tabla `auth_group_permissions`
--
ALTER TABLE `auth_group_permissions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `auth_group_permissions_group_id_permission_id_0cd325b0_uniq` (`group_id`,`permission_id`),
  ADD KEY `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` (`permission_id`);

--
-- Indices de la tabla `auth_permission`
--
ALTER TABLE `auth_permission`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `auth_permission_content_type_id_codename_01ab375a_uniq` (`content_type_id`,`codename`);

--
-- Indices de la tabla `auth_user`
--
ALTER TABLE `auth_user`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- Indices de la tabla `auth_user_groups`
--
ALTER TABLE `auth_user_groups`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `auth_user_groups_user_id_group_id_94350c0c_uniq` (`user_id`,`group_id`),
  ADD KEY `auth_user_groups_group_id_97559544_fk_auth_group_id` (`group_id`);

--
-- Indices de la tabla `auth_user_user_permissions`
--
ALTER TABLE `auth_user_user_permissions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `auth_user_user_permissions_user_id_permission_id_14a6b632_uniq` (`user_id`,`permission_id`),
  ADD KEY `auth_user_user_permi_permission_id_1fbb5f2c_fk_auth_perm` (`permission_id`);

--
-- Indices de la tabla `chatbot_core_conversation`
--
ALTER TABLE `chatbot_core_conversation`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `chatbot_core_message`
--
ALTER TABLE `chatbot_core_message`
  ADD PRIMARY KEY (`id`),
  ADD KEY `chatbot_core_message_conversation_id_83239ae3_fk_chatbot_c` (`conversation_id`);

--
-- Indices de la tabla `django_admin_log`
--
ALTER TABLE `django_admin_log`
  ADD PRIMARY KEY (`id`),
  ADD KEY `django_admin_log_content_type_id_c4bce8eb_fk_django_co` (`content_type_id`),
  ADD KEY `django_admin_log_user_id_c564eba6_fk_auth_user_id` (`user_id`);

--
-- Indices de la tabla `django_content_type`
--
ALTER TABLE `django_content_type`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `django_content_type_app_label_model_76bd3d3b_uniq` (`app_label`,`model`);

--
-- Indices de la tabla `django_migrations`
--
ALTER TABLE `django_migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `django_session`
--
ALTER TABLE `django_session`
  ADD PRIMARY KEY (`session_key`),
  ADD KEY `django_session_expire_date_a5c62663` (`expire_date`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `auth_group`
--
ALTER TABLE `auth_group`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `auth_group_permissions`
--
ALTER TABLE `auth_group_permissions`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `auth_permission`
--
ALTER TABLE `auth_permission`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=33;

--
-- AUTO_INCREMENT de la tabla `auth_user`
--
ALTER TABLE `auth_user`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `auth_user_groups`
--
ALTER TABLE `auth_user_groups`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `auth_user_user_permissions`
--
ALTER TABLE `auth_user_user_permissions`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `chatbot_core_conversation`
--
ALTER TABLE `chatbot_core_conversation`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `chatbot_core_message`
--
ALTER TABLE `chatbot_core_message`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=474;

--
-- AUTO_INCREMENT de la tabla `django_admin_log`
--
ALTER TABLE `django_admin_log`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `django_content_type`
--
ALTER TABLE `django_content_type`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT de la tabla `django_migrations`
--
ALTER TABLE `django_migrations`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `auth_group_permissions`
--
ALTER TABLE `auth_group_permissions`
  ADD CONSTRAINT `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  ADD CONSTRAINT `auth_group_permissions_group_id_b120cbf9_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`);

--
-- Filtros para la tabla `auth_permission`
--
ALTER TABLE `auth_permission`
  ADD CONSTRAINT `auth_permission_content_type_id_2f476e4b_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`);

--
-- Filtros para la tabla `auth_user_groups`
--
ALTER TABLE `auth_user_groups`
  ADD CONSTRAINT `auth_user_groups_group_id_97559544_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`),
  ADD CONSTRAINT `auth_user_groups_user_id_6a12ed8b_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`);

--
-- Filtros para la tabla `auth_user_user_permissions`
--
ALTER TABLE `auth_user_user_permissions`
  ADD CONSTRAINT `auth_user_user_permi_permission_id_1fbb5f2c_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  ADD CONSTRAINT `auth_user_user_permissions_user_id_a95ead1b_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`);

--
-- Filtros para la tabla `chatbot_core_message`
--
ALTER TABLE `chatbot_core_message`
  ADD CONSTRAINT `chatbot_core_message_conversation_id_83239ae3_fk_chatbot_c` FOREIGN KEY (`conversation_id`) REFERENCES `chatbot_core_conversation` (`id`);

--
-- Filtros para la tabla `django_admin_log`
--
ALTER TABLE `django_admin_log`
  ADD CONSTRAINT `django_admin_log_content_type_id_c4bce8eb_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`),
  ADD CONSTRAINT `django_admin_log_user_id_c564eba6_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
