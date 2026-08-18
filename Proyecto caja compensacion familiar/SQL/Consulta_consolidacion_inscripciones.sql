SELECT
    c.Id_Cliente,
    CONCAT(c.Nombre, ' ', c.Apellido) AS Cliente,
    c.Tipo_cliente,
    c.Direccion,
    e.Razon_social AS Empresa,

    cu.Id_Curso,
    cu.Nombre_curso,
	CONCAT(c.Nombre, ' ', c.Apellido) AS Formador,
    cu.Descripcion,
    cu. categoria,
    cu.Duracion_horas,
    cu.Fecha_inicio,
    cu.Fecha_fin,
    cu.Horario,
    cu.Costo,
    cu.Cupo_maximo,

    i.Id_Inscripcion,
    i.Estado AS Estado_inscripcion,
    i.Fecha_inscripcion,

    p.Id_Pago,
    p.Metodo_pago,
    p.Monto AS Total_pagado,
    p.estado_pago AS Estado_pago,
    p.Fecha_pago,

    ce.Codigo_certificado,
    ce.Fecha_emision

FROM inscripcion i
JOIN clientes c 
    ON i.Id_Cliente = c.Id_Cliente
JOIN cursos cu 
    ON i.Id_Curso = cu.Id_Curso
LEFT JOIN formadores f
    ON cu.Id_Formador = f.Id_Formador
LEFT JOIN empresa e 
    ON c.Id_Empresa = e.Id_Empresa
LEFT JOIN pagos p 
    ON i.Id_Inscripcion = p.Id_Inscripcion
LEFT JOIN certificados ce 
    ON i.Id_Inscripcion = ce.Id_Inscripcion

ORDER BY i.Fecha_inscripcion DESC;

