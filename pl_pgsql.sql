-- Vistas 
-- Vista 1: vista_anuncios_activos
-- Que hace: Une las tablas ANUNCIO, PELICULA y USUARIO para 
-- mostrar los anuncios que estan activos con el nombre de la 
-- pelicula, su precio y el dueño. Evita tener que escribir JOINs 
-- complejos cada vez que la interfaz grafica necesite mostrar el catalogo activo.


CREATE VIEW vista_anuncios_activos AS
SELECT 
    ANUNCIO.id AS id_anuncio,
    PELICULA.nombre AS nombre_pelicula,
    PELICULA.precio,
    USUARIO.nombre AS nombre_propietario,
    ANUNCIO.fecha_publicacion
FROM ANUNCIO
JOIN PELICULA ON ANUNCIO.id_pelicula = PELICULA.id
JOIN USUARIO ON PELICULA.id_usuario = USUARIO.id
WHERE ANUNCIO.activo = TRUE;


-- Vista 2: vista_resumen_reservas
-- Que hace: Une RESERVA, USUARIO y PELICULA para listar las reservas del 
-- sistema con el nombre del cliente y del producto reservado. Facilita el 
-- control de las ventas y alquileres a los administradores desde un unico lugar.


CREATE VIEW vista_resumen_reservas AS
SELECT 
    RESERVA.id AS id_reserva,
    USUARIO.nombre AS nombre_cliente,
    PELICULA.nombre AS nombre_producto,
    RESERVA.fecha_inicio,
    RESERVA.fecha_fin,
    RESERVA.estado AS reserva_confirmada
FROM RESERVA
JOIN USUARIO ON RESERVA.id_usuario = USUARIO.id
JOIN PELICULA ON RESERVA.id_pelicula = PELICULA.id;



-- Funciones y Cursores
-- Funcion 1: calcular_total_reserva
-- Que hace: Recibe el ID de una reserva, calcula la diferencia de dias 
-- entre la entrada y la salida, busca el precio del producto y devuelve el coste total.

CREATE OR REPLACE FUNCTION calcular_total_reserva(p_id_reserva NUMERIC)
RETURNS NUMERIC AS $$
DECLARE
    v_dias INT;
    v_precio_por_dia NUMERIC;
    v_total NUMERIC;
BEGIN
    SELECT (RESERVA.fecha_fin - RESERVA.fecha_inicio) INTO v_dias FROM RESERVA WHERE RESERVA.id = p_id_reserva;
    SELECT PELICULA.precio INTO v_precio_por_dia FROM RESERVA JOIN PELICULA ON RESERVA.id_pelicula = PELICULA.id WHERE RESERVA.id = p_id_reserva;
    v_total := v_dias * v_precio_por_dia;
    RETURN v_total;
END;
$$ LANGUAGE plpgsql;



-- Funcion 2: contar_anuncios_usuario
-- Que hace: Recibe el ID de un usuario y devuelve cuantos 
-- anuncios activos tiene publicados en la plataforma.

CREATE OR REPLACE FUNCTION contar_anuncios_usuario(p_id_usuario NUMERIC)
RETURNS INT AS $$
DECLARE
    v_cantidad INT;
BEGIN
    SELECT COUNT(*) INTO v_cantidad 
    FROM ANUNCIO
    WHERE ANUNCIO.id_usuario = p_id_usuario AND ANUNCIO.activo = TRUE;
    
    RETURN v_cantidad;
END;
$$ LANGUAGE plpgsql;



-- Funcion 3: dar_de_baja_usuario
-- Que hace: Recibe el ID de un usuario y actualiza 
-- automaticamente su estado a 'INACTIVO'.

CREATE OR REPLACE FUNCTION dar_de_baja_usuario(p_id_usuario NUMERIC)
RETURNS VOID AS $$
BEGIN
    UPDATE USUARIO SET estado = 'INACTIVO' WHERE USUARIO.id = p_id_usuario;
END;
$$ LANGUAGE plpgsql;


-- Funcion 4: aplicar_descuento_peliculas_caras (Con Cursor)
-- Que hace: Utiliza un cursor obligatorio para recorrer, fila a fila, todas las 
-- peliculas cuyo precio supera los 50e y aplicarles un descuento del 10%.

CREATE OR REPLACE FUNCTION aplicar_descuento_peliculas_caras()
RETURNS INT AS $$
DECLARE
    cur_peliculas CURSOR FOR SELECT PELICULA.id, PELICULA.precio FROM PELICULA WHERE PELICULA.precio > 50;
    v_reg RECORD;
    v_contador INT := 0;
BEGIN
    OPEN cur_peliculas;
    LOOP
        FETCH cur_peliculas INTO v_reg;
        EXIT WHEN NOT FOUND;
        
        UPDATE PELICULA SET precio = v_reg.precio * 0.90 WHERE PELICULA.id = v_reg.id;
        v_contador := v_contador + 1;
    END LOOP;
    CLOSE cur_peliculas;
    RETURN v_contador;
END;
$$ LANGUAGE plpgsql;



--Triggers
-- Trigger 1: Global (Validacion de precio)
-- Que hace: Bloquea la operacion (BEFORE INSERT OR UPDATE) si intentas poner 
-- un precio menor o igual a 0 en una pelicula, lanzando una excepcion.

CREATE OR REPLACE FUNCTION tg_validar_precio_pelicula()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.precio <= 0 THEN
        RAISE EXCEPTION 'El precio debe ser mayor que 0.';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_validar_precio
BEFORE INSERT OR UPDATE ON PELICULA
FOR EACH ROW
EXECUTE FUNCTION tg_validar_precio_pelicula();


-- Trigger 2: Global (Proteccion de borrado)
-- Que hace: Impide que se elimine un registro de 
-- la tabla USUARIO si su estado actual es 'ACTIVO'.

CREATE OR REPLACE FUNCTION tg_proteger_usuarios_activos()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.estado = 'ACTIVO' THEN
        RAISE EXCEPTION 'No se puede borrar un usuario activo. Cambia su estado primero.';
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_proteger_borrado_usuarios
BEFORE DELETE ON USUARIO
FOR EACH ROW
EXECUTE FUNCTION tg_proteger_usuarios_activos();


-- Trigger 3: Por fila / Automatizacion (Desactivar anuncio)
-- Que hace: Cuando un cliente realiza una reserva (AFTER INSERT ON RESERVA), 
-- el disparador cambia automaticamente el estado del anuncio de esa pelicula a FALSE (inactivo).

CREATE OR REPLACE FUNCTION tg_desactivar_anuncio_por_reserva()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE ANUNCIO SET activo = FALSE WHERE ANUNCIO.id_pelicula = NEW.id_pelicula;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_desactivar_anuncio
AFTER INSERT ON RESERVA
FOR EACH ROW
EXECUTE FUNCTION tg_desactivar_anuncio_por_reserva();


-- Trigger 4: Por fila / Automatizacion (Asignacion de rol)
-- Que hace: Al insertar un nuevo registro en USUARIO, si su rol asignado es 'COMUN', 
-- el trigger realiza un INSERT automatico en la tabla hija USUARIO_COMUN.

CREATE OR REPLACE FUNCTION tg_auto_insertar_usuario_comun()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.rol = 'COMUN' THEN
        INSERT INTO USUARIO_COMUN (id_usuario_comun, permisos_admin) VALUES (NEW.id, FALSE);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_auto_usuario_comun    
AFTER INSERT ON USUARIO
FOR EACH ROW
EXECUTE FUNCTION tg_auto_insertar_usuario_comun();