USE chatbot;

-- =====================================================
-- DATOS DE EJEMPLO: TABLA respuestas - PREGUNTAS FRECUENTES
-- =====================================================

-- Limpiamos datos previos (solo en desarrollo)
TRUNCATE TABLE respuestas;

-- CATEGORÍA: TRÁMITES
INSERT INTO respuestas (pregunta, respuesta, categoria, palabras_clave, prioridad) VALUES
('¿cómo saco mi licencia de funcionamiento?', 'Para obtener tu Licencia de Funcionamiento necesitas:\n1. Solicitud con carácter de Declaración Jurada (Formato disponible en nuestra web)\n2. Vigencia de poder en caso de actuar mediante representante\n3. Declaración Jurada de Observancia de Condiciones de Seguridad\n4. Pago por derecho de trámite\n\nPuedes acercarte a Mesa de Partes o realizar el trámite en línea: https://www.munieltambo.gob.pe', 'Trámites', 'licencia,funcionamiento,negocio,local,comercial', 10),

('¿qué documentos necesito para matrimonio civil?', 'Para el matrimonio civil en la Municipalidad de El Tambo necesitas:\n1. Copia certificada de partidas de nacimiento (3 meses de antigüedad)\n2. DNI de ambos contrayentes y testigos (2 testigos por cada uno)\n3. Certificado médico prenupcial\n4. Certificado de domicilio\n5. Declaración Jurada de Estado Civil\n6. Pago de S/. 68.00 (derecho de trámite)\n\nEl proceso dura aproximadamente 15 días hábiles. Oficina de Registro Civil: 2do piso', 'Trámites', 'matrimonio,civil,casarse,boda', 9),

('¿cómo obtengo una copia de mi acta de nacimiento?', 'Para obtener una copia certificada de tu Acta de Nacimiento:\n\n📍 PRESENCIAL:\n- Acércate a la Oficina de Registro Civil (2do piso)\n- Presenta tu DNI\n- Pago: S/. 22.00 por copia certificada\n- Entrega inmediata (si el acta está registrada en El Tambo)\n\n💻 EN LÍNEA:\n- Ingresa a: https://www.gob.pe/reniec\n- Descarga tu acta digital (GRATIS)\n\nHorario de atención: Lunes a Viernes 8:00 AM - 5:00 PM', 'Trámites', 'acta,nacimiento,partida,certificado', 9),

('¿cómo solicito la construcción de una obra?', 'Para solicitar Licencia de Edificación necesitas:\n1. Formulario Único de Edificación (FUE) con firma de arquitecto\n2. Planos firmados por profesionales responsables\n3. Memoria descriptiva\n4. Estudios de impacto ambiental (según corresponda)\n5. Certificado de Parámetros Urbanísticos y Edificatorios\n6. Pago de derechos de trámite\n\nEl plazo de aprobación es de 30 días hábiles. Área de Obras Privadas: 3er piso', 'Trámites', 'construcción,edificación,obra,licencia,construir', 8),

('¿cómo saco mi certificado de defunción?', 'Para obtener el Certificado de Defunción:\n1. Presentar DNI del solicitante\n2. Copia del DNI del fallecido\n3. Certificado médico de defunción\n4. Pago: S/. 22.00\n\nSi el fallecimiento ocurrió en El Tambo, la atención es inmediata en Registro Civil (2do piso). Si fue en otro distrito, debes solicitarlo donde se registró el deceso.\n\nHorario: Lunes a Viernes 8:00 AM - 5:00 PM', 'Trámites', 'defunción,fallecimiento,muerte,certificado', 7),

-- CATEGORÍA: PAGOS
('¿dónde pago mis arbitrios municipales?', '💳 Puedes pagar tus Arbitrios Municipales en:\n\n1. CAJA MUNICIPAL (Presencial):\n   - Ubicación: 1er piso de la Municipalidad\n   - Horario: Lunes a Viernes 8:00 AM - 2:00 PM\n\n2. BANCOS AUTORIZADOS:\n   - Banco de la Nación\n   - BCP\n   - Interbank\n   - BBVA\n\n3. EN LÍNEA:\n   - www.munieltambo.gob.pe/pagos\n   - Pago Link, Yape, Plin (próximamente)\n\nRecuerda que pagando antes del 31 de marzo tienes descuentos.', 'Pagos', 'arbitrios,pagos,tributos,impuestos', 10),

('¿cuánto cuesta el impuesto predial?', 'El Impuesto Predial se calcula según el valor de tu propiedad:\n\n📊 TASAS:\n- Hasta 15 UIT: 0.2%\n- De 15 a 60 UIT: 0.6%\n- Más de 60 UIT: 1.0%\n\n💰 DESCUENTOS:\n- 10% pagando al contado hasta el 31 de marzo\n- 5% pagando hasta el 31 de mayo\n\n📱 Para calcular tu impuesto:\nwww.munieltambo.gob.pe/calculadora-predial\n\nConsultas: Área de Rentas (1er piso)', 'Pagos', 'predial,impuesto,predio,casa,terreno', 9),

('¿cómo pago una multa de tránsito?', 'Para pagar multas de tránsito:\n\n1️⃣ CONSULTA TU PAPELETA:\n   - Web: www.sat.gob.pe\n   - Código de infracción en la papeleta\n\n2️⃣ LUGARES DE PAGO:\n   - Caja Municipal (1er piso)\n   - Bancos autorizados\n   - Pago en línea: www.sat.gob.pe/pagomultas\n\n3️⃣ DESCUENTOS:\n   - 50% si pagas dentro de los primeros 5 días\n   - 25% si pagas antes de 15 días\n\n4️⃣ RECLAMOS:\n   - Mesa de Partes (1er piso) con documentos sustentatorios', 'Pagos', 'multa,papeleta,tránsito,infracción', 8),

('¿cómo obtengo mi estado de cuenta de arbitrios?', 'Para obtener tu Estado de Cuenta:\n\n💻 EN LÍNEA (RECOMENDADO):\n- Ingresa a: www.munieltambo.gob.pe/consultas\n- Ingresa tu número de predio o DNI\n- Descarga tu estado de cuenta en PDF\n\n🏢 PRESENCIAL:\n- Área de Rentas (1er piso)\n- Presenta tu DNI\n- Entrega inmediata y gratuita\n\n📧 Por correo electrónico:\n- Envía solicitud a: rentas@munieltambo.gob.pe\n- Asunto: "Estado de Cuenta - [Tu DNI]"\n- Te responden en 24 horas', 'Pagos', 'estado,cuenta,deuda,adeudo', 7),

-- CATEGORÍA: SERVICIOS
('¿qué servicios de salud ofrece la municipalidad?', '🏥 La Municipalidad de El Tambo ofrece:\n\n1. CENTROS DE SALUD:\n   - C.S. El Tambo\n   - C.S. Azapampa\n   - C.S. Justicia Paz y Vida\n\n2. PROGRAMA VASO DE LECHE:\n   - Para niños de 0-13 años, madres gestantes y ancianos\n   - Inscripciones: Oficina de Programas Sociales\n\n3. CAMPAÑAS MÉDICAS:\n   - Vacunación gratuita\n   - Despistaje de diabetes e hipertensión\n   - Salud bucal\n\n4. OMAPED:\n   - Atención a personas con discapacidad\n   - Tel: (064) 481-120 anexo 205', 'Servicios', 'salud,médico,centro,vaso,leche', 8),

('¿hay servicio de recojo de basura?', '♻️ SERVICIO DE LIMPIEZA PÚBLICA:\n\n📅 HORARIOS POR ZONA:\n- Zona Centro: Lunes, Miércoles, Viernes (6:00 PM - 10:00 PM)\n- Zona Norte: Martes, Jueves, Sábado (6:00 PM - 10:00 PM)\n- Zona Sur: Lunes, Miércoles, Viernes (5:00 AM - 9:00 AM)\n\n♻️ RECICLAJE:\n- Programa "El Tambo Recicla"\n- Puntos de acopio: Municipalidad, Parque de la Identidad Wanka\n- Materiales: papel, cartón, plástico, vidrio, latas\n\n📞 Reportar irregularidades:\nÁrea de Limpieza Pública: (064) 481-120 anexo 310', 'Servicios', 'basura,recojo,limpieza,reciclaje', 9),

('¿dónde puedo hacer deporte o actividades recreativas?', '⚽ ESPACIOS DEPORTIVOS Y RECREATIVOS:\n\n1. ESTADIO HUANCAYO:\n   - Fútbol, atletismo\n   - Entrada libre\n\n2. LOSAS DEPORTIVAS:\n   - Diversas zonas del distrito\n   - Uso gratuito previa reserva\n\n3. PARQUE DE LA IDENTIDAD WANKA:\n   - Caminatas, biohuerto\n   - Área de juegos infantiles\n\n4. PROGRAMAS MUNICIPALES:\n   - Escuelas deportivas (niños 6-17 años)\n   - Adulto mayor activo\n   - Aeróbicos en parques\n\n📞 Oficina de Deportes: (064) 481-120 anexo 401', 'Servicios', 'deporte,recreación,parque,estadio', 7),

('¿cómo me inscribo al programa vaso de leche?', '🥛 INSCRIPCIÓN AL PROGRAMA VASO DE LECHE:\n\n👶 BENEFICIARIOS:\n- Niños de 0 a 13 años\n- Madres gestantes\n- Madres lactantes hasta 6 meses después del parto\n- Adultos mayores en situación de riesgo\n\n📝 REQUISITOS:\n1. DNI del beneficiario y del padre/madre\n2. Partida de nacimiento (menores)\n3. Control de CRED o Control Prenatal\n4. Declaración Jurada de domicilio\n5. Vivir en El Tambo\n\n📍 INSCRIPCIONES:\n- Oficina de Programas Sociales (2do piso)\n- Lunes a Viernes: 8:00 AM - 1:00 PM', 'Servicios', 'vaso,leche,programa,social,inscripción', 9),

-- CATEGORÍA: HORARIOS Y CONTACTO
('¿cuál es el horario de atención de la municipalidad?', '🕐 HORARIOS DE ATENCIÓN:\n\n📍 MUNICIPALIDAD PRINCIPAL:\n- Lunes a Viernes: 8:00 AM - 5:00 PM (sin cerrar al mediodía)\n- Sábados: CERRADO\n- Domingos y Feriados: CERRADO\n\n💰 CAJA MUNICIPAL:\n- Lunes a Viernes: 8:00 AM - 2:00 PM\n\n📋 MESA DE PARTES:\n- Lunes a Viernes: 8:00 AM - 4:30 PM\n\n📞 ATENCIÓN TELEFÓNICA:\n- Lunes a Viernes: 8:00 AM - 5:00 PM\n- Tel: (064) 481-120\n\n💻 TRÁMITES VIRTUALES:\n- 24/7 en: www.munieltambo.gob.pe', 'Horarios', 'horario,atención,abierto,cerrado', 10),

('¿cuál es la dirección de la municipalidad?', '📍 UBICACIÓN:\nMunicipalidad Distrital de El Tambo\nAv. Mariscal Castilla N° 2860\nEl Tambo - Huancayo - Junín\n\n📞 TELÉFONOS:\n- Central: (064) 481-120\n- Mesa de Partes: (064) 481-120 anexo 101\n- Rentas: (064) 481-120 anexo 201\n\n📧 EMAIL:\n- info@munieltambo.gob.pe\n- mesadepartes@munieltambo.gob.pe\n\n🌐 WEB:\nwww.munieltambo.gob.pe\n\n📱 REDES SOCIALES:\nFacebook: /MuniElTambo\nTwitter: @MuniElTambo', 'Horarios', 'dirección,ubicación,teléfono,contacto', 10),

('¿cómo puedo contactar al alcalde?', '👔 CONTACTO CON LA ALCALDÍA:\n\n📧 CORREO ELECTRÓNICO:\nalcaldia@munieltambo.gob.pe\n\n📝 MESA DE PARTES:\nPresentar solicitud formal dirigida al Sr. Alcalde\n- 1er piso de la Municipalidad\n- Formato disponible en mesa de partes\n\n📞 SECRETARÍA DE ALCALDÍA:\n(064) 481-120 anexo 100\nLunes a Viernes: 8:00 AM - 5:00 PM\n\n🗓️ AUDIENCIA PÚBLICA:\nCada último viernes de mes\n9:00 AM - 12:00 PM\nPrevia inscripción en Secretaría (cupos limitados)', 'Horarios', 'alcalde,contacto,audiencia,autoridad', 8),

-- CATEGORÍA: TRANSPARENCIA
('¿dónde puedo ver el presupuesto de la municipalidad?', '📊 TRANSPARENCIA MUNICIPAL:\n\n💻 PORTAL DE TRANSPARENCIA:\nwww.munieltambo.gob.pe/transparencia\n\n📋 INFORMACIÓN DISPONIBLE:\n- Presupuesto anual\n- Ejecución presupuestal mensual\n- Plan Operativo Institucional (POI)\n- Adquisiciones y contrataciones\n- Personal y planillas\n- Proyectos de inversión\n\n🏢 ÁREA DE TRANSPARENCIA:\n- 2do piso de la Municipalidad\n- Lunes a Viernes: 8:00 AM - 5:00 PM\n\n📧 SOLICITUD DE INFORMACIÓN:\ntransparencia@munieltambo.gob.pe\n(Respuesta en 10 días hábiles)', 'Transparencia', 'transparencia,presupuesto,información,pública', 9),

('¿cómo presento una queja o reclamo?', '📢 LIBRO DE RECLAMACIONES:\n\n💻 EN LÍNEA:\nwww.munieltambo.gob.pe/libro-reclamaciones\n\n🏢 PRESENCIAL:\n- Disponible en todas las áreas de atención\n- Solicita el Libro de Reclamaciones\n- Llena el formulario\n- Recibes copia sellada\n\n📧 POR CORREO:\nreclamos@munieltambo.gob.pe\n\n📞 LÍNEA DIRECTA:\n(064) 481-120 anexo 150\n\n⏱️ PLAZO DE RESPUESTA:\n- 15 días hábiles máximo\n- Seguimiento con tu número de reclamo', 'Transparencia', 'queja,reclamo,libro,denuncia', 9),

-- CATEGORÍA: EXPEDIENTES
('¿cómo consulto el estado de mi expediente?', '📄 CONSULTA DE EXPEDIENTES:\n\n💻 EN LÍNEA:\n1. Ingresa a: www.munieltambo.gob.pe/expedientes\n2. Ingresa tu número de expediente\n3. Visualiza el estado y observaciones\n\n🏢 PRESENCIAL:\n- Mesa de Partes (1er piso)\n- Presenta tu DNI y número de expediente\n\n📧 POR CORREO:\nmesadepartes@munieltambo.gob.pe\nAsunto: "Consulta Expediente N° [TU NÚMERO]"\n\n📞 POR TELÉFONO:\n(064) 481-120 anexo 101\n\n⏱️ ESTADOS POSIBLES:\n- En trámite\n- Observado\n- Aprobado\n- Denegado', 'Expedientes', 'expediente,trámite,seguimiento,consulta', 10),

('¿cuánto demora un trámite?', '⏱️ PLAZOS DE TRÁMITES (TUPA):\n\n📋 TRÁMITES COMUNES:\n- Licencia de Funcionamiento: 15 días\n- Certificados de Registro Civil: Inmediato\n- Licencia de Edificación: 30 días\n- Matrimonio Civil: 15 días\n- Copia de Planos: 7 días\n- Certificado de Numeración: 10 días\n\n📄 TUPA COMPLETO:\nwww.munieltambo.gob.pe/tupa\n\n⚠️ OBSERVACIONES:\nSi tu expediente es observado, el plazo se reinicia desde que subsanas las observaciones.\n\n📞 Consultas: Mesa de Partes (064) 481-120 anexo 101', 'Expedientes', 'demora,plazo,tiempo,tupa', 9),

-- CATEGORÍA: GENERAL
('¿qué es el tambo?', 'El Tambo es uno de los 28 distritos de la provincia de Huancayo, ubicado en el departamento de Junín, Perú. 🇵🇪\n\n📊 DATOS:\n- Población: ~180,000 habitantes\n- Superficie: 73.56 km²\n- Altitud: 3,259 msnm\n- Creación: 15 de enero de 1941\n\n🏛️ Es un distrito comercial, educativo y residencial importante de Huancayo.\n\n🎯 PRINCIPALES ATRACTIVOS:\n- Parque de la Identidad Wanka\n- Estadio Huancayo\n- Zona comercial de la Av. Huancavelica', 'General', 'tambo,distrito,información,historia', 7),

('hola', '¡Hola! 👋 Bienvenido al Asistente Virtual de la Municipalidad Distrital de El Tambo.\n\n¿En qué puedo ayudarte hoy? Puedo orientarte sobre:\n\n📋 Trámites municipales\n💰 Pagos y arbitrios\n🏥 Servicios que ofrecemos\n🕐 Horarios y contacto\n📊 Transparencia municipal\n📄 Estado de expedientes\n\n¡Escribe tu consulta y te ayudaré!', 'General', 'hola,buenos,días,buenas,tardes', 10),

('¿quién es el alcalde?', 'El actual Alcalde de la Municipalidad Distrital de El Tambo es elegido democráticamente para un periodo de 4 años.\n\nPara información actualizada sobre las autoridades municipales:\n📊 www.munieltambo.gob.pe/autoridades\n\n📞 Contacto con Alcaldía:\n- Email: alcaldia@munieltambo.gob.pe\n- Teléfono: (064) 481-120 anexo 100\n\n🗓️ Audiencia pública: Último viernes de cada mes (previa inscripción)', 'General', 'alcalde,autoridad,burgomaestre', 7),

('gracias', '¡De nada! 😊 Fue un gusto ayudarte.\n\nSi tienes más consultas sobre la Municipalidad de El Tambo, no dudes en escribir.\n\n¡Que tengas un excelente día! 🌟\n\n---\n🌐 www.munieltambo.gob.pe\n📞 (064) 481-120', 'General', 'gracias,agradecimiento,bye,adiós', 5),

('¿ofrecen wifi gratis?', '📶 WIFI GRATUITO:\n\nLa Municipalidad de El Tambo cuenta con zonas de WIFI gratuito:\n\n📍 UBICACIONES:\n- Plaza principal de El Tambo\n- Parque de la Identidad Wanka\n- Local municipal (áreas de atención)\n\n🔐 CONEXIÓN:\n- Red: "WIFI_MUNI_TAMBO"\n- Sin contraseña\n- Navegación gratuita\n\n⏱️ DISPONIBILIDAD:\n- Lunes a Domingo\n- 8:00 AM - 8:00 PM\n\n💡 Proyecto de expansión en ejecución para más zonas.', 'Servicios', 'wifi,internet,gratis,conexión', 6);

-- =====================================================
-- CONVERSACIONES DE EJEMPLO (Para testing)
-- =====================================================

-- Limpiamos datos previos
TRUNCATE TABLE conversaciones;

-- Insertamos algunas conversaciones de ejemplo
INSERT INTO conversaciones (pregunta, respuesta, fuente, modelo_usado, tiempo_respuesta, sesion_id) VALUES
('hola', '¡Hola! Bienvenido al Asistente Virtual de la Municipalidad de El Tambo. ¿En qué puedo ayudarte?', 'BD', NULL, 0.125, 'ses_001'),
('¿cómo pago mis arbitrios?', 'Puedes pagar tus arbitrios en caja municipal, bancos autorizados o en línea en www.munieltambo.gob.pe/pagos', 'BD', NULL, 0.156, 'ses_001'),
('¿cuál es el horario?', 'El horario de atención es de lunes a viernes de 8:00 AM a 5:00 PM.', 'BD', NULL, 0.142, 'ses_002'),
('necesito una licencia', 'Para licencias de funcionamiento necesitas presentar documentos en Mesa de Partes. ¿Quieres que te detalle los requisitos?', 'IA', 'bloomz-1b1', 2.345, 'ses_003'),
('gracias', '¡De nada! Que tengas un excelente día.', 'BD', NULL, 0.098, 'ses_003');

-- =====================================================
-- VERIFICACIÓN DE DATOS
-- =====================================================

-- Contar registros insertados
SELECT 'RESUMEN DE DATOS INSERTADOS:' as Info;

SELECT
    'respuestas' as Tabla,
    COUNT(*) as 'Total Registros',
    COUNT(DISTINCT categoria) as 'Categorías Únicas'
FROM respuestas;

SELECT categoria, COUNT(*) as cantidad
FROM respuestas
GROUP BY categoria
ORDER BY cantidad DESC;

SELECT
    'conversaciones' as Tabla,
    COUNT(*) as 'Total Registros'
FROM conversaciones;

SELECT
    'categorias' as Tabla,
    COUNT(*) as 'Total Registros'
FROM categorias;

-- =====================================================
-- PRUEBAS DE CONSULTA
-- =====================================================

-- Probar búsqueda exacta
SELECT '--- PRUEBA: Búsqueda exacta ---' as Test;
SELECT pregunta, LEFT(respuesta, 100) as respuesta_preview
FROM respuestas
WHERE pregunta = '¿cómo pago mis arbitrios municipales?';

-- Probar búsqueda por categoría
SELECT '--- PRUEBA: Por categoría ---' as Test;
SELECT COUNT(*) as total, categoria
FROM respuestas
GROUP BY categoria;

-- Ver últimas conversaciones
SELECT '--- PRUEBA: Últimas 5 conversaciones ---' as Test;
SELECT LEFT(pregunta, 50) as pregunta, fuente, fecha
FROM conversaciones
ORDER BY fecha DESC
LIMIT 5;


SELECT '✅ Base de datos poblada correctamente con datos de ejemplo' as Estado;
