-- PROYECTO: Sistema de Gestión de Ventas - Comercio Ya


PRAGMA foreign_keys = ON;

-- Creación de la base y estructura relacional

CREATE TABLE clientes (
    id_cliente INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre TEXT NOT NULL,
    apellido TEXT NOT NULL,
    ciudad TEXT NOT NULL,
    email TEXT UNIQUE,
    telefono TEXT
);

CREATE TABLE productos (
    id_producto INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre_producto TEXT NOT NULL,
    categoria TEXT NOT NULL,
    precio REAL NOT NULL CHECK (precio >= 0),
    stock INTEGER DEFAULT 0 CHECK (stock >= 0)
);

CREATE TABLE ventas (
    id_venta INTEGER PRIMARY KEY AUTOINCREMENT,
    id_cliente INTEGER NOT NULL,
    id_producto INTEGER NOT NULL,
    fecha_venta TEXT NOT NULL,
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    total REAL NOT NULL CHECK (total >= 0),
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto)
);


--Inserción de clientes y consultas simples


INSERT INTO clientes (nombre, apellido, ciudad, email, telefono) VALUES
('Ana', 'Pérez', 'Santiago', 'ana.perez@correo.cl', '987654321'),
('Luis', 'Gómez', 'Valparaíso', 'luis.gomez@correo.cl', '912345678'),
('Carla', 'Muñoz', 'Santiago', 'carla.munoz@correo.cl', '976543210'),
('Diego', 'Rojas', 'Concepción', 'diego.rojas@correo.cl', '934567890');

-- Consultas simples
SELECT * FROM clientes;
SELECT * FROM clientes WHERE ciudad = 'Santiago';
SELECT * FROM clientes WHERE nombre = 'Ana';


-- Inserción de productos y ventas + JOIN


INSERT INTO productos (nombre_producto, categoria, precio, stock) VALUES
('Notebook Lenovo', 'Computación', 450000, 10),
('Mouse Gamer', 'Periféricos', 25000, 30),
('Teclado Mecánico', 'Periféricos', 55000, 20),
('Monitor 24 pulgadas', 'Monitores', 120000, 8),
('Audífonos USB', 'Audio', 18000, 15);

INSERT INTO ventas (id_cliente, id_producto, fecha_venta, cantidad, total) VALUES
(1, 1, '2026-03-01', 1, 450000),
(2, 2, '2026-03-02', 2, 50000),
(1, 3, '2026-03-03', 1, 55000),
(3, 2, '2026-03-04', 1, 25000),
(4, 4, '2026-03-05', 1, 120000),
(3, 5, '2026-03-06', 2, 36000),
(1, 2, '2026-03-07', 1, 25000);

-- JOIN para saber qué cliente compró qué producto y cuándo
SELECT 
    c.nombre || ' ' || c.apellido AS cliente,
    p.nombre_producto AS producto,
    v.fecha_venta,
    v.cantidad,
    v.total
FROM ventas v
INNER JOIN clientes c ON v.id_cliente = c.id_cliente
INNER JOIN productos p ON v.id_producto = p.id_producto
ORDER BY v.fecha_venta;

-- Consultas agrupadas y agregaciones


-- Total vendido por todas las ventas
SELECT SUM(total) AS total_general_ventas FROM ventas;

-- Promedio de venta
SELECT AVG(total) AS promedio_ventas FROM ventas;

-- Cantidad de ventas registradas
SELECT COUNT(*) AS cantidad_ventas FROM ventas;

-- Total de ventas por cliente
SELECT 
    c.nombre || ' ' || c.apellido AS cliente,
    COUNT(v.id_venta) AS cantidad_compras,
    SUM(v.total) AS total_gastado
FROM ventas v
INNER JOIN clientes c ON v.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nombre, c.apellido
ORDER BY total_gastado DESC;

-- Total de unidades vendidas por producto
SELECT 
    p.nombre_producto,
    SUM(v.cantidad) AS unidades_vendidas,
    SUM(v.total) AS monto_vendido
FROM ventas v
INNER JOIN productos p ON v.id_producto = p.id_producto
GROUP BY p.id_producto, p.nombre_producto
ORDER BY unidades_vendidas DESC;


--Subconsultas


-- Clientes que han realizado más de una compra
SELECT nombre, apellido
FROM clientes
WHERE id_cliente IN (
    SELECT id_cliente
    FROM ventas
    GROUP BY id_cliente
    HAVING COUNT(*) > 1
);

-- Producto más vendido (por unidades)
SELECT nombre_producto
FROM productos
WHERE id_producto = (
    SELECT id_producto
    FROM ventas
    GROUP BY id_producto
    ORDER BY SUM(cantidad) DESC
    LIMIT 1
);

-- Cliente que más gastó en total
SELECT nombre, apellido
FROM clientes
WHERE id_cliente = (
    SELECT id_cliente
    FROM ventas
    GROUP BY id_cliente
    ORDER BY SUM(total) DESC
    LIMIT 1
);


--Manipulación de tablas


-- Actualizar stock después de registrar ventas
UPDATE productos
SET stock = stock - 1
WHERE id_producto = 1;

UPDATE productos
SET stock = stock - 2
WHERE id_producto = 2;

UPDATE productos
SET stock = stock - 1
WHERE id_producto = 3;

UPDATE productos
SET stock = stock - 1
WHERE id_producto = 2;

UPDATE productos
SET stock = stock - 1
WHERE id_producto = 4;

UPDATE productos
SET stock = stock - 2
WHERE id_producto = 5;

UPDATE productos
SET stock = stock - 1
WHERE id_producto = 2;

-- Verificación del stock actualizado
SELECT * FROM productos;

-- Eliminar un producto obsoleto
DELETE FROM productos
WHERE id_producto = 5;

-- Ver productos restantes
SELECT * FROM productos;


