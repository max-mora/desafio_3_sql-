 --crear base de datos--
DROP DATABASE IF EXISTS desafio3_max_mora_123;
CREATE DATABASE desafio3_max_mora_123;


--conectarse a la base de datos--

\c desafio3_max_mora_123;

--Crear tabla usuarios--

CREATE TABLE usuarios (
    id SERIAL PRIMARY KEY,
    email VARCHAR(100),
    nombre VARCHAR(50),
    apellido VARCHAR(50),
    rol VARCHAR(20)
);


--Insertar usuarios--

INSERT INTO usuarios (email, nombre, apellido, rol) VALUES
('admin@gmail.com', 'Admin', 'istrador', 'administrador'),
('juan.perez@gmail.com', 'Juan', 'Perez', 'usuario'),
('maria.gomez@gmail.com', 'Maria', 'Gomez', 'usuario'),
('pedro.lopez@gmail.com', 'Pedro', 'Lopez', 'usuario'),
('ana.diaz@gmail.com', 'Ana', 'Diaz', 'usuario');

--Crear tabla posts--

CREATE TABLE posts (
    id SERIAL PRIMARY KEY,
    titulo VARCHAR(100),
    contenido TEXT,
    fecha_creacion TIMESTAMP,
    fecha_actualizacion TIMESTAMP,
    destacado BOOLEAN,
    usuario_id BIGINT,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
);

--Insertar posts--

INSERT INTO posts (titulo, contenido, fecha_creacion, fecha_actualizacion, destacado, usuario_id) VALUES
('Pelicula 1', 'Rambo', NOW(), NOW(), true, 1),
('Pelicula 2', 'Rocky', NOW(), NOW(), false, 1),
('Pelicula 3', 'Titanic', NOW(), NOW(), false, 2),
('Pelicula 4', 'Harry Potter', NOW(), NOW(), true, 3),
('Pelicula 5', 'Capitana Marvel', NOW(), NOW(), false, NULL);


-- Crear tabla comentarios--

CREATE TABLE comentarios (
    id SERIAL PRIMARY KEY,
    contenido TEXT,
    fecha_creacion TIMESTAMP,
    usuario_id BIGINT,
    post_id BIGINT,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
    FOREIGN KEY (post_id) REFERENCES posts(id)
);

--Insertar comentarios--


INSERT INTO comentarios (contenido, fecha_creacion, usuario_id, post_id) VALUES
('me gustó', NOW(), 1, 1),
('no me gustó', NOW(), 2, 1),
('me encantó', NOW(), 3, 1),
('horrible', NOW(), 1, 2),
('devuelvan la plata', NOW(), 2, 2);

--cruzar usuarios con posts mostrando nombre, email, título y contenido--

SELECT u.nombre, u.email, p.titulo, p.contenido
FROM usuarios u
JOIN posts p ON u.id = p.usuario_id;

--Mostrar posts de administradores--

SELECT p.id, p.titulo, p.contenido
FROM posts p
JOIN usuarios u ON p.usuario_id = u.id
WHERE u.rol = 'administrador';

--Cantidad de posts por usuario--

SELECT u.id, u.email, COUNT(p.id) AS cantidad_posts
FROM usuarios u
LEFT JOIN posts p ON u.id = p.usuario_id
GROUP BY u.id, u.email;

--Email del usuario con más posts--

SELECT u.email
FROM usuarios u
JOIN posts p ON u.id = p.usuario_id
GROUP BY u.email
ORDER BY COUNT(p.id) DESC
LIMIT 1;

--Último post de cada usuario--

SELECT u.email, MAX(p.fecha_creacion) AS ultimo_post
FROM usuarios u
JOIN posts p ON u.id = p.usuario_id
GROUP BY u.email;

--Post con más comentarios--

SELECT p.titulo, p.contenido
FROM posts p
JOIN comentarios c ON p.id = c.post_id
GROUP BY p.id, p.titulo, p.contenido
ORDER BY COUNT(c.id) DESC
LIMIT 1;

--Posts + comentarios + email--

SELECT p.titulo, p.contenido, c.contenido, u.email
FROM posts p
JOIN comentarios c ON p.id = c.post_id
JOIN usuarios u ON c.usuario_id = u.id;

--Último comentario por usuario--

SELECT u.email, c.contenido
FROM comentarios c
JOIN usuarios u ON u.id = c.usuario_id
WHERE c.fecha_creacion = (
    SELECT MAX(c2.fecha_creacion)
    FROM comentarios c2
    WHERE c2.usuario_id = c.usuario_id
);

--Usuarios sin comentarios--

SELECT u.email
FROM usuarios u
LEFT JOIN comentarios c ON u.id = c.usuario_id
GROUP BY u.email
HAVING COUNT(c.id) = 0;