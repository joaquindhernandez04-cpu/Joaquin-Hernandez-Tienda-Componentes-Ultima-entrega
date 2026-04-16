CREATE DATABASE IF NOT EXISTS TIENDA_COMPONENTES;
USE TIENDA_COMPONENTES;

-- TABLA usuarios--
 CREATE TABLE IF NOT EXISTS usuario(
	id_usuario INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
	nombre_usuario VARCHAR(50),
	apellido_usuario VARCHAR(50),
	email_usuario VARCHAR(80) NOT NULL UNIQUE,
	direccion_usuario VARCHAR(150),
    registro_usuario DATETIME DEFAULT CURRENT_TIMESTAMP);
    
-- TABLA marca--
CREATE TABLE IF NOT EXISTS marca(
	id_marca int PRIMARY KEY NOT NULL AUTO_INCREMENT,
    nombre_marca VARCHAR(50) NOT NULL UNIQUE);
    
-- TABLA categorias --
CREATE TABLE IF NOT EXISTS categoria(
	id_categoria INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    nombre_categoria VARCHAR(50) NOT NULL UNIQUE);
    
-- TABLA productos--
CREATE TABLE IF NOT EXISTS producto(
		id_producto INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
		nombre_producto VARCHAR(50),
        descripcion_producto text,
        precio_producto DECIMAL(10,2),
        stock_producto INT DEFAULT 0,
		id_marca INT NOT NULL,
        id_categoria INT NOT NULL,
        FOREIGN KEY (id_marca) REFERENCES marca(id_marca),
		FOREIGN KEY (id_categoria) REFERENCES categoria(id_categoria));
        
-- TABLA compra --

CREATE TABLE IF NOT EXISTS compra(
    id_compra INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NOT NULL,
    fecha_compra DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
);

-- TABLA detalle compra --

CREATE TABLE IF NOT EXISTS detalle_compra(
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_compra INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT DEFAULT 1,
	precio_unitario DECIMAL(10,2) NOT NULL,

    FOREIGN KEY (id_compra) REFERENCES compra(id_compra),
    FOREIGN KEY (id_producto) REFERENCES producto(id_producto)
);

USE tienda_componentes;

INSERT INTO tienda_componentes.usuario (nombre_usuario, apellido_usuario, email_usuario, direccion_usuario) VALUES
('Juan', 'Perez', 'juan1@gmail.com', 'Calle 123'),
('Maria', 'Gomez', 'maria2@gmail.com', 'Av Siempre Viva 742'),
('Lucas', 'Martinez', 'lucas3@gmail.com', 'San Martin 456'),
('Sofia', 'Lopez', 'sofia4@gmail.com', 'Belgrano 789'),
('Mateo', 'Fernandez', 'mateo5@gmail.com', 'Rivadavia 321'),
('Valentina', 'Diaz', 'valentina6@gmail.com', 'Mitre 654');

SELECT * FROM usuario;

INSERT INTO marca (nombre_marca) VALUES
('Intel'),
('AMD'),
('Nvidia'),
('Corsair'),
('Kingston');

SELECT * FROM marca;

INSERT INTO categoria (nombre_categoria) VALUES
('Procesadores'),
('Placas de Video'),
('Memorias RAM'),
('Almacenamiento'),
('Fuentes');

SELECT * FROM categoria;

INSERT INTO producto (nombre_producto, descripcion_producto, precio_producto, stock_producto, id_marca, id_categoria) VALUES
('Fuente Corsair 1200W 80 Plus Gold', 'Fuente de Alimentacion', 360000, 10, 4, 5),
('AMD Ryzen 5 5600X', 'Procesador AMD', 230000, 8, 2, 1),
('RTX 3060', 'Placa de video Nvidia', 400000, 5, 3, 2),
('Corsair 16GB RAM', 'Memoria RAM DDR4', 200000, 20, 4, 3),
('Kingston SSD 1TB', 'Disco SSD', 90000, 15, 5, 4);

SELECT * FROM producto;

INSERT INTO compra (id_usuario) VALUES
(1),
(2),
(3),
(1),
(4);

INSERT INTO detalle_compra (id_compra, id_producto, cantidad, precio_unitario) VALUES
(1, 1, 1, 360000),
(1, 4, 2, 200000),

(2, 2, 1, 230000),

(3, 3, 1, 400000),
(3, 5, 1, 90000),

(4, 4, 1, 200000),

(5, 1, 1, 360000),
(5, 2, 1, 230000);

CREATE VIEW detalles_compras AS
SELECT 
    c.id_compra,
    u.nombre_usuario,
    u.apellido_usuario,
    p.nombre_producto,
    dc.cantidad,
    dc.precio_unitario,
    (dc.cantidad * dc.precio_unitario) AS subtotal,
    c.fecha_compra
FROM detalle_compra dc
JOIN compra c ON dc.id_compra = c.id_compra
JOIN usuario u ON c.id_usuario = u.id_usuario
JOIN producto p ON dc.id_producto = p.id_producto;

CREATE VIEW total_por_usuario AS
SELECT 
    u.id_usuario,
    u.nombre_usuario,
    SUM(dc.cantidad * dc.precio_unitario) AS total_gastado
FROM usuario u
JOIN compra c ON u.id_usuario = c.id_usuario
JOIN detalle_compra dc ON c.id_compra = dc.id_compra
GROUP BY u.id_usuario, u.nombre_usuario
ORDER BY total_gastado DESC;

CREATE VIEW stock_bajo AS
SELECT 
    nombre_producto,
    stock_producto
FROM producto
WHERE stock_producto <= 5;

DELIMITER //
CREATE FUNCTION total_compra (id_compra_param INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE total DECIMAL(10,2);

    SELECT SUM(cantidad * precio_unitario)
    INTO total
    FROM detalle_compra
    WHERE id_compra = id_compra_param;

    RETURN IFNULL(total, 0);
END //

SELECT total_compra(5);

DELIMITER //

CREATE FUNCTION valor_stock(id_producto_param INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE valor_total DECIMAL(10,2);

    SELECT stock_producto * precio_producto
    INTO valor_total
    FROM producto
    WHERE id_producto = id_producto_param;

    RETURN IFNULL(valor_total, 0);
END //

SELECT valor_stock(4);

DELIMITER //

CREATE FUNCTION stock_vendido_marca(p_id_marca INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE total_vendido INT;

    SELECT SUM(dc.cantidad)
    INTO total_vendido
    FROM detalle_compra dc
    JOIN producto p ON dc.id_producto = p.id_producto
    WHERE p.id_marca = p_id_marca;

    RETURN IFNULL(total_vendido, 0);
END //
SELECT stock_vendido_marca(4);

DELIMITER //

CREATE PROCEDURE ver_compras_usuario(IN p_id_usuario INT)
BEGIN
    SELECT 
        c.id_compra,
        c.fecha_compra,
        p.nombre_producto,
        dc.cantidad,
        dc.precio_unitario
    FROM compra c
    JOIN detalle_compra dc ON c.id_compra = dc.id_compra
    JOIN producto p ON dc.id_producto = p.id_producto
    WHERE c.id_usuario = p_id_usuario;
END //

CALL ver_compras_usuario(1);

DELIMITER //

CREATE TRIGGER descontar_stock
AFTER INSERT ON detalle_compra
FOR EACH ROW
BEGIN
    UPDATE producto
    SET stock_producto = stock_producto - NEW.cantidad
    WHERE id_producto = NEW.id_producto;
END //