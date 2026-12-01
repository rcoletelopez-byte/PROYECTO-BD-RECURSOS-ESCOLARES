USE sigre;

-- -----------------------------------------------------------------------------
-- 1. ALUMNOS (29 alumnos unificados para Biblioteca y Comedor)
-- -----------------------------------------------------------------------------
INSERT INTO alumnos (dni, nombre, apellidos, curso, comedor) VALUES
-- Alumnos compartidos entre escenarios de Biblioteca y Comedor
('12345678A', 'Lucía',   'García López',       2, TRUE),
('23456789B', 'Mateo',   'Martínez Ruiz',      3, TRUE),
('56789012E', 'Daniela', 'Moreno Torres',      6, TRUE),
('39482015L', 'Carmen',  'Ortiz Vega',         1, TRUE),  -- Escenario 5 (alérgica en comedor)
('72940183F', 'Lucía',   'Pérez Ruiz',         2, TRUE),  -- Escenario 2 (incidencia Matilda)
('77975237R', 'Juan',    'Martín García',      1, FALSE), -- Escenario 1 (préstamo vencido) y comensal ocasional

-- Resto de alumnos del módulo de Biblioteca
('51234876P', 'Pablo',   'Gil Soto',           3, TRUE),
('40679852K', 'Sara',    'Gómez Díaz',         2, FALSE), -- Escenario 3 (2 libros activos)
('89635244G', 'Rafael',  'Navarro Villalobos', 3, FALSE), -- Escenario 6 (reserva Matilda)
('66698510S', 'Nuria',   'Campos Rey',         4, FALSE), -- Escenario 6 (tiene Matilda prestada)
('78901234G', 'Elena',   'Serrano Molina',     5, FALSE),
('91827364M', 'Hugo',    'Sánchez Romero',     4, TRUE),
('28374651N', 'Valeria', 'Castro Méndez',      6, FALSE),
('64738291P', 'Álvaro',  'Ruiz Delgado',       5, TRUE),
('19283746Q', 'Sofía',   'Molina Herrero',     1, FALSE),

-- Resto de alumnos del módulo de Comedor (fijos y ocasionales)
('34567890C', 'Sofía',   'Sánchez Pérez',      1, TRUE),
('67890123F', 'Álvaro',  'Moreno Álvarez',     5, TRUE),
('11223344G', 'Pablo',   'Delgado Castro',     1, TRUE),
('22334455H', 'Valeria', 'Rubio Ortiz',        4, TRUE),
('33445566J', 'Adrián',  'Molina Marín',       5, TRUE),
('44556677K', 'Martina', 'Sanz Iglesias',      6, TRUE),
('55667788M', 'Leo',     'Garrido Cortés',     2, TRUE),
('66778899N', 'Julia',   'Vázquez Medina',     3, TRUE),
('77889900P', 'Izan',    'Reyes Guerrero',     4, TRUE),
('45678901D', 'Hugo',    'Fernández Gómez',    4, FALSE),
('88990011Q', 'Carla',   'Lozano Cano',        5, FALSE),
('99001122S', 'Bruno',   'Prieto Méndez',      6, FALSE),
('10203040T', 'Nora',    'Cruz Herrera',       2, FALSE),
('20304050V', 'Diego',   'Flores Peña',        3, FALSE);


-- -----------------------------------------------------------------------------
-- 2. POBLADO MÓDULO DE COMEDOR
-- -----------------------------------------------------------------------------

-- 2.1. Intolerancias
INSERT INTO intolerancias (lactosa, gluten, fructosa, dni) VALUES
(TRUE,  FALSE, FALSE, '12345678A'), -- Lucía: solo lactosa
(FALSE, TRUE,  FALSE, '23456789B'), -- Mateo: gluten (+ alergia huevo)
(TRUE,  TRUE,  FALSE, '34567890C'), -- Sofía: lactosa + gluten (+ alergia frutos secos y pescado)
(FALSE, FALSE, TRUE,  '67890123F'), -- Álvaro: solo fructosa
(TRUE,  FALSE, TRUE,  '11223344G'), -- Pablo: lactosa + fructosa
(FALSE, TRUE,  FALSE, '88990011Q'), -- Carla (ocasional): gluten (+ alergia lácteos)
(FALSE, FALSE, FALSE, '77889900P'); -- Izan: ficha creada sin restricción activa

-- 2.2. Alergias
INSERT INTO alergias (huevo, lacteos, frutosSecos, pescado, dni) VALUES
(TRUE,  TRUE,  FALSE, FALSE, '39482015L'), -- Carmen (Escenario 5): huevo + lácteos
(TRUE,  FALSE, FALSE, FALSE, '23456789B'), -- Mateo: huevo (+ intolerancia gluten)
(FALSE, FALSE, TRUE,  TRUE,  '34567890C'), -- Sofía: frutos secos + pescado
(FALSE, TRUE,  FALSE, FALSE, '45678901D'), -- Hugo (ocasional): lácteos
(FALSE, FALSE, TRUE,  FALSE, '22334455H'), -- Valeria: frutos secos
(FALSE, FALSE, FALSE, TRUE,  '44556677K'), -- Martina: pescado
(FALSE, TRUE,  FALSE, FALSE, '88990011Q'), -- Carla (ocasional): lácteos (+ intolerancia gluten)
(FALSE, FALSE, FALSE, FALSE, '66778899N'); -- Julia: ficha creada sin restricción activa

-- 2.3. Menús (Normal y Especial por día)
INSERT INTO menus (oidM, fecha, clase, postre, primerPlato, segundoPlato) VALUES
(1,  '2026-11-02', 'Normal', 'Manzana',   'Macarrones con tomate',     'Pollo a la plancha con patatas'),
(3,  '2026-11-16', 'Normal', 'Manzana',   'Lentejas estofadas',        'Pechuga de pollo a la plancha'),
(5,  '2026-11-17', 'Normal', 'Pera',      'Macarrones con tomate',     'Merluza al horno'),
(7,  '2026-11-18', 'Normal', 'Plátano',   'Crema de calabacín',        'Tortilla de patatas'),
(9,  '2026-11-19', 'Normal', 'Mandarina', 'Arroz a la cubana',         'Filete de ternera con ensalada'),
(11, '2026-11-20', 'Normal', 'Uvas',      'Garbanzos con espinacas',   'Lomo a la plancha'),
(13, '2026-11-23', 'Normal', 'Yogur',     'Sopa de fideos',            'Albóndigas en salsa'),
(15, '2026-11-24', 'Normal', 'Naranja',   'Judías verdes con patatas', 'Salmón a la plancha');

INSERT INTO menus (oidM, fecha, clase, postre, primerPlatoEspecial, segundoPlatoEspecial) VALUES
(2,  '2026-11-02', 'Especial', 'Manzana',   'Puré de verduras',                 'Pollo a la plancha con patatas'),
(4,  '2026-11-16', 'Especial', 'Manzana',   'Lentejas con verduras sin gluten', 'Pechuga de pollo a la plancha'),
(6,  '2026-11-17', 'Especial', 'Pera',      'Arroz blanco con verduras',        'Pechuga de pavo asada'),
(8,  '2026-11-18', 'Especial', 'Plátano',   'Puré de patata y zanahoria',       'Filete de ternera a la plancha'),
(10, '2026-11-19', 'Especial', 'Mandarina', 'Arroz blanco con tomate',          'Pollo asado con patatas'),
(12, '2026-11-20', 'Especial', 'Uvas',      'Verduras salteadas',               'Pechuga de pollo a la plancha'),
(14, '2026-11-23', 'Especial', 'Manzana',   'Caldo de pollo con arroz',         'Pechuga de pavo a la plancha'),
(16, '2026-11-24', 'Especial', 'Naranja',   'Menestra de verduras',             'Pollo asado sin especias');

-- 2.4. Asistencias (validadas automáticamente por trgValidarAsistenciaInsert)
INSERT INTO asistencias (asiste, fichaConfirmada, dni, oidM) VALUES
-- Lunes 02/11/2026
(TRUE,  TRUE,  '39482015L', 2),  -- Escenario 5: Carmen (alérgica) con ficha confirmada y menú Especial
(TRUE,  FALSE, '77975237R', 1),  -- Juan (ocasional, sin restricciones) -> Normal
(TRUE,  FALSE, '72940183F', 1),  -- Lucía Pérez (fija, sin restricciones) -> Normal
(TRUE,  FALSE, '66778899N', 1),  -- Julia (ficha en FALSE -> sin restricción activa) -> Normal

-- Lunes 16/11/2026
(TRUE,  TRUE,  '12345678A', 4),  -- Lucía García (lactosa) -> Especial
(TRUE,  TRUE,  '23456789B', 4),  -- Mateo (gluten + huevo) -> Especial
(FALSE, FALSE, '34567890C', 4),  -- Sofía NO asiste (permitido sin confirmar ficha)
(TRUE,  FALSE, '56789012E', 3),  -- Daniela -> Normal
(TRUE,  FALSE, '77975237R', 3),  -- Juan -> Normal
(TRUE,  TRUE,  '11223344G', 4),  -- Pablo (lactosa + fructosa) -> Especial
(TRUE,  FALSE, '33445566J', 3),  -- Adrián -> Normal

-- Martes 17/11/2026
(TRUE,  TRUE,  '12345678A', 6),  -- Lucía García -> Especial
(TRUE,  FALSE, '56789012E', 5),  -- Daniela -> Normal
(TRUE,  TRUE,  '67890123F', 6),  -- Álvaro (fructosa) -> Especial
(TRUE,  TRUE,  '22334455H', 6),  -- Valeria (frutos secos) -> Especial
(TRUE,  TRUE,  '44556677K', 6),  -- Martina (pescado; evita merluza del menú normal) -> Especial
(FALSE, FALSE, '55667788M', 5),  -- Leo falta este día

-- Miércoles 18/11/2026
(TRUE,  TRUE,  '45678901D', 8),  -- Hugo (ocasional con alergia lácteos) -> Especial
(FALSE, FALSE, '56789012E', 7),  -- Daniela falta este día
(TRUE,  FALSE, '77889900P', 7),  -- Izan (ficha en FALSE) -> Normal
(TRUE,  FALSE, '99001122S', 7),  -- Bruno (ocasional sin restricciones) -> Normal

-- Jueves 19/11/2026
(TRUE,  TRUE,  '23456789B', 10), -- Mateo -> Especial
(TRUE,  TRUE,  '88990011Q', 10), -- Carla (ocasional con gluten + lácteos) -> Especial
(TRUE,  FALSE, '10203040T', 9),  -- Nora -> Normal
(TRUE,  FALSE, '20304050V', 9),  -- Diego -> Normal

-- Viernes 20/11/2026
(TRUE,  TRUE,  '34567890C', 12), -- Sofía asiste con ficha confirmada -> Especial
(TRUE,  FALSE, '72940183F', 11), -- Lucía Pérez -> Normal
(TRUE,  FALSE, '55667788M', 11), -- Leo -> Normal

-- Lunes 23/11/2026 y Martes 24/11/2026
(TRUE,  TRUE,  '39482015L', 14), -- Carmen -> Especial
(TRUE,  FALSE, '33445566J', 13), -- Adrián -> Normal
(TRUE,  TRUE,  '44556677K', 16), -- Martina (pescado; evita salmón del menú normal) -> Especial
(TRUE,  FALSE, '56789012E', 15); -- Daniela -> Normal


-- -----------------------------------------------------------------------------
-- 3. POBLADO MÓDULO DE INVENTARIO
-- -----------------------------------------------------------------------------

-- 3.1. Artículos (el stock y estado los calculan los triggers tras los movimientos)
INSERT INTO articulos (oidAr, nombre, categoria, stockMinimo, ubicacion) VALUES
-- Deporte
(1,  'Pelota de futbol',                 'Deporte',     5,  'Gimnasio'),
(2,  'Pelota de baloncesto',             'Deporte',     6,  'Gimnasio'),
(3,  'Cuerda de saltar',                 'Deporte',     10, 'Gimnasio'),
-- Aula
(4,  'Folios DIN A4 (paquete 500)',      'Aula',        15, 'Almacen general'),
(5,  'Lapices HB (caja 12)',             'Aula',        10, 'Almacen general'),
(6,  'Rotuladores de colores (caja)',    'Aula',        8,  'Almacen general'),
(7,  'Tizas (caja 100)',                 'Aula',        5,  'Almacen general'),
(8,  'Borradores de pizarra',            'Aula',        4,  'Armario aula 3'),
(17, 'Grapas (caja)',                    'Aula',        10, 'Secretaria'),
-- Fiestas
(9,  'Globos (bolsa 100)',               'Fiestas',     10, 'Salon de actos'),
(10, 'Guirnaldas decorativas',           'Fiestas',     10, 'Salon de actos'),
(11, 'Cartulinas de colores (paquete)',  'Fiestas',     20, 'Almacen general'),
(12, 'Pintura facial (set)',             'Fiestas',     2,  'Almacen general'), -- sin movimientos ni pedidos
-- Laboratorio
(13, 'Microscopio escolar',              'Laboratorio', 2,  'Laboratorio de ciencias'),
(14, 'Probetas',                         'Laboratorio', 10, 'Laboratorio de ciencias'),
(15, 'Gafas de proteccion',              'Laboratorio', 6,  'Laboratorio de ciencias'),
(16, 'Caja de guantes',                  'Laboratorio', 3,  'Laboratorio de ciencias');

-- 3.2. Proveedores
INSERT INTO proveedores (oidPr, nombre, telefono, email) VALUES
(1, 'PRODIUR Sports',                '954001122', 'pedidos@prodiursports.es'),
(2, 'Papeleria Hispalis',            '954223344', 'ventas@papeleriahispalis.es'),
(3, 'Suministros Cientificos Camas', '954556677', 'info@sumicamas.es'),
(4, 'Fiestas Triana',                '955112233', 'tienda@fiestastriana.es'),
(5, 'Distribuciones Aljarafe',       '955998877', 'contacto@distaljarafe.es');

-- 3.3. Movimientos de Stock (disparan trgMovimientosStockAi y trgArticulosBu)
INSERT INTO movimientosStock (fecha, tipoMvto, cantidad, motivo, oidAr) VALUES
-- 1 Pelota de futbol: 12-2-2-2-1 = 5 (Escenario 4: baja de 6 a 5 y avisa a Dirección)
('2026-09-01', 'Entrada',       12, 'Alta inicial de stock',                       1),
('2026-09-28', 'Baja',          2,  'Pelotas pinchadas',                           1),
('2026-10-05', 'Salida',        2,  'Clase de Educacion Fisica',                   1),
('2026-10-19', 'Salida',        2,  'Clase de Educacion Fisica',                   1),
('2026-11-02', 'Salida',        1,  'Clase de Educacion Fisica',                   1),

-- 2 Pelota de baloncesto: 15-3 = 12 (Transferencia no altera stock)
('2026-09-01', 'Entrada',       15, 'Alta inicial de stock',                       2),
('2026-09-08', 'Transferencia', 4,  'Traslado de Almacen general a Gimnasio',      2),
('2026-10-14', 'Salida',        3,  'Torneo de recreo',                            2),

-- 3 Cuerda de saltar: 10-5-2 = 3
('2026-09-01', 'Entrada',       10, 'Alta inicial de stock',                       3),
('2026-10-12', 'Salida',        5,  'Unidad didactica de comba',                   3),
('2026-11-09', 'Baja',          2,  'Cuerdas deterioradas',                        3),

-- 4 Folios: 40+20-10-10 = 40
('2026-09-01', 'Entrada',       40, 'Alta inicial de stock',                       4),
('2026-09-22', 'Salida',        10, 'Reparto a tutorias',                          4),
('2026-10-06', 'Entrada',       20, 'Recepcion de pedido de compra',               4),
('2026-10-20', 'Salida',        10, 'Reparto a tutorias',                          4),

-- 5 Lapices: 30-5 = 25
('2026-09-01', 'Entrada',       30, 'Alta inicial de stock',                       5),
('2026-09-15', 'Salida',        5,  'Entrega a Educacion Infantil',                5),

-- 6 Rotuladores: 20-8-6 = 6
('2026-09-01', 'Entrada',       20, 'Alta inicial de stock',                       6),
('2026-09-29', 'Salida',        8,  'Reparto a tutorias',                          6),
('2026-10-27', 'Salida',        6,  'Reparto a tutorias',                          6),

-- 7 Tizas: 10-4-3-3 = 0 (Sin Unidades)
('2026-09-01', 'Entrada',       10, 'Alta inicial de stock',                       7),
('2026-09-30', 'Salida',        4,  'Uso en aulas',                                7),
('2026-10-21', 'Salida',        3,  'Uso en aulas',                                7),
('2026-11-04', 'Salida',        3,  'Uso en aulas',                                7),

-- 8 Borradores: 14
('2026-09-01', 'Entrada',       14, 'Alta inicial de stock',                       8),

-- 9 Globos: 30-10 = 20
('2026-09-01', 'Entrada',       30, 'Alta inicial de stock',                       9),
('2026-09-10', 'Transferencia', 20, 'Traslado de Almacen general a Salon de actos', 9),
('2026-10-30', 'Salida',        10, 'Fiesta de Halloween',                         9),

-- 10 Guirnaldas: 12-2 = 10
('2026-09-01', 'Entrada',       12, 'Alta inicial de stock',                       10),
('2026-10-30', 'Salida',        2,  'Fiesta de Halloween',                         10),

-- 11 Cartulinas: 60-10 = 50
('2026-09-01', 'Entrada',       60, 'Alta inicial de stock',                       11),
('2026-10-09', 'Salida',        10, 'Mural del Dia de la Hispanidad',              11),

-- 13 Microscopios: 6
('2026-09-01', 'Entrada',       6,  'Alta inicial de stock',                       13),
('2026-09-03', 'Transferencia', 6,  'Traslado de Almacen general a Laboratorio de ciencias', 13),

-- 14 Probetas: 20-5 = 15
('2026-09-01', 'Entrada',       20, 'Alta inicial de stock',                       14),
('2026-10-15', 'Baja',          5,  'Rotura en practica de laboratorio',           14),

-- 15 Gafas de proteccion: 10-2-4 = 4
('2026-09-01', 'Entrada',       10, 'Alta inicial de stock',                       15),
('2026-10-27', 'Salida',        2,  'Practica de laboratorio de 6º',               15),
('2026-11-10', 'Baja',          4,  'Gafas rayadas',                               15),

-- 16 Caja de guantes: 12-3 = 9
('2026-09-01', 'Entrada',       12, 'Alta inicial de stock',                       16),
('2026-10-13', 'Salida',        3,  'Practica de laboratorio',                     16),

-- 17 Grapas: 30
('2026-09-01', 'Entrada',       30, 'Alta inicial de stock',                       17);

-- 3.4. Pedidos de Compra
INSERT INTO pedidosCompra (oidPc, fechaPedido, unidades, precio, oidAr, oidPr) VALUES
(1,  '2026-10-24', 10, 150.00, 1,  1), -- Escenario 4: pelotas de futbol a PRODIUR Sports
(2,  '2026-10-01', 20, 70.00,  4,  2), -- Recibido el 06/10
(3,  '2026-10-26', 15, 45.00,  3,  1), -- Pendiente de recibir
(4,  '2026-11-05', 10, 18.00,  7,  2), -- Reposición de tizas agotadas
(5,  '2026-11-05', 12, 36.00,  6,  2),
(6,  '2026-11-11', 10, 25.00,  15, 3),
(7,  '2026-09-14', 12, 24.00,  10, 4),
(8,  '2026-11-03', 10, 22.00,  10, 2),
(9,  '2026-09-02', 6,  540.00, 13, 3),
(10, '2026-09-02', 20, 60.00,  14, 3);


-- -----------------------------------------------------------------------------
-- 4. POBLADO MÓDULO DE BIBLIOTECA
-- -----------------------------------------------------------------------------

-- 4.1. Libros (15 títulos)
INSERT INTO libros (oidL, titulo, editorial, genero, esLecturaObligatoria) VALUES
(1,  'Jojolion',                           'Ivrea',        'Aventura',        TRUE),
(2,  'Matilda',                            'SM',           'Infantil',        TRUE),
(3,  'La Celestina',                       'SM',           'Drama',           TRUE),
(4,  'El principito',                      'SM',           'Fábula',          FALSE),
(5,  'La historia interminable',           'Alfaguara',    'Fantasía',        FALSE),
(6,  'El Hobbit',                          'Minotauro',    'Fantasía',        TRUE),
(7,  'La sombra del viento',               'Planeta',      'Misterio',        FALSE),
(8,  'Los juegos del hambre',              'Molino',       'Juvenil',         FALSE),
(9,  'Matemáticas 5.º',                    'Santillana',   'Didactico',       TRUE),
(10, 'Lengua Castellana 6.º',              'Santillana',   'Didactico',       TRUE),
(11, 'Fundación',                          'Debolsillo',   'Ciencia Ficción', FALSE),
(12, 'Harry Potter y la piedra filosofal', 'Salamandra',   'Fantasía',        FALSE),
(13, 'Ciencias Naturales 4.º',             'Anaya',        'Didactico',       TRUE),
(14, 'Don Quijote (Adaptación)',           'Vicens Vives', 'Clásico',         TRUE),
(15, 'Charlie y la fábrica de chocolate',  'Alfaguara',    'Infantil',        FALSE);

-- 4.2. Ejemplares (20 copias físicas)
INSERT INTO ejemplares (oidE, codigo, estadoConservacion, disponibilidad, oidL) VALUES
(1,  1,  'Bueno',     TRUE, 1),
(2,  2,  'Muy bueno', TRUE, 2),
(3,  3,  'Bueno',     TRUE, 6),
(4,  4,  'Malo',      TRUE, 6),
(5,  5,  'Muy malo',  TRUE, 6),
(6,  6,  'Bueno',     TRUE, 7),
(7,  7,  'Muy bueno', TRUE, 8),
(8,  8,  'Bueno',     TRUE, 9),
(9,  9,  'Malo',      TRUE, 9),
(10, 10, 'Bueno',     TRUE, 4),
(11, 11, 'Muy bueno', TRUE, 3),
(12, 12, 'Muy malo',  TRUE, 5),
(13, 13, 'Muy bueno', TRUE, 10),
(14, 14, 'Muy bueno', TRUE, 12),
(15, 15, 'Bueno',     TRUE, 12),
(16, 16, 'Muy bueno', TRUE, 13),
(17, 17, 'Bueno',     TRUE, 13),
(18, 18, 'Bueno',     TRUE, 14),
(19, 19, 'Muy bueno', TRUE, 15),
(20, 20, 'Bueno',     TRUE, 11);

-- 4.3. Préstamos (20 registros entre históricos y activos)
-- trgPrestamoEjemplar actualiza automáticamente disponibilidad = FALSE en préstamos activos
INSERT INTO prestamos (oidP, fechaInicio, fechaLimite, fechaDevolucion, dni, oidE) VALUES
-- Escenario 2: historial previo de Matilda (oidE = 2)
(1,  '2026-10-01', '2026-10-15', '2026-10-14', '51234876P', 2),
(2,  '2026-10-25', '2026-11-05', '2026-11-02', '72940183F', 2),
-- Escenario 1 (RN-01): préstamo vencido de Juan
(3,  '2026-10-20', '2026-10-30', NULL,         '77975237R', 1),
-- Escenario 3 (RN-03): Sara con 2 libros de lectura no obligatoria activos (oidE 6 y 10)
(4,  '2026-10-28', '2026-11-11', NULL,         '40679852K', 6),
(5,  '2026-10-25', '2026-11-05', NULL,         '40679852K', 10),
-- Escenario 6: préstamo activo de Nuria sobre Matilda (oidE = 2)
(6,  '2026-11-02', '2026-11-16', NULL,         '66698510S', 2),
-- Préstamos históricos y en plazo
(7,  '2026-09-10', '2026-09-24', '2026-09-22', '77975237R', 3),
(8,  '2026-09-28', '2026-10-12', '2026-10-20', '89635244G', 3),
(9,  '2026-11-18', '2026-12-02', NULL,         '89635244G', 4),
-- Daniela con 3 libros obligatorios activos (permitido por RN-03)
(10, '2026-11-09', '2026-11-30', NULL,         '56789012E', 8),
(11, '2026-11-09', '2026-11-30', NULL,         '56789012E', 13),
(12, '2026-10-05', '2026-10-19', '2026-10-19', '23456789B', 7),
(13, '2026-09-15', '2026-09-29', '2026-09-25', '12345678A', 12),
(14, '2026-11-10', '2026-11-30', NULL,         '56789012E', 11),
-- Préstamos adicionales
(15, '2026-10-10', '2026-10-24', '2026-10-23', '91827364M', 14),
(16, '2026-11-15', '2026-11-29', NULL,         '91827364M', 16),
(17, '2026-11-12', '2026-11-26', NULL,         '28374651N', 14),
(18, '2026-11-14', '2026-11-28', NULL,         '28374651N', 19),
(19, '2026-10-02', '2026-10-16', '2026-10-18', '64738291P', 18),
(20, '2026-11-19', '2026-12-03', NULL,         '39482015L', 20);

-- 4.4. Incidencias iniciales (activan trgIncidenciaEjemplares automáticamente)
INSERT INTO incidencias (descripcionDesperfecto, gravedad, oidP) VALUES
('Páginas arrancadas', 'Leve',  2),  -- Degrada oidE = 2 (Matilda) de 'Muy bueno' a 'Malo'
('Páginas pintadas',   'Leve',  8),  -- Degrada oidE = 3 (El Hobbit) de 'Bueno' a 'Malo'
('Libro mojado',       'Media', 13), -- oidE = 12 estaba en 'Muy malo' -> disponibilidad = FALSE
('Páginas pintadas',   'Leve',  15), -- Degrada oidE = 14 (Harry Potter) de 'Muy bueno' a 'Malo'
('Libro mojado',       'Media', 19); -- Degrada oidE = 18 (Don Quijote) de 'Bueno' a 'Malo'

-- 4.5. Reservas (10 solicitudes; trgOrdenPrioridadReserva calcula ordenPrioridad)
INSERT INTO reservas (fechaSolicitud, ordenPrioridad, estadoReserva, dni, oidL) VALUES
('2026-11-02', 1, 'Pendiente',  '89635244G', 2),  -- Escenario 6: Rafael en lista de espera por Matilda
('2026-11-04', 2, 'Pendiente',  '51234876P', 2),
('2026-11-06', 3, 'Pendiente',  '39482015L', 2),
('2026-10-20', 1, 'Notificada', '78901234G', 8),
('2026-09-20', 1, 'Completada', '89635244G', 6),
('2026-10-10', 1, 'Cancelada',  '23456789B', 3),
('2026-11-10', 1, 'Pendiente',  '12345678A', 11),
('2026-11-16', 1, 'Pendiente',  '64738291P', 12),
('2026-11-18', 2, 'Pendiente',  '19283746Q', 12),
('2026-11-20', 1, 'Pendiente',  '78901234G', 15);
