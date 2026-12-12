DROP DATABASE IF EXISTS marea_alta;
CREATE DATABASE marea_alta CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE marea_alta;

CREATE TABLE ubicacion (
  id_ubicacion INT AUTO_INCREMENT PRIMARY KEY,
  zona VARCHAR(10) NOT NULL,
  division VARCHAR(15) NOT NULL,
  nombre VARCHAR(100) NOT NULL,
  referencia VARCHAR(200) NULL,
  CONSTRAINT chk_ubicacion_zona CHECK (zona IN ('URBANA','RURAL')),
  CONSTRAINT chk_ubicacion_division CHECK (division IN ('BARRIO','CORREGIMIENTO','VEREDA')),
  CONSTRAINT chk_ubicacion_zona_division CHECK (
    (zona = 'URBANA' AND division = 'BARRIO')
    OR (zona = 'RURAL' AND division IN ('CORREGIMIENTO','VEREDA'))
  ),
  CONSTRAINT uq_ubicacion_nombre_division UNIQUE (nombre, division)
) ENGINE=InnoDB;

CREATE TABLE hogar (
  id_hogar INT AUTO_INCREMENT PRIMARY KEY,
  nombre_contacto VARCHAR(100) NOT NULL,
  telefono_contacto VARCHAR(20) NOT NULL,
  numero_personas INT NOT NULL,
  id_ubicacion INT NOT NULL,
  CONSTRAINT chk_hogar_personas CHECK (numero_personas > 0),
  CONSTRAINT fk_hogar_ubicacion FOREIGN KEY (id_ubicacion) REFERENCES ubicacion(id_ubicacion),
  INDEX idx_hogar_posible_duplicado (telefono_contacto, id_ubicacion)
) ENGINE=InnoDB;

CREATE TABLE condicion (
  id_condicion INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(60) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE hogar_condicion (
  id_hogar INT NOT NULL,
  id_condicion INT NOT NULL,
  PRIMARY KEY (id_hogar, id_condicion),
  CONSTRAINT fk_hogcon_hogar FOREIGN KEY (id_hogar) REFERENCES hogar(id_hogar),
  CONSTRAINT fk_hogcon_condicion FOREIGN KEY (id_condicion) REFERENCES condicion(id_condicion)
) ENGINE=InnoDB;

CREATE TABLE necesidad (
  id_necesidad INT AUTO_INCREMENT PRIMARY KEY,
  nombre_categoria VARCHAR(60) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE reporte (
  id_reporte INT AUTO_INCREMENT PRIMARY KEY,
  urgencia VARCHAR(10) NOT NULL,
  cantidad_estimada DECIMAL(10,2) NULL,
  estado VARCHAR(15) NOT NULL DEFAULT 'PENDIENTE',
  observacion VARCHAR(300) NULL,
  fecha DATE NOT NULL DEFAULT (CURRENT_DATE),
  id_hogar INT NOT NULL,
  id_necesidad INT NOT NULL,
  clave_abierta VARCHAR(25) GENERATED ALWAYS AS (
    CASE WHEN estado <> 'ATENDIDO' THEN CONCAT(id_hogar, '-', id_necesidad) END
  ) STORED,
  CONSTRAINT chk_reporte_urgencia CHECK (urgencia IN ('ALTA','MEDIA','BAJA')),
  CONSTRAINT chk_reporte_cantidad CHECK (cantidad_estimada > 0),
  CONSTRAINT chk_reporte_estado CHECK (estado IN ('PENDIENTE','EN_ATENCION','ATENDIDO')),
  CONSTRAINT fk_reporte_hogar FOREIGN KEY (id_hogar) REFERENCES hogar(id_hogar),
  CONSTRAINT fk_reporte_necesidad FOREIGN KEY (id_necesidad) REFERENCES necesidad(id_necesidad),
  CONSTRAINT uq_reporte_abierto UNIQUE (clave_abierta)
) ENGINE=InnoDB;

CREATE TABLE seguimiento (
  id_seguimiento INT AUTO_INCREMENT PRIMARY KEY,
  estado VARCHAR(15) NOT NULL,
  fecha TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  observacion VARCHAR(300) NULL,
  id_reporte INT NOT NULL,
  CONSTRAINT chk_seguimiento_estado CHECK (estado IN ('PENDIENTE','EN_ATENCION','ATENDIDO')),
  CONSTRAINT fk_seguimiento_reporte FOREIGN KEY (id_reporte) REFERENCES reporte(id_reporte)
) ENGINE=InnoDB;

CREATE TABLE donante (
  id_donante INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  tipo_donante VARCHAR(25) NOT NULL,
  telefono VARCHAR(20) NULL,
  CONSTRAINT chk_donante_tipo CHECK (tipo_donante IN
    ('PERSONA','ORGANIZACION_COMUNITARIA','EMPRESA','ENTIDAD_PUBLICA'))
) ENGINE=InnoDB;

CREATE TABLE donacion (
  id_donacion INT AUTO_INCREMENT PRIMARY KEY,
  fecha_recepcion DATE NOT NULL,
  id_donante INT NOT NULL,
  CONSTRAINT fk_donacion_donante FOREIGN KEY (id_donante) REFERENCES donante(id_donante)
) ENGINE=InnoDB;

CREATE TABLE tipo_ayuda (
  id_tipo_ayuda INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(80) NOT NULL UNIQUE,
  unidad_medida VARCHAR(20) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE detalle_donacion (
  id_detalle_donacion INT AUTO_INCREMENT PRIMARY KEY,
  cantidad_recibida DECIMAL(10,2) NOT NULL,
  id_donacion INT NOT NULL,
  id_tipo_ayuda INT NOT NULL,
  CONSTRAINT chk_detdon_cantidad CHECK (cantidad_recibida > 0),
  CONSTRAINT fk_detdon_donacion FOREIGN KEY (id_donacion) REFERENCES donacion(id_donacion),
  CONSTRAINT fk_detdon_tipo FOREIGN KEY (id_tipo_ayuda) REFERENCES tipo_ayuda(id_tipo_ayuda),
  CONSTRAINT uq_detdon UNIQUE (id_donacion, id_tipo_ayuda)
) ENGINE=InnoDB;

CREATE TABLE punto_atencion (
  id_punto INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL UNIQUE,
  direccion VARCHAR(150) NOT NULL,
  estado_habilitado BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE usuario (
  id_usuario INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  telefono VARCHAR(20) NULL,
  estado VARCHAR(10) NOT NULL DEFAULT 'ACTIVO',
  CONSTRAINT chk_usuario_estado CHECK (estado IN ('ACTIVO','INACTIVO'))
) ENGINE=InnoDB;

CREATE TABLE funcion (
  id_funcion INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL UNIQUE,
  descripcion VARCHAR(200) NULL
) ENGINE=InnoDB;

CREATE TABLE usuario_funcion (
  id_usuario_funcion INT AUTO_INCREMENT PRIMARY KEY,
  fecha_inicio DATE NOT NULL,
  fecha_fin DATE NULL,
  estado VARCHAR(10) NOT NULL DEFAULT 'ACTIVA',
  id_usuario INT NOT NULL,
  id_funcion INT NOT NULL,
  CONSTRAINT chk_usufun_estado CHECK (estado IN ('ACTIVA','INACTIVA')),
  CONSTRAINT chk_usufun_fechas CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
  CONSTRAINT fk_usufun_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario),
  CONSTRAINT fk_usufun_funcion FOREIGN KEY (id_funcion) REFERENCES funcion(id_funcion),
  CONSTRAINT uq_usufun UNIQUE (id_usuario, id_funcion, fecha_inicio)
) ENGINE=InnoDB;

CREATE TABLE equipo (
  id_equipo INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE usuario_equipo (
  id_usuario INT NOT NULL,
  id_equipo INT NOT NULL,
  PRIMARY KEY (id_usuario, id_equipo),
  CONSTRAINT fk_usueq_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario),
  CONSTRAINT fk_usueq_equipo FOREIGN KEY (id_equipo) REFERENCES equipo(id_equipo)
) ENGINE=InnoDB;

CREATE TABLE jornada (
  id_jornada INT AUTO_INCREMENT PRIMARY KEY,
  fecha DATE NOT NULL,
  estado VARCHAR(12) NOT NULL DEFAULT 'PROGRAMADA',
  id_equipo INT NOT NULL,
  id_ubicacion INT NOT NULL,
  CONSTRAINT chk_jornada_estado CHECK (estado IN ('PROGRAMADA','EN_CURSO','FINALIZADA')),
  CONSTRAINT fk_jornada_equipo FOREIGN KEY (id_equipo) REFERENCES equipo(id_equipo),
  CONSTRAINT fk_jornada_ubicacion FOREIGN KEY (id_ubicacion) REFERENCES ubicacion(id_ubicacion),
  CONSTRAINT uq_jornada_equipo_fecha UNIQUE (id_equipo, fecha)
) ENGINE=InnoDB;

CREATE TABLE entrega (
  id_entrega INT AUTO_INCREMENT PRIMARY KEY,
  fecha_entrega DATE NOT NULL,
  fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  estado VARCHAR(12) NOT NULL DEFAULT 'PENDIENTE',
  id_hogar INT NOT NULL,
  id_punto INT NOT NULL,
  id_usuario INT NOT NULL,
  id_jornada INT NULL,
  CONSTRAINT chk_entrega_estado CHECK (estado IN ('PENDIENTE','CONFIRMADA')),
  CONSTRAINT chk_entrega_fechas CHECK (DATE(fecha_registro) >= fecha_entrega),
  CONSTRAINT fk_entrega_hogar FOREIGN KEY (id_hogar) REFERENCES hogar(id_hogar),
  CONSTRAINT fk_entrega_punto FOREIGN KEY (id_punto) REFERENCES punto_atencion(id_punto),
  CONSTRAINT fk_entrega_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario),
  CONSTRAINT fk_entrega_jornada FOREIGN KEY (id_jornada) REFERENCES jornada(id_jornada)
) ENGINE=InnoDB;

CREATE TABLE detalle_entrega (
  id_detalle_entrega INT AUTO_INCREMENT PRIMARY KEY,
  cantidad_entregada DECIMAL(10,2) NOT NULL,
  id_entrega INT NOT NULL,
  id_tipo_ayuda INT NOT NULL,
  CONSTRAINT chk_detent_cantidad CHECK (cantidad_entregada > 0),
  CONSTRAINT fk_detent_entrega FOREIGN KEY (id_entrega) REFERENCES entrega(id_entrega),
  CONSTRAINT fk_detent_tipo FOREIGN KEY (id_tipo_ayuda) REFERENCES tipo_ayuda(id_tipo_ayuda),
  CONSTRAINT uq_detent UNIQUE (id_entrega, id_tipo_ayuda)
) ENGINE=InnoDB;

INSERT INTO ubicacion (zona, division, nombre, referencia) VALUES
('URBANA','BARRIO','Lleras','Cerca del parque'),
('URBANA','BARRIO','Pueblo Nuevo',NULL),
('RURAL','CORREGIMIENTO','Bajo Calima','Sobre la via principal');

INSERT INTO hogar (nombre_contacto, telefono_contacto, numero_personas, id_ubicacion) VALUES
('Maria Prueba','3000000001',5,1),
('Pedro Ejemplo','3000000002',3,2),
('Rosa Ficticia','3000000003',6,3);

INSERT INTO condicion (nombre) VALUES
('Ninos pequenos'),('Personas mayores'),('Gestantes'),('Movilidad reducida');

INSERT INTO hogar_condicion (id_hogar, id_condicion) VALUES
(1,1),(1,2),(2,3),(3,1);

INSERT INTO necesidad (nombre_categoria) VALUES
('Agua'),('Alimentos'),('Aseo');

INSERT INTO reporte (urgencia, cantidad_estimada, estado, observacion, fecha, id_hogar, id_necesidad) VALUES
('ALTA', 60.00, 'PENDIENTE', 'Sin agua potable', '2026-08-12', 1, 1),
('MEDIA', 20.00, 'EN_ATENCION', NULL, '2026-08-12', 2, 2),
('BAJA', NULL, 'ATENDIDO', 'Ya recibieron el kit', '2026-08-13', 3, 3);

INSERT INTO seguimiento (estado, observacion, id_reporte) VALUES
('PENDIENTE','Reporte creado',1),
('PENDIENTE','Reporte creado',2),
('EN_ATENCION','Se asigno a una jornada',2),
('PENDIENTE','Reporte creado',3),
('ATENDIDO','Entrega confirmada',3);

INSERT INTO donante (nombre, tipo_donante, telefono) VALUES
('Ana Donante','PERSONA','3100000001'),
('Empresa Ejemplo S.A.','EMPRESA',NULL);

INSERT INTO donacion (fecha_recepcion, id_donante) VALUES
('2026-08-14',1),('2026-08-15',2);

INSERT INTO tipo_ayuda (nombre, unidad_medida) VALUES
('Agua potable','litros'),('Arroz','libras'),('Kit de aseo','unidades');

INSERT INTO detalle_donacion (cantidad_recibida, id_donacion, id_tipo_ayuda) VALUES
(200.00,1,1),(100.00,1,2),(50.00,2,3),(300.00,2,1);

INSERT INTO punto_atencion (nombre, direccion) VALUES
('Coliseo Municipal','Centro'),
('Colegio Ejemplo','Barrio Lleras');

INSERT INTO usuario (nombre, telefono) VALUES
('Laura Registradora','3200000001'),
('Carlos Coordinador','3200000002');

INSERT INTO funcion (nombre, descripcion) VALUES
('Registrador','Registra las entregas'),
('Coordinador','Coordina las jornadas');

INSERT INTO usuario_funcion (fecha_inicio, fecha_fin, estado, id_usuario, id_funcion) VALUES
('2026-08-11',NULL,'ACTIVA',1,1),
('2026-08-11',NULL,'ACTIVA',2,2);

INSERT INTO equipo (nombre) VALUES ('Equipo Norte');

INSERT INTO usuario_equipo (id_usuario, id_equipo) VALUES (1,1),(2,1);

INSERT INTO jornada (fecha, estado, id_equipo, id_ubicacion) VALUES
('2026-08-16','FINALIZADA',1,1);

INSERT INTO entrega (fecha_entrega, estado, id_hogar, id_punto, id_usuario, id_jornada) VALUES
('2026-08-16','CONFIRMADA',1,1,1,1),
('2026-08-17','PENDIENTE',2,2,1,NULL);

INSERT INTO detalle_entrega (cantidad_entregada, id_entrega, id_tipo_ayuda) VALUES
(60.00,1,1),(20.00,1,2),(10.00,2,3);

SELECT t.id_tipo_ayuda, t.nombre, t.unidad_medida,
       COALESCE((SELECT SUM(dd.cantidad_recibida)
                 FROM detalle_donacion dd
                 WHERE dd.id_tipo_ayuda = t.id_tipo_ayuda), 0)
     - COALESCE((SELECT SUM(de.cantidad_entregada)
                 FROM detalle_entrega de
                 JOIN entrega e ON e.id_entrega = de.id_entrega
                 WHERE de.id_tipo_ayuda = t.id_tipo_ayuda
                   AND e.estado = 'CONFIRMADA'), 0) AS disponible
FROM tipo_ayuda t;
