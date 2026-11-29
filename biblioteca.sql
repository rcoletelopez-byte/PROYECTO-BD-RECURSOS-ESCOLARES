-- Creación de la base de datos de la biblioteca
DROP DATABASE if EXISTS biblioteca;
CREATE DATABASE biblioteca;
USE biblioteca;

-- Tablas de las relaciones de la biblioteca
DROP TABLE if EXISTS reservas;
DROP TABLE if EXISTS incidencias;
DROP TABLE if EXISTS prestamos;
DROP TABLE if EXISTS ejemplares;
DROP TABLE if EXISTS libros;
DROP TABLE if EXISTS alumnos;


CREATE TABLE alumnos(
dni VARCHAR(40) PRIMARY KEY,
nombre VARCHAR(30) NOT NULL,
apellidos VARCHAR(50),
curso INT,
comedor BOOLEAN DEFAULT FALSE
);

CREATE TABLE libros(
oidL SMALLINT AUTO_INCREMENT PRIMARY KEY, 
titulo VARCHAR(60) NOT NULL,
editorial VARCHAR(40) NOT NULL,
genero VARCHAR(30),
esLecturaObligatoria BOOLEAN DEFAULT FALSE,
UNIQUE (titulo, editorial)
);

CREATE TABLE ejemplares(
oidE SMALLINT AUTO_INCREMENT PRIMARY KEY,
codigo INT NOT NULL UNIQUE,                                                 -- R06: El codigo del ejemplar debe ser único.
estadoConservacion ENUM ('Muy bueno','Bueno', 'Malo', 'Muy malo'),
disponibilidad BOOLEAN,
oidL SMALLINT,
FOREIGN KEY (oidL) REFERENCES libros(oidL) ON UPDATE CASCADE
);

CREATE TABLE prestamos(
oidP SMALLINT AUTO_INCREMENT PRIMARY KEY, 
fechaInicio DATE DEFAULT SYSDATE(),
fechaLimite DATE,
fechaDevolucion DATE DEFAULT NULL,
dni VARCHAR (40) NOT NULL,
oidE SMALLINT,
FOREIGN KEY (dni) REFERENCES alumnos(dni) ON UPDATE CASCADE ,
FOREIGN KEY (oidE) REFERENCES ejemplares(oidE) ON UPDATE CASCADE,
CONSTRAINT fechasValidas CHECK (fechaInicio<fechaLimite)
);


CREATE TABLE incidencias(
oidI SMALLINT AUTO_INCREMENT PRIMARY KEY,
descripcionDesperfecto ENUM ('Páginas pintadas','Páginas arrancadas', 'Libro mojado'),
gravedad ENUM ('Leve', 'Media', 'Alta'),
oidP SMALLINT,
FOREIGN KEY (oidP) REFERENCES prestamos(oidP) ON UPDATE CASCADE 
);

CREATE TABLE reservas(
oidR SMALLINT AUTO_INCREMENT PRIMARY KEY,
fechaSolicitud DATE DEFAULT SYSDATE(), 
ordenPrioridad INT, 
estadoReserva VARCHAR(30),
dni VARCHAR(40),
oidL SMALLINT,
FOREIGN KEY (dni) REFERENCES alumnos(dni),
FOREIGN KEY (oidL) REFERENCES libros(oidL) ON UPDATE CASCADE,
CONSTRAINT ordenPositivo CHECK (ordenPrioridad >= 0)
);


-- TRIGGERS 

DELIMITER //

-- RN-01: Bloquea nuevos préstamos si el alumno tiene algún libro vencido sin devolver
CREATE OR REPLACE TRIGGER trgPrestamosVencidos
BEFORE INSERT ON prestamos
FOR EACH ROW
BEGIN
      IF (SELECT COUNT(*) FROM prestamos WHERE dni = NEW.dni AND fechaDevolucion IS NULL AND fechaLimite < NEW.fechaInicio) > 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN-01: el alumno no puede tomar prestado un nuevo libro al tener préstamos vencidos sin devolver';
    END IF;
END //

-- RN-02 Actualizamos el estado de conservacion del ejemplar y si es muy malo ya no estará disponible
CREATE OR REPLACE TRIGGER trgIncidenciaEjemplares
BEFORE INSERT ON incidencias 
FOR EACH ROW
BEGIN 
      DECLARE ejemplarDanado ROW TYPE OF ejemplares;
      SELECT e.oidE, e.codigo, e.estadoConservacion, e.disponibilidad, e.oidL INTO ejemplarDanado
		FROM prestamos p
    	JOIN ejemplares e ON p.oidE = e.oidE
    	WHERE p.oidP = NEW.oidP;
      
		IF NEW.gravedad IN ('Leve' , 'Media') THEN
		   IF (ejemplarDanado.estadoConservacion IN ('Muy bueno', 'Bueno')) THEN 
		      UPDATE ejemplares SET estadoConservacion = 'Malo' WHERE ejemplarDanado.oidE = oidE;
		   ELSEIF (ejemplarDanado.estadoConservacion = 'Malo') THEN 
		   	UPDATE ejemplares SET estadoConservacion = 'Muy malo' WHERE ejemplarDanado.oidE = oidE;
		   ELSE 
		      UPDATE ejemplares SET disponibilidad = FALSE WHERE ejemplarDanado.oidE = oidE;
		   END IF;
		
		ELSE 
			UPDATE ejemplares SET disponibilidad = FALSE WHERE ejemplarDanado.oidE = oidE;
		
		END IF;
END//

-- RN-03: Impide tener más de 2 libros de lectura en préstamo activo simultáneamente (excluyendo libros obligatorios) 
CREATE OR REPLACE TRIGGER trgLimitePrestamos
BEFORE INSERT ON prestamos
FOR EACH ROW
BEGIN
   IF ((SELECT esLecturaObligatoria FROM ejemplares NATURAL JOIN libros WHERE NEW.oidE= oidE) IS FALSE) THEN
      IF ((SELECT COUNT(*) FROM prestamos NATURAL JOIN ejemplares NATURAL JOIN libros 
		WHERE dni= NEW.dni AND fechaDevolucion IS NULL AND esLecturaObligatoria IS FALSE) >= 2) THEN
         SIGNAL SQLSTATE '45000'
         SET MESSAGE_TEXT = 'RN-03: máximo 2 libros de lectura en préstamo activo';
      END IF;
   END IF;
END //


DELIMITER ;


-- Alumnos (datos exactos de los escenarios del documento)
INSERT INTO alumnos (dni, nombre, apellidos, curso, comedor) VALUES
('51234876P', 'Pablo',   'Gil Soto',           3, TRUE),
('72940183F', 'Lucía',   'Pérez Ruiz',         2, TRUE),
('77975237R', 'Juan',    'Martín García',      1, TRUE),
('40679852K', 'Sara',    'Gómez Díaz',         2, FALSE),
('89635244G', 'Rafael',  'Navarro Villalobos', 3, FALSE),
('56789012E', 'Daniela', 'Moreno Torres',      6, TRUE),
('23456789B', 'Mateo',   'Jiménez Navarro',    3, FALSE),
('12345678A', 'Lucía',   'Gómez Ortiz',        2, TRUE),
('66698510S', 'Nuria',   'Campos Rey',         4, FALSE),
('39482015L', 'Carmen',  'Ortiz Vega',         1, TRUE),
('78901234G', 'Elena',   'Serrano Molina',     5, FALSE);

-- Libros
INSERT INTO libros (oidL, titulo, editorial, genero, esLecturaObligatoria) VALUES
(1,  'Jojolion',                  'Ivrea',      'Aventura',        TRUE),
(2,  'Matilda',                   'SM',         'Infantil',        TRUE),
(3,  'La Celestina',              'SM',         'Drama',           TRUE),
(4,  'El principito',             'SM',         'Fábula',          FALSE),
(5,  'La historia interminable',  'Alfaguara',  'Fantasía',        FALSE),
(6,  'El Hobbit',                 'Minotauro',  'Fantasía',        TRUE),
(7,  'La sombra del viento',      'Planeta',    'Misterio',        FALSE),
(8,  'Los juegos del hambre',     'Molino',     'Juvenil',         FALSE),
(9,  'Matemáticas 5.º',           'Santillana', 'Didactico',           FALSE),
(10, 'Lengua Castellana 6.º',     'Santillana', 'Didactico',           FALSE),
(11, 'Fundación',                 'Debolsillo', 'Ciencia Ficción', FALSE);

-- Ejemplares (nacen en TRUE para que RC-02.1 permita registrar sus préstamos activos)
INSERT INTO ejemplares (oidE, codigo, estadoConservacion, disponibilidad, oidL) VALUES
(1,  1,  'Bueno', TRUE, 1),
(2,  2,  'Muy bueno', TRUE, 2),
(3,  3,  'Bueno',    TRUE, 6),
(4,  4,  'Malo', TRUE, 6),
(5,  5,  'Muy malo',  TRUE, 6),
(6,  6,  'Bueno',    TRUE, 7),
(7,  7,  'Muy bueno',  TRUE, 8),
(8,  8,  'Bueno',    TRUE, 9),
(9,  9,  'Bueno',    TRUE, 9),
(10, 10, 'Malo', TRUE, 4),
(11, 11, 'Malo', TRUE, 3),
(12, 12, 'Muy malo', TRUE, 5),
(13, 13, 'Muy bueno', TRUE, 10);

-- Préstamos
INSERT INTO prestamos (oidP, fechaInicio, fechaLimite, fechaDevolucion, dni, oidE) VALUES
(1,  '2026-10-01', '2026-10-15', '2026-10-14', '51234876P', 2),
(2,  '2026-10-25', '2026-11-05', '2026-11-02', '72940183F', 2),
(3,  '2026-10-20', '2026-10-30', NULL,         '77975237R', 1),
(4,  '2026-10-28', '2026-11-11', NULL,         '40679852K', 9),
(5,  '2026-10-25', '2026-11-05', NULL,         '40679852K', 10),
(7,  '2026-09-10', '2026-09-24', '2026-09-22', '77975237R', 3),
(8,  '2026-09-28', '2026-10-12', '2026-10-20', '89635244G', 3),
(9,  '2026-11-18', '2026-12-02', NULL,         '89635244G', 4),
(10, '2026-11-09', '2026-11-30', NULL,         '56789012E', 8),
(11, '2026-11-09', '2026-11-30', NULL,         '56789012E', 13),
(12, '2026-10-05', '2026-10-19', '2026-10-19', '23456789B', 7),
(13, '2026-09-15', '2026-09-29', '2026-09-25', '12345678A', 12);


-- Escenario 6: Préstamo activo de Nuria sobre Matilda (ejemplar 2)
INSERT INTO prestamos (oidP, fechaInicio, fechaLimite, fechaDevolucion, dni, oidE) VALUES
(6, '2026-11-02', '2026-11-16', NULL, '66698510S', 2);

-- Se actualiza a FALSE la disponibilidad de todos los ejemplares con préstamo activo
UPDATE ejemplares
SET disponibilidad = FALSE
WHERE oidE IN (SELECT oidE FROM prestamos WHERE fechaDevolucion IS NULL);

-- Reservas (se ejecutan al final cuando Matilda ya figura como no disponible para cumplir tReservasBi)
INSERT INTO reservas (fechaSolicitud, ordenPrioridad, estadoReserva, dni, oidL) VALUES
('2026-11-02', 1, 'Pendiente',  '89635244G', 2),
('2026-11-04', 2, 'Pendiente',  '51234876P', 2),
('2026-11-06', 3, 'Pendiente',  '39482015L', 2),
('2026-10-20', 1, 'Notificada', '78901234G', 8),
('2026-09-20', 1, 'Completada', '89635244G', 6),
('2026-10-10', 1, 'Cancelada',  '23456789B', 3),
('2026-11-10', 1, 'Pendiente',  '12345678A', 11);

-- =====================================================================
-- 1. PRUEBAS PARA RN-01: Bloqueo por préstamos vencidos
-- =====================================================================

-- Juan (77975237R) tiene el préstamo 3 vencido desde el 2026-10-30 (Escenario 1).
-- Al intentar sacar otro libro el 2026-11-02, el trigger bloquea el INSERT.
#INSERT INTO prestamos (fechaInicio, fechaLimite, fechaDevolucion, dni, oidE)
#VALUES ('2026-11-02', '2026-11-16', NULL, '77975237R', 3);

-- =====================================================================
-- 2. PRUEBAS RN-02: Incidencia al último préstamo
-- =====================================================================

-- 1. Gravedad 'Leve' sobre oidE = 2 ('Muy bueno') -> estadoConservacion pasa a 'Malo'
INSERT INTO incidencias (descripcionDesperfecto, gravedad, oidP) VALUES
('Páginas pintadas', 'Leve', 1);

-- 2. Gravedad 'Media' sobre oidE = 7 ('Muy bueno') -> estadoConservacion pasa a 'Malo'
INSERT INTO incidencias (descripcionDesperfecto, gravedad, oidP) VALUES
('Libro mojado', 'Media', 12);

-- 3. Gravedad 'Media' sobre oidE = 9 ('Bueno') -> estadoConservacion pasa a 'Malo'
INSERT INTO incidencias (descripcionDesperfecto, gravedad, oidP) VALUES
('Páginas pintadas', 'Media', 4);

-- 4. Gravedad 'Media' sobre oidE = 12 ('Muy malo') -> entra al ELSE interno, disponibilidad = FALSE (0)
INSERT INTO incidencias (descripcionDesperfecto, gravedad, oidP) VALUES
('Libro mojado', 'Media', 13);

-- 5. Gravedad 'Alta' sobre oidE = 1 ('Bueno') -> entra al ELSE principal, disponibilidad = FALSE (0)
INSERT INTO incidencias (descripcionDesperfecto, gravedad, oidP) VALUES
('Páginas arrancadas', 'Alta', 3);

-- Comprobación
SELECT oidE, codigo, estadoConservacion, disponibilidad
FROM ejemplares
WHERE oidE IN (1, 2, 7, 9, 12)
ORDER BY oidE;

-- =====================================================================
-- 4. PRUEBAS PARA tPrestamosBiRn03 (RN-03: Máximo 2 libros de lectura activos)
-- =====================================================================

#INSERT INTO prestamos (oidP, fechaInicio, fechaLimite, fechaDevolucion, dni, oidE) VALUES
#(15, '2026-9-27', '2026-12-12', NULL, '40679852K', 7);

-- =====================================================================
-- 5. PRUEBAS PARA RN-06: Código de ejemplar único
-- =====================================================================

-- El código 1 ya pertenece al ejemplar 1 (Jojolion). El UNIQUE evita que se inserte.
#INSERT INTO ejemplares (codigo, estadoConservacion, disponibilidad, oidL)
#VALUES (1, 'Perfecto', TRUE, 11);

