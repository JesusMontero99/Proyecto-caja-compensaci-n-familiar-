-- =====================================================
-- Script de Creación de Base de Datos
-- bd_caja_compensacion
-- =====================================================

-- Crear la base de datos
CREATE DATABASE IF NOT EXISTS bd_caja_compensacion
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE bd_caja_compensacion;

-- =====================================================
-- TABLA: EMPRESA
-- =====================================================
CREATE TABLE EMPRESA (
    Id_Empresa INT AUTO_INCREMENT PRIMARY KEY,
    Razon_social VARCHAR(100) NOT NULL,
    Nit VARCHAR(20) NOT NULL UNIQUE,
    Direccion VARCHAR(200),
    Telefono VARCHAR(20),
    Correo VARCHAR(100),
    Contacto_nombre VARCHAR(100),
    Contacto_cargo VARCHAR(100),
    Contacto_telefono VARCHAR(20),
    Contacto_correo VARCHAR(100),
    
    INDEX idx_nit (Nit),
    INDEX idx_razon_social (Razon_social)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLA: CLIENTES
-- =====================================================
CREATE TABLE CLIENTES (
    Id_Cliente INT AUTO_INCREMENT PRIMARY KEY,
    Id_Empresa INT NULL,
    Nombre VARCHAR(100) NOT NULL,
    Apellido VARCHAR(100) NOT NULL,
    Tipo_documento VARCHAR(20) NOT NULL,
    Documento_identidad VARCHAR(20) NOT NULL UNIQUE,
    Telefono VARCHAR(20),
    Correo VARCHAR(100),
    Direccion VARCHAR(200),
    Tipo_cliente ENUM('individual', 'corporativo') NOT NULL DEFAULT 'individual',
    Fecha_registro DATE NOT NULL DEFAULT (CURRENT_DATE),
    
    CONSTRAINT fk_cliente_empresa 
        FOREIGN KEY (Id_Empresa) 
        REFERENCES EMPRESA(Id_Empresa)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    
    INDEX idx_documento (Documento_identidad),
    INDEX idx_tipo_cliente (Tipo_cliente),
    INDEX idx_empresa (Id_Empresa)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Nota: La validación de que Id_Empresa sea NULL solo para clientes 'individual'
-- debe implementarse mediante un TRIGGER debido a limitaciones de MySQL con
-- CHECK constraints en columnas con foreign keys
-- =====================================================
-- TABLA: FORMADORES
-- =====================================================
CREATE TABLE FORMADORES (
    Id_Formador INT AUTO_INCREMENT PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL,
    Apellido VARCHAR(100) NOT NULL,
    Profesion VARCHAR(100),
    Anios_experiencia INT,
    Telefono VARCHAR(20),
    Correo VARCHAR(100) UNIQUE,
    
    INDEX idx_nombre_apellido (Nombre, Apellido),
    INDEX idx_correo (Correo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLA: CURSOS
-- =====================================================
CREATE TABLE CURSOS (
    Id_Curso INT AUTO_INCREMENT PRIMARY KEY,
    Id_Formador INT NOT NULL,
    Nombre_curso VARCHAR(100) NOT NULL,
    Descripcion TEXT,
    Categoria ENUM('educacion', 'capacitacion_laboral', 'bienestar', 'desarrollo_personal') NOT NULL,
    Duracion_horas INT NOT NULL,
    Fecha_inicio DATE NOT NULL,
    Fecha_fin DATE NOT NULL,
    Horario VARCHAR(200),
    Ubicacion VARCHAR(200),
    Costo DECIMAL(10,2) NOT NULL,
    Cupo_maximo INT NOT NULL,
    
    CONSTRAINT fk_curso_formador 
        FOREIGN KEY (Id_Formador) 
        REFERENCES FORMADORES(Id_Formador)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
    CONSTRAINT chk_fechas_curso 
        CHECK (Fecha_fin >= Fecha_inicio),
    
    CONSTRAINT chk_duracion_positiva 
        CHECK (Duracion_horas > 0),
    
    CONSTRAINT chk_costo_positivo 
        CHECK (Costo >= 0),
    
    CONSTRAINT chk_cupo_positivo 
        CHECK (Cupo_maximo > 0),
    
    INDEX idx_formador (Id_Formador),
    INDEX idx_categoria (Categoria),
    INDEX idx_fechas (Fecha_inicio, Fecha_fin),
    INDEX idx_nombre_curso (Nombre_curso)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLA: INSCRIPCION
-- =====================================================
CREATE TABLE INSCRIPCION (
    Id_Inscripcion INT AUTO_INCREMENT PRIMARY KEY,
    Id_Cliente INT NOT NULL,
    Id_Curso INT NOT NULL,
    Fecha_inscripcion DATE NOT NULL DEFAULT (CURRENT_DATE),
    Estado ENUM('inscrito', 'cursando', 'completado', 'retirado') NOT NULL DEFAULT 'inscrito',
    
    CONSTRAINT fk_inscripcion_cliente 
        FOREIGN KEY (Id_Cliente) 
        REFERENCES CLIENTES(Id_Cliente)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
    CONSTRAINT fk_inscripcion_curso 
        FOREIGN KEY (Id_Curso) 
        REFERENCES CURSOS(Id_Curso)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
    -- Un cliente no puede inscribirse dos veces en el mismo curso
    CONSTRAINT uk_cliente_curso 
        UNIQUE (Id_Cliente, Id_Curso),
    
    INDEX idx_cliente (Id_Cliente),
    INDEX idx_curso (Id_Curso),
    INDEX idx_estado (Estado),
    INDEX idx_fecha_inscripcion (Fecha_inscripcion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLA: PAGOS
-- =====================================================
CREATE TABLE PAGOS (
    Id_Pago INT AUTO_INCREMENT PRIMARY KEY,
    Id_Inscripcion INT NOT NULL,
    Monto DECIMAL(10,2) NOT NULL,
    Fecha_pago DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Metodo_pago ENUM('efectivo', 'tarjeta_debito', 'tarjeta_credito', 'transferencia') NOT NULL,
    Estado_pago ENUM('pendiente', 'completado', 'cancelado') NOT NULL DEFAULT 'pendiente',
    
    CONSTRAINT fk_pago_inscripcion 
        FOREIGN KEY (Id_Inscripcion) 
        REFERENCES INSCRIPCION(Id_Inscripcion)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
    CONSTRAINT chk_monto_positivo 
        CHECK (Monto > 0),
    
    INDEX idx_inscripcion (Id_Inscripcion),
    INDEX idx_estado_pago (Estado_pago),
    INDEX idx_fecha_pago (Fecha_pago),
    INDEX idx_metodo_pago (Metodo_pago)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLA: CERTIFICADOS
-- =====================================================
CREATE TABLE CERTIFICADOS (
    Id_Certificado INT AUTO_INCREMENT PRIMARY KEY,
    Id_Inscripcion INT NOT NULL UNIQUE,
    Codigo_certificado VARCHAR(50) NOT NULL UNIQUE,
    Fecha_emision DATE NOT NULL DEFAULT (CURRENT_DATE),
    Url_certificado VARCHAR(400),
    
    CONSTRAINT fk_certificado_inscripcion 
        FOREIGN KEY (Id_Inscripcion) 
        REFERENCES INSCRIPCION(Id_Inscripcion)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
    INDEX idx_codigo_certificado (Codigo_certificado),
    INDEX idx_fecha_emision (Fecha_emision)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TRIGGERS PARA VALIDACIONES
-- =====================================================

-- Trigger para validar que los clientes individuales no tengan empresa
-- y clientes corporativos sí tengan empresa

DELIMITER $

CREATE TRIGGER trg_validar_cliente_empresa_insert
BEFORE INSERT ON CLIENTES
FOR EACH ROW
BEGIN
    IF (NEW.Tipo_cliente = 'individual' AND NEW.Id_Empresa IS NOT NULL) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Los clientes individuales no pueden tener una empresa asociada (Id_Empresa debe ser NULL)';
    END IF;
    
    IF (NEW.Tipo_cliente = 'corporativo' AND NEW.Id_Empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Los clientes corporativos deben tener una empresa asociada (Id_Empresa no puede ser NULL)';
    END IF;
END$

CREATE TRIGGER trg_validar_cliente_empresa_update
BEFORE UPDATE ON CLIENTES
FOR EACH ROW
BEGIN
    IF (NEW.Tipo_cliente = 'individual' AND NEW.Id_Empresa IS NOT NULL) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Los clientes individuales no pueden tener una empresa asociada (Id_Empresa debe ser NULL)';
    END IF;
    
    IF (NEW.Tipo_cliente = 'corporativo' AND NEW.Id_Empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Los clientes corporativos deben tener una empresa asociada (Id_Empresa no puede ser NULL)';
    END IF;
END$

DELIMITER ;

-- =====================================================
-- FIN DEL SCRIPT
-- =====================================================