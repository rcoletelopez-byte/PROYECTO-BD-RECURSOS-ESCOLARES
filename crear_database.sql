DROP DATABASE IF EXISTS sigre;
CREATE DATABASE sigre CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sigre;

-- 1. BORRADO ORDENADO DE PROCEDIMIENTOS Y TABLAS EXISTENTES

DROP PROCEDURE IF EXISTS pValidarAsistencia;
DROP PROCEDURE IF EXISTS pRecalcularStock;
DROP PROCEDURE IF EXISTS pEjemplaresRetirados;

-- Tablas Módulo Comedor
DROP TABLE IF EXISTS asistencias;
DROP TABLE IF EXISTS alergias;
DROP TABLE IF EXISTS intolerancias;
DROP TABLE IF EXISTS menus;

-- Tablas Módulo Biblioteca
DROP TABLE IF EXISTS reservas;
DROP TABLE IF EXISTS incidencias;
DROP TABLE IF EXISTS prestamos;
DROP TABLE IF EXISTS ejemplares;
DROP TABLE IF EXISTS libros;

-- Tablas Módulo Inventario
DROP TABLE IF EXISTS movimientosStock;
DROP TABLE IF EXISTS pedidosCompra;
DROP TABLE IF EXISTS proveedores;
DROP TABLE IF EXISTS articulos;

-- Tabla General Compartida
DROP TABLE IF EXISTS alumnos;


-- 2. CREACIÓN DE TABLAS


-- =========================
-- 2.1. TABLA COMPARTIDA
-- =========================
CREATE TABLE alumnos (
    dni CHAR(9) PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    apellidos VARCHAR(50) NOT NULL,
    curso TINYINT NOT NULL,
    comedor BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT chkCursoAlumno CHECK (curso BETWEEN 1 AND 6)
);

-- =========================
-- 2.2. MÓDULO DE COMEDOR
-- =========================
CREATE TABLE menus (
    oidM SMALLINT PRIMARY KEY AUTO_INCREMENT,
    fecha DATE NOT NULL,
    clase ENUM('Normal', 'Especial') NOT NULL,
    postre VARCHAR(50) NOT NULL,
    primerPlato VARCHAR(60),
    segundoPlato VARCHAR(60),
    primerPlatoEspecial VARCHAR(60),
    segundoPlatoEspecial VARCHAR(60),
    CONSTRAINT uqMenuClase UNIQUE (fecha, clase),
    CONSTRAINT chkPlatosMenuSegunClase CHECK (
        (clase = 'Normal'
            AND primerPlato IS NOT NULL AND segundoPlato IS NOT NULL
            AND primerPlatoEspecial IS NULL AND segundoPlatoEspecial IS NULL)
        OR
        (clase = 'Especial'
            AND primerPlatoEspecial IS NOT NULL AND segundoPlatoEspecial IS NOT NULL
            AND primerPlato IS NULL AND segundoPlato IS NULL)
    )
);

CREATE TABLE asistencias (
    oidAd SMALLINT PRIMARY KEY AUTO_INCREMENT,
    asiste BOOLEAN NOT NULL DEFAULT FALSE,
    fichaConfirmada BOOLEAN NOT NULL DEFAULT FALSE,
    dni CHAR(9) NOT NULL,
    oidM SMALLINT NOT NULL,
    CONSTRAINT fkAsistenciaAlumno FOREIGN KEY (dni)
        REFERENCES alumnos (dni) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fkAsistenciaMenus FOREIGN KEY (oidM)
        REFERENCES menus (oidM) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uqAsistenciaAlumnoMenu UNIQUE (dni, oidM)
);

CREATE TABLE intolerancias (
    oidIn SMALLINT PRIMARY KEY AUTO_INCREMENT,
    lactosa BOOLEAN NOT NULL DEFAULT FALSE,
    gluten BOOLEAN NOT NULL DEFAULT FALSE,
    fructosa BOOLEAN NOT NULL DEFAULT FALSE,
    dni CHAR(9) NOT NULL,
    CONSTRAINT fkIntoleranciaAlumno FOREIGN KEY (dni)
        REFERENCES alumnos (dni) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT uqDniIntolerancia UNIQUE (dni)
);

CREATE TABLE alergias (
    oidAle SMALLINT PRIMARY KEY AUTO_INCREMENT,
    huevo BOOLEAN NOT NULL DEFAULT FALSE,
    lacteos BOOLEAN NOT NULL DEFAULT FALSE,
    frutosSecos BOOLEAN NOT NULL DEFAULT FALSE,
    pescado BOOLEAN NOT NULL DEFAULT FALSE,
    dni CHAR(9) NOT NULL,
    CONSTRAINT fkAlergiaAlumno FOREIGN KEY (dni)
        REFERENCES alumnos (dni) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT uqDniAlergia UNIQUE (dni)
);

-- =========================
-- 2.3. MÓDULO DE INVENTARIO
-- =========================
CREATE TABLE articulos (
    oidAr SMALLINT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(60) NOT NULL UNIQUE,
    categoria ENUM('Aula', 'Deporte', 'Fiestas', 'Laboratorio') NOT NULL,
    stockActual INT NOT NULL DEFAULT 0,
    stockMinimo INT NOT NULL,
    ubicacion VARCHAR(40) NOT NULL,
    estadoArticulo ENUM('Requiere Reposicion', 'Cantidad Adecuada', 'Sin Unidades') NOT NULL DEFAULT 'Sin Unidades',
    CONSTRAINT chkStockActualPositivo CHECK (stockActual >= 0),
    CONSTRAINT chkStockMinimoPositivo CHECK (stockMinimo >= 0),
    CONSTRAINT chkEstadoAdecuadoStock CHECK (
        (stockActual = 0 AND estadoArticulo = 'Sin Unidades')
        OR (stockActual > 0 AND stockActual <= stockMinimo AND estadoArticulo = 'Requiere Reposicion')
        OR (stockActual > stockMinimo AND estadoArticulo = 'Cantidad Adecuada')
    )
);

CREATE TABLE movimientosStock (
    oidMs INT PRIMARY KEY AUTO_INCREMENT,
    fecha DATE NOT NULL,
    tipoMvto ENUM('Entrada', 'Salida', 'Transferencia', 'Baja') NOT NULL,
    cantidad INT NOT NULL,
    motivo VARCHAR(80) NOT NULL,
    oidAr SMALLINT NOT NULL,
    CONSTRAINT chkCantidadPositiva CHECK (cantidad > 0),
    CONSTRAINT fkMovimientoArticulo FOREIGN KEY (oidAr)
        REFERENCES articulos (oidAr) ON UPDATE CASCADE
);

CREATE TABLE proveedores (
    oidPr SMALLINT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(60) NOT NULL UNIQUE,
    telefono VARCHAR(15),
    email VARCHAR(60)
);

CREATE TABLE pedidosCompra (
    oidPc INT PRIMARY KEY AUTO_INCREMENT,
    fechaPedido DATE NOT NULL,
    unidades INT NOT NULL,
    precio DECIMAL(8,2) NOT NULL, -- importe total del pedido
    oidAr SMALLINT NOT NULL,
    oidPr SMALLINT NOT NULL,
    CONSTRAINT chkUnidadesPositivas CHECK (unidades > 0),
    CONSTRAINT chkPrecioPositivo CHECK (precio >= 0),
    CONSTRAINT fkPedidoArticulo FOREIGN KEY (oidAr)
        REFERENCES articulos (oidAr) ON UPDATE CASCADE,
    CONSTRAINT fkPedidoProveedor FOREIGN KEY (oidPr)
        REFERENCES proveedores (oidPr) ON UPDATE CASCADE
);

-- =========================
-- 2.4. MÓDULO DE BIBLIOTECA
-- =========================
CREATE TABLE libros (
    oidL SMALLINT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(60) NOT NULL,
    editorial VARCHAR(40) NOT NULL,
    genero VARCHAR(30),
    esLecturaObligatoria BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT uqLibroTituloEditorial UNIQUE (titulo, editorial)
);

CREATE TABLE ejemplares (
    oidE SMALLINT AUTO_INCREMENT PRIMARY KEY,
    codigo INT NOT NULL UNIQUE, -- RN-06: El código del ejemplar debe ser único
    estadoConservacion ENUM('Muy bueno', 'Bueno', 'Malo', 'Muy malo') NOT NULL,
    disponibilidad BOOLEAN NOT NULL DEFAULT TRUE,
    oidL SMALLINT NOT NULL,
    CONSTRAINT fkEjemplarLibro FOREIGN KEY (oidL)
        REFERENCES libros (oidL) ON UPDATE CASCADE
);

CREATE TABLE prestamos (
    oidP SMALLINT AUTO_INCREMENT PRIMARY KEY,
    fechaInicio DATE NOT NULL DEFAULT SYSDATE(),
    fechaLimite DATE NOT NULL,
    fechaDevolucion DATE DEFAULT NULL,
    dni CHAR(9) NOT NULL,
    oidE SMALLINT NOT NULL,
    CONSTRAINT fkPrestamoAlumno FOREIGN KEY (dni)
        REFERENCES alumnos (dni) ON UPDATE CASCADE,
    CONSTRAINT fkPrestamoEjemplar FOREIGN KEY (oidE)
        REFERENCES ejemplares (oidE) ON UPDATE CASCADE,
    CONSTRAINT uqPrestamoEjemplarFecha UNIQUE (oidE, fechaInicio),
    CONSTRAINT chkFechasValidasPrestamo CHECK (fechaInicio < fechaLimite)
);

CREATE TABLE incidencias (
    oidI SMALLINT AUTO_INCREMENT PRIMARY KEY,
    descripcionDesperfecto ENUM('Páginas pintadas', 'Páginas arrancadas', 'Libro mojado') NOT NULL,
    gravedad ENUM('Leve', 'Media', 'Alta') NOT NULL,
    oidP SMALLINT NOT NULL,
    CONSTRAINT fkIncidenciaPrestamo FOREIGN KEY (oidP)
        REFERENCES prestamos (oidP) ON UPDATE CASCADE
);

CREATE TABLE reservas (
    oidR SMALLINT AUTO_INCREMENT PRIMARY KEY,
    fechaSolicitud DATE NOT NULL DEFAULT SYSDATE(),
    ordenPrioridad INT NOT NULL,
    estadoReserva VARCHAR(30) NOT NULL,
    dni CHAR(9) NOT NULL,
    oidL SMALLINT NOT NULL,
    CONSTRAINT fkReservaAlumno FOREIGN KEY (dni)
        REFERENCES alumnos (dni) ON UPDATE CASCADE,
    CONSTRAINT fkReservaLibro FOREIGN KEY (oidL)
        REFERENCES libros (oidL) ON UPDATE CASCADE,
    CONSTRAINT uqReservaLibroPrioridad UNIQUE (oidL, ordenPrioridad),
    CONSTRAINT chkOrdenPositivo CHECK (ordenPrioridad >= 0)
);


-- -----------------------------------------------------------------------------
-- 3. TRIGGERS Y PROCEDIMIENTOS ALMACENADOS
-- -----------------------------------------------------------------------------

DELIMITER //

-- =============================================================================
-- 3.1. TRIGGERS Y PROCEDIMIENTO DEL MÓDULO DE COMEDOR
-- =============================================================================

-- RN-05: Valida que un alumno con alergias o intolerancias tenga confirmada
-- la ficha nutricional y tenga asignado un menú Especial (y único por fecha).
CREATE OR REPLACE PROCEDURE pValidarAsistencia(
    IN newAsiste BOOLEAN,
    IN newFichaConfirmada BOOLEAN,
    IN newDni CHAR(9),
    IN newOidAd SMALLINT,
    IN newOidM SMALLINT
)
BEGIN
    DECLARE newTieneRestriccion BOOLEAN DEFAULT FALSE;
    DECLARE newClase ENUM('Normal', 'Especial');
    DECLARE newFecha DATE;

    IF (newAsiste = TRUE) THEN
        IF EXISTS (
            SELECT 1 FROM alergias
            WHERE dni = newDni AND (huevo = TRUE OR lacteos = TRUE OR frutosSecos = TRUE OR pescado = TRUE)
        ) OR EXISTS (
            SELECT 1 FROM intolerancias
            WHERE dni = newDni AND (lactosa = TRUE OR gluten = TRUE OR fructosa = TRUE)
        ) THEN
            SET newTieneRestriccion = TRUE;
        END IF;
    END IF;

    SELECT clase, fecha INTO newClase, newFecha FROM menus WHERE oidM = newOidM;

    IF (newTieneRestriccion = TRUE AND newFichaConfirmada = FALSE) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-05: Debe confirmar la lectura de la ficha de alergias/intolerancias antes de validar la asistencia.';
    END IF;

    IF (newTieneRestriccion = TRUE AND newClase <> 'Especial') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-05: Un alumno con alergias o intolerancias debe tener asignado un menú Especial.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM asistencias a
        JOIN menus m ON a.oidM = m.oidM
        WHERE m.fecha = newFecha
          AND a.dni = newDni
          AND (newOidAd <> a.oidAd OR newOidAd IS NULL)
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: El alumno ya tiene un menú asignado para esa fecha.';
    END IF;
END //

CREATE OR REPLACE TRIGGER trgValidarAsistenciaInsert
BEFORE INSERT ON asistencias
FOR EACH ROW
BEGIN
    CALL pValidarAsistencia(NEW.asiste, NEW.fichaConfirmada, NEW.dni, NULL, NEW.oidM);
END //

CREATE OR REPLACE TRIGGER trgValidarAsistenciaUpdate
BEFORE UPDATE ON asistencias
FOR EACH ROW
BEGIN
    CALL pValidarAsistencia(NEW.asiste, NEW.fichaConfirmada, NEW.dni, NEW.oidAd, NEW.oidM);
END //


-- =============================================================================
-- 3.2. TRIGGERS Y PROCEDIMIENTO DEL MÓDULO DE INVENTARIO
-- =============================================================================

-- RC-03.2: No se puede sacar o dar de baja más stock del disponible
CREATE OR REPLACE TRIGGER trgMovimientosStockBi
BEFORE INSERT ON movimientosStock
FOR EACH ROW
BEGIN
    DECLARE vStockActual INT;

    SET @alertaStock = NULL;
    SET vStockActual = (SELECT stockActual FROM articulos WHERE oidAr = NEW.oidAr);

    IF (NEW.tipoMvto IN ('Salida', 'Baja') AND NEW.cantidad > vStockActual) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RC-03.2: Stock insuficiente para realizar el movimiento.';
    END IF;
END //

-- Aplica el movimiento al stock: Entrada suma; Salida y Baja restan; Transferencia no altera stock
CREATE OR REPLACE TRIGGER trgMovimientosStockAi
AFTER INSERT ON movimientosStock
FOR EACH ROW
BEGIN
    IF (NEW.tipoMvto = 'Entrada') THEN
        UPDATE articulos
        SET stockActual = stockActual + NEW.cantidad
        WHERE oidAr = NEW.oidAr;
    ELSEIF (NEW.tipoMvto IN ('Salida', 'Baja')) THEN
        UPDATE articulos
        SET stockActual = stockActual - NEW.cantidad
        WHERE oidAr = NEW.oidAr;
    END IF;
END //

-- RN-04: Recalcula el estado del artículo cuando cambia su stock o su mínimo
-- y deja en @alertaStock el aviso para Dirección.
CREATE OR REPLACE TRIGGER trgArticulosBu
BEFORE UPDATE ON articulos
FOR EACH ROW
BEGIN
    SET @alertaStock = NULL;

    IF (NEW.stockActual = 0) THEN
        SET NEW.estadoArticulo = 'Sin Unidades';
        IF (OLD.estadoArticulo <> 'Sin Unidades') THEN
            SET @alertaStock = CONCAT('SinStock: ', NEW.nombre, ' se ha quedado sin unidades');
        END IF;
    ELSEIF (NEW.stockActual <= NEW.stockMinimo) THEN
        SET NEW.estadoArticulo = 'Requiere Reposicion';
        IF (OLD.estadoArticulo <> 'Requiere Reposicion') THEN
            SET @alertaStock = CONCAT('StockBajo: ', NEW.nombre, ' requiere reposicion (quedan ',
                                      NEW.stockActual, ', minimo ', NEW.stockMinimo, ')');
        END IF;
    ELSE
        SET NEW.estadoArticulo = 'Cantidad Adecuada';
    END IF;
END //

-- Cursor de auditoría y reparación del stock a partir del histórico de movimientos
CREATE OR REPLACE PROCEDURE pRecalcularStock()
BEGIN
    DECLARE vOid SMALLINT;
    DECLARE vGuardado INT;
    DECLARE vReal INT;
    DECLARE vCorregidos INT DEFAULT 0;
    DECLARE vDone BOOLEAN DEFAULT FALSE;

    DECLARE curArticulos CURSOR FOR
        SELECT a.oidAr,
               a.stockActual,
               IFNULL(SUM(CASE m.tipoMvto
                            WHEN 'Entrada' THEN  m.cantidad
                            WHEN 'Salida'  THEN -m.cantidad
                            WHEN 'Baja'    THEN -m.cantidad
                            ELSE 0
                          END), 0)
        FROM articulos a
        LEFT JOIN movimientosStock m ON m.oidAr = a.oidAr
        GROUP BY a.oidAr, a.stockActual;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET vDone := TRUE;

    OPEN curArticulos;
    readLoop: LOOP
        FETCH curArticulos INTO vOid, vGuardado, vReal;
        IF vDone THEN
            LEAVE readLoop;
        END IF;

        IF (vGuardado <> vReal) THEN
            UPDATE articulos SET stockActual = vReal WHERE oidAr = vOid;
            SET vCorregidos = vCorregidos + 1;
        END IF;
    END LOOP;
    CLOSE curArticulos;

    SELECT vCorregidos AS articulosCorregidos;
END //


-- =============================================================================
-- 3.3. TRIGGERS Y PROCEDIMIENTO DEL MÓDULO DE BIBLIOTECA
-- =============================================================================

-- RN-01: Bloquea nuevos préstamos si el alumno tiene algún libro vencido sin devolver
CREATE OR REPLACE TRIGGER trgPrestamosVencidos
BEFORE INSERT ON prestamos
FOR EACH ROW
BEGIN
    IF (
        SELECT COUNT(*)
        FROM prestamos
        WHERE dni = NEW.dni
          AND fechaDevolucion IS NULL
          AND fechaLimite < NEW.fechaInicio
    ) > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-01: El alumno no puede tomar prestado un nuevo libro al tener préstamos vencidos sin devolver.';
    END IF;
END //

-- RN-03: Impide tener más de 2 libros de lectura no obligatoria en préstamo activo simultáneamente
CREATE OR REPLACE TRIGGER trgLimitePrestamos
BEFORE INSERT ON prestamos
FOR EACH ROW
BEGIN
    IF ((SELECT esLecturaObligatoria FROM ejemplares NATURAL JOIN libros WHERE oidE = NEW.oidE) IS FALSE) THEN
        IF ((
            SELECT COUNT(*)
            FROM prestamos
            NATURAL JOIN ejemplares
            NATURAL JOIN libros
            WHERE dni = NEW.dni
              AND fechaDevolucion IS NULL
              AND esLecturaObligatoria IS FALSE
        ) >= 2) THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error RN-03: Máximo 2 libros de lectura en préstamo activo simultáneamente.';
        END IF;
    END IF;
END //

-- RC-02.1: Al registrar un préstamo activo, el ejemplar pasa a no disponible
CREATE OR REPLACE TRIGGER trgPrestamoEjemplar
AFTER INSERT ON prestamos
FOR EACH ROW
BEGIN
    IF (NEW.fechaDevolucion IS NULL) THEN
        UPDATE ejemplares SET disponibilidad = FALSE WHERE oidE = NEW.oidE;
    END IF;
END //

-- RC-02.2: Al devolver un ejemplar, pasa a estar disponible (si no está inutilizado en 'Muy malo')
CREATE OR REPLACE TRIGGER trgDevolucionEjemplar
BEFORE UPDATE ON prestamos
FOR EACH ROW
BEGIN
    IF (OLD.fechaDevolucion IS NULL AND NEW.fechaDevolucion IS NOT NULL) THEN
        UPDATE ejemplares
        SET disponibilidad = TRUE
        WHERE oidE = NEW.oidE
          AND estadoConservacion <> 'Muy malo';
    END IF;
END //

-- RN-02: Actualiza el estado de conservación del ejemplar tras una incidencia
-- y lo retira (disponibilidad = FALSE) si estaba en mal estado o la incidencia es grave.
CREATE OR REPLACE TRIGGER trgIncidenciaEjemplares
BEFORE INSERT ON incidencias
FOR EACH ROW
BEGIN
    DECLARE ejemplarDanado ROW TYPE OF ejemplares;

    SELECT e.oidE, e.codigo, e.estadoConservacion, e.disponibilidad, e.oidL
    INTO ejemplarDanado
    FROM prestamos p
    JOIN ejemplares e ON p.oidE = e.oidE
    WHERE p.oidP = NEW.oidP;

    IF NEW.gravedad IN ('Leve', 'Media') THEN
        IF (ejemplarDanado.estadoConservacion IN ('Muy bueno', 'Bueno')) THEN
            UPDATE ejemplares
            SET estadoConservacion = 'Malo'
            WHERE oidE = ejemplarDanado.oidE;
        ELSE
            UPDATE ejemplares
            SET estadoConservacion = 'Muy malo', disponibilidad = FALSE
            WHERE oidE = ejemplarDanado.oidE;
        END IF;
    ELSE
        UPDATE ejemplares
        SET estadoConservacion = 'Muy malo', disponibilidad = FALSE
        WHERE oidE = ejemplarDanado.oidE;
    END IF;
END //

-- RC-02.4: Establece automáticamente el orden de prioridad en la lista de espera
CREATE OR REPLACE TRIGGER trgOrdenPrioridadReserva
BEFORE INSERT ON reservas
FOR EACH ROW
BEGIN
    DECLARE vMaxPrioridad INT DEFAULT 0;

    SELECT COALESCE(MAX(ordenPrioridad), 0)
    INTO vMaxPrioridad
    FROM reservas
    WHERE oidL = NEW.oidL;

    SET NEW.ordenPrioridad = vMaxPrioridad + 1;
END //

-- RC-02.6 / RN-02: Procedimiento que lista los ejemplares retirados/deteriorados
-- junto con el último alumno responsable de la incidencia registrada.
CREATE OR REPLACE PROCEDURE pEjemplaresRetirados()
BEGIN
    SELECT e.codigo AS codigoEjemplar,
           l.titulo,
           l.genero,
           e.estadoConservacion,
           a.dni AS dniAlumnoResponsable,
           CONCAT(a.nombre, ' ', a.apellidos) AS alumnoResponsable,
           i.descripcionDesperfecto AS descripcionIncidencia,
           i.gravedad
    FROM ejemplares e
    JOIN libros l ON e.oidL = l.oidL
    JOIN prestamos p ON e.oidE = p.oidE
    JOIN alumnos a ON a.dni = p.dni
    JOIN incidencias i ON i.oidP = p.oidP
    WHERE e.estadoConservacion IN ('Malo', 'Muy malo')
    ORDER BY e.codigo;
END //

DELIMITER ;

SET @alertaStock = NULL;