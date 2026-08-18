-- Resumen General de la Base de Datos
SELECT 
    'Total Registros' AS Metrica,
    (SELECT COUNT(*) FROM EMPRESA) + (SELECT COUNT(*) FROM CLIENTES) + (SELECT COUNT(*) FROM FORMADORES) + 
    (SELECT COUNT(*) FROM CURSOS) + (SELECT COUNT(*) FROM INSCRIPCION) + (SELECT COUNT(*) FROM PAGOS) + 
    (SELECT COUNT(*) FROM CERTIFICADOS) AS Valor
UNION ALL
SELECT 
    'Empresas Asociadas',
    COUNT(*) FROM EMPRESA
UNION ALL
SELECT 
    'Clientes Registrados',
    COUNT(*) FROM CLIENTES
UNION ALL
SELECT 
    'Formadores Registrados',
    COUNT(*) FROM FORMADORES
UNION ALL
SELECT 
    'Cursos Ofrecidos',
    COUNT(*) FROM CURSOS
UNION ALL
SELECT 
    'Inscripciones Realizadas',
    COUNT(*) FROM INSCRIPCION
UNION ALL
SELECT 
    'Pagos Registrados',
    COUNT(*) FROM PAGOS
UNION ALL
SELECT 
    'Certificados Emitidos',
    COUNT(*) FROM CERTIFICADOS;