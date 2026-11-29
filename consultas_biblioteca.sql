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
-- Prestamos activos actuales
SELECT a.nombre, l.titulo, p.fechaLimite, (p.fechaLimite < CURDATE()) AS fuera_de_plazo 
FROM alumnos a JOIN prestamos p ON a.dni = p.dni 
JOIN ejemplares e ON p.oidE = e.oidE 
JOIN libros l ON l.oidL=e.oidL 
WHERE p.fechaDevolucion IS NULL;

-- Procedimiento para mostrar los ejemplares retirados y los últimos alumnos que deterioraron los libros
DELIMITER //
CREATE OR REPLACE PROCEDURE pEjemplaresRetirados () 
BEGIN
		SELECT codigo AS codigo_ejemplar, nombre AS nombre_incidente, titulo, genero, 
		i.descripcionDesperfecto AS descripcion_incidencia , i.gravedad
		FROM ejemplares e JOIN libros l ON e.oidL=l.oidL  
		JOIN prestamos p ON e.oidE=p.oidE
		JOIN alumnos a ON a.dni= p.dni 
		JOIN incidencias i ON i.oidP=p.oidP
		WHERE p.fechaDevolucion IS NULL AND e.disponibilidad IS FALSE
		ORDER BY codigo;
END //
DELIMITER ;

CALL pEjemplaresRetirados();
		
		

