CREATE TABLE USUARIO(
id NUMERIC(6) PRIMARY KEY,
dni VARCHAR(9),
nombre VARCHAR(20),
email VARCHAR(30),
contraseña VARCHAR(20),
telefono NUMERIC(9),
fecha_registro DATE,
rol VARCHAR(10),
estado VARCHAR(10)
);

CREATE TABLE ADMIN (
    id_admin NUMERIC(6) PRIMARY KEY,
    permisos_admin BOOLEAN,
    FOREIGN KEY (id_admin) REFERENCES USUARIO(id)
);

CREATE TABLE USUARIO_COMUN (
    id_usuario_comun NUMERIC(6) PRIMARY KEY,
    permisos_admin BOOLEAN,
    FOREIGN KEY (id_usuario_comun) REFERENCES USUARIO(id)
);

CREATE TABLE PELICULA(
id NUMERIC(6) PRIMARY KEY,
nombre VARCHAR(20),
descripcion VARCHAR(200),
ubicacion VARCHAR(100),
precio NUMERIC(100),
fecha_creacion DATE,
estado VARCHAR(10),
id_usuario NUMERIC(6),
FOREIGN KEY (id_usuario) REFERENCES USUARIO(id)
);

CREATE TABLE CATEGORIA(
id NUMERIC(6) PRIMARY KEY,
nombre VARCHAR(20),
descripcion VARCHAR(200),
id_admin NUMERIC(6),
FOREIGN KEY (id_admin) REFERENCES ADMIN(id_admin)
);

CREATE TABLE PELICULA_CATEGORIA(
id_pelicula NUMERIC(6),
id_categoria NUMERIC(6),
PRIMARY KEY (id_pelicula, id_categoria),
FOREIGN KEY (id_pelicula) REFERENCES PELICULA(id),
FOREIGN KEY (id_categoria) REFERENCES CATEGORIA(id)
);

CREATE TABLE RESEÑA (
id NUMERIC(6) PRIMARY KEY,
puntuacion NUMERIC(2),
comentario VARCHAR(200),
fecha DATE,
id_usuario NUMERIC(6),
id_producto NUMERIC(6),
FOREIGN KEY (id_usuario) REFERENCES USUARIO(id),
FOREIGN KEY (id_producto) REFERENCES PELICULA(id)
);

CREATE TABLE ANUNCIO(
id NUMERIC(6) PRIMARY KEY,
fecha_expiracion DATE,
fecha_publicacion DATE,
activo BOOLEAN,
visitas NUMERIC(1000),
id_pelicula NUMERIC(6),
id_usuario NUMERIC(6),
FOREIGN KEY (id_pelicula) REFERENCES PELICULA(id),
FOREIGN KEY (id_usuario) REFERENCES USUARIO(id)
);

CREATE TABLE PROMOCION(
id NUMERIC(6) PRIMARY KEY,
fecha_incio DATE,
fecha_fin DATE,
importe NUMERIC(10),
metodo_pago VARCHAR(20),
id_anuncio NUMERIC(6),
FOREIGN KEY (id_anuncio) REFERENCES ANUNCIO(id)
);

CREATE TABLE RESERVA(
id numeric(6) PRIMARY KEY,
fecha_reserva DATE,
fecha_inicio DATE,
fecha_fin DATE,
estado BOOLEAN,
id_usuario NUMERIC(6),
id_pelicula NUMERIC(6),
FOREIGN KEY (id_usuario) REFERENCES USUARIO(id),
FOREIGN KEY (id_pelicula) REFERENCES PELICULA(id)
);

CREATE TABLE MENSAJE(
id NUMERIC(6) PRIMARY KEY,
mensaje VARCHAR(300),
fecha DATE,
hora TIME,
id_emisor NUMERIC(6),
id_receptor NUMERIC(6),
FOREIGN KEY (id_emisor) REFERENCES USUARIO(id),
FOREIGN KEY (id_receptor) REFERENCES USUARIO(id)
);