USE sigre;

-- -----------------------------------------------------------------------------
-- 1. VISTAS Y CONSULTAS DEL MÓDULO DE COMEDOR
-- -----------------------------------------------------------------------------

-- CONSULTA 1 (RC-04.2): Alumnos con alergias o intolerancias alimentarias activas
SELECT a.dni, a.nombre, a.apellidos
FROM (
    SELECT dni FROM alergias
    WHERE huevo = TRUE OR lacteos = TRUE OR frutosSecos = TRUE OR pescado = TRUE
    UNION
    SELECT dni FROM intolerancias
    WHERE lactosa = TRUE OR gluten = TRUE OR fructosa = TRUE
) ar
JOIN alumnos a ON ar.dni = a.dni;

-- CONSULTA 2 (RC-04.3): Vista comparativa de menús Normal y Especial de cada día
CREATE OR REPLACE VIEW vMenuDeCadaDia AS
SELECT m1.fecha,
       m1.primerPlato,
       m1.segundoPlato,
       m2.primerPlatoEspecial,
       m2.segundoPlatoEspecial,
       m1.postre
FROM menus m1
JOIN menus m2 ON m1.fecha = m2.fecha
WHERE m1.clase = 'Normal' AND m2.clase = 'Especial';

-- CONSULTA 3 (RC-04.3): Menús de cada día en una franja de tiempo usando la vista
SELECT *
FROM vMenuDeCadaDia
WHERE fecha BETWEEN '2026-11-16' AND '2026-11-20';

-- CONSULTA 4 (RC-04.1): Total de días asistidos al comedor por cada alumno
SELECT a.dni,
       a.nombre,
       a.apellidos,
       COALESCE(SUM(asi.asiste), 0) AS diasAsistido
FROM alumnos a
LEFT JOIN asistencias asi ON a.dni = asi.dni
GROUP BY a.dni, a.nombre, a.apellidos
ORDER BY diasAsistido DESC;

-- CONSULTA 5: Menú/servicio con mayor número de comensales asistentes
SELECT m.fecha, m.clase, COUNT(*) AS asistentes
FROM asistencias a
JOIN menus m ON a.oidM = m.oidM
WHERE a.asiste = TRUE
GROUP BY m.oidM, m.fecha, m.clase
HAVING COUNT(*) >= ALL (
    SELECT COUNT(*)
    FROM asistencias asi
    WHERE asi.asiste = TRUE
    GROUP BY asi.oidM
);


-- =============================================================================
-- 2. PRUEBAS DE ERROR: CONSTRAINTS Y TRIGGERS (DESCOMENTAR UNA A UNA)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- A) PRUEBAS DE CONSTRAINTS DE TABLAS
-- -----------------------------------------------------------------------------

-- 1. PRIMARY KEY duplicada en alumnos (ERROR 1062: Duplicate entry)
-- INSERT INTO alumnos (dni, nombre, apellidos, curso, comedor) VALUES ('12345678A', 'Repetido', 'Test', 1, TRUE);

-- 2. CHECK curso fuera de rango 1..6 en alumnos (ERROR 4025: chkCursoAlumno failed)
-- INSERT INTO alumnos (dni, nombre, apellidos, curso, comedor) VALUES ('99999999Z', 'Carlos', 'Fuera Rango', 7, TRUE);

-- 3. NOT NULL en nombre de alumnos (ERROR 1048: Column 'nombre' cannot be null)
-- INSERT INTO alumnos (dni, nombre, apellidos, curso, comedor) VALUES ('88888888Y', NULL, 'Sin Nombre', 2, TRUE);

-- 4. UNIQUE (fecha, clase) en menus: ya existe menú 'Normal' el 2026-11-02 (ERROR 1062)
-- INSERT INTO menus (fecha, clase, postre, primerPlato, segundoPlato) VALUES ('2026-11-02', 'Normal', 'Pera', 'Sopa', 'Pollo');

-- 5. CHECK chkPlatosMenuSegunClase: menú 'Normal' con platos especiales rellenos (ERROR 4025)
-- INSERT INTO menus (fecha, clase, postre, primerPlato, segundoPlato, primerPlatoEspecial) VALUES ('2026-12-01', 'Normal', 'Pera', 'Sopa', 'Pollo', 'Puré');

-- 6. CHECK chkPlatosMenuSegunClase: menú 'Especial' sin platos especiales (ERROR 4025)
-- INSERT INTO menus (fecha, clase, postre, primerPlato, segundoPlato) VALUES ('2026-12-02', 'Especial', 'Pera', 'Sopa', 'Pollo');

-- 7. FOREIGN KEY fkIntoleranciaAlumno: DNI inexistente en alumnos (ERROR 1452)
-- INSERT INTO intolerancias (lactosa, gluten, fructosa, dni) VALUES (TRUE, FALSE, FALSE, '00000000X');

-- 8. UNIQUE uqDniIntolerancia: alumno que ya tiene registro en intolerancias (ERROR 1062)
-- INSERT INTO intolerancias (lactosa, gluten, fructosa, dni) VALUES (FALSE, TRUE, FALSE, '12345678A');

-- 9. FOREIGN KEY fkAlergiaAlumno: DNI inexistente en alumnos (ERROR 1452)
-- INSERT INTO alergias (huevo, lacteos, frutosSecos, pescado, dni) VALUES (TRUE, FALSE, FALSE, FALSE, '00000000X');

-- 10. UNIQUE uqDniAlergia: alumno que ya tiene registro en alergias (ERROR 1062)
-- INSERT INTO alergias (huevo, lacteos, frutosSecos, pescado, dni) VALUES (FALSE, FALSE, TRUE, FALSE, '39482015L');

-- 11. FOREIGN KEY fkAsistenciaAlumno: DNI inexistente en alumnos (ERROR 1452)
-- INSERT INTO asistencias (asiste, fichaConfirmada, dni, oidM) VALUES (TRUE, FALSE, '00000000X', 1);

-- 12. FOREIGN KEY fkAsistenciaMenus: oidM inexistente en menus (ERROR 1452)
-- INSERT INTO asistencias (asiste, fichaConfirmada, dni, oidM) VALUES (TRUE, FALSE, '56789012E', 999);

-- 13. UNIQUE uqAsistenciaAlumnoMenu: mismo alumno y mismo oidM exacto (ERROR 1062)
-- INSERT INTO asistencias (asiste, fichaConfirmada, dni, oidM) VALUES (TRUE, FALSE, '56789012E', 3);


-- -----------------------------------------------------------------------------
-- B) PRUEBAS DE TRIGGERS (trgValidarAsistenciaInsert y trgValidarAsistenciaUpdate)
-- -----------------------------------------------------------------------------

-- 14. TRIGGER INSERT - Regla RN-05 (Alergia sin confirmar ficha):
-- Mateo ('23456789B', gluten + huevo) asiste el 20/11 (oidM=12 Especial) con fichaConfirmada = FALSE -> ERROR 45000
-- INSERT INTO asistencias (asiste, fichaConfirmada, dni, oidM) VALUES (TRUE, FALSE, '23456789B', 12);

-- 15. TRIGGER INSERT - Regla RN-05 (Intolerancia sin confirmar ficha):
-- Álvaro ('67890123F', fructosa) asiste el 20/11 (oidM=12 Especial) con fichaConfirmada = FALSE -> ERROR 45000
-- INSERT INTO asistencias (asiste, fichaConfirmada, dni, oidM) VALUES (TRUE, FALSE, '67890123F', 12);

-- 16. TRIGGER INSERT - Menú incorrecto para alumno con restricciones:
-- Mateo ('23456789B') con fichaConfirmada = TRUE pero asignado al menú Normal (oidM=11) -> ERROR 45000
-- INSERT INTO asistencias (asiste, fichaConfirmada, dni, oidM) VALUES (TRUE, TRUE, '23456789B', 11);

-- 17. TRIGGER INSERT - Doble menú en la misma fecha:
-- Daniela ('56789012E') ya tiene menú Normal (oidM=3) el 16/11; se intenta darle el Especial (oidM=4) -> ERROR 45000
-- INSERT INTO asistencias (asiste, fichaConfirmada, dni, oidM) VALUES (TRUE, FALSE, '56789012E', 4);

-- 18. TRIGGER UPDATE - Pasar lista (asiste FALSE -> TRUE) sin confirmar ficha:
-- Sofía ('34567890C', alérgica/intolerante) tenía asiste=FALSE y fichaConfirmada=FALSE el 16/11 (oidM=4) -> ERROR 45000
-- UPDATE asistencias SET asiste = TRUE WHERE dni = '34567890C' AND oidM = 4;

-- 19. TRIGGER UPDATE - Cambiar a menú Normal a una alumna con alergia que asiste:
-- Carmen ('39482015L') asiste el 02/11 con oidM=2 (Especial); se intenta cambiar su oidM a 1 (Normal) -> ERROR 45000
-- UPDATE asistencias SET oidM = 1 WHERE dni = '39482015L' AND oidM = 2;

-- 20. TRIGGER UPDATE - Cambiar la fecha/menú a un día donde la alumna ya tiene otro menú:
-- Daniela ('56789012E') asiste el 17/11 (oidM=5); se intenta cambiar al menú 4 (16/11, donde ya tiene oidM=3) -> ERROR 45000
-- UPDATE asistencias SET oidM = 4 WHERE dni = '56789012E' AND oidM = 5;