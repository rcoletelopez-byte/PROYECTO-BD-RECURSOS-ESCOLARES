# Sistema de Gestión Integral de Recursos Escolares

Proyecto de Bases de Datos desarrollado para el CEIP Virgen del Rocío de Camas, Sevilla.
La base de datos centraliza la gestión de la biblioteca, el inventario y el comedor escolar.

Curso: 2026/27

## Objetivo del proyecto

El colegio llevaba el control de sus recursos en papel y hojas de cálculo separadas.
La base de datos busca organizar esa información en una sola base relacional y automatizar
las comprobaciones habituales:

- Registro y devolución de libros.
- Control de ejemplares, incidencias y reservas.
- Gestión de artículos, proveedores, pedidos y movimientos de stock.
- Registro de asistencia y restricciones alimentarias en el comedor.

## Requisitos

- MariaDB o MySQL compatible con procedimientos almacenados, triggers, vistas y `CHECK`.
- Un cliente SQL como MariaDB CLI, MySQL Workbench o DBeaver.
- Permisos suficientes para crear una base de datos y sus objetos.

## Instalación y ejecución

Para crear la versión unificada del proyecto, ejecuta los scripts en este orden:

1. `crear_database.sql`
2. `poblar_database.sql`

`crear_database.sql` crea la base de datos `sigre`, las tablas comunes y de los tres módulos,
los triggers y los procedimientos almacenados.

`poblar_database.sql` añade los datos de prueba de alumnos, libros, ejemplares, préstamos,
menús, asistencias, artículos, proveedores y movimientos.

También se pueden ejecutar los scripts individuales de cada módulo:

- `biblioteca.sql`
- `inventario.sql`
- `Comedor.sql`

Estos archivos preparan una versión independiente del módulo correspondiente.

## Contenido de la base de datos

### Comedor

Guarda el alumnado, sus alergias e intolerancias, los menús normales y especiales y las
asistencias diarias.

El procedimiento `pValidarAsistencia` y los triggers asociados impiden registrar como
asistente a un alumno con restricciones si no se ha confirmado su ficha o si el menú asignado
no es especial. También evitan asignar dos menús al mismo alumno el mismo día.

La vista `vMenuDeCadaDia` relaciona los menús normal y especial de cada fecha.

### Biblioteca

La información se organiza en libros, ejemplares físicos, préstamos, incidencias y reservas.
El sistema controla:

- Préstamos vencidos.
- Máximo de dos libros de lectura activos por alumno.
- Libros obligatorios excluidos de ese límite.
- Estado de conservación y disponibilidad de cada ejemplar.
- Incidencias asociadas al último préstamo responsable.
- Orden de prioridad de las reservas.

Los procedimientos y consultas permiten localizar préstamos fuera de plazo, ejemplares
deteriorados y retirados, y el historial de incidencias.

### Inventario

Los artículos quedan clasificados por categoría y ubicación. Los movimientos de stock
permiten registrar entradas, salidas, transferencias y bajas.

Los proveedores y pedidos están relacionados con los artículos comprados. Los triggers
impiden consumir más unidades de las disponibles, actualizan el stock y cambian el estado
del artículo a `Sin Unidades` o `Requiere Reposicion` cuando corresponde.

El procedimiento `pRecalcularStock` compara el stock guardado con el histórico de movimientos
y corrige posibles diferencias.

## Consultas y pruebas

Los archivos de consultas incluyen informes del proyecto y casos de prueba comentados.
Para ejecutarlos hay que seleccionar las consultas o descomentar una prueba cada vez:

- `consultas_triggers_biblioteca.sql`: actividad bibliotecaria, préstamos vencidos,
  estado del catálogo y pruebas de las reglas RN-01, RN-02, RN-03 y RN-06.
- `consultas_biblioteca.sql`: vista general, días de préstamo, ejemplares retirados
  y alumnos con incidencias.
- `consultas_triggers_inventario.sql`: reposición, inventario por ubicación,
  proveedores, pedidos e integridad del stock.
- `consultas_triggers_comedor.sql`: restricciones alimentarias, menús, asistencia
  y pruebas de constraints y triggers.
- `Consultas Comedor.sql`: versión de consultas básicas del módulo de comedor.

Las pruebas están preparadas para comprobar tanto valores incorrectos como el bloqueo de
operaciones que vulneran una regla de negocio.

## Reglas principales

- RN-01: un alumno con préstamos vencidos no puede hacer uno nuevo.
- RN-02: una incidencia grave o sobre un ejemplar deteriorado lo deja retirado.
- RN-03: un alumno no puede tener más de dos libros de lectura en préstamo a la vez.
- RN-04: el stock igual o inferior al mínimo activa la reposición.
- RN-05: las restricciones alimentarias requieren confirmar la ficha y usar menú especial.
- RN-06: cada ejemplar tiene un código único.

## Archivos del proyecto

- `crear_database.sql`: esquema unificado, restricciones, triggers y procedimientos.
- `poblar_database.sql`: datos de ejemplo para probar los tres módulos.
- `biblioteca.sql`: creación independiente del módulo de biblioteca.
- `inventario.sql`: creación independiente del módulo de inventario.
- `Comedor.sql`: creación independiente del módulo de comedor.
- `consultas_biblioteca.sql`: consultas y función o procedimiento de biblioteca.
- `consultas_triggers_biblioteca.sql`: informes y pruebas de biblioteca.
- `consultas_triggers_inventario.sql`: informes y pruebas de inventario.
- `consultas_triggers_comedor.sql`: informes y pruebas de comedor.
- `Consultas Comedor.sql`: consultas básicas adicionales del comedor.

## Diseño

El modelo relacional está desarrollado en tercera forma normal. Las claves ajenas conservan
las relaciones entre alumnos, préstamos, ejemplares, reservas, menús, asistencias, artículos,
proveedores y pedidos.

La jerarquía de menús se ha representado en una sola tabla `menus`, con el campo `clase`
como discriminante. Así, cada fila corresponde a un menú normal o especial y las asistencias
mantienen una única relación con la tabla de menús.

## Equipo

- Eduardo Caracuel Botija
- Rocío Colete López
- Inés Dávila Herrero
- Juan Luis Pavón Bejarano
- Marcos Pérez Alonso