-- Crear la base de datos
CREATE DATABASE IF NOT EXISTS Aprendizaje_en_Linea;

-- Seleccionar la base de datos
USE Aprendizaje_en_Linea;

-- Eliminar tablas si ya existen
DROP TABLE IF EXISTS ventas_cursos;
DROP TABLE IF EXISTS usuarios_examenes;
DROP TABLE IF EXISTS ventas;
DROP TABLE IF EXISTS cursos_usuarios;
DROP TABLE IF EXISTS examenes;
DROP TABLE IF EXISTS lecciones;
DROP TABLE IF EXISTS modulos;
DROP TABLE IF EXISTS cursos;
DROP TABLE IF EXISTS usuarios;
DROP TABLE IF EXISTS ciudades;
DROP TABLE IF EXISTS paises;
DROP TABLE IF EXISTS roles;

-- Crear tabla de roles
CREATE TABLE roles (
    rolID INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(255) UNIQUE NOT NULL
);

-- Crear tabla de países
CREATE TABLE paises (
    paisID INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(255) UNIQUE NOT NULL
);

-- Crear tabla de ciudades
CREATE TABLE ciudades (
    ciudadID INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL,
    paisID INT,
    FOREIGN KEY (paisID) REFERENCES paises(paisID)
);


-- Crear tabla de usuarios
CREATE TABLE usuarios (
    usuarioID INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL,
    apellidos VARCHAR(255) NOT NULL,
    nombreUsuario VARCHAR(255) UNIQUE NOT NULL,
    correoElectronico VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    fechaRegistro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ciudadID INT,
    rolID INT,
    ocultarDatos BOOLEAN DEFAULT FALSE,
    estado ENUM('activo', 'suspendido', 'inactivo') DEFAULT 'activo',
    FOREIGN KEY (ciudadID) REFERENCES ciudades(ciudadID),
    FOREIGN KEY (rolID) REFERENCES roles(rolID)
);

-- Crear tabla de cursos
CREATE TABLE cursos (
    cursoID INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL,
    descripcion TEXT,
    instructorID INT NOT NULL DEFAULT 1,
    fechaCreacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (instructorID) REFERENCES usuarios(usuarioID)
);

-- Crear tabla de módulos
CREATE TABLE modulos (
    moduloID INT AUTO_INCREMENT PRIMARY KEY,
    cursoID INT,
    nombre VARCHAR(255) NOT NULL,
    descripcion TEXT,
    orden INT NOT NULL,
    FOREIGN KEY (cursoID) REFERENCES cursos(cursoID)
);

-- Crear tabla de lecciones
CREATE TABLE lecciones (
    leccionID INT AUTO_INCREMENT PRIMARY KEY,
    moduloID INT,
    nombre VARCHAR(255) NOT NULL,
    contenido TEXT,
    tipo ENUM('documento', 'video', 'presentacion', 'cuestionario') NOT NULL,
    FOREIGN KEY (moduloID) REFERENCES modulos(moduloID)
);

-- Crear tabla de exámenes
CREATE TABLE examenes (
    examenID INT AUTO_INCREMENT PRIMARY KEY,
    cursoID INT,
    nombre VARCHAR(255) NOT NULL,
    descripcion TEXT,
    fechaCreacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (cursoID) REFERENCES cursos(cursoID)
);

-- Crear tabla de relación entre usuarios y cursos
CREATE TABLE cursos_usuarios (
    usuarioID INT,
    cursoID INT,
    fechaInscripcion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fechaFinalizacion TIMESTAMP,
    calificacion DECIMAL(5,2),
    fechaCertificacion TIMESTAMP,
    PRIMARY KEY (usuarioID, cursoID),
    FOREIGN KEY (usuarioID) REFERENCES usuarios(usuarioID),
    FOREIGN KEY (cursoID) REFERENCES cursos(cursoID)
);

-- Crear tabla de ventas
CREATE TABLE ventas (
    ventaID INT AUTO_INCREMENT PRIMARY KEY,
    usuarioID INT,
    codigoVenta VARCHAR(255) UNIQUE NOT NULL,
    descuento DECIMAL(5,2),
    FOREIGN KEY (usuarioID) REFERENCES usuarios(usuarioID)
);

-- Crear tabla intermedia entre ventas y cursos
CREATE TABLE ventas_cursos (
    ventaID INT,
    cursoID INT,
    PRIMARY KEY (ventaID, cursoID),
    FOREIGN KEY (ventaID) REFERENCES ventas(ventaID),
    FOREIGN KEY (cursoID) REFERENCES cursos(cursoID)
);

-- Crear tabla intermedia entre usuarios y exámenes
CREATE TABLE usuarios_examenes (
    usuarioID INT,
    examenID INT,
    calificacion DECIMAL(5,2),
    fechaPresentacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (usuarioID, examenID),
    FOREIGN KEY (usuarioID) REFERENCES usuarios(usuarioID),
    FOREIGN KEY (examenID) REFERENCES examenes(examenID)
);





-- PROCEDIMIENTOS ALMACENADOS
-- USE Aprendizaje_en_Linea;


DROP PROCEDURE IF EXISTS Registrar;
DROP PROCEDURE IF EXISTS LoginUsuario;
DROP PROCEDURE IF EXISTS CrearCurso;
DROP PROCEDURE IF EXISTS InscribirUsuarioEnCurso;
DROP PROCEDURE IF EXISTS ActualizarCalificacion;
DROP PROCEDURE IF EXISTS ObtenerCursosInstructor;
DROP PROCEDURE IF EXISTS ObtenerEstudiantesCurso;
DROP PROCEDURE IF EXISTS CompletarCurso;
DROP PROCEDURE IF EXISTS GenerarCertificado;
DROP PROCEDURE IF EXISTS AnadirModulo;
DROP PROCEDURE IF EXISTS AnadirLeccion;
DROP PROCEDURE IF EXISTS ObtenerProgresoCurso;
DROP PROCEDURE IF EXISTS CambiarEstadoUsuario;
DROP PROCEDURE IF EXISTS ObtenerExamenesCurso;
DROP PROCEDURE IF EXISTS RegistrarVenta;
DROP PROCEDURE IF EXISTS ObtenerEstadisticasCurso;
DROP PROCEDURE IF EXISTS EliminarUsuario;


-- Procedimiento para Registrar un nuevo usuario
DELIMITER //
CREATE PROCEDURE Registrar(
    IN _nombre VARCHAR(255),
    IN _apellidos VARCHAR(255),
    IN _nombreUsuario VARCHAR(255),
    IN _correoElectronico VARCHAR(255),
    IN _password VARCHAR(255),
    IN _ciudadID INT,
    IN _rolID INT,
    OUT _resultado INT
)
BEGIN
    DECLARE existe VARCHAR(255);
    SET existe = NULL;
    
    SELECT nombreUsuario FROM usuarios WHERE nombreUsuario LIKE _nombreUsuario
    INTO existe;
    
    IF(_nombre IS NULL OR _nombre LIKE "") THEN
        SET _resultado = -1; -- Caso nombre vacío
    ELSEIF(_apellidos IS NULL OR _apellidos LIKE "") THEN
        SET _resultado = -2; -- Caso apellidos vacíos
    ELSEIF(existe IS NOT NULL) THEN
        SET _resultado = -3; -- Caso usuario ya existe
    ELSE
        INSERT INTO usuarios(nombre, apellidos, nombreUsuario, correoElectronico, password, ciudadID, rolID)
        VALUES(_nombre, _apellidos, _nombreUsuario, _correoElectronico, _password, _ciudadID, _rolID);
        SET _resultado = 0; -- TODO OK
    END IF;            
END//
DELIMITER ;

-- Procedimiento para Login de usuario
DELIMITER //
CREATE PROCEDURE LoginUsuario(
    IN _nombreUsuario VARCHAR(255),
    IN _password VARCHAR(255),
    OUT _resultado INT
)
BEGIN
    DECLARE existe VARCHAR(255);
    DECLARE passCorrecta VARCHAR(255);    
    SET existe = NULL;
    SET passCorrecta = NULL;
    
    SELECT nombreUsuario FROM usuarios WHERE nombreUsuario LIKE _nombreUsuario
    INTO existe;
    SELECT password FROM usuarios WHERE nombreUsuario LIKE _nombreUsuario AND password LIKE _password
    INTO passCorrecta;
    
    IF(_nombreUsuario LIKE "" OR _nombreUsuario IS NULL) THEN
        SET _resultado = -1; -- Caso nombre de usuario vacío o nulo
    ELSEIF(existe IS NULL) THEN
        SET _resultado = -2; -- Caso usuario no existe
    ELSEIF(passCorrecta IS NULL) THEN
        SET _resultado = -3; -- Caso contraseña incorrecta
    ELSE
        SET _resultado = 0; -- TODO OK (Contraseña correcta)
    END IF;
END//
DELIMITER ;


DELIMITER //
-- 2. Crear un nuevo curso
CREATE PROCEDURE CrearCurso(
    IN p_nombre VARCHAR(255),
    IN p_descripcion TEXT,
    IN p_instructorID INT,
    OUT p_resultado INT
)
BEGIN
    DECLARE instructor_existe INT;

    SELECT COUNT(*) INTO instructor_existe
    FROM usuarios
    WHERE usuarioID = p_instructorID AND rolID = (SELECT rolID FROM roles WHERE nombre = 'instructor');

    IF (p_nombre IS NULL OR p_nombre LIKE '') THEN
        SET p_resultado = -1; -- Nombre de curso vacío
    ELSEIF instructor_existe = 0 THEN
        SET p_resultado = -2; -- El instructor no existe o no tiene el rol adecuado
    ELSE
        INSERT INTO cursos (nombre, descripcion, instructorID)
        VALUES (p_nombre, p_descripcion, p_instructorID);
        SET p_resultado = 0; -- Curso creado exitosamente
    END IF;
END//
DELIMITER ;


DELIMITER //
-- 3. Inscribir usuario en un curso
CREATE PROCEDURE InscribirUsuarioEnCurso(
    IN p_usuarioID INT,
    IN p_cursoID INT,
    OUT p_resultado INT
)
BEGIN
    DECLARE inscripcion_existe INT;
    DECLARE usuario_existe INT;
    DECLARE curso_existe INT;

    SELECT COUNT(*) INTO usuario_existe FROM usuarios WHERE usuarioID = p_usuarioID;
    SELECT COUNT(*) INTO curso_existe FROM cursos WHERE cursoID = p_cursoID;
    SELECT COUNT(*) INTO inscripcion_existe
    FROM cursos_usuarios
    WHERE usuarioID = p_usuarioID AND cursoID = p_cursoID;

    IF usuario_existe = 0 THEN
        SET p_resultado = -1; -- El usuario no existe
    ELSEIF curso_existe = 0 THEN
        SET p_resultado = -2; -- El curso no existe
    ELSEIF inscripcion_existe > 0 THEN
        SET p_resultado = -3; -- El usuario ya está inscrito en este curso
    ELSE
        INSERT INTO cursos_usuarios (usuarioID, cursoID)
        VALUES (p_usuarioID, p_cursoID);
        SET p_resultado = 0; -- Inscripción exitosa
    END IF;
END//
DELIMITER ;

DELIMITER //
-- 4. Actualizar calificación de un usuario en un curso
CREATE PROCEDURE ActualizarCalificacion(
    IN p_usuarioID INT,
    IN p_cursoID INT,
    IN p_calificacion DECIMAL(5,2),
    OUT p_resultado INT
)
BEGIN
    DECLARE inscripcion_existe INT;
    DECLARE usuario_existe INT;
    DECLARE curso_existe INT;

    SELECT COUNT(*) INTO usuario_existe FROM usuarios WHERE usuarioID = p_usuarioID;
    SELECT COUNT(*) INTO curso_existe FROM cursos WHERE cursoID = p_cursoID;
    SELECT COUNT(*) INTO inscripcion_existe
    FROM cursos_usuarios
    WHERE usuarioID = p_usuarioID AND cursoID = p_cursoID;

    IF usuario_existe = 0 THEN
        SET p_resultado = -1; -- El usuario no existe
    ELSEIF curso_existe = 0 THEN
        SET p_resultado = -2; -- El curso no existe
    ELSEIF inscripcion_existe = 0 THEN
        SET p_resultado = -3; -- El usuario no está inscrito en este curso
    ELSEIF (p_calificacion < 0 OR p_calificacion > 100) THEN
      SET p_resultado = -4; -- Calificación fuera de rango
    ELSE
        UPDATE cursos_usuarios
        SET calificacion = p_calificacion
        WHERE usuarioID = p_usuarioID AND cursoID = p_cursoID;
        SET p_resultado = 0; -- Calificación actualizada exitosamente
    END IF;
END//
DELIMITER ;

DELIMITER //
-- 5. Obtener lista de cursos de un instructor (Sin Cambios, solo consulta)
CREATE PROCEDURE ObtenerCursosInstructor(
    IN p_instructorID INT
)
BEGIN
    SELECT c.cursoID, c.nombre, c.descripcion, c.fechaCreacion
    FROM cursos c
    WHERE c.instructorID = p_instructorID;
END//
DELIMITER ;

DELIMITER //
-- 6. Obtener lista de estudiantes inscritos en un curso (Sin Cambios, solo consulta)
CREATE PROCEDURE ObtenerEstudiantesCurso(
    IN p_cursoID INT
)
BEGIN
    SELECT u.usuarioID, u.nombre, u.apellidos, u.correoElectronico, cu.fechaInscripcion
    FROM usuarios u
    JOIN cursos_usuarios cu ON u.usuarioID = cu.usuarioID
    WHERE cu.cursoID = p_cursoID;
END//
DELIMITER ;

DELIMITER //
-- 7. Marcar curso como completado
CREATE PROCEDURE CompletarCurso(
    IN p_usuarioID INT,
    IN p_cursoID INT,
    OUT p_resultado INT
)
BEGIN
    DECLARE inscripcion_existe INT;
    DECLARE usuario_existe INT;
    DECLARE curso_existe INT;

    SELECT COUNT(*) INTO usuario_existe FROM usuarios WHERE usuarioID = p_usuarioID;
    SELECT COUNT(*) INTO curso_existe FROM cursos WHERE cursoID = p_cursoID;
    SELECT COUNT(*) INTO inscripcion_existe
    FROM cursos_usuarios
    WHERE usuarioID = p_usuarioID AND cursoID = p_cursoID;

    IF usuario_existe = 0 THEN
        SET p_resultado = -1; -- El usuario no existe
    ELSEIF curso_existe = 0 THEN
        SET p_resultado = -2; -- El curso no existe
    ELSEIF inscripcion_existe = 0 THEN
        SET p_resultado = -3; -- El usuario no está inscrito en este curso
    ELSE
        UPDATE cursos_usuarios
        SET fechaFinalizacion = CURRENT_TIMESTAMP
        WHERE usuarioID = p_usuarioID AND cursoID = p_cursoID;
        SET p_resultado = 0; -- Curso marcado como completado exitosamente
    END IF;
END//
DELIMITER ;

DELIMITER //
-- 8. Generar certificado
CREATE PROCEDURE GenerarCertificado(
    IN p_usuarioID INT,
    IN p_cursoID INT,
    OUT p_resultado INT
)
BEGIN
    DECLARE curso_completado INT;
    DECLARE usuario_existe INT;
    DECLARE curso_existe INT;

    SELECT COUNT(*) INTO usuario_existe FROM usuarios WHERE usuarioID = p_usuarioID;
    SELECT COUNT(*) INTO curso_existe FROM cursos WHERE cursoID = p_cursoID;
    SELECT COUNT(*) INTO curso_completado
    FROM cursos_usuarios
    WHERE usuarioID = p_usuarioID AND cursoID = p_cursoID AND fechaFinalizacion IS NOT NULL;

    IF usuario_existe = 0 THEN
        SET p_resultado = -1; -- El usuario no existe
    ELSEIF curso_existe = 0 THEN
        SET p_resultado = -2; -- El curso no existe
    ELSEIF curso_completado = 0 THEN
        SET p_resultado = -3; -- El usuario no ha completado este curso
    ELSE
        UPDATE cursos_usuarios
        SET fechaCertificacion = CURRENT_TIMESTAMP
        WHERE usuarioID = p_usuarioID AND cursoID = p_cursoID;
        SET p_resultado = 0; -- Certificado generado exitosamente
    END IF;
END//
DELIMITER ;

DELIMITER //
-- 9. Añadir módulo a un curso
CREATE PROCEDURE AnadirModulo(
    IN p_cursoID INT,
    IN p_nombre VARCHAR(255),
    IN p_descripcion TEXT,
    IN p_orden INT,
    OUT p_resultado INT
)
BEGIN
    DECLARE curso_existe INT;

    SELECT COUNT(*) INTO curso_existe
    FROM cursos
    WHERE cursoID = p_cursoID;

    IF curso_existe = 0 THEN
        SET p_resultado = -1; -- El curso no existe
    ELSEIF (p_nombre IS NULL OR p_nombre LIKE '') THEN
        SET p_resultado = -2; -- Nombre del módulo vacío
    ELSE
        INSERT INTO modulos (cursoID, nombre, descripcion, orden)
        VALUES (p_cursoID, p_nombre, p_descripcion, p_orden);
        SET p_resultado = 0; -- Módulo añadido exitosamente
    END IF;
END//
DELIMITER ;

DELIMITER //
-- 10. Añadir lección a un módulo
CREATE PROCEDURE AnadirLeccion(
    IN p_moduloID INT,
    IN p_nombre VARCHAR(255),
    IN p_contenido TEXT,
    IN p_tipo ENUM('documento', 'video', 'presentacion', 'cuestionario'),
    OUT p_resultado INT
)
BEGIN
    DECLARE modulo_existe INT;

    SELECT COUNT(*) INTO modulo_existe
    FROM modulos
    WHERE moduloID = p_moduloID;

    IF modulo_existe = 0 THEN
        SET p_resultado = -1; -- El módulo no existe
    ELSEIF (p_nombre IS NULL OR p_nombre LIKE '') THEN
        SET p_resultado = -2; -- Nombre de la lección vacío
    ELSE
        INSERT INTO lecciones (moduloID, nombre, contenido, tipo)
        VALUES (p_moduloID, p_nombre, p_contenido, p_tipo);
        SET p_resultado = 0; -- Lección añadida exitosamente
    END IF;
END//
DELIMITER ;

DELIMITER //
-- 11. Obtener progreso de un estudiante en un curso (Sin Cambios, solo consulta)
CREATE PROCEDURE ObtenerProgresoCurso(
    IN p_usuarioID INT,
    IN p_cursoID INT
)
BEGIN
    SELECT cu.fechaInscripcion, cu.fechaFinalizacion, cu.calificacion, cu.fechaCertificacion
    FROM cursos_usuarios cu
    WHERE cu.usuarioID = p_usuarioID AND cu.cursoID = p_cursoID;
END//
DELIMITER ;

DELIMITER //
-- 12. Cambiar estado de un usuario
CREATE PROCEDURE CambiarEstadoUsuario(
    IN p_usuarioID INT,
    IN p_nuevoEstado ENUM('activo', 'suspendido', 'inactivo'),
    OUT p_resultado INT
)
BEGIN
    DECLARE usuario_existe INT;

    SELECT COUNT(*) INTO usuario_existe
    FROM usuarios
    WHERE usuarioID = p_usuarioID;

    IF usuario_existe = 0 THEN
        SET p_resultado = -1; -- El usuario no existe
    ELSEIF (p_nuevoEstado NOT IN ('activo', 'suspendido', 'inactivo')) THEN
        SET p_resultado = -2; -- Estado inválido
    ELSE
        UPDATE usuarios
        SET estado = p_nuevoEstado
        WHERE usuarioID = p_usuarioID;
        SET p_resultado = 0; -- Estado cambiado exitosamente
    END IF;
END//
DELIMITER ;

DELIMITER //
-- 13. Obtener lista de exámenes de un curso (Sin Cambios, solo consulta)
CREATE PROCEDURE ObtenerExamenesCurso(
    IN p_cursoID INT
)
BEGIN
    SELECT examenID, nombre, descripcion, fechaCreacion
    FROM examenes
    WHERE cursoID = p_cursoID;
END//


-- 14. Registrar venta de curso
CREATE PROCEDURE RegistrarVenta(
    IN p_codigoVenta VARCHAR(255),
    IN p_descuento DECIMAL(5,2),
    OUT p_resultado INT
)
BEGIN
    DECLARE venta_existe INT;

    SELECT COUNT(*) INTO venta_existe
    FROM ventas
    WHERE codigoVenta = p_codigoVenta;

    IF (p_codigoVenta IS NULL OR p_codigoVenta LIKE '') THEN
        SET p_resultado = -1; -- Código de venta vacío
    ELSEIF venta_existe > 0 THEN
        SET p_resultado = -2; -- El código de venta ya existe
    ELSE
        INSERT INTO ventas (codigoVenta, descuento)
        VALUES (p_codigoVenta, p_descuento);
        SET p_resultado = 0; -- Venta registrada exitosamente
    END IF;
END//
DELIMITER ;

DELIMITER //
-- 15. Obtener estadísticas de un curso (Sin Cambios, solo consulta)
CREATE PROCEDURE ObtenerEstadisticasCurso(
    IN p_cursoID INT
)
BEGIN
    SELECT
        COUNT(DISTINCT cu.usuarioID) as total_estudiantes,
        COUNT(CASE WHEN cu.fechaFinalizacion IS NOT NULL THEN 1 END) as estudiantes_completados,
        AVG(cu.calificacion) as promedio_calificacion
    FROM cursos_usuarios cu
    WHERE cu.cursoID = p_cursoID;
END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE EliminarUsuario(IN p_usuario_id INT, OUT p_resultado INT)
BEGIN
    DELETE FROM usuarios WHERE usuarioID = p_usuario_id;
    SET p_resultado = 0;
END //
DELIMITER ;







-- TRIGGER 

-- USE Aprendizaje_en_Linea;
-- Trigger para Evitar Duplicar Usuarios con el Mismo Correo o Nombre de Usuario

DELIMITER //
CREATE TRIGGER evitar_duplicacion_usuario
BEFORE INSERT ON usuarios
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM usuarios WHERE correoElectronico = NEW.correoElectronico OR nombreUsuario = NEW.nombreUsuario) THEN -- 0 falso -- 1 verdadero
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El nombre de usuario o correo electrónico ya está en uso';
    END IF;
END;
//
DELIMITER ;






-- VISTAS

-- USE Aprendizaje_en_Linea;

-- Eliminar vistas existentes si ya existen
DROP VIEW IF EXISTS VistaUsuariosPorRolYCiudad;
DROP VIEW IF EXISTS VistaCursosConInstructor;
DROP VIEW IF EXISTS VistaModulosYLeccionesPorCurso;
DROP VIEW IF EXISTS VistaProgresoEstudiantes;
DROP VIEW IF EXISTS VistaExamenesConCurso;
DROP VIEW IF EXISTS VistaVentasDetalladas;
DROP VIEW IF EXISTS VistaUsuariosActivosPorPais;


-- 1. Vista de usuarios por rol y ciudad
CREATE VIEW VistaUsuariosPorRolYCiudad AS
SELECT u.usuarioID, u.nombre, u.apellidos, r.nombre AS rol, c.nombre AS ciudad, p.nombre AS pais
FROM usuarios u
JOIN roles r ON u.rolID = r.rolID
JOIN ciudades c ON u.ciudadID = c.ciudadID
JOIN paises p ON c.paisID = p.paisID
WHERE u.ocultarDatos = FALSE
ORDER BY r.nombre, p.nombre, c.nombre;


-- 2. Vista de cursos con detalles del instructor
-- CREATE VIEW VistaCursosConInstructor AS
-- SELECT c.cursoID, c.nombre AS nombreCurso, c.descripcion,
-- u.usuarioID AS instructorID, u.nombre AS nombreInstructor, u.apellidos AS apellidosInstructor
-- FROM cursos c
-- JOIN usuarios u ON c.instructorID = u.usuarioID
-- ORDER BY c.fechaCreacion DESC;


-- 3. Vista de módulos y lecciones por curso
CREATE VIEW VistaModulosYLeccionesPorCurso AS
SELECT c.cursoID, c.nombre AS nombreCurso,
m.moduloID, m.nombre AS nombreModulo, m.orden AS ordenModulo,
l.leccionID, l.nombre AS nombreLeccion, l.tipo AS tipoLeccion
FROM cursos c
JOIN modulos m ON c.cursoID = m.cursoID
LEFT JOIN lecciones l ON m.moduloID = l.moduloID
ORDER BY c.cursoID, m.orden, l.leccionID;


-- 4. Vista de progreso de estudiantes en cursos
CREATE VIEW VistaProgresoEstudiantes AS
SELECT u.usuarioID, u.nombre, u.apellidos,
c.cursoID, c.nombre AS nombreCurso,
cu.fechaInscripcion, cu.fechaFinalizacion, cu.calificacion,
CASE
WHEN cu.fechaFinalizacion IS NOT NULL THEN 'Completado'
ELSE 'En progreso'
END AS estado
FROM usuarios u
JOIN cursos_usuarios cu ON u.usuarioID = cu.usuarioID
JOIN cursos c ON cu.cursoID = c.cursoID
WHERE u.rolID = (SELECT rolID FROM roles WHERE nombre = 'estudiante')
ORDER BY u.usuarioID, cu.fechaInscripcion;


-- 5. Vista de exámenes con detalles del curso
CREATE VIEW VistaExamenesConCurso AS
SELECT e.examenID, e.nombre AS nombreExamen, e.descripcion,
c.cursoID, c.nombre AS nombreCurso,
u.usuarioID AS instructorID, u.nombre AS nombreInstructor, u.apellidos AS apellidosInstructor
FROM examenes e
JOIN cursos c ON e.cursoID = c.cursoID
JOIN usuarios u ON c.instructorID = u.usuarioID
ORDER BY e.fechaCreacion DESC;


-- 6. Vista de ventas con detalles de curso y usuario
CREATE VIEW VistaVentasDetalladas AS
SELECT v.ventaID, v.codigoVenta, v.descuento,
cu.usuarioID, u.nombre AS nombreUsuario, u.apellidos AS apellidosUsuario,
cu.cursoID, c.nombre AS nombreCurso,
cu.fechaInscripcion, cu.calificacion
FROM ventas v
JOIN cursos_usuarios cu ON v.ventaID = cu.cursoID -- Asumiendo que hay una relación entre ventas y cursos_usuarios
JOIN usuarios u ON cu.usuarioID = u.usuarioID
JOIN cursos c ON cu.cursoID = c.cursoID
ORDER BY v.ventaID;


-- 7. Vista de usuarios activos por país
CREATE VIEW VistaUsuariosActivosPorPais AS
SELECT p.nombre AS pais, COUNT(u.usuarioID) AS totalUsuariosActivos
FROM usuarios u
JOIN ciudades c ON u.ciudadID = c.ciudadID
JOIN paises p ON c.paisID = p.paisID
WHERE u.estado = 'activo'
GROUP BY p.paisID
ORDER BY totalUsuariosActivos DESC;






CALL Registrar(
    '', -- Nombre vacío
    'Pérez',
    'juanperez',
    'juanperez@email.com',
    'password123',
    1,
    2,
    @resultado
);
SELECT @resultado; -- Esperado: -1

CALL Registrar(
    'Juan',
    '', -- Apellidos vacíos
    'juanperez',
    'juanperez@email.com',
    'password123',
    1,
    2,
    @resultado
);
SELECT @resultado; -- Esperado: -2

/*
CALL Registrar(
    'Juan',
    'Pérez',
    'juanperez', -- Usuario ya existente
    'juanperez@email.com',
    'password123',
    1,
    2,
    @resultado
);
SELECT @resultado; -- Esperado: -3

CALL Registrar(
    'Carlos',
    'Gómez',
    'carlosgomez', -- Nuevo usuario
    'carlosgomez@email.com',
    'password456',
    1,
    2,
    @resultado
);
SELECT @resultado; -- Esperado: 0
*/
SELECT * FROM usuarios;

USE Aprendizaje_en_Linea;








-- USE Aprendizaje_en_Linea;

-- Insertar roles
INSERT INTO roles (nombre) VALUES ('Estudiante'), ('Instructor'), ('Administrador'), ('Soporte'), ('Invitado');

-- Insertar países
INSERT INTO paises (nombre) VALUES ('México'), ('Argentina'), ('España'), ('Colombia'), ('Chile');

-- Insertar ciudades
INSERT INTO ciudades (nombre, paisID) VALUES ('Ciudad de México', 1), ('Buenos Aires', 2), ('Madrid', 3), ('Bogotá', 4), ('Santiago', 5);

-- Insertar usuarios
INSERT INTO usuarios (nombre, apellidos, nombreUsuario, correoElectronico, password, ciudadID, rolID) VALUES
('Juan', 'Pérez', 'juanp', 'juanp@example.com', 'hashedpassword1', 1, 1),
('Ana', 'Gómez', 'anag', 'anag@example.com', 'hashedpassword2', 2, 2),
('Carlos', 'López', 'carlitos', 'carlos@example.com', 'hashedpassword3', 3, 3),
('María', 'Fernández', 'mariaf', 'mariaf@example.com', 'hashedpassword4', 4, 1),
('Pedro', 'Ramírez', 'pedror', 'pedror@example.com', 'hashedpassword5', 5, 2);

-- Insertar cursos
INSERT INTO cursos (nombre, descripcion) VALUES 
('Curso de Python', 'Aprende Python desde cero.'),
('Curso de SQL', 'Domina la gestión de bases de datos.'),
('Curso de JavaScript', 'Desarrollo web con JS.'),
('Curso de Diseño UX', 'Principios de diseño de experiencia de usuario.'),
('Curso de Machine Learning', 'Introducción a la inteligencia artificial.');

-- Insertar módulos
INSERT INTO modulos (cursoID, nombre, descripcion, orden) VALUES
(1, 'Introducción a Python', 'Conceptos básicos de Python.', 1),
(2, 'Fundamentos de SQL', 'Conceptos básicos de SQL.', 1),
(3, 'Sintaxis de JavaScript', 'Aprender la sintaxis y estructuras.', 1),
(4, 'Investigación UX', 'Principios básicos de UX Research.', 1),
(5, 'Fundamentos de Machine Learning', 'Conceptos básicos de ML.', 1);

-- Insertar lecciones
INSERT INTO lecciones (moduloID, nombre, contenido, tipo) VALUES
(1, 'Variables y Tipos de Datos', 'Explicación sobre variables.', 'documento'),
(2, 'SELECT y FROM en SQL', 'Cómo hacer consultas básicas.', 'video'),
(3, 'Funciones y Arrays', 'Uso de funciones en JavaScript.', 'presentacion'),
(4, 'Heurísticas de Nielsen', '10 heurísticas de usabilidad.', 'documento'),
(5, 'Regresión Lineal', 'Ejemplo práctico con Python.', 'cuestionario');

-- Insertar exámenes
INSERT INTO examenes (cursoID, nombre, descripcion) VALUES
(1, 'Examen Python Básico', 'Prueba de conocimientos básicos de Python.'),
(2, 'Examen SQL Inicial', 'Prueba de conocimientos básicos de SQL.'),
(3, 'Examen JavaScript', 'Evalúa conceptos de JavaScript.'),
(4, 'Examen UX', 'Prueba sobre principios de UX.'),
(5, 'Examen Machine Learning', 'Examen introductorio de ML.');

-- Insertar relación cursos_usuarios
INSERT INTO cursos_usuarios (usuarioID, cursoID, fechaFinalizacion, calificacion, fechaCertificacion) VALUES
(1, 1, '2024-01-10', 90.5, '2024-01-12'),
(2, 1, '2024-01-10', 90.5, '2024-01-12'),
(2, 2, NULL, NULL, NULL),
(3, 3, '2024-02-20', 85.0, '2024-02-22'),
(4, 4, NULL, NULL, NULL),
(5, 5, '2024-03-15', 88.5, '2024-03-17');

-- Insertar ventas
INSERT INTO ventas (usuarioID, codigoVenta, descuento) VALUES
(1, 'VENTA12345', 10.00),
(2, 'VENTA67890', 5.00),
(3, 'VENTA54321', 15.00),
(4, 'VENTA09876', 20.00),
(5, 'VENTA11223', 0.00);

-- Insertar ventas_cursos
INSERT INTO ventas_cursos (ventaID, cursoID) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5);

-- Insertar usuarios_examenes
INSERT INTO usuarios_examenes (usuarioID, examenID, calificacion, fechaPresentacion) VALUES
(1, 1, 85.0, '2024-01-15'),
(2, 2, 92.0, '2024-02-05'),
(3, 3, 78.5, '2024-03-10'),
(4, 4, 88.0, '2024-04-20'),
(5, 5, 95.0, '2024-05-30');