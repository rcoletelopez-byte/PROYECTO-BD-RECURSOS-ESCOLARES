USE sigre;

-- -----------------------------------------------------------------------------
-- 1. VISTAS Y CONSULTAS DEL MÓDULO DE BIBLIOTECA
-- -----------------------------------------------------------------------------

-- CONSULTA 1: Vista general de actividad de alumnos en biblioteca (préstamos, incidencias y reservas)
SELECT a.dni,
       a.nombre,
       a.apellidos,
       lp.titulo AS libroPrestado,
       e.codigo AS codigoEjemplar,
       p.fechaInicio,
       p.fechaLimite,
       p.fechaDevolucion,
       i.descripcionDesperfecto,
       i.gravedad,
       lr.titulo AS libroReservado,
       r.ordenPrioridad,
       r.estadoReserva
FROM alumnos a
LEFT JOIN prestamos p ON a.dni = p.dni
LEFT JOIN ejemplares e ON p.oidE = e.oidE
LEFT JOIN libros lp ON e.oidL = lp.oidL
LEFT JOIN incidencias i ON p.oidP = i.oidP
LEFT JOIN reservas r ON a.dni = r.dni
LEFT JOIN libros lr ON r.oidL = lr.oidL;

-- CONSULTA 2 (RC-02.5): Listado de préstamos activos y detección de retrasos con días de demora
SELECT a.dni,
       CONCAT(a.nombre, ' ', a.apellidos) AS alumno,
       l.titulo,
       e.codigo AS codigoEjemplar,
       p.fechaInicio,
       p.fechaLimite,
       (p.fechaLimite < CURDATE()) AS fueraDePlazo,
       GREATEST(DATEDIFF(CURDATE(), p.fechaLimite), 0) AS diasDemora
FROM alumnos a
JOIN prestamos p ON a.dni = p.dni
JOIN ejemplares e ON p.oidE = e.oidE
JOIN libros l ON l.oidL = e.oidL
WHERE p.fechaDevolucion IS NULL
ORDER BY diasDemora DESC, p.fechaLimite ASC;

-- CONSULTA 3 (RC-02.6): Listado de estado del catálogo bibliográfico (disponibilidad y estado)
SELECT l.oidL,
       l.titulo,
       l.editorial,
       l.genero,
       l.esLecturaObligatoria,
       COUNT(e.oidE) AS totalEjemplares,
       SUM(e.disponibilidad = TRUE) AS ejemplaresDisponibles,
       SUM(e.estadoConservacion IN ('Malo', 'Muy malo')) AS ejemplaresDeteriorados
FROM libros l
LEFT JOIN ejemplares e ON l.oidL = e.oidL
GROUP BY l.oidL, l.titulo, l.editorial, l.genero, l.esLecturaObligatoria
ORDER BY l.titulo ASC;

-- CONSULTA 4 (RC-02.6 / RN-02): Informe de ejemplares deteriorados/retirados y último alumno responsable
CALL pEjemplaresRetirados();


-- =============================================================================
-- 2. PRUEBAS DE REGLAS DE NEGOCIO (DESCOMENTAR UNA A UNA PARA PROBAR)
-- =============================================================================

-- 1. RN-01 (trgPrestamosVencidos): Juan ('77975237R') tiene el préstamo 3 vencido desde el 2026-10-30 -> ERROR 45000
-- INSERT INTO prestamos (fechaInicio, fechaLimite, fechaDevolucion, dni, oidE)
-- VALUES ('2026-11-02', '2026-11-16', NULL, '77975237R', 15);

-- 2. RN-02 (trgIncidenciaEjemplares):
-- Caso A: Gravedad 'Media' sobre oidE = 4 ('Malo', préstamo 9) -> pasa a 'Muy malo' y disponibilidad = FALSE
-- INSERT INTO incidencias (descripcionDesperfecto, gravedad, oidP) VALUES ('Páginas pintadas', 'Media', 9);
-- Caso B: Gravedad 'Alta' sobre oidE = 13 ('Muy bueno', préstamo 11) -> pasa a 'Muy malo' y disponibilidad = FALSE
-- INSERT INTO incidencias (descripcionDesperfecto, gravedad, oidP) VALUES ('Páginas arrancadas', 'Alta', 11);
-- Comprobación del cambio de estado y disponibilidad:
-- SELECT oidE, codigo, estadoConservacion, disponibilidad FROM ejemplares WHERE oidE IN (4, 13);

-- 3. RN-03 (trgLimitePrestamos): Sara ('40679852K') ya tiene 2 préstamos activos no obligatorios (oidE 6 y 10) -> ERROR 45000
-- INSERT INTO prestamos (fechaInicio, fechaLimite, fechaDevolucion, dni, oidE)
-- VALUES ('2026-11-02', '2026-11-16', NULL, '40679852K', 7);

-- 4. RN-06 (Restricción UNIQUE en codigo): El código 1 ya pertenece a oidE = 1 -> ERROR 1062
-- INSERT INTO ejemplares (codigo, estadoConservacion, disponibilidad, oidL)
-- VALUES (1, 'Muy bueno', TRUE, 11);

-- 5. RC-02.4 (trgOrdenPrioridadReserva): Nueva reserva sobre 'Matilda' (oidL = 2) -> asigna ordenPrioridad = 4
-- INSERT INTO reservas (fechaSolicitud, ordenPrioridad, estadoReserva, dni, oidL)
-- VALUES ('2026-11-22', 0, 'Pendiente', '19283746Q', 2);
-- SELECT * FROM reservas WHERE oidL = 2 ORDER BY ordenPrioridad;