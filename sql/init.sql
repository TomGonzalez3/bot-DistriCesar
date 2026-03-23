-- DistriCesar WhatsApp Chatbot - PostgreSQL schema + mock data
-- Fresh database-ready SQL script

BEGIN;

-- =========================================================
-- 1) SCHEMA
-- =========================================================

DROP TABLE IF EXISTS orden_detalle;
DROP TABLE IF EXISTS ordenes;
DROP TABLE IF EXISTS clientes;
DROP TABLE IF EXISTS productos;

-- productos: autoparts catalog
CREATE TABLE productos (
  id SERIAL PRIMARY KEY,
  sku VARCHAR(20) UNIQUE NOT NULL,
  nombre VARCHAR(255) NOT NULL,
  categoria VARCHAR(100) NOT NULL,
  marca VARCHAR(100),
  vehiculos TEXT,
  oem_refs TEXT,
  precio_unitario DECIMAL(10,2) NOT NULL,
  precio_mayorista DECIMAL(10,2),
  stock INTEGER DEFAULT 0,
  ubicacion VARCHAR(50),
  descripcion TEXT
);

-- clientes: B2B customers
CREATE TABLE clientes (
  id SERIAL PRIMARY KEY,
  nombre VARCHAR(255) NOT NULL,
  tipo VARCHAR(50),
  telefono VARCHAR(20) UNIQUE,
  email VARCHAR(255),
  descuento_especial DECIMAL(5,2) DEFAULT 0,
  estado VARCHAR(50) DEFAULT 'activo'
);

-- ordenes: customer orders
CREATE TABLE ordenes (
  id SERIAL PRIMARY KEY,
  cliente_id INTEGER REFERENCES clientes(id),
  estado VARCHAR(50) DEFAULT 'pendiente',
  total DECIMAL(12,2),
  creado_en TIMESTAMP DEFAULT NOW(),
  actualizado TIMESTAMP DEFAULT NOW()
);

-- orden_detalle: line items
CREATE TABLE orden_detalle (
  id SERIAL PRIMARY KEY,
  orden_id INTEGER REFERENCES ordenes(id),
  producto_id INTEGER REFERENCES productos(id),
  cantidad INTEGER NOT NULL,
  precio_unitario DECIMAL(10,2)
);

-- =========================================================
-- 2) MOCK DATA - PRODUCTOS (50)
-- =========================================================

INSERT INTO productos (sku, nombre, categoria, marca, vehiculos, oem_refs, precio_unitario, precio_mayorista, stock, ubicacion, descripcion) VALUES
-- Caños curvos (10)
('CC-RCL-001','Caño Curvo Admisión Renault Clio 1.2','caños curvos','IHI','Renault Clio 1.2,Renault Clio Mio','8200145788,7700411234',8500.00,7200.00,34,'A1-R1','Caño curvo de admisión reforzado'),
('CC-RPA-002','Caño Curvo Refrigeración Renault Partner','caños curvos','Compat','Renault Kangoo 1.6,Peugeot Partner 1.6','7700102233,1351K8',9200.00,7800.00,21,'A1-R2','Caño curvo circuito refrigeración'),
('CC-P208-003','Caño Curvo Radiador Peugeot 208 1.5','caños curvos','Peugeot','Peugeot 208 1.5,Peugeot 2008 1.6','1351Q9,9802334580',11800.00,9900.00,18,'A1-P1','Caño curvo superior radiador'),
('CC-PPA-004','Caño Curvo Aire Peugeot Partner 1.6','caños curvos','Compat','Peugeot Partner 1.6,Citroën Berlingo 1.6','1434C8,9671234580',12400.00,10600.00,15,'A1-P2','Caño curvo admisión motor TU5'),
('CC-FFI-005','Caño Curvo Ford Fiesta Kinetic','caños curvos','Ford','Ford Fiesta Kinetic 1.6,Ford EcoSport 1.6','8V21-8B274-AA,CV6Z-8K012-A',9800.00,8400.00,26,'A1-F1','Caño curvo retorno refrigerante'),
('CC-FKA-006','Caño Curvo Ford Ka 1.5','caños curvos','Compat','Ford Ka 1.5,Ford Ka Freestyle','GN1G-8K012-AB,GN1G-8260',10500.00,9000.00,19,'A1-F2','Caño curvo calefacción'),
('CC-VGO-007','Caño Curvo VW Gol Trend','caños curvos','VW','VW Gol Trend 1.6,VW Voyage 1.6','5U0121086A,030121065M',13300.00,11300.00,17,'A1-V1','Caño curvo refrigeración Gol/Voyage'),
('CC-VSU-008','Caño Curvo VW Suran 1.6 MSI','caños curvos','VW','VW Suran 1.6,VW Fox 1.6 MSI','5Z0121087D,04E121065N',14500.00,12300.00,12,'A1-V2','Caño curvo superior con acople'),
('CC-RCL-009','Caño Curvo Escape Renault Clio 1.6','caños curvos','TPA','Renault Clio 1.6,Renault Symbol','8200184455,7700876543',7600.00,6500.00,28,'A1-R3','Caño curvo metálico pre-silenciador'),
('CC-PPA-010','Caño Curvo Escape Partner 1.4','caños curvos','TPA','Peugeot Partner 1.4,Citroën Berlingo 1.4','1717A7,1717F5',8100.00,6900.00,24,'A1-P3','Caño curvo línea escape'),

-- Mangueras (8)
('MG-AIR-011','Manguera de Aire 16mm x 1m','mangueras','Genérica','Universal','AIR16-AR',2200.00,1800.00,120,'B1-M1','Manguera aire reforzada textil'),
('MG-CMB-012','Manguera Combustible 8mm x 1m','mangueras','Gates','Universal','GT-3225-08',3500.00,2950.00,95,'B1-M2','Manguera nafta/gas oil'),
('MG-RAD-013','Manguera Radiador Superior Clio','mangueras','Renault','Renault Clio 1.2/1.6','8200209966',4200.00,3550.00,44,'B1-M3','Manguera radiador superior'),
('MG-RAD-014','Manguera Radiador Inferior 208','mangueras','Peugeot','Peugeot 208 1.5','1351VF',2800.00,2350.00,38,'B1-M4','Manguera radiador inferior'),
('MG-AIR-015','Manguera Turbo Silicona 51mm','mangueras','SiliconePro','Universal turbo','SIL-51-BL',5100.00,4300.00,32,'B1-M5','Manguera silicona alta temperatura'),
('MG-CMB-016','Manguera Combustible 10mm x 1m','mangueras','Gates','Universal','GT-3225-10',6800.00,5750.00,27,'B1-M6','Manguera combustible inyección'),
('MG-AIR-017','Manguera Vacío 4mm x 1m','mangueras','Genérica','Universal','VAC-4-AR',1900.00,1600.00,140,'B1-M7','Manguera vacío freno/avance'),
('MG-RAD-018','Manguera Radiador Partner 1.6','mangueras','Compat','Peugeot Partner 1.6,Citroën Berlingo 1.6','1351K7,1351VQ',7400.00,6250.00,23,'B1-M8','Manguera retorno refrigerante'),

-- Correas (10)
('CR-PV-019','Correa Poli-V 6PK1115','correas','Gates','Ford Fiesta,Peugeot 208','6PK1115,K060438',2600.00,2200.00,88,'C1-C1','Correa accesorios poli-v'),
('CR-TR-020','Correa Trapezoidal AVX13x1000','correas','Hutchinson','Renault Clio,VW Gol','AVX13x1000,13A1000',3900.00,3300.00,70,'C1-C2','Correa trapezoidal alternador'),
('CR-DT-021','Correa Distribución 104D','correas','Gates','Renault Clio 1.2','5521XS,7701477024',5700.00,4850.00,55,'C1-C3','Correa distribución motor D7F'),
('CR-DT-022','Correa Distribución 114D','correas','Hutchinson','Peugeot Partner 1.6','114HTD,0816G2',8300.00,7050.00,49,'C1-C4','Correa distribución TU5'),
('CR-DT-023','Correa Distribución 120D','correas','Gates','VW Gol 1.6 MSI','5545XS,04E109119F',12000.00,10200.00,36,'C1-C5','Correa distribución VW EA211'),
('CR-PV-024','Correa Poli-V 6PK1730','correas','Hutchinson','Ford Ka 1.5,Ford Fiesta','6PK1730,JK6-1730',14500.00,12300.00,29,'C1-C6','Correa accesorios servicio pesado'),
('CR-TR-025','Correa Trapezoidal 10x900','correas','Dayco','Universal','10A0900,10X900',3600.00,3050.00,64,'C1-C7','Correa trapezoidal clásica'),
('CR-DT-026','Correa Distribución 97D','correas','Dexco','Peugeot 208 1.5','97HTD,0816N4',5400.00,4600.00,46,'C1-C8','Correa distribución 97 dientes'),
('CR-PV-027','Correa Poli-V 5PK905','correas','Gates','VW Suran 1.6,Renault Clio','5PK905,K050356',9800.00,8300.00,33,'C1-C9','Correa poli-v compresor/A/C'),
('CR-DT-028','Correa Distribución 136D','correas','Hutchinson','Ford Fiesta Kinetic 1.6','136SP254,AV6Q-6M260-AA',13200.00,11200.00,22,'C1-C10','Correa distribución Sigma'),

-- Abrazaderas (5)
('AB-ST-029','Abrazadera Standard 16-27mm','abrazaderas','Mikalor','Universal','AB1627',650.00,500.00,300,'D1-A1','Abrazadera inoxidable estándar'),
('AB-SP-030','Abrazadera Spring 20mm','abrazaderas','IHI','Universal','SPR20',850.00,700.00,260,'D1-A2','Abrazadera tipo resorte'),
('AB-WD-031','Abrazadera Worm Drive 32-50mm','abrazaderas','Mikalor','Universal','WD3250',1200.00,980.00,210,'D1-A3','Abrazadera tornillo sin fin'),
('AB-ST-032','Abrazadera Standard 40-60mm','abrazaderas','Genérica','Universal','AB4060',1800.00,1450.00,180,'D1-A4','Abrazadera reforzada'),
('AB-WD-033','Abrazadera Worm Drive 60-80mm','abrazaderas','Mikalor','Universal','WD6080',2400.00,1980.00,140,'D1-A5','Abrazadera alta presión'),

-- Tubos metálicos (5)
('TM-TPA-034','Tubo Metálico TPA 38mm x 1m','tubos metálicos','TPA','Universal','TPA38-1000',5200.00,4400.00,75,'E1-T1','Tubo acero aluminizado'),
('TM-ESC-035','Caño de Escape 45mm x 1m','tubos metálicos','TPA','Universal','ESC45-1000',6800.00,5750.00,63,'E1-T2','Caño escape pared reforzada'),
('TM-ESC-036','Caño de Escape 50mm Curvo','tubos metálicos','TPA','Universal','ESC50-C90',7400.00,6250.00,58,'E1-T3','Curva 90° para escape'),
('TM-TPA-037','Tubo Metálico Inox 32mm','tubos metálicos','IHI','Universal','INOX32-1000',8900.00,7550.00,41,'E1-T4','Tubo inoxidable línea premium'),
('TM-ESC-038','Caño Escape Flexible 2"','tubos metálicos','Genérica','Universal','FLEX2-AR',9600.00,8150.00,35,'E1-T5','Flexible mallado inox'),

-- Soportes de motor (5)
('SM-GMB-039','Soporte Motor Delantero Clio','soportes de motor','GMB','Renault Clio 1.2/1.6','8200042457',12500.00,10600.00,20,'F1-S1','Soporte motor hidráulico'),
('SM-IHI-040','Soporte Motor Lateral Peugeot 208','soportes de motor','IHI','Peugeot 208 1.5','1807HC',13800.00,11700.00,18,'F1-S2','Soporte lateral derecho'),
('SM-CMP-041','Soporte Motor Inferior Gol Trend','soportes de motor','Compat','VW Gol Trend 1.6','5U0199855B',11200.00,9500.00,24,'F1-S3','Soporte cuna inferior'),
('SM-GMB-042','Soporte Caja Fiesta Kinetic','soportes de motor','GMB','Ford Fiesta Kinetic 1.6','8V51-6P082-AB',15700.00,13300.00,16,'F1-S4','Soporte caja cambios'),
('SM-CMP-043','Soporte Motor Partner 1.6','soportes de motor','Compat','Peugeot Partner 1.6,Citroën Berlingo 1.6','180692,1806A9',9800.00,8300.00,27,'F1-S5','Soporte motor trasero'),

-- Tensores y poleas (5)
('TP-GMB-044','Tensor Correa Poli-V 6PK','tensores y poleas','GMB','Ford Ka,Ford Fiesta','T39180,534033910',6200.00,5250.00,39,'G1-T1','Tensor automático poli-v'),
('TP-HUT-045','Polea Loca Distribución TU5','tensores y poleas','Hutchinson','Peugeot Partner 1.6','0831R6,531075910',7100.00,6000.00,33,'G1-T2','Polea loca distribución'),
('TP-GMB-046','Tensor Distribución Renault D7F','tensores y poleas','GMB','Renault Clio 1.2','7700108117,T43236',8300.00,7050.00,29,'G1-T3','Tensor manual distribución'),
('TP-HUT-047','Polea Alternador VW Gol','tensores y poleas','Hutchinson','VW Gol Trend,VW Suran','06A903341,APV2495',9400.00,7980.00,25,'G1-T4','Polea desembragable alternador'),
('TP-CMP-048','Tensor Correa Accesorios 5PK','tensores y poleas','Compat','Renault Clio,VW Suran','T38432,534014110',7800.00,6600.00,31,'G1-T5','Tensor accesorios universal'),

-- Kits de distribución (2)
('KD-HUT-049','Kit Distribución Hutchinson Clio','kits de distribución','Hutchinson','Renault Clio 1.2/1.6','KH104,7701477024',22500.00,19100.00,14,'H1-K1','Kit completo correa + tensor + polea'),
('KD-DEX-050','Kit Distribución Dexco Partner 1.6','kits de distribución','Dexco','Peugeot Partner 1.6,Citroën Berlingo 1.6','DXK116,0816G2',24800.00,21000.00,11,'H1-K2','Kit distribución línea pesada');

-- =========================================================
-- 3) MOCK DATA - CLIENTES (20)
-- =========================================================

INSERT INTO clientes (nombre, tipo, telefono, email, descuento_especial, estado) VALUES
('Taller García Hnos','taller','1112457781','compras@tallergarcia.com.ar',5.00,'activo'),
('Repuestos López Sur','minorista','1113568823','ventas@lopezsur.com.ar',2.50,'activo'),
('Distribuidora Martínez','distribuidor','1114679934','pedidos@distmartinez.com.ar',8.00,'activo'),
('Taller Integral Fernández','taller','1115781045','admin@tallerfernandez.com.ar',4.00,'activo'),
('Autopartes Rodríguez','minorista','1116892156','info@autopartesrodriguez.com.ar',3.00,'activo'),
('Distribuciones Pérez','distribuidor','1117903267','compras@distribperez.com.ar',9.00,'activo'),
('Taller Mecánico González','taller','1118014378','turnos@tmgonzalez.com.ar',4.50,'activo'),
('Repuestos Díaz','minorista','1119125489','ventas@repuestosdiaz.com.ar',2.00,'activo'),
('Taller San Martín','taller','1120236590','contacto@tallersanmartin.com.ar',3.50,'activo'),
('Mayorista Núñez','distribuidor','1121347601','pedidos@mayoristanunez.com.ar',10.00,'activo'),
('Lubri-Centro Álvarez','minorista','1122458712','compras@lubrialvarez.com.ar',1.50,'activo'),
('Taller Móvil Herrera','taller','1123569823','herrera.taller@gmail.com',3.00,'activo'),
('Repuestos Morales','minorista','1124670934','ventas@moralesrep.com.ar',2.00,'activo'),
('Distribuidora Castro','distribuidor','1125781046','operaciones@dcastro.com.ar',7.50,'activo'),
('Taller El Puente','taller','1126892157','elpuente.taller@gmail.com',4.00,'activo'),
('Autopartes Benítez','minorista','1127903268','info@abenitez.com.ar',2.50,'activo'),
('Taller Norte Ramírez','taller','1128014379','ramirez.norte@gmail.com',3.00,'activo'),
('Distribuidora Suárez','distribuidor','1129125490','compras@dsuarez.com.ar',8.50,'activo'),
('Repuestos Vidal','minorista','1130236501','ventas@repuestosvidal.com.ar',1.00,'activo'),
('Taller CABA Express','taller','1131347612','contacto@cabaexpress.com.ar',3.50,'activo');

-- =========================================================
-- 4) MOCK DATA - ORDENES (30)
-- =========================================================

INSERT INTO ordenes (cliente_id, estado, total, creado_en, actualizado) VALUES
(1,'entregado',49000.00,'2026-01-05 10:12:00','2026-01-07 18:22:00'),
(2,'confirmado',30200.00,'2026-01-08 11:30:00','2026-01-08 12:10:00'),
(3,'enviado',51900.00,'2026-01-12 09:05:00','2026-01-13 15:40:00'),
(4,'entregado',34600.00,'2026-01-15 14:20:00','2026-01-17 11:00:00'),
(5,'pendiente',41200.00,'2026-01-18 16:45:00','2026-01-18 16:45:00'),
(6,'confirmado',47000.00,'2026-01-22 10:10:00','2026-01-22 11:30:00'),
(7,'enviado',39600.00,'2026-01-28 13:15:00','2026-01-29 09:10:00'),
(8,'entregado',43200.00,'2026-02-02 08:55:00','2026-02-03 17:20:00'),
(9,'confirmado',45600.00,'2026-02-06 12:40:00','2026-02-06 13:05:00'),
(10,'entregado',56700.00,'2026-02-10 15:30:00','2026-02-12 10:25:00'),
(11,'pendiente',35700.00,'2026-02-14 09:45:00','2026-02-14 09:45:00'),
(12,'enviado',36800.00,'2026-02-18 11:12:00','2026-02-19 14:48:00'),
(13,'confirmado',34300.00,'2026-02-21 17:05:00','2026-02-21 18:00:00'),
(14,'entregado',43000.00,'2026-02-25 10:35:00','2026-02-27 09:40:00'),
(15,'enviado',45600.00,'2026-03-01 13:22:00','2026-03-02 16:12:00'),
(16,'confirmado',47800.00,'2026-03-05 09:18:00','2026-03-05 10:02:00'),
(17,'pendiente',39700.00,'2026-03-08 14:44:00','2026-03-08 14:44:00'),
(18,'entregado',39500.00,'2026-03-12 10:00:00','2026-03-14 12:31:00'),
(19,'enviado',46200.00,'2026-03-16 15:50:00','2026-03-17 18:05:00'),
(20,'confirmado',47100.00,'2026-03-20 11:27:00','2026-03-20 12:15:00'),
(3,'entregado',58400.00,'2026-03-25 09:09:00','2026-03-27 16:42:00'),
(6,'enviado',48400.00,'2026-04-01 16:11:00','2026-04-02 11:08:00'),
(9,'confirmado',54400.00,'2026-04-06 10:33:00','2026-04-06 11:01:00'),
(12,'entregado',70250.00,'2026-04-10 12:58:00','2026-04-12 17:55:00'),
(15,'enviado',76200.00,'2026-04-15 08:40:00','2026-04-16 13:12:00'),
(18,'confirmado',104800.00,'2026-04-20 14:16:00','2026-04-20 15:20:00'),
(2,'entregado',96800.00,'2026-04-24 11:03:00','2026-04-26 10:45:00'),
(5,'enviado',133200.00,'2026-05-02 09:50:00','2026-05-03 16:15:00'),
(8,'confirmado',220200.00,'2026-05-10 13:37:00','2026-05-10 14:30:00'),
(11,'pendiente',262500.00,'2026-05-18 10:41:00','2026-05-18 10:41:00');

-- =========================================================
-- 5) MOCK DATA - ORDEN_DETALLE
-- =========================================================

INSERT INTO orden_detalle (orden_id, producto_id, cantidad, precio_unitario) VALUES
(1,1,5,8500.00),(1,29,10,650.00),
(2,23,2,12000.00),(2,44,1,6200.00),
(3,49,1,22500.00),(3,27,3,9800.00),
(4,11,8,2200.00),(4,30,20,850.00),
(5,34,4,5200.00),(5,35,3,6800.00),
(6,7,2,13300.00),(6,16,3,6800.00),
(7,40,2,13800.00),(7,33,5,2400.00),
(8,25,6,3600.00),(8,26,4,5400.00),
(9,42,2,15700.00),(9,45,2,7100.00),
(10,3,4,11800.00),(10,17,5,1900.00),
(11,22,3,8300.00),(11,32,6,1800.00),
(12,50,1,24800.00),(12,31,10,1200.00),
(13,18,2,7400.00),(13,29,30,650.00),
(14,28,2,13200.00),(14,46,2,8300.00),
(15,38,3,9600.00),(15,14,6,2800.00),
(16,24,2,14500.00),(16,47,2,9400.00),
(17,36,3,7400.00),(17,12,5,3500.00),
(18,41,2,11200.00),(18,21,3,5700.00),
(19,5,3,9800.00),(19,13,4,4200.00),
(20,37,3,8900.00),(20,15,4,5100.00),
(21,8,2,14500.00),(21,43,3,9800.00),
(22,39,2,12500.00),(22,20,6,3900.00),
(23,2,4,9200.00),(23,11,8,2200.00),
(24,27,5,9800.00),(24,30,25,850.00),
(25,49,2,22500.00),(25,34,6,5200.00),
(26,50,2,24800.00),(26,40,4,13800.00),
(27,42,4,15700.00),(27,35,5,6800.00),
(28,23,8,12000.00),(28,44,6,6200.00),
(29,24,10,14500.00),(29,47,8,9400.00),
(30,1,15,8500.00),(30,49,6,22500.00);

COMMIT;