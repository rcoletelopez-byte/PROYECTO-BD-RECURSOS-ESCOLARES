USE biblioteca;

-- Vista completa biblioteca
SELECT * FROM alumnos a
LEFT JOIN prestamos p ON a.dni = p.dni
LEFT JOIN ejemplares e ON p.oidE = e.oidE
LEFT JOIN libros lp ON e.oidL = lp.oidL
LEFT JOIN incidencias i ON p.oidP = i.oidP
LEFT JOIN reservas r ON a.dni = r.dni
LEFT JOIN libros lr ON r.oidL = lr.oidL;

-- Consultas biblioteca

-- Prestamos activos actuales y si estan ya fuera de plazo o no
SELECT a.nombre, apellidos, l.titulo, p.fechaLimite, (p.fechaLimite < CURDATE()) AS fuera_de_plazo 
FROM alumnos a JOIN prestamos p ON a.dni = p.dni 
JOIN ejemplares e ON p.oidE = e.oidE 
JOIN libros l ON l.oidL=e.oidL 
WHERE p.fechaDevolucion IS NULL;

-- Procedimiento para mostrar los ejemplares retirados y los últimos alumnos causantes de la retirada de los libros
DELIMITER //
CREATE OR REPLACE PROCEDURE pEjemplaresRetirados () 
BEGIN
		SELECT codigo AS codigo_ejemplar, titulo, genero, nombre AS alumno_causante, apellidos, curso, 
		i.descripcionDesperfecto AS descripcion_incidencia , i.gravedad, estadoConservacion
		FROM ejemplares e JOIN libros l ON e.oidL=l.oidL  
		JOIN prestamos p ON e.oidE=p.oidE
		JOIN alumnos a ON a.dni= p.dni 
		JOIN incidencias i ON i.oidP=p.oidP
		WHERE p.fechaDevolucion IS NOT NULL AND e.disponibilidad IS FALSE 
		AND NOT EXISTS (
          SELECT 1 FROM prestamos p_act WHERE p_act.oidE = e.oidE 
			 AND p_act.fechaDevolucion IS NULL) 
		ORDER BY codigo;
END //
DELIMITER ;

CALL pEjemplaresRetirados();


-- Funcion que devuelve los días de retraso o dias prestados de un libro en función de si se ha devuelto o no
DELIMITER //
CREATE OR REPLACE FUNCTION fDiasPrestado (p_oidP SMALLINT)
RETURNS INT
BEGIN 
	DECLARE fecha_inicio DATE;
	DECLARE fecha_fin  DATE;
	DECLARE numDias INT; 
	
	SELECT fechaInicio, COALESCE(fechaDevolucion, CURDATE())
   INTO fecha_inicio, fecha_fin
   FROM prestamos
   WHERE oidP = p_oidP;

    SET numDias = DATEDIFF(fecha_fin, fecha_inicio);
    RETURN numDias;
    
END //
DELIMITER ;

SELECT
    p.oidP,
    nombre,
    apellidos,
    l.titulo,
    fDiasPrestado(p.oidP) AS diasPrestados,
    fechaDevolucion IS NULL AS retrasado
FROM prestamos p
JOIN alumnos a ON p.dni = a.dni
JOIN ejemplares e ON p.oidE = e.oidE
JOIN libros l ON e.oidL = l.oidL
ORDER BY p.oidP;

-- Consulta agregada que muestra los alumnos con una o mas incidencias en sus prestamos
SELECT
    a.dni,
    nombre,
    apellidos,
    curso,
    COUNT(i.oidI) AS totalIncidencias,
    SUM(CASE WHEN i.gravedad = 'Alta' THEN 1 ELSE 0 END) AS incidenciasGraves
FROM alumnos a
JOIN prestamos p ON a.dni = p.dni
JOIN incidencias i ON p.oidP = i.oidP
GROUP BY a.dni
HAVING COUNT(i.oidI) >= 1
ORDER BY totalIncidencias DESC, incidenciasGraves DESC;
