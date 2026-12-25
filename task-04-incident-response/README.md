# Tarea 04 — Gestión de incidente en producción
## Flujo de respuesta a incidentes

![Incident Response Workflow](diagrams/incident-response-flow.png)

[Diagrama editable en Draw.io](diagrams/incident-response-flow.drawio)

## 1. Descripción del incidente

A las 02:47 AM, el sistema de alertas notifica que el
microservicio payments-processor, desplegado en Amazon ECS,
ha alcanzado su capacidad máxima de escalamiento y presenta
una degradación significativa en sus tiempos de respuesta.

| Indicador | Estado reportado |
|---|---|
| Servicio | payments-processor |
| Plataforma | Amazon ECS |
| Hora de detección | 02:47 AM |
| Capacidad de tareas | 10/10 |
| Latencia p99 | Superior a 4 segundos |
| Severidad inicial | SEV-1 provisional |
| Estado | En investigación |

Debido a la naturaleza financiera del servicio, se considera
inicialmente un incidente de alta prioridad, cuya severidad
deberá confirmarse en función del impacto real sobre los
clientes y las transacciones.

## 2. Objetivos de la respuesta

- Restablecer el rendimiento del servicio.
- Minimizar el impacto sobre los clientes.
- Mantener la continuidad operativa.
- Proteger la integridad de las transacciones financieras.
- Identificar la causa raíz mediante evidencia.
- Implementar acciones para prevenir recurrencias.

Alcanzar el máximo de tareas de ECS no implica necesariamente
que la causa raíz sea la falta de capacidad de procesamiento.

Por lo tanto, no se recomienda incrementar indiscriminadamente
el número de tareas sin identificar previamente el componente
que está generando la degradación.

## 3. Activación del proceso de respuesta

### 3.1. Detección y clasificación

Durante los primeros minutos se realizarán las siguientes
actividades:

1. Confirmar la recepción de la alerta.
2. Registrar la hora de detección y abrir el incidente.
3. Validar las métricas reportadas por el sistema de monitoreo.
4. Determinar el alcance y los servicios afectados.
5. Designar un Incident Commander.
6. Activar un canal centralizado de comunicación.
7. Convocar a los responsables técnicos necesarios.
8. Suspender temporalmente los despliegues no relacionados
   con la recuperación del servicio.

La severidad deberá determinarse considerando:

- Porcentaje de transacciones fallidas.
- Incremento de la latencia.
- Cantidad de clientes afectados.
- Incumplimiento de los SLO establecidos.
- Riesgo financiero y operativo.
- Existencia de transacciones pendientes o inconsistentes.

## 4. Diagnóstico técnico y orden de ejecución

El diagnóstico se realizará desde la perspectiva del usuario
hacia los componentes internos del servicio.

### 4.1. Validación del impacto

Herramientas:

- Amazon CloudWatch.
- Application Load Balancer, si forma parte de la arquitectura.
- Plataforma de observabilidad APM.
- Métricas funcionales de la aplicación.

Indicadores que se deben revisar:

| Métrica | Propósito |
|---|---|
| Latencia p50, p95 y p99 | Identificar degradación de respuesta |
| RequestCount | Determinar incremento de tráfico |
| TargetResponseTime | Evaluar latencia de los targets |
| HTTPCode_Target_5XX_Count | Identificar errores de aplicación |
| HTTPCode_ELB_5XX_Count | Identificar errores del balanceador |
| HealthyHostCount | Verificar targets saludables |
| Transaction Success Rate | Evaluar impacto funcional |
| Transaction Throughput | Medir transacciones procesadas |

Se compararán las métricas actuales con su comportamiento
histórico para identificar desviaciones y determinar el
momento de inicio de la degradación.

### 4.2. Verificación de Amazon ECS

Se revisará el estado del servicio payments-processor y
sus tareas asociadas.

Indicadores:

- CPUUtilization.
- MemoryUtilization.
- DesiredTaskCount.
- RunningTaskCount.
- PendingTaskCount.
- Eventos del servicio ECS.
- Tareas detenidas y motivos de detención.
- Estado de los health checks.
- Actividades de Application Auto Scaling.
- Saturación de recursos del clúster, cuando corresponda.

Comandos de diagnóstico de referencia:

```bash
aws ecs describe-services \
  --cluster <cluster-name> \
  --services payments-processor
```

```bash
aws ecs list-tasks \
  --cluster <cluster-name> \
  --service-name payments-processor
```

```bash
aws ecs describe-tasks \
  --cluster <cluster-name> \
  --tasks <task-arn>
```

```bash
aws application-autoscaling describe-scaling-activities \
  --service-namespace ecs \
  --resource-id service/<cluster-name>/payments-processor
```

Estos comandos permiten verificar el estado operativo
del servicio y el comportamiento del escalamiento.

Se deberá confirmar que las diez tareas estén realmente
en estado Running y saludables.

### 4.3. Revisión de cambios recientes

Se verificará si existen cambios relacionados temporalmente
con el inicio del incidente:

- Despliegues recientes.
- Nuevas revisiones de Task Definitions.
- Cambios en variables de entorno.
- Cambios en políticas de escalamiento.
- Modificaciones de configuración.
- Cambios de infraestructura.
- Actualizaciones de dependencias.

Se utilizarán los registros del pipeline CI/CD, eventos
de ECS y AWS CloudTrail para correlacionar los cambios
con el inicio de la degradación.

### 4.4. Análisis de logs y trazas distribuidas

Se utilizarán CloudWatch Logs Insights y herramientas
de observabilidad como AWS X-Ray u OpenTelemetry,
si están disponibles.

Se buscarán los siguientes patrones:

- Connection timeout.
- Read timeout.
- Connection refused.
- Too many connections.
- OutOfMemoryError.
- HTTP 429.
- HTTP 500.
- HTTP 503.
- HTTP 504.
- Agotamiento de pools de conexiones.
- Excepciones de aplicación.

Consulta de referencia en CloudWatch Logs Insights:

```sql
fields @timestamp, @message
| filter @message like /(?i)(error|timeout|exception|connection refused)/
| sort @timestamp desc
| limit 100
```

Mediante identificadores de correlación y trazas distribuidas
se analizará el recorrido de las solicitudes para determinar
en qué componente se concentra la latencia.

No se deberán exponer datos financieros, credenciales ni
información personal durante el análisis o la comunicación.

## 5. Determinación del origen del problema

Se evaluarán tres hipótesis principales.

### 5.1. Hipótesis A — Saturación de capacidad en ECS

Indicadores:

- CPU elevada de manera sostenida.
- Consumo elevado de memoria.
- Incremento significativo de solicitudes.
- Saturación de threads o workers.
- Aumento de solicitudes pendientes.
- Escalamiento detenido en el máximo configurado.

Si las tareas presentan saturación y las dependencias
mantienen tiempos de respuesta normales, existe evidencia
de un cuello de botella en la capacidad del microservicio.

También se verificará la capacidad disponible en el clúster,
los límites de servicio y la posibilidad de aprovisionar
tareas adicionales.

### 5.2. Hipótesis B — Saturación de base de datos

En caso de utilizar Amazon Aurora PostgreSQL, se revisarán
las métricas de CloudWatch y CloudWatch Database Insights.

| Indicador | Propósito |
|---|---|
| CPUUtilization | Identificar saturación de procesamiento |
| DatabaseConnections | Evaluar conexiones activas |
| DB Load | Determinar carga de base de datos |
| FreeableMemory | Verificar memoria disponible |
| ReadLatency | Identificar degradación de lectura |
| WriteLatency | Identificar degradación de escritura |
| Deadlocks | Identificar conflictos transaccionales |
| AuroraReplicaLag | Evaluar retraso de replicación |

Adicionalmente, se analizarán:

- Consultas SQL de alto consumo.
- Bloqueos de transacciones.
- Esperas de base de datos.
- Saturación de pools de conexiones.
- Transacciones de larga duración.
- Consultas sin índices adecuados.

Si la latencia se concentra en operaciones de base de datos,
incrementar el número de tareas ECS podría generar más
conexiones y agravar el incidente.

### 5.3. Hipótesis C — Dependencia externa degradada

El microservicio podría depender de APIs externas,
procesadores de pagos u otros servicios internos.

Se analizarán:

- Latencia de las llamadas externas.
- Timeouts.
- Errores HTTP 429, 502, 503 y 504.
- Incremento de reintentos.
- Disponibilidad de los proveedores.
- Saturación de conexiones salientes.
- Estado de los mecanismos Circuit Breaker.

Mediante trazas distribuidas se determinará cuánto tiempo
consume cada dependencia dentro de una transacción.

Si el procesamiento interno mantiene tiempos normales,
pero las llamadas externas presentan una latencia elevada,
la dependencia será considerada una hipótesis prioritaria.

### 5.4. Matriz de decisión

| Evidencia observada | Posible origen | Acción inicial |
|---|---|---|
| CPU elevada y dependencias saludables | Capacidad ECS | Escalamiento controlado |
| Memoria elevada y tareas reiniciándose | Aplicación o capacidad | Revisar consumo y dimensionamiento |
| DB Load y conexiones elevadas | Base de datos | Reducir presión sobre la BD |
| Bloqueos y consultas lentas | Base de datos | Analizar consultas y transacciones |
| Timeouts en llamadas externas | Dependencia externa | Aplicar mecanismos de resiliencia |
| Errores posteriores a un despliegue | Aplicación | Evaluar rollback |
| Tareas Pending | Capacidad o aprovisionamiento | Revisar eventos, recursos y cuotas |

Las hipótesis no son excluyentes. La causa raíz deberá
confirmarse mediante la correlación de métricas, logs,
trazas y cambios recientes.

## 6. Acciones de mitigación inmediata

El objetivo es recuperar el servicio sin introducir
interrupciones planificadas ni comprometer la integridad
de las operaciones financieras.

### 6.1. Mitigación por saturación de ECS

Si se confirma que el cuello de botella corresponde
a la capacidad del microservicio:

1. Verificar capacidad disponible y cuotas de AWS.
2. Confirmar que las dependencias soporten mayor carga.
3. Incrementar temporalmente el límite de Auto Scaling.
4. Aumentar progresivamente el número de tareas.
5. Verificar el registro y health checks de los nuevos targets.
6. Monitorear la evolución de la latencia y los errores.

Como ejemplo, se podría evaluar un incremento del máximo
de tareas de 10 a 15, siempre que exista capacidad
disponible y que la base de datos pueda soportarlo.

Comando de referencia:

```bash
aws application-autoscaling register-scalable-target \
  --service-namespace ecs \
  --resource-id service/<cluster-name>/payments-processor \
  --scalable-dimension ecs:service:DesiredCount \
  --min-capacity <current-min-capacity> \
  --max-capacity 15
```

Si es necesario, se ajustará de forma controlada el número
deseado de tareas, coordinando el cambio con las políticas
de Auto Scaling.

El valor de 15 tareas es ilustrativo y deberá determinarse
según la capacidad real del entorno.

Los cambios de emergencia deberán registrarse y reconciliarse
posteriormente con la configuración de infraestructura como
código para evitar configuration drift.

### 6.2. Mitigación por saturación de base de datos

Si el cuello de botella corresponde a la base de datos:

- Evitar incrementar indiscriminadamente las tareas ECS.
- Identificar consultas de alto consumo.
- Reducir temporalmente cargas no críticas.
- Controlar la concurrencia de conexiones.
- Revisar la configuración de los pools existentes.
- Redirigir lecturas compatibles hacia réplicas disponibles.
- Aplicar mecanismos de backpressure cuando estén disponibles.

Cualquier modificación sobre transacciones activas deberá
coordinarse con el equipo responsable de base de datos.

No se recomienda reiniciar la base de datos ni finalizar
transacciones financieras de forma indiscriminada.

Los cambios de capacidad que puedan producir interrupciones
deberán evaluarse mediante un procedimiento independiente.

### 6.3. Mitigación por dependencia externa

Si se identifica una dependencia externa degradada:

- Activar Circuit Breaker, si está implementado.
- Aplicar timeouts controlados.
- Limitar reintentos mediante exponential backoff y jitter.
- Reducir solicitudes no críticas.
- Activar mecanismos de contingencia previamente aprobados.
- Escalar el incidente al proveedor correspondiente.
- Utilizar procesamiento asíncrono cuando el flujo de
  negocio lo permita.

No se deberán reintentar automáticamente operaciones
financieras cuyo resultado sea desconocido sin verificar
su estado e idempotencia.

### 6.4. Mitigación por despliegue defectuoso

Si existe evidencia de que una versión reciente originó
la degradación:

1. Identificar la última revisión estable.
2. Verificar compatibilidad de configuraciones y esquemas.
3. Evaluar la ejecución de un rollback.
4. Utilizar un despliegue gradual.
5. Mantener tareas saludables durante la transición.
6. Validar las nuevas tareas mediante health checks.
7. Monitorear errores y latencia durante el proceso.

Se utilizará la estrategia de despliegue configurada
en ECS, como Rolling Update o Blue/Green, cuando esté
disponible y sea compatible con el servicio.

No se garantiza ausencia absoluta de downtime sin conocer
la configuración real de despliegue, capacidad y dependencias.

### 6.5. Protección de transacciones financieras

Durante cualquier mitigación se deberán preservar:

- Idempotencia de las operaciones.
- Identificadores únicos de transacción.
- Consistencia de los estados financieros.
- Trazabilidad de operaciones pendientes.
- Prevención de cobros duplicados.
- Prevención de pérdida de transacciones.
- Conciliación de operaciones con resultado desconocido.

No se deberá considerar exitosa una transacción únicamente
porque el servicio haya recuperado su disponibilidad.

La recuperación técnica debe complementarse con la
validación funcional y financiera.

## 7. Comunicación durante el incidente

La comunicación se adaptará a las necesidades de cada
audiencia y se mantendrá durante todo el incidente.

### 7.1. Roles y responsabilidades

| Rol | Responsabilidad |
|---|---|
| Incident Commander | Coordinar decisiones y respuesta |
| Equipo Cloud/SRE | Diagnosticar infraestructura ECS |
| Equipo de desarrollo | Analizar aplicación y dependencias |
| Equipo DBA | Analizar rendimiento de base de datos |
| Equipo de Producto | Evaluar impacto funcional |
| Responsable de comunicación | Mantener informados a los interesados |

### 7.2. Equipo técnico

Frecuencia propuesta: cada 10 a 15 minutos y ante
cualquier cambio significativo.

Información requerida:

- Métricas actuales.
- Evidencia técnica.
- Hipótesis investigadas.
- Acciones ejecutadas.
- Responsables.
- Riesgos técnicos.
- Próximos pasos.

Ejemplo de comunicación inicial:

"02:50 AM. El servicio payments-processor alcanzó su
límite de escalamiento de 10 tareas y presenta una
latencia p99 superior a 4 segundos. Se está verificando
el estado de las tareas, los recursos de procesamiento,
la base de datos y las dependencias externas.
La causa raíz aún no ha sido confirmada."

### 7.3. Equipo de Producto

Frecuencia propuesta: cada 15 a 30 minutos.

Información requerida:

- Funcionalidades afectadas.
- Impacto sobre clientes.
- Transacciones fallidas o pendientes.
- Alternativas operativas.
- Estado de recuperación.

Ejemplo:

"Se ha identificado una degradación en el procesamiento
de pagos. El equipo técnico está determinando el alcance
del impacto y ejecutando acciones de diagnóstico.
Se está verificando el estado de las transacciones para
preservar su integridad."

### 7.4. C-Level

Frecuencia propuesta: cada 30 minutos o ante cambios
significativos en el impacto del negocio.

Información requerida:

- Severidad del incidente.
- Impacto financiero y operativo confirmado.
- Riesgos para clientes.
- Estado de las acciones de recuperación.
- Decisiones que requieran aprobación.
- Hora de la próxima actualización.

Ejemplo:

"Se está gestionando un incidente de alta prioridad
relacionado con el procesamiento de pagos. Existe una
degradación de rendimiento cuyo impacto financiero
se encuentra en evaluación. Los equipos responsables
han sido activados y trabajan en la recuperación
del servicio y la protección de las transacciones."

No se comunicarán estimaciones de recuperación sin
evidencia suficiente ni se confirmarán impactos que
todavía no hayan sido verificados.

## 8. Cronograma operativo de referencia

| Hora | Actividad propuesta |
|---|---|
| 02:47 | Recepción de la alerta |
| 02:47 - 02:52 | Validación y activación del incidente |
| 02:52 - 03:02 | Diagnóstico de ECS, aplicación y dependencias |
| 03:02 - 03:17 | Selección y ejecución de mitigación |
| Desde 03:17 | Validación y monitoreo de recuperación |
| Según evolución | Confirmación de estabilidad y cierre |
| Posterior al cierre | Postmortem y acciones correctivas |

Los tiempos son objetivos operativos de referencia.
No representan resultados reales ni garantizan un
tiempo determinado de recuperación.

## 9. Recuperación y validación del servicio

Después de ejecutar la mitigación, se verificará:

| Indicador | Criterio de recuperación |
|---|---|
| Latencia p99 | Dentro del SLO establecido |
| Tasa de errores | Dentro de valores aceptables |
| Tareas ECS | Saludables y operativas |
| CPU y memoria | Dentro de rangos normales |
| Base de datos | Sin saturación significativa |
| Dependencias externas | Respuestas dentro de umbrales |
| Transacciones | Procesamiento funcional correcto |
| Operaciones pendientes | Identificadas y reconciliadas |

Se propone mantener un período de observación de
al menos 30 minutos, ajustado según la criticidad,
el volumen transaccional y las políticas operativas.

Durante este período se deberá verificar que no exista
una nueva degradación ni un incremento anormal de errores.

## 10. Cierre del incidente

El Incident Commander coordinará el cierre una vez
confirmados los siguientes criterios:

- Servicio estable.
- Latencia dentro de los objetivos establecidos.
- Tasa de errores normalizada.
- Validación funcional por el equipo de Producto.
- Transacciones pendientes identificadas y gestionadas.
- Ausencia de inconsistencias financieras no controladas.
- Evidencias y acciones registradas.
- Comunicación de recuperación a los interesados.
- Responsables asignados para las acciones posteriores.

La recuperación del servicio no implica necesariamente
que la causa raíz haya sido eliminada.

Las acciones temporales deberán documentarse y mantenerse
bajo seguimiento hasta implementar una solución definitiva.

## 11. Postmortem y análisis de causa raíz

Se realizará un postmortem sin culpabilización
(Blameless Postmortem), orientado al aprendizaje
y a la mejora continua.

### 11.1. Contenido del postmortem

- Identificador y descripción del incidente.
- Severidad final.
- Servicios afectados.
- Cronología detallada.
- Duración del incidente.
- Impacto sobre clientes.
- Impacto financiero y operativo.
- Causa raíz confirmada o estado de investigación.
- Factores contribuyentes.
- Evidencias técnicas.
- Acciones de mitigación ejecutadas.
- Evaluación de la respuesta.
- Lecciones aprendidas.
- Acciones correctivas y preventivas.

Se podrán utilizar metodologías como los 5 Whys
para profundizar en las causas técnicas y operativas.

### 11.2. Indicadores de gestión

| Indicador | Descripción |
|---|---|
| MTTD | Tiempo medio de detección |
| MTTA | Tiempo medio de reconocimiento |
| MTTR | Tiempo medio de recuperación |
| Transaction Failure Rate | Porcentaje de transacciones fallidas |
| SLO Compliance | Cumplimiento de objetivos de servicio |

Los valores deberán calcularse utilizando los registros
reales del incidente y, para las métricas medias, el
conjunto de incidentes del período evaluado.

### 11.3. Acciones preventivas propuestas

| Acción | Responsable propuesto | Prioridad | Plazo objetivo |
|---|---|---|---|
| Alertas preventivas de saturación ECS | Cloud/SRE | Alta | 48 horas |
| Revisar límites y políticas de Auto Scaling | Cloud/SRE | Alta | 5 días |
| Implementar pruebas de carga | Desarrollo/QA | Alta | 10 días |
| Mejorar trazabilidad distribuida | Desarrollo/SRE | Alta | 10 días |
| Optimizar consultas y conexiones | DBA/Desarrollo | Según RCA | 10 días |
| Revisar Circuit Breaker y reintentos | Desarrollo | Alta | 15 días |
| Validar idempotencia y conciliación | Desarrollo/Producto | Alta | 10 días |
| Actualizar runbooks operativos | SRE | Media | 5 días |
| Ejecutar simulacros de incidentes | Cloud/SRE | Media | 30 días |

Las acciones y sus plazos deberán priorizarse según
la causa raíz confirmada y el riesgo residual.

## 12. Integración con las tareas anteriores

La gestión del incidente se complementa con la solución
de monitoreo desarrollada en la Tarea 01.

El sistema de alertas permitirá identificar cuándo un
microservicio alcanza su capacidad máxima de escalamiento
y correlacionar este evento con métricas de rendimiento.

Se propone incorporar alertas preventivas cuando el
servicio se aproxime a su capacidad máxima, evitando
depender exclusivamente de alertas de saturación total.

La combinación de métricas, logs, trazas y alertas
permitirá reducir los tiempos de detección y diagnóstico.

Asimismo, la infraestructura como código desarrollada
en la Tarea 03 proporciona una base para gestionar
cambios de infraestructura de manera controlada y auditable.

## 13. Conclusiones

La gestión de incidentes en plataformas financieras
requiere un equilibrio entre disponibilidad, rendimiento,
integridad transaccional y continuidad operativa.

La estrategia propuesta prioriza el diagnóstico basado
en evidencia, la mitigación progresiva y la comunicación
efectiva con los diferentes interesados.

El incremento de capacidad constituye una posible
acción de recuperación, pero no reemplaza el análisis
de causa raíz.

Finalmente, el postmortem y el seguimiento de las
acciones preventivas permiten fortalecer la resiliencia
de la plataforma y reducir la probabilidad de recurrencia.

## 14. Alcance del ejercicio

El presente documento corresponde a una propuesta de
respuesta ante un escenario hipotético de producción.

No se han ejecutado comandos sobre infraestructura
productiva ni se han realizado modificaciones reales.

Las causas raíz, acciones de mitigación y resultados
de recuperación deberán determinarse mediante evidencia
obtenida durante un incidente real.

## 15. Referencias técnicas

- Amazon ECS:
  https://docs.aws.amazon.com/AmazonECS/latest/developerguide/

- Amazon ECS Service Auto Scaling:
  https://docs.aws.amazon.com/AmazonECS/latest/developerguide/service-auto-scaling.html

- Amazon CloudWatch:
  https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/

- Amazon Aurora:
  https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/

- AWS X-Ray:
  https://docs.aws.amazon.com/xray/

- AWS Well-Architected Reliability Pillar:
  https://docs.aws.amazon.com/wellarchitected/latest/reliability-pillar/

- AWS Well-Architected Operational Excellence Pillar:
  https://docs.aws.amazon.com/wellarchitected/latest/operational-excellence-pillar/