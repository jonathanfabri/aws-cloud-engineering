# Tarea 02 — Costeo por tipo de transacción

## 1. Objetivo

Diseñar una solución automatizada que permita identificar,
distinguir y calcular el costo aproximado de las transacciones
monetarias y no monetarias, considerando el consumo de servicios
compartidos en AWS.

La solución busca proporcionar visibilidad financiera a los
equipos de Producto y Finanzas mediante un modelo de atribución
de costos basado en principios de FinOps.

## 2. Problemática

Los flujos transaccionales utilizan diferentes servicios AWS,
entre ellos:

- Amazon API Gateway.
- AWS Lambda.
- Amazon Aurora.
- Amazon SQS.
- Amazon S3.

Cada servicio posee su propio modelo de facturación y puede
ser compartido entre múltiples flujos transaccionales.

Las herramientas tradicionales de facturación permiten
identificar costos por servicio, recurso o cuenta, pero no
determinan directamente el costo individual de una transacción
de negocio dentro de una infraestructura compartida.

Por esta razón, se propone correlacionar la telemetría
transaccional con los datos detallados de facturación de AWS.

## 3. Arquitectura propuesta

La solución se basa en una arquitectura automatizada de
recolección, procesamiento y análisis de datos.

![Arquitectura de costeo transaccional](diagrams/transaction-costing-architecture.png)

La arquitectura se divide en tres capas:

- Recolección de telemetría y datos de facturación.
- Procesamiento y atribución de costos.
- Visualización de indicadores financieros.

## 4. Identificación y propagación de transacciones

### 4.1. Clasificación transaccional

Cada operación será identificada y clasificada por el backend
de la aplicación según su naturaleza.

| Tipo | Ejemplos |
|---|---|
| Monetaria | Transferencias, pagos y cobros. |
| No monetaria | Consultas de saldo, movimientos y perfil. |

Cada transacción contará con los siguientes atributos:

| Atributo | Descripción |
|---|---|
| transaction_id | Identificador único de la transacción. |
| transaction_type | Clasificación monetaria o no monetaria. |
| operation | Operación de negocio ejecutada. |
| trace_id | Identificador de trazabilidad distribuida. |
| timestamp | Fecha y hora de ejecución. |

Ejemplo de una transacción monetaria:

```json
{
  "transaction_id": "txn-000001",
  "transaction_type": "MONETARY",
  "operation": "TRANSFER"
}
```

Ejemplo de una transacción no monetaria:

```json
{
  "transaction_id": "txn-000002",
  "transaction_type": "NON_MONETARY",
  "operation": "BALANCE_INQUIRY"
}
```

### 4.2. Instrumentación y propagación

Se propone utilizar OpenTelemetry y el estándar W3C Trace
Context para implementar trazabilidad distribuida.

Los atributos de negocio serán propagados explícitamente
entre los componentes de la aplicación.

| Servicio | Mecanismo de propagación |
|---|---|
| API Gateway | Headers y contexto de solicitud. |
| AWS Lambda | Contexto de ejecución y registros estructurados. |
| Amazon SQS | Message Attributes. |
| Amazon Aurora | Instrumentación de consultas desde la aplicación. |
| Amazon S3 | Instrumentación de operaciones de almacenamiento. |

La clasificación transaccional será determinada por el backend,
evitando confiar directamente en atributos enviados por el cliente.

### 4.3. Etiquetas de recursos AWS

Las etiquetas de recursos AWS complementarán el modelo de
atribución de costos.

Ejemplos:

- Environment: Production.
- Application: Payments.
- CostCenter: FinTech.
- Owner: CloudEngineering.

Sin embargo, estas etiquetas no permiten distinguir
transacciones individuales cuando los recursos son compartidos.

Por ello, se requiere instrumentación a nivel de aplicación.

## 5. Modelo de atribución de costos compartidos

### 5.1. Medición del consumo

Cada servicio será analizado utilizando unidades de consumo
relacionadas con su modelo de facturación.

| Servicio | Unidad de consumo |
|---|---|
| API Gateway | Número de solicitudes. |
| AWS Lambda | Invocaciones y GB-segundo. |
| Amazon Aurora | Tiempo de consultas, operaciones I/O y capacidad. |
| Amazon SQS | Solicitudes facturables. |
| Amazon S3 | Solicitudes, almacenamiento y transferencia de datos. |

Los componentes de facturación deberán analizarse por separado
para evitar distribuir costos utilizando unidades incompatibles.

En Aurora, el tiempo de ejecución de consultas podrá utilizarse
como indicador aproximado para distribuir costos compartidos
de capacidad, cuando no exista una medición directa.

### 5.2. Fórmula de atribución

El costo de cada componente de facturación será distribuido
proporcionalmente al consumo asociado a cada transacción.

Costo atribuido = Costo del componente x
(Consumo de la transacción / Consumo total)

El costo individual de una transacción será la suma de los
costos atribuidos de todos los servicios utilizados.

Costo total de transacción = Costo API Gateway +
Costo Lambda + Costo Aurora + Costo SQS + Costo S3

La correlación se realizará considerando el recurso,
la cuenta, la región, el período y la unidad de consumo.

Los costos sin información suficiente para su atribución
se mantendrán como costos no asignados.

### 5.3. Ejemplo de atribución

Supongamos que el componente de duración de una función
Lambda compartida tiene un costo diario de USD 100.

| Tipo de transacción | Consumo | Participación | Costo atribuido |
|---|---:|---:|---:|
| Monetaria | 700 GB-s | 70% | USD 70 |
| No monetaria | 300 GB-s | 30% | USD 30 |
| Total | 1.000 GB-s | 100% | USD 100 |

Este procedimiento será aplicado a los diferentes componentes
de facturación de cada servicio.

Los valores presentados son ilustrativos y no corresponden
a datos reales de producción.

## 6. Herramientas AWS para el análisis granular

| Servicio | Responsabilidad |
|---|---|
| OpenTelemetry | Instrumentación y trazabilidad distribuida. |
| Amazon CloudWatch Logs | Recolección de registros de consumo. |
| Amazon Data Firehose | Transporte de registros hacia S3. |
| AWS Data Exports (CUR 2.0) | Exportación detallada de costos y uso. |
| Amazon S3 | Almacenamiento centralizado de datos. |
| AWS Glue | Transformación y catalogación de datos. |
| Amazon Athena | Consultas SQL y atribución de costos. |
| EventBridge Scheduler | Programación de ejecuciones periódicas. |
| AWS Step Functions | Orquestación del procesamiento. |
| Amazon QuickSight | Visualización de indicadores financieros. |

AWS Cost Explorer podrá utilizarse como herramienta
complementaria para validar tendencias generales de costos.

## 7. Automatización del pipeline

### 7.1. Recolección de telemetría

Las aplicaciones instrumentadas generarán registros
estructurados con información del consumo transaccional.

Ejemplo:

```json
{
  "transaction_id": "txn-000001",
  "transaction_type": "MONETARY",
  "operation": "TRANSFER",
  "service": "AWS Lambda",
  "resource_id": "payments-processor",
  "usage_type": "GB_SECOND",
  "usage_quantity": 0.25,
  "timestamp": "2026-12-24T10:00:00Z"
}
```

Los registros serán enviados a Amazon CloudWatch Logs.

Mediante Subscription Filters, los registros serán
transportados por Amazon Data Firehose hacia Amazon S3.

La telemetría utilizada para el costeo deberá mantener una
cobertura suficiente de las transacciones, independientemente
del muestreo aplicado a las trazas de observabilidad.

### 7.2. Recolección de facturación

AWS Data Exports generará reportes CUR 2.0 con información
detallada de costos y uso de los servicios AWS.

Estos reportes serán almacenados en Amazon S3.

Se propone la siguiente organización lógica del Data Lake:

```text
data-lake/
├── raw/
│   ├── telemetry/
│   └── billing/
├── processed/
│   ├── telemetry/
│   └── billing/
└── results/
    └── transaction-costs/
```

### 7.3. Procesamiento y cálculo

EventBridge Scheduler iniciará diariamente un flujo de
trabajo mediante AWS Step Functions.

El flujo ejecutará las siguientes actividades:

1. Verificar la disponibilidad de telemetría y facturación.
2. Ejecutar AWS Glue para limpiar y normalizar los datos.
3. Eliminar registros duplicados de consumo.
4. Actualizar el catálogo de datos.
5. Ejecutar consultas SQL mediante Amazon Athena.
6. Correlacionar el consumo con los costos de facturación.
7. Calcular el costo aproximado por transacción.
8. Almacenar los resultados procesados en Amazon S3.
9. Actualizar los conjuntos de datos de QuickSight.

Step Functions garantizará que cada etapa finalice
correctamente antes de ejecutar la siguiente.

Se implementarán mecanismos de reintentos y alertas
ante fallos del pipeline.

### 7.4. Actualización de costos

Los datos de facturación AWS pueden presentar retrasos
y ajustes posteriores.

Por esta razón, se propone reprocesar periódicamente
los períodos recientes, evitando duplicar resultados.

Los costos diarios serán considerados estimaciones
provisionales hasta completar su conciliación financiera.

## 8. Presentación de resultados

Amazon QuickSight permitirá construir dashboards
orientados a los equipos de Producto y Finanzas.

QuickSight consultará los resultados procesados en
Amazon S3 mediante Amazon Athena.

### 8.1. Indicadores principales

- Costo total por tipo de transacción.
- Costo promedio por transacción monetaria.
- Costo promedio por transacción no monetaria.
- Volumen de transacciones procesadas.
- Distribución de costos por servicio AWS.
- Evolución diaria y mensual de costos.
- Porcentaje de costos no asignados.
- Cobertura de la telemetría transaccional.

### 8.2. Ejemplo de resultados

| Indicador | Monetarias | No monetarias |
|---|---:|---:|
| Transacciones procesadas | 100.000 | 200.000 |
| Costo atribuido | USD 350 | USD 150 |
| Costo unitario | USD 0,00350 | USD 0,00075 |
| Participación del costo | 70% | 30% |

Costo total atribuido: USD 500.

Total de transacciones: 300.000.

Los valores son simulados para demostrar el funcionamiento
del modelo de atribución.

### 8.3. Beneficios para el negocio

La información permitirá:

- Identificar los flujos transaccionales más costosos.
- Detectar oportunidades de optimización de infraestructura.
- Evaluar la eficiencia económica de los microservicios.
- Facilitar la planificación presupuestaria.
- Medir el impacto financiero de cambios arquitectónicos.

## 9. Seguridad y confiabilidad financiera

### 9.1. Controles de seguridad

Se propone implementar los siguientes controles:

- IAM bajo el principio de mínimo privilegio.
- Cifrado de datos en reposo mediante AWS KMS.
- Cifrado de comunicaciones mediante TLS.
- Bloqueo de acceso público en los buckets S3.
- Políticas de retención y ciclo de vida de datos.
- Identificadores transaccionales opacos.
- Exclusión de credenciales y datos personales o financieros
  sensibles de los registros de telemetría.
- Auditoría de accesos mediante AWS CloudTrail.

### 9.2. Conciliación financiera

El modelo deberá garantizar que la suma de los costos
atribuidos y no atribuidos coincida con los costos
de facturación incluidos en el alcance del análisis.

Costo total = Costo monetario +
Costo no monetario + Costo no asignado

Los costos que no puedan atribuirse de manera razonable
permanecerán identificados como no asignados.

Los criterios de distribución de costos fijos, descuentos,
créditos y costos compartidos deberán ser acordados con
el equipo de Finanzas.

### 9.3. Optimización de costos del pipeline

Para reducir el costo operativo de la propia solución,
se propone:

- Utilizar formatos columnares como Apache Parquet.
- Particionar los datos por fecha.
- Aplicar políticas de ciclo de vida en Amazon S3.
- Ejecutar procesos de transformación de forma programada.
- Optimizar las consultas SQL de Amazon Athena.
- Monitorear los costos generados por la plataforma FinOps.

## 10. Conclusiones

La arquitectura propuesta permite correlacionar el consumo
de recursos AWS con los datos detallados de facturación,
obteniendo una estimación del costo individual y promedio
de las transacciones monetarias y no monetarias.

La automatización del pipeline reduce la intervención manual
y facilita la generación periódica de indicadores financieros.

La solución proporciona visibilidad sobre los costos de
infraestructura compartida y permite identificar oportunidades
de optimización desde una perspectiva técnica y de negocio.

El presente entregable corresponde a un diseño conceptual
de arquitectura. Su implementación y validación requerirán
acceso a la infraestructura, telemetría y facturación real.

## 11. Referencias

- AWS Data Exports:
  https://docs.aws.amazon.com/cur/latest/userguide/what-is-data-exports.html

- Amazon Athena:
  https://docs.aws.amazon.com/athena/

- AWS Glue:
  https://docs.aws.amazon.com/glue/

- AWS Step Functions:
  https://docs.aws.amazon.com/step-functions/

- OpenTelemetry:
  https://opentelemetry.io/docs/

- FinOps Foundation:
  https://www.finops.org/framework/