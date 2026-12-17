# 🔍 Auditoría de Devoluciones y Detección de Fraude en Retail (PostgreSQL + Power BI)

![Dashboard Preview](Assets/dashboard_preview.png)

## 📌 Contexto del Problema
En operaciones de retail, las devoluciones representan un punto crítico donde suelen ocultarse pérdidas económicas, errores operativos o maniobras irregulares cuando no existen controles automatizados. 

El objetivo de este proyecto es diseñar una solución **end-to-end** capaz de auditar registros transaccionales, aislar anomalías mediante reglas de negocio en **PostgreSQL** y visualizar los focos de riesgo en un tablero ejecutivo en **Power BI** para la toma de decisiones de Operaciones y Prevención de Pérdidas.

---

## 🛠️ Arquitectura y Tecnologías
* **Base de Datos Relacional:** PostgreSQL (Modelado de tablas, claves foráneas, restricciones `CHECK` y `DEFAULT`).
* **Motor de Auditoría SQL:** Consultas analíticas, CTEs (`WITH`), funciones de ventana (`OVER PARTITION BY`) y vistas (`CREATE VIEW`).
* **Business Intelligence:** Power BI Desktop (Power Query, modelado de medidas en **DAX**, tema personalizado en **JSON** y visualización ejecutiva).

---

## 🗄️ Modelo de Datos y Reglas de Auditoría (`SQL`)
La base de datos integra 4 entidades principales: `SUCURSALES`, `ARTICULOS`, `TRANSACCIONES` y `DEVOLUCIONES`. 

A través de la vista maestra (`VW_AUDITORIA_MAESTRA`), se evalúan **4 reglas de negocio en simultáneo** sobre las devoluciones aprobadas:
1. **Monto Inflado:** Reintegros superiores al precio real de catálogo (`MONTO_DEVUELTO > PRECIO`).
2. **Reintegros Duplicados:** Múltiples devoluciones aprobadas sobre una misma transacción y artículo (`COUNT(*) OVER(PARTITION BY ...)`).
3. **Horario Fuera de Atención:** Operaciones registradas de madrugada fuera del horario comercial (`EXTRACT(HOUR FROM FECHA_HORA_DEV) NOT BETWEEN 8 AND 22`).
4. **Inconsistencia Temporal:** Devoluciones registradas con fecha anterior a la compra original (`FECHA_HORA_DEV < FECHA_HORA`).

Clasificación automática de tickets:
* **Riesgo Crítico:** 2 o más banderas activadas en la misma operación.
* **Riesgo Alto:** 1 bandera activada.
* **Normal:** Sin anomalías detectadas.

---

## 📊 Principales Hallazgos (Insights)
* **Concentración del Desvío:** El **68,65%** del monto total devuelto (**$7.755** de **$11.297**) presenta al menos una irregularidad, concentrándose críticamente en una sola sucursal (**Sucursal Cerro**).
* **Doble Infracción (Riesgo Crítico):** Se detectaron múltiples reintegros aprobados sobre una misma venta original en intervalos de 2 a 3 minutos durante la madrugada (02:00 AM - 04:00 AM).
* **Brecha de Precios:** Identificación de devoluciones manuales que superaban ampliamente el valor real del artículo en catálogo.

---

## 💡 Recomendaciones de Negocio
1. **Bloqueo Sistémico en Caja:** Impedir a nivel de sistema POS que el monto devuelto supere el precio de venta original y bloquear reintegros duplicados sobre un mismo ID de transacción.
2. **Restricción Horaria:** Deshabilitar permisos de devolución en efectivo fuera del horario comercial (22:00 a 08:00 hs) salvo autorización de auditoría central.
3. **Auditoría Presencial:** Intervención inmediata y arqueo de caja en la **Sucursal Cerro**.

---

## 🚀 Cómo reproducir este proyecto
1. Ejecuta los scripts de la carpeta `/SQL` en orden numérico (`01` → `02` → `03`) dentro de **pgAdmin / PostgreSQL**.
2. Abre el archivo `Power_Bi/Auditoria_Fraude_Retail.pbix` en **Power BI Desktop**.
3. Ve a **Transformar datos → Configuración de origen de datos** y actualiza las credenciales con tu servidor local (`localhost`) y nombre de base de datos.
4. Haz clic en **Actualizar** para cargar los datos en tiempo real.
