#1, Alumnos con alergias o intolerancias
SELECT A.dni, A.nombre, A.apellidos 
FROM (
    SELECT dni FROM alergias 
    WHERE huevo = TRUE OR lacteos = TRUE OR frutosSecos = TRUE OR pescado = TRUE
    UNION 
    SELECT dni FROM intolerancias 
    WHERE lactosa = TRUE OR gluten = TRUE OR fructosa = TRUE
) AR
JOIN alumnos A ON AR.dni = A.dni;

#2, Menus de cada dia
CREATE OR REPLACE VIEW vMenuDeCadaDia AS
SELECT M1.fecha, M1.primerPlato, M1.segundoPlato, M2.primerPlatoEspecial, M2.segundoPlatoEspecial 
FROM menus M1
JOIN menus M2 ON M1.fecha = M2.fecha 
WHERE M1.clase = 'Normal' AND M2.clase = 'Especial';

#3, Menus de cada dia en una franja de tiempo, usando la vista de la consulta 2
SELECT * FROM vMenuDeCadaDia 
WHERE fecha BETWEEN '2026-11-16' AND '2026-11-20';

#4, Veces que asiste cada alumno
SELECT A.dni, A.nombre, A.apellidos, COALESCE(SUM(ASI.asiste), 0) AS dias_asistido 
FROM alumnos A 
LEFT JOIN asistencias ASI ON A.dni = ASI.dni
GROUP BY A.dni, A.nombre, A.apellidos 
ORDER BY dias_asistido DESC;

#5, El menu donde mas alumnos han asistido
SELECT M.fecha, M.clase, COUNT(*) AS asistentes 
FROM asistencias A 
JOIN menus M ON A.oidM = M.oidM
WHERE A.asiste = TRUE
GROUP BY M.oidM, M.fecha, M.clase
HAVING COUNT(*) >= ALL (
    SELECT COUNT(*) 
    FROM asistencias ASI 
    WHERE ASI.asiste = TRUE 
    GROUP BY ASI.oidM
);