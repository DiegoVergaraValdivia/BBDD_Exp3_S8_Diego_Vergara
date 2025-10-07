SHOW USER;


DROP TABLE region CASCADE CONSTRAINTS;
DROP TABLE categoria CASCADE CONSTRAINTS;
DROP TABLE marca CASCADE CONSTRAINTS;
DROP TABLE medio_pago CASCADE CONSTRAINTS;
DROP TABLE afp CASCADE CONSTRAINTS;
DROP TABLE salud CASCADE CONSTRAINTS;
DROP TABLE comuna CASCADE CONSTRAINTS;
DROP TABLE proveedor CASCADE CONSTRAINTS;
DROP TABLE empleado CASCADE CONSTRAINTS;
DROP TABLE producto CASCADE CONSTRAINTS;
DROP TABLE venta CASCADE CONSTRAINTS;
DROP TABLE detalle_venta CASCADE CONSTRAINTS;
DROP TABLE vendedor CASCADE CONSTRAINTS;
DROP TABLE administrativo CASCADE CONSTRAINTS;

DROP SEQUENCE seq_salud;
DROP SEQUENCE seq_empleado;

--------------------------------------------------------------------
--Creación de tablas fuertes

CREATE TABLE region (
    id_region NUMBER(4) NOT NULL,
    nom_region VARCHAR2(255) NOT NULL
);

ALTER TABLE region
    ADD CONSTRAINT region_pk PRIMARY KEY(id_region);
    
    

CREATE TABLE categoria (
    id_categoria NUMBER(3) NOT NULL,
    nombre_categoria VARCHAR2(255) NOT NULL
);

ALTER TABLE categoria
    ADD CONSTRAINT categoria_pk PRIMARY KEY(id_categoria);



CREATE TABLE marca (
    id_marca NUMBER(3) NOT NULL,
    nombre_marca VARCHAR2(25) NOT NULL
);

ALTER TABLE marca
    ADD CONSTRAINT marca_pk PRIMARY KEY(id_marca);

ALTER TABLE marca
    ADD CONSTRAINT un_marca_nombre_marca UNIQUE (nombre_marca); --Restriccion para que no se repitan los nombres de las marcas



CREATE TABLE medio_pago (
    id_mpago NUMBER(3) NOT NULL,
    nombre_mpago VARCHAR2(50) NOT NULL
);

ALTER TABLE medio_pago
    ADD CONSTRAINT medio_pago_pk PRIMARY KEY(id_mpago);
    

-- Tabla de afp con incremeto de 6 e inicio en 210
CREATE TABLE afp (
    id_afp NUMBER(5) GENERATED ALWAYS AS IDENTITY
        START WITH 210
        INCREMENT BY 6
        NOT NULL,
    nom_afp VARCHAR2(255) NOT NULL
);

ALTER TABLE afp
    ADD CONSTRAINT afp_pk PRIMARY KEY(id_afp);
    
    

CREATE TABLE salud (
    id_salud NUMBER(4) NOT NULL,
    nom_salud VARCHAR2(40) NOT NULL
);

ALTER TABLE salud
    ADD CONSTRAINT salud_pk PRIMARY KEY(id_salud);

CREATE SEQUENCE seq_salud --Objeto para incrementer el id de salud
    START WITH 2050
    MINVALUE 2050
    NOMAXVALUE
    INCREMENT BY 10
    NOCYCLE;

--------------------------------------------------------------------
--Creación de tablas debiles

CREATE TABLE comuna (
    id_comuna NUMBER(4) NOT NULL,
    nom_comuna VARCHAR2(100) NOT NULL,
    cod_region NUMBER(4) NOT NULL
);

ALTER TABLE comuna
    ADD CONSTRAINT comuna_pk PRIMARY KEY(id_comuna);
    
ALTER TABLE comuna
    ADD CONSTRAINT comuna_fk_region FOREIGN KEY(cod_region)
        REFERENCES region (id_region);



CREATE TABLE proveedor (
    id_proveedor NUMBER(5) NOT NULL,
    nombre_proveedor VARCHAR2(150) NOT NULL,
    rut_proveedor VARCHAR2(10) NOT NULL,
    telefono VARCHAR2(10) NOT NULL,
    email VARCHAR2(200) NOT NULL,
    direccion VARCHAR2(200) NOT NULL,
    cod_comuna NUMBER(4) NOT NULL
);

ALTER TABLE proveedor
    ADD CONSTRAINT proveedor_pk PRIMARY KEY(id_proveedor);
    
ALTER TABLE proveedor
    ADD CONSTRAINT proveedor_fk_comuna FOREIGN KEY(cod_comuna)
        REFERENCES comuna (id_comuna);

ALTER TABLE proveedor
    ADD CONSTRAINT un_proveedor_email UNIQUE (email); --Restriccion unique para que no se repita el correo electronico



CREATE TABLE empleado (
    id_empleado NUMBER(4) NOT NULL,
    rut_empleado VARCHAR2(10) NOT NULL,
    nombre_empleado VARCHAR2(25) NOT NULL,
    apellido_paterno VARCHAR2(25) NOT NULL,
    apellido_materno VARCHAR2(25) NOT NULL,
    fecha_contratacion DATE NOT NULL,
    sueldo_base NUMBER(10) NOT NULL,
    bono_jefatura NUMBER(10),
    activo CHAR(1) NOT NULL,
    tipo_empleado VARCHAR2(25) NOT NULL,
    cod_empleado NUMBER(4),
    cod_salud NUMBER(4) NOT NULL,
    cod_afp NUMBER(5) NOT NULL
);

ALTER TABLE empleado
    ADD CONSTRAINT empleado_pk PRIMARY KEY(id_empleado);

ALTER TABLE empleado
    ADD CONSTRAINT empleado_fk_salud FOREIGN KEY(cod_salud)
        REFERENCES salud (id_salud);

ALTER TABLE empleado
    ADD CONSTRAINT empleado_fk_afp FOREIGN KEY(cod_afp)
        REFERENCES afp (id_afp);

ALTER TABLE empleado
    ADD CONSTRAINT empleado_fk_empleado FOREIGN KEY(cod_empleado)
        REFERENCES empleado (id_empleado);

ALTER TABLE empleado
    ADD CONSTRAINT ck_empleado_sueldo_base
        CHECK (sueldo_base >= 400000); -- condicion del sueldo minimo
        
CREATE SEQUENCE seq_empleado --Objeto para incrementer el id de empleado
    START WITH 750
    MINVALUE 750
    NOMAXVALUE
    INCREMENT BY 3
    NOCYCLE;        



CREATE TABLE producto (
    id_producto NUMBER(4) NOT NULL,
    nombre_producto VARCHAR2(100) NOT NULL,
    precio_unitario NUMBER NOT NULL,
    origen_nacional CHAR(1) NOT NULL,
    stock_minimo NUMBER(3) NOT NULL,
    activo CHAR(1) NOT NULL,
    cod_marca NUMBER(3) NOT NULL,
    cod_categoria NUMBER(3) NOT NULL,
    cod_proveedor NUMBER(5) NOT NULL
);

ALTER TABLE producto
    ADD CONSTRAINT producto_pk PRIMARY KEY(id_producto);

ALTER TABLE producto
    ADD CONSTRAINT producto_fk_marca FOREIGN KEY(cod_marca)
        REFERENCES marca (id_marca);

ALTER TABLE producto
    ADD CONSTRAINT producto_fk_categoria FOREIGN KEY(cod_categoria)
        REFERENCES categoria (id_categoria);

ALTER TABLE producto
    ADD CONSTRAINT producto_fk_proveedor FOREIGN KEY(cod_proveedor)
        REFERENCES proveedor (id_proveedor);

ALTER TABLE producto
    ADD CONSTRAINT ck_producto_stock_minimo
        CHECK (stock_minimo >= 3); -- condicion de para el stock



CREATE TABLE venta (
    id_venta NUMBER(4) GENERATED ALWAYS AS IDENTITY
        START WITH 5050
        INCREMENT BY 3    
        NOT NULL,
    fecha_venta DATE NOT NULL,
    total_venta NUMBER(10) NOT NULL,
    cod_mpago NUMBER(3) NOT NULL,
    cod_empleado NUMBER(4) NOT NULL
);

ALTER TABLE venta
    ADD CONSTRAINT venta_pk PRIMARY KEY(id_venta);

ALTER TABLE venta
    ADD CONSTRAINT venta_fk_empleado FOREIGN KEY(cod_empleado)
        REFERENCES empleado (id_empleado);

ALTER TABLE venta
    ADD CONSTRAINT venta_fk_medio_pago FOREIGN KEY(cod_mpago)
        REFERENCES medio_pago (id_mpago);



CREATE TABLE detalle_venta (
    cod_venta NUMBER(4) NOT NULL,
    cod_producto NUMBER(4) NOT NULL,
    cantidad NUMBER(6)
);

ALTER TABLE detalle_venta
    ADD CONSTRAINT detalle_venta_pk PRIMARY KEY(cod_venta, cod_producto);

ALTER TABLE detalle_venta
    ADD CONSTRAINT det_venta_fk_venta FOREIGN KEY(cod_venta)
        REFERENCES venta (id_venta);

ALTER TABLE detalle_venta
    ADD CONSTRAINT det_venta_fk_producto FOREIGN KEY(cod_producto)
        REFERENCES producto (id_producto);

ALTER TABLE detalle_venta
    ADD CONSTRAINT ck_detalle_venta_cantidad
        CHECK (cantidad <= 0); -- condicion para que salga error si la cantidad es menor o igual a 0 
        
        

CREATE TABLE vendedor (
    id_empleado NUMBER(4) NOT NULL,
    comision_venta NUMBER(5,2)
);

ALTER TABLE vendedor
    ADD CONSTRAINT vendedor_pk PRIMARY KEY(id_empleado);

ALTER TABLE vendedor
    ADD CONSTRAINT vendedor_fk_empleado FOREIGN KEY(id_empleado)
        REFERENCES empleado (id_empleado);
        
ALTER TABLE vendedor
    ADD CONSTRAINT ck_vendedor_comision_venta
        CHECK (comision_venta >= 0 AND comision_venta <= 0.25); -- condicion de la comisión



CREATE TABLE administrativo (
    id_empleado NUMBER(4) NOT NULL
);

ALTER TABLE administrativo
    ADD CONSTRAINT administrativo_pk PRIMARY KEY(id_empleado);
    
ALTER TABLE administrativo
    ADD CONSTRAINT admin_fk_empleado FOREIGN KEY(id_empleado)
        REFERENCES empleado (id_empleado);



--------------------------------------------------------------------
-- se agregan datos a las tablas


--Se agregan valores a la tabla de region
INSERT INTO region VALUES (1, 'Región Metropolitana');
INSERT INTO region VALUES (2, 'Región de Valparaiso');
INSERT INTO region VALUES (3, 'Región del Biobio');
INSERT INTO region VALUES (4, 'Región de los Lagos');

--Se agregan valores a la tabla de afp
INSERT INTO salud (id_salud, nom_salud) VALUES (seq_salud.NEXTVAL, 'Fonasa');
INSERT INTO salud (id_salud, nom_salud) VALUES (seq_salud.NEXTVAL, 'Isapre Colmena');
INSERT INTO salud (id_salud, nom_salud) VALUES (seq_salud.NEXTVAL, 'Isapre Banmedica');
INSERT INTO salud (id_salud, nom_salud) VALUES (seq_salud.NEXTVAL, 'Isapre Cruz Blanca');

--Se agregan valores a la tabla de afp
INSERT INTO afp (nom_afp) VALUES ('Habitat');
INSERT INTO afp (nom_afp) VALUES ('Cuprum');
INSERT INTO afp (nom_afp) VALUES ('Provida');
INSERT INTO afp (nom_afp) VALUES ('Planvital');

--Se agregan valores a la tabla de medio de pago
INSERT INTO medio_pago VALUES (11, 'Efectivo');
INSERT INTO medio_pago VALUES (12, 'Tarjeta de Débito');
INSERT INTO medio_pago VALUES (13, 'Región de Crédito');
INSERT INTO medio_pago VALUES (14, 'Cheque');


--Se agregan valores a la tabla de empleado
INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
    VALUES (seq_empleado.NEXTVAL, '11111111-1', 'Marcela', 'Gonzales', 'Pérez', To_DATE('15/03/2022', 'dd/mm/yyyy'), 950000, 80000, 'S', 'Administrativo', NULL, 2050, 210);
    
INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
    VALUES (seq_empleado.NEXTVAL, '22222222-2', 'José', 'Muños', 'Ramirez', To_DATE('10/07/2021', 'dd/mm/yyyy'), 900000, 75000,'S', 'Administrativo', NULL, 2060, 216);

INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
    VALUES (seq_empleado.NEXTVAL, '33333333-3', 'Véronica', 'Soto', 'Alarcón', To_DATE('05/01/2020', 'dd/mm/yyyy'), 880000, 70000,'S', 'Vendedor', 750, 2060, 228);

INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
    VALUES (seq_empleado.NEXTVAL, '44444444-4', 'Luis', 'Reyes', 'Fuentes', To_DATE('01/04/2023', 'dd/mm/yyyy'), 560000, NULL,'S', 'Vendedor', 750, 2070, 228);

INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
    VALUES (seq_empleado.NEXTVAL, '55555555-5', 'Claudia', 'Fernández', 'Lagos', To_DATE('15/04/2023', 'dd/mm/yyyy'), 600000, NULL,'S', 'Vendedor', 753, 2070, 216);

INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
    VALUES (seq_empleado.NEXTVAL, '66666666-6', 'Carlos', 'Navarro', 'Vega', To_DATE('01/05/2023', 'dd/mm/yyyy'), 610000, NULL,'S', 'Administrativo', 753, 2060, 210);

INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
    VALUES (seq_empleado.NEXTVAL, '77777777-7', 'Javiera', 'Pino', 'Rojas', To_DATE('10/05/2023', 'dd/mm/yyyy'), 650000, NULL,'S', 'Administrativo', 750, 2050, 210);

INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
    VALUES (seq_empleado.NEXTVAL, '88888888-8', 'Diego', 'Mella', 'Contreras', To_DATE('12/05/2023', 'dd/mm/yyyy'), 620000, NULL,'S', 'Vendedor', 750, 2060, 216);

INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
    VALUES (seq_empleado.NEXTVAL, '99999999-9', 'Fernanda', 'Salas', 'Herrera', To_DATE('18/05/2023', 'dd/mm/yyyy'), 570000, NULL,'S', 'Vendedor', 753, 2070, 228);
    
INSERT INTO empleado (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
    VALUES (seq_empleado.NEXTVAL, '10101010-1', 'Tomás', 'Vidal', 'Espinoza', To_DATE('01/06/2023', 'dd/mm/yyyy'), 530000, NULL,'S', 'Vendedor', NULL, 2050, 222);    
        
    
--Se agregan valores a la tabla venta
INSERT INTO venta (fecha_venta, total_venta, cod_mpago, cod_empleado) VALUES (To_DATE('12/05/2023', 'dd/mm/yyyy'), 225990, 12, 771);  
INSERT INTO venta (fecha_venta, total_venta, cod_mpago, cod_empleado) VALUES (To_DATE('23-10-2023', 'dd/mm/yyyy'), 524990, 13, 777);
INSERT INTO venta (fecha_venta, total_venta, cod_mpago, cod_empleado) VALUES (To_DATE('17-02-2023', 'dd/mm/yyyy'), 466990, 11, 759);


--SELECT * FROM venta;


-------------------------------------------------------------------
--informe 1 recuperacion de datos

SELECT 
    id_empleado AS "Identificador",
    nombre_empleado || ' ' || apellido_paterno  || ' ' || apellido_materno AS "Nombre completo",
    sueldo_base AS "Salario",
    bono_jefatura AS "Bonificacion",
    sueldo_base + bono_jefatura AS "Salario simulado"
FROM empleado
WHERE activo = 'S' AND bono_jefatura IS NOT NULL
ORDER BY "Salario simulado" DESC;



-------------------------------------------------------------------
--informe 2 recuperacion de datos

SELECT
    nombre_empleado || ' ' || apellido_paterno  || ' ' || apellido_materno AS "Empleado",
    sueldo_base AS "Sueldo",
    sueldo_base * 8 / 100 AS "Posible Aumento",
    sueldo_base + (sueldo_base * 8 / 100) AS "Sueldo Simulado"
FROM empleado
WHERE sueldo_base >= 550000 AND sueldo_base <= 800000
ORDER BY "Sueldo" ASC;














