# AWS Cloud Engineering — Caso práctico Fintech

## 1. Introducción

Este repositorio contiene la solución al caso práctico
para la posición Senior Ingeniero Cloud
(AWS, Terraform & Kubernetes) — Sector Fintech.

Las soluciones propuestas consideran cuatro pilares:

- Seguridad.
- Optimización de costos.
- Excelencia operativa.
- Observabilidad.

## 2. Autor

Jonathan Guamán
Ingeniero en Telecomunicaciones
Estudiante de Maestría en Ciberseguridad

## 3. Contenido del repositorio

| Tarea | Descripción | Documentación |
|---|---|---|
| 01 | Monitoreo de escalamiento de microservicios ECS | [Ver solución](./task-01-ecs-monitoring/) |
| 02 | Costeo por tipo de transacción | [Ver solución](./task-02-transaction-costing/) |
| 03 | Infraestructura como código mediante Terraform | [Ver solución](./task-03-terraform/) |
| 04 | Gestión de incidentes en producción | [Ver solución](./task-04-incident-response/) |

## 4. Resumen de las soluciones

### Tarea 01 — Monitoreo de microservicios ECS

Diseño de una solución automatizada para detectar
microservicios que alcanzan su capacidad máxima de
escalamiento, generar alertas y facilitar el diagnóstico
operativo.

### Tarea 02 — Costeo transaccional

Diseño de una arquitectura para estimar y distribuir
los costos de infraestructura asociados a transacciones
monetarias y no monetarias mediante telemetría,
datos de facturación y procesamiento analítico.

### Tarea 03 — Infraestructura como código

Desarrollo de una solución modular mediante Terraform
para aprovisionar los siguientes recursos:

- AWS KMS.
- Amazon S3.
- Amazon VPC.
- Amazon Aurora PostgreSQL.
- AWS Secrets Manager.

Se considera gestión remota del estado, cifrado,
aislamiento de red y controles de acceso.

### Tarea 04 — Gestión de incidentes

Diseño de una estrategia de respuesta ante un incidente
de producción que afecta al microservicio
payments-processor en Amazon ECS.

La propuesta contempla diagnóstico, mitigación,
comunicación, recuperación, cierre y postmortem.

## 5. Tecnologías consideradas

- Amazon ECS.
- AWS Application Auto Scaling.
- Amazon CloudWatch.
- Amazon EventBridge.
- AWS Lambda.
- Amazon Data Firehose.
- AWS Glue.
- Amazon Athena.
- Amazon QuickSight.
- Amazon S3.
- Amazon Aurora PostgreSQL.
- AWS KMS.
- AWS Secrets Manager.
- Terraform.
- OpenTelemetry.
- Git y GitHub.

## 6. Principios de diseño

- Principio de mínimo privilegio.
- Cifrado de información en reposo.
- Alta disponibilidad.
- Infraestructura como código.
- Modularización y reutilización.
- Observabilidad y trazabilidad.
- Optimización de costos.
- Resiliencia operativa.
- Integridad de transacciones financieras.

## 7. Validaciones realizadas

Para la infraestructura Terraform se ejecutaron:

- terraform fmt -recursive
- terraform init
- terraform validate

Resultado de la validación:

```text
Success! The configuration is valid.
```

También se realizó una revisión preliminar de posibles
credenciales y se configuró un archivo .gitignore para
evitar la publicación de archivos sensibles.

## 8. Alcance y limitaciones

Las soluciones corresponden a un ejercicio técnico
de diseño de arquitectura, infraestructura como código
y gestión operativa.

No se realizó un despliegue efectivo de recursos en AWS.

Las arquitecturas propuestas deberán someterse a pruebas
funcionales, de rendimiento y seguridad antes de su
implementación en producción.

Las herramientas TFLint, Checkov y Gitleaks se consideran
parte del proceso recomendado de validación, pero no
fueron ejecutadas durante el ejercicio.

## 9. Conclusión

Las soluciones presentadas buscan proporcionar una
base técnica para operar infraestructura cloud en
entornos financieros, priorizando la seguridad,
la disponibilidad, la eficiencia de costos y la
continuidad de los servicios.

Cada tarea incluye su respectiva documentación técnica
y diagramas de referencia.
