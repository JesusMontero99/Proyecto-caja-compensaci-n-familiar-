<div align="center">

# 📊 Diseño de Base de Datos para Gestión Integral de Cursos y Clientes en una Caja de Compensación Familiar

### Diseño de base de datos, automatización de datos y dashboard analítico

![MySQL](https://img.shields.io/badge/MySQL-005C84?style=for-the-badge&logo=mysql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Power BI](https://img.shields.io/badge/Power_BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![VS Code](https://img.shields.io/badge/VS_Code-007ACC?style=for-the-badge&logo=visualstudiocode&logoColor=white)

*Proyecto final — Bootcamp de Análisis de Datos, BeTeK*

</div>

---

Cubre el ciclo completo de un proceso de datos: diseño de base de datos relacional, generación de datos sintéticos y visualización analítica orientada a la toma de decisiones.

## 📑 Contenido

- [Contexto del proyecto](#-contexto-del-proyecto)
- [Proceso de desarrollo](#-proceso-de-desarrollo)
- [Stack tecnológico](#-stack-tecnológico)
- [Modelo de datos](#-modelo-de-datos)
- [Reglas de negocio destacadas](#-reglas-de-negocio-destacadas)
- [Generación de datos sintéticos](#-generación-de-datos-sintéticos)
- [Dashboard en Power BI](#-dashboard-en-power-bi)
- [Estructura del repositorio](#-estructura-del-repositorio)
- [Alcance y limitaciones](#-alcance-del-proyecto)
- [Autor](#-autor)

---

## 🧩 Contexto del proyecto

Una caja de compensación familiar necesita gestionar de forma eficiente su oferta de cursos (educación, capacitación laboral, bienestar y desarrollo personal) dirigida tanto a personas naturales como a empresas asociadas. El sistema debe:

- Administrar la información de clientes individuales y corporativos, incluyendo datos de contacto y facturación.
- Registrar los cursos ofrecidos: nombre, descripción, duración, fechas, horarios y ubicación.
- Llevar el seguimiento de los formadores que imparten los cursos.
- Gestionar las empresas asociadas y la participación de sus empleados.
- Registrar los pagos asociados a cada inscripción, con su método y estado (pendiente, completado, cancelado).
- Emitir certificados al finalizar satisfactoriamente un curso.

El diseño debe garantizar integridad y seguridad de los datos, además de eficiencia en la gestión de cursos, formadores, empresas y pagos.

---

## 🛠 Proceso de desarrollo

1. **Levantamiento de requerimientos** a partir del enunciado de negocio.
2. **Modelado de datos** — construcción del diagrama Entidad–Relación (conceptual) y del diagrama relacional (físico), definiendo entidades, atributos, llaves primarias/foráneas y relaciones.
3. **Implementación en MySQL** — creación de las tablas con sus restricciones (`CHECK`, `UNIQUE`, `FOREIGN KEY`) y triggers para reforzar reglas de negocio que las restricciones nativas no cubrían.
4. **Generación de datos de prueba** con Python y la librería Faker, conectando a la base de datos desde VS Code para poblarla con información realista y temporalmente coherente.
5. **Visualización en Power BI** — integración vía ODBC y construcción de un dashboard interactivo de 4 vistas.

---

## ⚙️ Stack tecnológico

| Categoría | Herramientas |
|---|---|
| 🧭 Modelado | draw.io (diagrama ER conceptual), MySQL Workbench (diagrama relacional por ingeniería inversa) |
| 🗄️ Base de datos | MySQL |
| 🐍 Generación de datos | Python, Faker |
| 💻 Entorno de desarrollo | Visual Studio Code |
| 📊 Visualización | Power BI Desktop (DAX, Power Query) |
| 🔌 Conexión BI | ODBC (`MySQL_PowerBI`) |

---

## 🗂 Modelo de datos

El modelo contempla 7 entidades: `EMPRESA`, `CLIENTES`, `FORMADORES`, `CURSOS`, `INSCRIPCION`, `PAGOS` y `CERTIFICADOS`.

**Diagrama Entidad-Relación (conceptual)**

`/Diagramas/Diagrama entidad-relacion.jpg`

**Diagrama Relacional (físico, generado desde MySQL Workbench)**

`/Diagramas/Diagrama relacional.png`

### Relaciones clave

- Una `EMPRESA` puede tener muchos `CLIENTES` corporativos (1:N). Los clientes individuales no tienen empresa asociada.
- Un `CLIENTE` puede tener muchas `INSCRIPCION` (1:N), y cada inscripción corresponde a un `CURSO` (N:1).
- Cada `INSCRIPCION` puede tener muchos `PAGOS` asociados (1:N), y genera un único `CERTIFICADO` (1:1).
- Un `FORMADOR` puede impartir muchos `CURSOS` (1:N).

---

## 🔐 Reglas de negocio destacadas

### Clientes individuales vs. corporativos

Un cliente individual no debe tener empresa asociada, y un cliente corporativo debe tenerla obligatoriamente. Esta regla no se puede implementar con un `CHECK constraint` estándar en MySQL porque la columna involucrada (`Id_Empresa`) es una `FOREIGN KEY`, y MySQL no evalúa `CHECK` de forma confiable sobre columnas con relaciones de este tipo. Por eso se optó por dos triggers (`BEFORE INSERT` y `BEFORE UPDATE`) que validan la condición y lanzan un error controlado (`SIGNAL SQLSTATE '45000'`) si se intenta violar la regla.

### Otras restricciones de integridad

- Un cliente no puede inscribirse dos veces en el mismo curso (`UNIQUE (Id_Cliente, Id_Curso)`).
- La fecha de fin de un curso no puede ser anterior a la fecha de inicio.
- Duración, costo y cupo máximo de un curso deben ser valores positivos.
- El monto de un pago debe ser mayor a cero.
- Cada inscripción solo puede generar un certificado (`UNIQUE` sobre `Id_Inscripcion` en `CERTIFICADOS`).

### Consultas SQL adicionales

Además del script de creación, la carpeta `/SQL` incluye dos consultas de apoyo usadas para validar y consolidar la información antes de conectarla a Power BI:

- `Consulta_consolidacion_inscripciones.sql`
- `Consulta_Resumen_general.sql`

---

## 🧪 Generación de datos sintéticos

Los datos de prueba se generaron con Python y Faker, conectando directamente a MySQL desde VS Code. El objetivo no fue solo llenar las tablas, sino mantener coherencia temporal y referencial entre los registros:

- La fecha de registro de un cliente es siempre anterior a la fecha de su primera inscripción.
- La fecha de inscripción es siempre anterior a la fecha de inicio del curso.
- Los pagos se generan con fecha posterior a la inscripción.
- Los certificados se emiten con fecha posterior a la finalización del curso.
- El estado de cada curso (pasado, en progreso, futuro) se deriva de la fecha de corte de la simulación, no se asigna al azar.
- El estado de cada inscripción usa pesos de probabilidad realistas (por ejemplo, en cursos ya finalizados: 80% completado / 20% retirado).
- Se usan reintentos controlados para evitar duplicar la combinación cliente-curso.

📓 Notebook completo: `/Pyhton-Fake/Registros_BD_Faker.ipynb`

> ⚠️ Las credenciales de conexión en el notebook están enmascaradas por seguridad antes de subirlo al repositorio.

---

## 📈 Dashboard en Power BI

El dashboard (`.pbix`) se ejecuta en Power BI Desktop, conectado a la base de datos MySQL local mediante ODBC (`MySQL_PowerBI`), y está organizado en 4 vistas, cada una respondiendo un conjunto de preguntas de negocio.

### 1️⃣ Resumen Ejecutivo

**Pregunta principal:** ¿Cuál es el estado general de la gestión de clientes, cursos, inscripciones y recaudo?

Responde cuántos clientes están registrados, cuántos cursos están activos, cuánto se ha recaudado, la tasa de finalización general, los certificados emitidos, la evolución de inscripciones en el tiempo, el top 10 de cursos más demandados, la distribución de clientes individuales vs. corporativos y el recaudo por categoría de curso.

`/Capturas/Resumen ejecutivo.png`

### 2️⃣ Análisis de Cursos

**Pregunta principal:** ¿Cómo se comportan los cursos en términos de participación, finalización y deserción?

Responde la tasa de éxito y deserción por curso, la distribución de participantes según su estado (inscrito, cursando, completado, retirado), el nivel de riesgo de deserción por curso, y cómo varía ese comportamiento según categoría, ciudad y período de inscripción. Identifica en qué ciudades se concentra la participación.

> 📌 Nota de alcance: el dashboard identifica qué cursos tienen mayor deserción, pero no la causa del abandono, ya que no existe una variable de motivo de retiro en el modelo.

`/Capturas/Analisis de cursos.png`

### 3️⃣ Análisis de Clientes

**Pregunta principal:** ¿Cómo participan los clientes en la oferta de formación y qué nivel de recurrencia presentan?

Responde la evolución del número de clientes registrados, el top 10 de clientes más activos, la distribución de clientes según cantidad de cursos realizados (1 a 5+), y la tasa de finalización comparada entre clientes individuales y corporativos.

`/Capturas/Analisis de clientes.png`

### 4️⃣ Análisis Financiero

**Pregunta principal:** ¿Cuál es el comportamiento de los ingresos, pagos y cartera asociada a los cursos?

Responde el total de ingresos, cuánto está completado, pendiente y cancelado, la distribución de ingresos por medio de pago, la evolución de ingresos en el tiempo, y el top 10 de clientes con mayor monto pendiente (cartera).

`/Capturas/Analisis financiero.png`

### ▶️ Requisitos para ejecutar el dashboard

El archivo `.pbix` se conecta a MySQL mediante un DSN de ODBC llamado `MySQL_PowerBI`, sin credenciales embebidas en el archivo. Para ejecutarlo en tu propio equipo:

1. Tener MySQL instalado con la base de datos `bd_caja_compensacion` creada (ver `/SQL/Script_Creacion_Tablas.sql`) y poblada (ver `/Pyhton-Fake`).
2. Crear un DSN de ODBC llamado `MySQL_PowerBI` apuntando a tu instancia local de MySQL (Panel de control → Herramientas administrativas → Orígenes de datos ODBC → Agregar → MySQL ODBC Driver).
3. Abrir el archivo `.pbix` y actualizar los datos (Inicio → Actualizar).

### 🧮 Medidas DAX principales

<details>
<summary><strong>Tasa de Éxito (finalización)</strong></summary>

```dax
Tasa Éxito =
DIVIDE(
    CALCULATE(
        COUNTROWS(inscripcion),
        inscripcion[Estado] = "Completado"
    ),
    COUNTROWS(inscripcion),
    0
)
```
</details>

<details>
<summary><strong>Tasa de Deserción</strong></summary>

```dax
Tasa Deserción =
DIVIDE(
    CALCULATE(
        COUNTROWS(inscripcion),
        inscripcion[Estado] = "Retirado"
    ),
    COUNTROWS(inscripcion),
    0
)
```
</details>

<details>
<summary><strong>Nivel de Riesgo</strong> — clasifica cada curso según su tasa de deserción</summary>

```dax
Nivel de Riesgo =
SWITCH(
    TRUE(),
    [Tasa Deserción] < 0.10, "Bajo",
    [Tasa Deserción] < 0.20, "Medio",
    "Alto"
)
```
</details>

<details>
<summary><strong>Tasa de Morosidad por Cliente</strong></summary>

```dax
Tasa Morosidad Cliente =
DIVIDE(
    CALCULATE(
        SUM(pagos[Monto]),
        pagos[Estado_pago] = "pendiente"
    ),
    CALCULATE(
        SUM(pagos[Monto]),
        pagos[Estado_pago] IN {"pendiente", "completado"}
    ),
    0
)
```
</details>

<details>
<summary><strong>Clientes por Rango de recurrencia</strong> — segmenta clientes según cantidad de cursos realizados</summary>

```dax
Clientes por Rango =
VAR TablaClientes =
    ADDCOLUMNS(
        VALUES(Clientes[Id_Cliente]),
        "CantidadCursos", CALCULATE(COUNTROWS(Inscripcion))
    )
RETURN
    SWITCH(
        SELECTEDVALUE('Rango Cursos'[Rango]),
        "1 curso", COUNTROWS(FILTER(TablaClientes, [CantidadCursos] = 1)),
        "2 cursos", COUNTROWS(FILTER(TablaClientes, [CantidadCursos] = 2)),
        "3 cursos", COUNTROWS(FILTER(TablaClientes, [CantidadCursos] = 3)),
        "4 cursos", COUNTROWS(FILTER(TablaClientes, [CantidadCursos] = 4)),
        "5 o más cursos", COUNTROWS(FILTER(TablaClientes, [CantidadCursos] >= 5))
    )
```
</details>

<details>
<summary><strong>Ingresos por Estado de pago</strong> — usado en tooltips, complementa el monto absoluto de las barras con su % de participación sobre el total</summary>

```dax
Ingresos por Estado =
DIVIDE(
    SUM(pagos[Monto]),
    CALCULATE(
        SUM(pagos[Monto]),
        REMOVEFILTERS(pagos[Estado_pago])
    ),
    0
)
```
</details>

<details>
<summary><strong>Ingresos por Medio de Pago</strong> — mismo propósito, para tooltip</summary>

```dax
Ingresos por Medio Pago =
DIVIDE(
    SUM(pagos[Monto]),
    CALCULATE(
        SUM(pagos[Monto]),
        REMOVEFILTERS(pagos[Metodo_pago])
    ),
    0
)
```
</details>

---

## 📁 Estructura del repositorio

```
Proyecto-caja-compensacion-familiar/
│
├── Capturas/
│       Analisis de clientes.png
│       Analisis de cursos.png
│       Analisis financiero.png
│       Resumen ejecutivo.png
│
├── Diagramas/
│       Diagrama entidad-relacion.jpg
│       Diagrama relacional.png
│
├── Power Bi/
│       Dashboard_CajaCompensacion final.pbix
│
├── Pyhton-Fake/
│       Registros_BD_Faker.ipynb
│
└── SQL/
        Consulta_consolidacion_inscripciones.sql
        Consulta_Resumen_general.sql
        Script_Creacion_Tablas.sql
```

---

## 🎯 Alcance del proyecto

- Diseño completo del modelo de datos (conceptual y relacional) para gestión de clientes, cursos, formadores, inscripciones, pagos y certificados.
- Implementación en MySQL con integridad referencial, restricciones (`CHECK`) y triggers para reglas de negocio.
- Generación de datos sintéticos realistas y con coherencia temporal mediante Python y Faker.
- Dashboard interactivo en Power BI Desktop, conectado a MySQL local mediante ODBC (`MySQL_PowerBI`), con 4 vistas orientadas a distintas preguntas de negocio (ejecutivo, cursos, clientes, financiero).

### Limitaciones

- Los datos son sintéticos, generados con fines demostrativos; no representan clientes o transacciones reales.
- No se implementó una capa de autenticación ni control de roles/permisos sobre la base de datos.
- El dashboard se ejecuta en Power BI Desktop de forma local; no está publicado en Power BI Service (requiere licencia Pro/Premium), por lo que no cuenta con actualización automática ni acceso web compartido.
- El sistema registra qué cursos presentan mayor deserción, pero no captura la causa del abandono (no existe una variable de motivo de retiro).

---

## 👤 Autor

**Jesús Montero**
Systems Engineer & Data Analyst

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0A66C2?style=flat&logo=linkedin&logoColor=white)](https://linkedin.com/in/jesusmontero99)
[![Email](https://img.shields.io/badge/Email-D14836?style=flat&logo=gmail&logoColor=white)](mailto:jedamoda10@gmail.com)
