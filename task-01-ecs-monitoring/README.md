# Tarea 01 — Monitoreo de escalamiento máximo en Amazon ECS

## 1. Objetivo

Diseñar una solución automatizada de monitoreo que permita identificar cuándo los microservicios desplegados en Amazon Elastic Container Service (ECS) alcanzan su capacidad máxima de escalamiento y generar alertas hacia una plataforma centralizada de observabilidad.

## 2. Problemática

Los microservicios cuentan con políticas de escalamiento automático que permiten incrementar o disminuir el número de tareas según la demanda.

Cuando un servicio alcanza el límite máximo configurado, pierde la capacidad de continuar escalando horizontalmente mediante dichas políticas, lo que representa un riesgo potencial para la disponibilidad y el rendimiento de la aplicación.

Entre los posibles impactos se encuentran:

- Incremento de la latencia.
- Saturación de CPU y memoria.
- Incremento de errores HTTP 5xx.
- Degradación de la experiencia del usuario.
- Afectación de transacciones financieras.

Alcanzar la capacidad máxima no implica necesariamente una degradación del servicio. Por ello, es necesario correlacionar esta condición con métricas operativas.

## 3. Arquitectura propuesta

Se propone una arquitectura orientada a eventos (Event-Driven Architecture), utilizando servicios administrados de AWS.

![Arquitectura de monitoreo ECS](./diagrams/ecs-monitoring-architecture.png)

[Consultar diagrama editable](./diagrams/ecs-monitoring-architecture.drawio)

### 3.1. Componentes de la solución

| Servicio | Responsabilidad |
|---|---|
| Amazon ECS | Ejecución de los microservicios. |
| Application Auto Scaling | Administración de las políticas y límites de escalamiento. |
| Amazon CloudWatch Metrics | Monitoreo de métricas operativas. |
| Amazon EventBridge | Captura y distribución de eventos de escalamiento. |
| EventBridge Scheduler | Verificación periódica de capacidad. |
| AWS Lambda | Procesamiento, validación y enriquecimiento de eventos. |
| Amazon CloudWatch Logs | Almacenamiento de alertas estructuradas. |
| Amazon Data Firehose | Transporte de registros hacia una plataforma externa compatible. |
| Plataforma de observabilidad | Visualización, correlación y notificación de alertas. |

## 4. Flujo de funcionamiento

1. Application Auto Scaling administra el número deseado de tareas de cada servicio ECS.
2. Amazon EventBridge captura los eventos de escalamiento correspondientes.
3. EventBridge invoca una función AWS Lambda.
4. Lambda consulta la configuración de escalamiento, el estado del servicio ECS y sus métricas operativas.
5. Se valida si el servicio ha alcanzado su capacidad máxima.
6. Lambda genera un registro estructurado en formato JSON cuando corresponde emitir una alerta.
7. CloudWatch Logs almacena el registro generado.
8. Mediante un Subscription Filter, los registros se distribuyen hacia Amazon Data Firehose.
9. Firehose entrega los registros a la plataforma externa de observabilidad, siempre que exista compatibilidad con el proveedor.
10. La plataforma de observabilidad procesa los registros y genera las alertas correspondientes.

Como mecanismo complementario, EventBridge Scheduler invoca periódicamente a Lambda, inicialmente cada minuto, para detectar condiciones que no hayan generado eventos o cuyos eventos no hayan sido entregados.

Lambda tiene exclusivamente responsabilidades de monitoreo y generación de alertas. No modifica las políticas de escalamiento ni la infraestructura de los microservicios.

### 4.1. Consultas mediante API

Lambda utilizará las siguientes operaciones:

| API | Propósito |
|---|---|
| DescribeScalableTargets | Obtener los límites de escalamiento configurados e identificar los servicios monitoreados. |
| DescribeServices | Consultar el número de tareas deseadas, activas y pendientes. |
| GetMetricStatistics | Consultar las métricas de CPU y memoria. |

## 5. Criterio de detección

La condición principal de detección será:

`DesiredCount >= MaxCapacity`

Donde:

- **DesiredCount:** número de tareas deseadas por el servicio ECS.
- **MaxCapacity:** límite máximo configurado en Application Auto Scaling.
- **RunningCount:** número de tareas actualmente en ejecución.
- **PendingCount:** número de tareas pendientes de ejecución.

El porcentaje de utilización de la capacidad de escalamiento se calcula mediante:

`Utilización (%) = (DesiredCount / MaxCapacity) × 100`

El cálculo aplica cuando MaxCapacity es mayor que cero.

### 5.1. Ejemplo de monitoreo

Los siguientes valores son ilustrativos.

| Microservicio | DesiredCount | MaxCapacity | Utilización | Estado |
|---|---:|---:|---:|---|
| payments-processor | 10 | 10 | 100% | Capacidad máxima |
| user-onboarding | 4 | 6 | 66,7% | Normal |
| balance-inquiry | 3 | 8 | 37,5% | Normal |
| transfers-service | 12 | 12 | 100% | Capacidad máxima |

En este escenario, los servicios payments-processor y transfers-service han alcanzado el límite máximo de escalamiento configurado.

## 6. Métricas complementarias

Para determinar el impacto operativo se recomienda monitorear:

- CPUUtilization.
- MemoryUtilization.
- DesiredCount.
- RunningCount.
- PendingCount.
- Latencia p95 y p99.
- Tasa de errores HTTP 5xx.
- Volumen de solicitudes.
- Tiempo de permanencia en capacidad máxima.

Las métricas de latencia y errores deberán obtenerse desde el Application Load Balancer, la instrumentación de la aplicación o la plataforma APM, según la arquitectura existente.

La correlación de estas métricas permitirá diferenciar entre un servicio que alcanzó su límite de escalamiento y un servicio que presenta una degradación real.

## 7. Clasificación de alertas

| Severidad | Condición propuesta |
|---|---|
| WARNING | Servicio próximo a su capacidad máxima, por ejemplo, al 80%. |
| HIGH | Servicio en su capacidad máxima sin degradación confirmada. |
| CRITICAL | Servicio en su capacidad máxima con degradación del rendimiento, incumplimiento del SLO o incremento significativo de errores. |

Los umbrales deberán ajustarse según el comportamiento histórico y los objetivos de nivel de servicio de cada microservicio.

### 7.1. Ejemplo de alerta estructurada

El siguiente registro JSON representa un ejemplo ilustrativo de una alerta generada por la solución:

```json
{
  "event_type": "ECS_MAX_CAPACITY_REACHED",
  "severity": "HIGH",
  "cluster": "production-cluster",
  "service": "payments-processor",
  "desired_count": 10,
  "running_count": 10,
  "pending_count": 0,
  "max_capacity": 10,
  "capacity_utilization_percent": 100,
  "cpu_utilization_percent": 85,
  "memory_utilization_percent": 78,
  "message": "El microservicio ha alcanzado su capacidad máxima de escalamiento."
}
```

El formato estructurado facilita la integración, búsqueda, correlación y procesamiento automatizado de eventos.

## 8. Integración con observabilidad

Las alertas serán registradas en CloudWatch Logs utilizando un formato JSON estructurado.

Se propone utilizar CloudWatch Logs Subscription Filters para distribuir los registros hacia Amazon Data Firehose, que permitirá entregar la información mediante HTTPS a una plataforma de observabilidad compatible.

La plataforma deberá permitir:

- Visualización centralizada de microservicios.
- Correlación de métricas y eventos.
- Notificaciones automáticas.
- Identificación de servicios en capacidad máxima.
- Gestión del ciclo de vida de las alertas.
- Deduplicación de eventos.

### 8.1. Dashboard operativo

Se propone implementar un dashboard que incluya:

- Número total de microservicios monitoreados.
- Número de servicios en capacidad máxima.
- Alertas activas por severidad.
- Consumo de CPU y memoria.
- Número de tareas deseadas, activas y pendientes.
- Latencia de los microservicios.
- Tasa de errores HTTP 5xx.
- Historial de eventos de escalamiento.

### 8.2. Gestión de alertas duplicadas

Para evitar la generación repetitiva de alertas sobre una misma condición, se propone implementar mecanismos de deduplicación utilizando como identificadores la cuenta AWS, la región, el clúster, el microservicio y el tipo de evento.

Una alerta deberá permanecer activa mientras persista la condición de capacidad máxima.

La verificación periódica permitirá detectar la recuperación del servicio y emitir un evento de resolución cuando la condición desaparezca.

## 9. Seguridad

La solución considera los siguientes controles:

- Principio de mínimo privilegio mediante IAM.
- Permisos de solo lectura para las consultas de Lambda sobre ECS, Application Auto Scaling y CloudWatch Metrics.
- Cifrado de registros en reposo.
- Comunicaciones cifradas en tránsito mediante HTTPS.
- Restricción de permisos de invocación de Lambda.
- Políticas de retención de registros.
- Ausencia de credenciales embebidas en el código.
- Exclusión de información sensible de clientes y transacciones financieras en los registros de monitoreo.

## 10. Resiliencia y confiabilidad

Para mejorar la confiabilidad de la solución se propone:

- Reintentos ante errores transitorios.
- Dead Letter Queue (DLQ) para fallos de entrega de EventBridge.
- Monitoreo de errores de ejecución de Lambda.
- Verificación periódica del estado de los servicios ECS.
- Procesamiento idempotente y deduplicación de alertas.
- Monitoreo de fallos en la entrega de registros hacia la plataforma externa.
- Control de paginación y límites de solicitudes de las API de AWS.

La combinación de una arquitectura orientada a eventos y verificaciones periódicas reduce el riesgo de que una condición de capacidad máxima pase inadvertida.

## 11. Optimización de costos

La arquitectura utiliza servicios administrados y mecanismos de ejecución bajo demanda, evitando la necesidad de mantener servidores dedicados para el monitoreo.

Se consideran las siguientes estrategias:

- Procesamiento de eventos mediante AWS Lambda.
- Ajuste de la frecuencia de verificación periódica según la criticidad de los servicios.
- Configuración de políticas de retención en CloudWatch Logs.
- Filtrado de registros antes de su envío a la plataforma externa.
- Reducción de alertas duplicadas.
- Monitoreo del volumen de registros y llamadas a las API de AWS.
- Evaluación del costo de Firehose frente a mecanismos de integración nativos del proveedor de observabilidad.

## 12. Beneficios

- Detección proactiva de límites de escalamiento.
- Reducción del tiempo de detección de incidentes (MTTD).
- Mayor visibilidad de la capacidad operativa.
- Prevención de posibles degradaciones del servicio.
- Reducción de actividades manuales de monitoreo.
- Integración con herramientas centralizadas de observabilidad.
- Mayor capacidad de respuesta ante incidentes de producción.

## 13. Conclusión

La arquitectura propuesta permite diseñar un mecanismo automatizado, escalable y seguro para detectar cuándo los microservicios ECS alcanzan su capacidad máxima.

La combinación de eventos de escalamiento, métricas operativas y verificaciones periódicas permite mejorar la visibilidad de la infraestructura y facilitar una respuesta proactiva ante posibles incidentes de producción.

El uso de servicios administrados de AWS contribuye a reducir la complejidad operativa y permite integrar la solución con plataformas externas de observabilidad.

## 14. Alcance de implementación

La solución corresponde a una propuesta de arquitectura técnica.

Los umbrales, métricas y ejemplos presentados son ilustrativos y deberán ajustarse a las características del ambiente productivo.

La validación funcional requiere desplegar los componentes en AWS, configurar las políticas de escalamiento y ejecutar pruebas controladas de carga y generación de alertas.

La compatibilidad de Amazon Data Firehose con la plataforma externa deberá confirmarse durante la implementación.
