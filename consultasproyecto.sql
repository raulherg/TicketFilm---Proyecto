1.Obtener los usuarios cuyo id sea mayor que la media de ids de todos los usuarios registrados.
SELECT *
FROM USUARIO
WHERE id > (SELECT AVG(id) FROM USUARIO);
2.Mostrar el rol y el número total de usuarios por rol, solo para aquellos roles que tengan más de 3 usuarios.
SELECT rol, COUNT(*) AS Total_Users
FROM USUARIO
GROUP BY rol
HAVING COUNT(*) > 3;
3.Listar los usuarios cuya fecha_registro sea posterior a la fecha de registro más antigua existente en la tabla USUARIO.
SELECT *
FROM USUARIO
WHERE fecha_registro > (SELECT MIN(fecha_registro) FROM USUARIOS);
4.Mostrar los administradores cuyo id_admin coincida con algún usuario que tenga el estado 'activo', usando una subconsulta.
SELECT *
FROM ADMIN
WHERE id_admin IN (SELECT id from USUARIO where estado = 'activo');
5.Obtener los usuarios comunes cuyo id_usuario_comun no aparezca entre los ids de los administradores.
SELECT *
FROM USUARIO
WHERE id NOT IN (SELECT id_admin FROM ADMIN);
6.Mostrar las películas cuyo precio sea mayor que el precio medio de todas las películas.
SELECT *
FROM PELICULA
WHERE precio > (SELECT AVG(precio) FROM PELICULA);
7.Obtener el estado de las películas y el precio máximo por cada estado, mostrando solo los estados cuyo precio máximo sea superior a 20.
SELECT estado, MAX(precio) AS Max_Price
FROM Peliculas
GROUP BY estado
HAVING MAX(precio) > 20;
8.Listar las películas cuya fecha_creacion sea igual a la más reciente registrada en la tabla PELICULA.
SELECT *
FROM PELICULA
WHERE fecha_creacion = (SELECT MAX(fecha_creacion) FROM PELICULA);
9.Mostrar las categorías cuyo id_admin corresponda a un administrador con permisos_admin en TRUE.
SELECT * 
FROM categorias 
WHERE id_admin IN (
    SELECT id_admin 
    FROM administradores 
    WHERE permisos_admin = TRUE
);
10.Mostrar el número total de anuncios activos e inactivos, agrupados por el campo activo.
SELECT activo, COUNT(*) as Total_Ads
FROM ANUNCIO
GROUP BY activo;
