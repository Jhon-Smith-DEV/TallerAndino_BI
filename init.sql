-- ===========================================
-- DROP (opcional, descomentar si se desea recrear)
-- ===========================================
-- DROP TABLE IF EXISTS Produccion CASCADE;
-- DROP TABLE IF EXISTS PedidoDetalle CASCADE;
-- DROP TABLE IF EXISTS Cuota CASCADE;
-- DROP TABLE IF EXISTS Pago CASCADE;
-- DROP TABLE IF EXISTS Pedido CASCADE;
-- DROP TABLE IF EXISTS ProductoMaterial CASCADE;
-- DROP TABLE IF EXISTS Color CASCADE;
-- DROP TABLE IF EXISTS Producto CASCADE;
-- DROP TABLE IF EXISTS Material CASCADE;
-- DROP TABLE IF EXISTS Usuario CASCADE;
-- DROP TABLE IF EXISTS Rol CASCADE;


-- ===========================================
-- CREATE TABLES (PostgreSQL)
-- ===========================================
CREATE TABLE IF NOT EXISTS  Rol (
    id      SERIAL PRIMARY KEY,
    nombre  VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS Usuario (
    id          SERIAL PRIMARY KEY,
    rol_id      INTEGER NOT NULL,
    fullname    VARCHAR(100) NOT NULL,
    correo      VARCHAR(100) UNIQUE,
    contrasenia VARCHAR(255) NOT NULL,
    telefono    VARCHAR(20),
    direccion   VARCHAR(255),
    ci_nit      VARCHAR(50) UNIQUE,
    CONSTRAINT fk_usuario_rol
        FOREIGN KEY (rol_id)
        REFERENCES Rol (id)
);

CREATE TABLE IF NOT EXISTS Material (
    id              SERIAL PRIMARY KEY,
    nombre_material VARCHAR(100) NOT NULL UNIQUE,
    unidad          VARCHAR(20) NOT NULL
);

CREATE TABLE IF NOT EXISTS Producto (
    id              SERIAL PRIMARY KEY,
    nombre_producto VARCHAR(100) NOT NULL UNIQUE,
    detalle         TEXT,
    precio          NUMERIC(10, 2) NOT NULL,
    activo          BOOLEAN NOT NULL
);

CREATE TABLE IF NOT EXISTS Color (
    id              SERIAL PRIMARY KEY,
    nombre_color    VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS ProductoMaterial (
    producto_id INTEGER NOT NULL,
    material_id INTEGER NOT NULL,
    cantidad    NUMERIC(10, 2) NOT NULL,
    detalle     VARCHAR(255),
    PRIMARY KEY (producto_id, material_id),
    CONSTRAINT fk_pm_producto
        FOREIGN KEY (producto_id)
        REFERENCES Producto (id),
    CONSTRAINT fk_pm_material
        FOREIGN KEY (material_id)
        REFERENCES Material (id)
);

CREATE TABLE IF NOT EXISTS Pedido (
    id              SERIAL PRIMARY KEY,
    cliente_id      INTEGER NOT NULL,
    total           NUMERIC(10, 2) NOT NULL,
    fecha_pedido    DATE NOT NULL DEFAULT CURRENT_DATE,
    estado          VARCHAR(50) NOT NULL,
    observaciones   TEXT,
    CONSTRAINT fk_pedido_cliente
        FOREIGN KEY (cliente_id)
        REFERENCES Usuario (id)
);

CREATE TABLE IF NOT EXISTS Pago (
    id              SERIAL PRIMARY KEY,
    pedido_id       INTEGER NOT NULL,
    fecha_pago      DATE NOT NULL DEFAULT CURRENT_DATE,
    tipo_pago       VARCHAR(50) NOT NULL,
    total_pagado    NUMERIC(10, 2) NOT NULL,
    estado          VARCHAR(50) NOT NULL,
    CONSTRAINT fk_pago_pedido
        FOREIGN KEY (pedido_id)
        REFERENCES Pedido (id)
);

CREATE TABLE IF NOT EXISTS Cuota (
    id                  SERIAL PRIMARY KEY,
    pago_id             INTEGER NOT NULL,
    fecha_vencimiento   DATE NOT NULL,
    monto               NUMERIC(10, 2) NOT NULL,
    numero_cuota        INTEGER NOT NULL,
    estado              VARCHAR(50) NOT NULL,
    comprobante_url     VARCHAR(255),
    CONSTRAINT fk_cuota_pago
        FOREIGN KEY (pago_id)
        REFERENCES Pago (id)
);

CREATE TABLE IF NOT EXISTS PedidoDetalle (
    id              SERIAL PRIMARY KEY,
    producto_id     INTEGER NOT NULL,
    pedido_id       INTEGER NOT NULL,
    color_id        INTEGER NOT NULL,
    cantidad        NUMERIC(10, 2) NOT NULL,
    subtotal        NUMERIC(10, 2) NOT NULL,
    precio_unitario NUMERIC(10, 2) NOT NULL,
    CONSTRAINT fk_pd_producto
        FOREIGN KEY (producto_id)
        REFERENCES Producto (id),
    CONSTRAINT fk_pd_pedido
        FOREIGN KEY (pedido_id)
        REFERENCES Pedido (id),
    CONSTRAINT fk_pd_color
        FOREIGN KEY (color_id)
        REFERENCES Color (id)
);

-- NOTE: REMOVED UNIQUE(pedido_id) to allow multiple production records (historical progress)
CREATE TABLE IF NOT EXISTS Produccion (
    id                  SERIAL PRIMARY KEY,
    responsable_id      INTEGER NOT NULL,
    pedido_id           INTEGER NOT NULL,
    fecha               DATE NOT NULL DEFAULT CURRENT_DATE,
    avance_porsentaje   NUMERIC(5, 2) NOT NULL,
    observaciones       TEXT,
    CONSTRAINT fk_produccion_responsable
        FOREIGN KEY (responsable_id)
        REFERENCES Usuario (id),
    CONSTRAINT fk_produccion_pedido
        FOREIGN KEY (pedido_id)
        REFERENCES Pedido (id)
);


-- ===========================================
-- INSERTS: Datos base y coherentes
-- ===========================================

-- ROL
INSERT INTO Rol (id, nombre) VALUES
(1, 'Dueño'),
(2, 'Mecanico'),
(3, 'Cliente');

-- USUARIOS (con todas las contraseñas = '12345678')
INSERT INTO Usuario (id, rol_id, fullname, correo, contrasenia, telefono, direccion, ci_nit) VALUES
(1, 1, 'Max Escobar', 'max.escobar@test.com', '12345678', '87654321', 'Santa Cruz', '8754329'),
(2, 2, 'Pedro Montero', 'pedro.montero@test.com', '12345678', '87654321', 'Santa Cruz', '9865214'),
(3, 3, 'Ana López', 'ana.lopez@test.com', '12345678', '79011234', 'La Paz', '7523412'),
(4, 3, 'Jorge Ramos', 'jorge.ramos@test.com', '12345678', '76783456', 'Santa Cruz', '8632109'),
(5, 3, 'María Gutiérrez', 'maria.gutierrez@test.com', '12345678', '78899011', 'Cochabamba', '9123456'),
(6, 2, 'Luis Álvarez', 'luis.alvarez@test.com', '12345678', '76543210', 'Santa Cruz', '9988776');

-- MATERIAL
INSERT INTO Material (id, nombre_material, unidad) VALUES
(1, 'Electrodo Nro. 6013', 'KL'),
(2, 'Angular de 1 pulg', 'MTS'),
(3, 'Fierro liso de 1/4', 'MTS'),
(4, 'Plancha de 20 x 15 Cm', 'UD'),
(5, 'Angular de 3/4 pulg', 'MTS'),
(6, 'Pintura negra', 'LTS'),
(7, 'Pintura blanca', 'LTS'),
(8, 'Adorno tipo lanza', 'UD'),
(9, 'Adorno tipo flor', 'UD'),
(10, 'Fierro liso cuadrado de 1/2 pulg', 'MTS');

-- PRODUCTO
INSERT INTO Producto (id, nombre_producto, detalle, precio, activo) VALUES
(1, 'Cruz diseño A', 'fierro liso en forma de corazones con adornos tipo flor', 145, TRUE),
(2, 'Cruz diseño A simple', 'fierro liso en forma de corazones', 130, TRUE),
(3, 'Cruz diseño B', 'fierro liso en forma triangular y adorno tipo lanza', 145, TRUE),
(4, 'Cruz diseño B simple', 'fierro liso en forma triangular', 130, TRUE);

-- COLOR
INSERT INTO Color (id, nombre_color) VALUES
(1, 'Negro'),
(2, 'Blanco');

-- PRODUCTO-MATERIAL (bill of materials)
-- Nota: las filas de pintura están marcadas como "uso condicional según color del PedidoDetalle".
INSERT INTO ProductoMaterial (producto_id, material_id, cantidad, detalle) VALUES
-- Producto 1
(1, 1, 0.20, '20% de un kilo de electrodo'),
(1, 3, 3.80, 'para figura superior e inferior de la cruz'),
(1, 4, 1.00, 'espacio donde irá escrito el nombre del difunto'),
-- (1, 6, 0.10, '100 ml pintura negra (uso condicional según color en PedidoDetalle)'),
-- (1, 7, 0.10, '100 ml pintura blanca (uso condicional según color en PedidoDetalle)'),
(1, 9, 4.00, 'adornos tipo flor'),
(1, 10, 1.20, 'para la base de la cruz'),

-- Producto 2 (usa mismos valores para materiales comunes)
(2, 1, 0.20, 'igual que producto 1'),
(2, 3, 3.80, 'igual que producto 1'),
(2, 4, 1.00, 'igual que producto 1'),
-- (2, 6, 0.10, 'pintura negra (uso condicional según color en PedidoDetalle)'),
-- (2, 7, 0.10, 'pintura blanca (uso condicional según color en PedidoDetalle)'),
(2, 10, 1.20, 'base de la cruz'),

-- Producto 3
(3, 1, 0.20, 'igual que producto 1'),
(3, 2, 5.00, 'material adicional para altura (cantidad estimada)'),
(3, 3, 3.80, 'igual que producto 1'),
(3, 4, 1.00, 'igual que producto 1'),
-- (3, 6, 0.10, 'pintura negra (uso condicional según color en PedidoDetalle)'),
-- (3, 7, 0.10, 'pintura blanca (uso condicional según color en PedidoDetalle)'),
(3, 8, 2.50, 'adornos/refuerzos superiores'),

-- Producto 4
(4, 1, 0.20, 'igual que producto 1'),
(4, 2, 2.00, 'madera principal (cantidad estimada)'),
(4, 3, 3.80, 'igual que producto 1'),
-- (4, 6, 0.10, 'pintura negra (uso condicional según color en PedidoDetalle)'),
-- (4, 7, 0.10, 'pintura blanca (uso condicional según color en PedidoDetalle)');
(4, 4, 1.00, 'igual que producto 1');

-- PEDIDOS (3 pedidos previos + 1 pedido nuevo que será a cuotas y completo)
INSERT INTO Pedido (id, cliente_id, total, fecha_pedido, estado, observaciones) VALUES
(1, 3, 145, '2025-10-20', 'cotización', 'ninguna'),
(2, 4, 145, '2025-10-20', 'entregado', 'pedido completado y entregado'),
(3, 5, 130, '2025-11-11', 'entregado', 'pedido al crédito'),
-- Pedido nuevo (id 4) -> pago en cuotas, cliente 3 (Ana López), producto 3
(4, 3, 145, '2025-11-15', 'entregado', 'pedido en cuotas, pagado en 2 cuotas');

-- PEDIDO DETALLE
-- Nota: el color determina qué pintura usar (6=Negro, 7=Blanco)
INSERT INTO PedidoDetalle (id, producto_id, pedido_id, color_id, cantidad, subtotal, precio_unitario) VALUES
(1, 1, 1, 1, 1, 145, 145),  -- pedido 1 (cotización) producto 1 negro
(2, 1, 2, 1, 1, 145, 145),  -- pedido 2 (entregado) producto 1 negro
(3, 2, 3, 2, 1, 130, 130),  -- pedido 3 (entregado) producto 2 blanco
(4, 3, 4, 1, 1, 145, 145);  -- pedido 4 (nuevo) producto 3 negro

-- PAGOS
-- Pago 1: pedido 2 -> contado completado
-- Pago 2: pedido 3 -> cuotas (en proceso) -> adaptado abajo; sus cuotas serán marcado 'Recibido'
-- Pago 3: pedido 4 -> cuotas -> aquí pago completado (ambas cuotas recibidas)
INSERT INTO Pago (id, pedido_id, fecha_pago, tipo_pago, total_pagado, estado) VALUES
(1, 2, '2025-10-20', 'contado', 145, 'completado'),
(2, 3, '2025-11-11', 'cuotas', 130, 'en proceso'),
(3, 4, '2025-11-15', 'cuotas', 145, 'completado');

-- CUOTAS
-- Para pago 2 (id=2) ajusto 2 cuotas con separación entre 3 y 6 días y estado "Recibido"
-- Para pago 3 (id=3) 2 cuotas que completan el total, ambas "Recibido"
INSERT INTO Cuota (id, pago_id, fecha_vencimiento, monto, numero_cuota, estado, comprobante_url) VALUES
-- Cuotas para pago 2
(1, 2, '2025-11-11', 65, 1, 'Recibido', 'https://www.tallerandino.bo.com/pagos/cuotas/cuota1_pago2.jpg'),
(2, 2, '2025-11-16', 65, 2, 'Recibido', 'https://www.tallerandino.bo.com/pagos/cuotas/cuota2_pago2.jpg'),

-- Cuotas para pago 3 (pedido 4) -> totalmente pagado en 2 cuotas
(3, 3, '2025-11-18', 72.50, 1, 'Recibido', 'https://www.tallerandino.bo.com/pagos/cuotas/cuota1_pago3.jpg'),
(4, 3, '2025-11-21', 72.50, 2, 'Recibido', 'https://www.tallerandino.bo.com/pagos/cuotas/cuota2_pago3.jpg');

-- PRODUCCION
-- registro histórico existente para pedido 2 + completado
-- registro para pedido 3 completado
-- para pedido 4 (nuevo) registraré 3 estados: 0%, 50%, 100% (histórico de avance)
INSERT INTO Produccion (id, responsable_id, pedido_id, fecha, avance_porsentaje, observaciones) VALUES
-- histórico original (pedido 2)
(1, 2, 2, '2025-10-20', 0, 'Asignación inicial (registro histórico)'),
(2, 6, 2, '2025-10-22', 100, 'Finalizado por mecánico Luis Álvarez'),

-- pedido 3 (entregado)
(3, 6, 3, '2025-11-12', 100, 'Finalizado por mecánico Luis Álvarez'),

-- pedido 4 (nuevo pedido; simulación de avance)
(4, 2, 4, '2025-11-15', 0, 'Inicio de producción, asignado a Pedro Montero (registro inicial)'),
(5, 6, 4, '2025-11-18', 50, 'Avance intermedio 50% por mecánico Luis Álvarez'),
(6, 6, 4, '2025-11-21', 100, 'Producción completada 100% por mecánico Luis Álvarez');

-- ===========================================
-- FIN
-- ===========================================
