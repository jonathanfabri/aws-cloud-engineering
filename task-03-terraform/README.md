# Tarea 03 — Implementación IaC con Terraform

## 1. Objetivo

Diseñar e implementar una solución de infraestructura como código
(IaC) mediante Terraform para el aprovisionamiento de recursos
AWS en un entorno financiero, considerando buenas prácticas de
seguridad, modularización, disponibilidad y gestión del estado.

La solución contempla los siguientes servicios:

- AWS Key Management Service (KMS).
- Amazon Simple Storage Service (S3).
- Amazon Virtual Private Cloud (VPC).
- Amazon Aurora PostgreSQL.
- AWS Secrets Manager.

## 2. Arquitectura propuesta

La arquitectura utiliza servicios administrados de AWS y controles
de seguridad orientados a proteger la información financiera,
restringir el acceso a los recursos y facilitar su administración.

![Arquitectura Terraform](diagrams/terraform-architecture.png)

[Diagrama editable en Draw.io](diagrams/terraform-architecture.drawio)

## 3. Estructura del repositorio

```text
task-03-terraform/
├── bootstrap/
├── diagrams/
│   ├── terraform-architecture.drawio
│   └── terraform-architecture.png
├── modules/
│   ├── kms/
│   ├── s3/
│   ├── network/
│   ├── aurora/
│   └── secrets-manager/
├── backend.tf
├── main.tf
├── outputs.tf
├── providers.tf
├── variables.tf
├── versions.tf
├── terraform.tfvars.example
└── README.md
```

La infraestructura se organiza mediante módulos independientes,
permitiendo separar responsabilidades, reutilizar componentes,
facilitar el mantenimiento y reducir la duplicación de código.

Cada módulo contiene sus propios archivos de configuración,
variables de entrada y valores de salida.

El módulo raíz centraliza la configuración y establece las
dependencias entre los diferentes recursos.

## 4. Recursos implementados

### 4.1. AWS Key Management Service (KMS)

Se contempla una llave simétrica administrada por el cliente
(Customer Managed Key) para el cifrado de información en reposo.

Controles de seguridad:

- Llave simétrica para operaciones de cifrado y descifrado.
- Rotación automática de la llave.
- Key policy basada en el principio de mínimo privilegio.
- Separación de permisos administrativos y de utilización.
- Etiquetas de clasificación y administración de recursos.

La llave KMS se utiliza para proteger los datos financieros
almacenados en S3, Aurora PostgreSQL y Secrets Manager.

### 4.2. Amazon S3

El bucket de datos financieros incorpora los siguientes
controles de seguridad:

- Cifrado del lado del servidor mediante SSE-KMS.
- Bloqueo de acceso público.
- Versionado de objetos.
- Política de ciclo de vida.
- Retención configurable de versiones anteriores.
- Bucket policy orientada a restringir accesos inseguros.

La política de ciclo de vida permite administrar las versiones
anteriores de los objetos y controlar los costos de almacenamiento.

Los períodos de retención deberán ajustarse a las políticas
institucionales y requisitos regulatorios aplicables.

### 4.3. Amazon VPC

Se incorpora un módulo de red para proporcionar aislamiento
a los recursos de base de datos.

| Componente | Configuración |
|---|---|
| VPC | 10.100.0.0/16 |
| Subnet privada 1 | 10.100.1.0/24 |
| Subnet privada 2 | 10.100.2.0/24 |
| Zonas de disponibilidad | 2 |
| Puerto PostgreSQL | TCP 5432 |

La distribución en dos zonas de disponibilidad proporciona
la base de red necesaria para una arquitectura de alta
disponibilidad.

El acceso a la base de datos debe limitarse a los orígenes
autorizados mediante Security Groups.

### 4.4. Amazon Aurora PostgreSQL

Se propone un clúster Aurora PostgreSQL con dos instancias
para proporcionar disponibilidad y capacidad de recuperación
ante fallos.

Configuración de referencia:

| Parámetro | Valor |
|---|---|
| Motor | Aurora PostgreSQL |
| Base de datos | financialdb |
| Usuario administrador | pgadmin |
| Clase de instancia | db.r6g.large |
| Número de instancias | 2 |
| Retención de backups | 7 días |
| Cifrado | AWS KMS |
| Acceso público | Deshabilitado |
| Protección contra eliminación | Habilitada |

Controles considerados:

- Cifrado de datos en reposo.
- Despliegue en subnets privadas.
- Acceso restringido mediante Security Groups.
- Backups automatizados.
- Monitoreo y métricas de rendimiento.
- Protección contra eliminación accidental.

La arquitectura contempla una instancia Writer y una
instancia Reader, que puede ser promovida ante un fallo
de la instancia principal.

### 4.5. AWS Secrets Manager

Se utiliza AWS Secrets Manager para gestionar las credenciales
del usuario administrador pgadmin.

La solución contempla:

- Gestión centralizada de credenciales.
- Cifrado mediante la llave KMS.
- Rotación automática administrada mediante la integración
  con Amazon RDS.
- Resource policy con acceso restringido.
- Autorización mediante roles IAM.

La contraseña no debe almacenarse directamente en los archivos
Terraform ni en el repositorio GitHub.

Las aplicaciones deben utilizar identidades IAM autorizadas
para recuperar los secretos necesarios durante su ejecución.

## 5. Gestión del estado remoto de Terraform

Terraform utiliza un archivo de estado para mantener la relación
entre la configuración declarada y los recursos aprovisionados.

Para un entorno empresarial se propone almacenar el estado
remotamente mediante un backend Amazon S3.

El directorio bootstrap contiene la configuración independiente
para aprovisionar los recursos necesarios para el backend.

Controles considerados:

- Bucket dedicado exclusivamente al estado de Terraform.
- Cifrado de información en reposo.
- Versionado habilitado.
- Bloqueo de acceso público.
- Acceso restringido mediante IAM.
- Bloqueo de estado mediante el mecanismo nativo de S3.

El bloqueo de estado evita modificaciones concurrentes durante
las operaciones de Terraform.

El bucket de estado es independiente del bucket destinado
al almacenamiento de información financiera.

Los archivos terraform.tfstate y sus respaldos no deben
publicarse en GitHub, debido a que pueden contener
información sensible.

## 6. Estrategia de seguridad

La solución considera los siguientes principios:

| Control | Implementación propuesta |
|---|---|
| Least Privilege | Políticas IAM y KMS restringidas |
| Encryption at Rest | KMS y cifrado del backend |
| Network Isolation | Subnets privadas |
| Access Control | Security Groups y Resource Policies |
| Secret Management | AWS Secrets Manager |
| Data Protection | Versionado y backups |
| Availability | Distribución en dos AZ |
| Governance | Etiquetado de recursos |
| Deletion Protection | Protección de Aurora |

Para ambientes productivos, los permisos deberán revisarse
de acuerdo con las identidades y necesidades reales de
cada aplicación.

## 7. Validaciones previas al despliegue

Se propone incorporar un pipeline de validación de
infraestructura como código antes de ejecutar terraform apply.

| Herramienta | Propósito |
|---|---|
| Terraform fmt | Estandarización del formato |
| Terraform validate | Validación de la configuración |
| TFLint | Detección de errores y malas prácticas |
| Checkov | Análisis estático de seguridad IaC |
| Gitleaks | Detección de credenciales y secretos |
| Terraform plan | Revisión de los cambios propuestos |

El flujo de validación recomendado es:

1. Formatear el código Terraform.
2. Validar la configuración.
3. Ejecutar TFLint.
4. Ejecutar Checkov.
5. Ejecutar Gitleaks.
6. Generar y revisar el plan de ejecución.
7. Solicitar aprobación para el despliegue.
8. Ejecutar terraform apply únicamente después de la aprobación.

En un entorno productivo, estas validaciones deberían
integrarse dentro de un pipeline CI/CD.

## 8. Instrucciones de revisión

### 8.1. Requisitos

- Terraform CLI.
- AWS CLI.
- Git.
- Cuenta AWS autorizada para un eventual despliegue.
- Roles IAM con los permisos correspondientes.

### 8.2. Clonar el repositorio

```bash
git clone https://github.com/jonathanfabri/aws-cloud-engineering.git
cd aws-cloud-engineering/task-03-terraform
```

### 8.3. Validar la configuración sin desplegar recursos

```bash
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
```

### 8.4. Preparar las variables

El archivo terraform.tfvars.example contiene valores
de referencia para configurar la infraestructura.

Antes de un despliegue real, se deberá crear un archivo
terraform.tfvars local y reemplazar los valores de ejemplo.

Los ARN de los roles IAM y los nombres de los buckets
deberán ajustarse a la cuenta AWS correspondiente.

No se deben incluir credenciales ni contraseñas.

### 8.5. Procedimiento de despliegue propuesto

Para un despliegue autorizado:

1. Configurar la autenticación de AWS.
2. Verificar los roles IAM requeridos.
3. Aprovisionar el backend mediante el directorio bootstrap.
4. Configurar el backend remoto con el bucket correspondiente.
5. Inicializar Terraform con el backend remoto.
6. Ejecutar las herramientas de validación de seguridad.
7. Generar y revisar terraform plan.
8. Aprobar y ejecutar terraform apply.
9. Verificar los recursos y controles de seguridad desplegados.

El aprovisionamiento de recursos AWS puede generar costos,
especialmente por las instancias Aurora PostgreSQL.

## 9. Consideraciones de costos

La infraestructura utiliza servicios administrados para
reducir la carga operativa.

Se consideran las siguientes estrategias de optimización:

- Políticas de ciclo de vida en Amazon S3.
- Retención configurable de backups.
- Dimensionamiento de instancias Aurora según la demanda.
- Parametrización de recursos por ambiente.
- Monitoreo del consumo de infraestructura.

La clase y cantidad de instancias Aurora deberán ajustarse
según las necesidades de rendimiento, disponibilidad y
presupuesto de cada ambiente.

## 10. Estado de implementación y validación

Durante el desarrollo del caso práctico se realizaron
las siguientes actividades:

| Actividad | Estado |
|---|---|
| Desarrollo de módulos Terraform | Completado |
| Configuración del Bootstrap | Completado |
| Variables de ejemplo | Completado |
| Terraform fmt | Ejecutado |
| Terraform init | Exitoso |
| Terraform validate | Exitoso |
| Diagrama de arquitectura | Completado |
| TFLint | Propuesto |
| Checkov | Propuesto |
| Gitleaks | Propuesto |
| Terraform plan | Pendiente |
| Terraform apply | No ejecutado |

Resultado obtenido durante la validación:

```text
Success! The configuration is valid.
```

El alcance del ejercicio corresponde al desarrollo y
validación estática de la infraestructura como código.

No se realizó el aprovisionamiento efectivo de los recursos
en AWS, por lo que las políticas, la conectividad, la rotación
de secretos y los controles operativos deberán verificarse
durante un despliegue autorizado.

## 11. Conclusiones

La solución propuesta proporciona una arquitectura modular
de infraestructura como código orientada a entornos
financieros en AWS.

La utilización de Terraform permite estandarizar el
aprovisionamiento de recursos, mejorar la trazabilidad
de cambios y facilitar la administración de diferentes
ambientes.

La incorporación de controles de cifrado, aislamiento de
red, gestión de secretos y protección de datos contribuye
a reducir los riesgos asociados con el almacenamiento
y procesamiento de información financiera.

## 12. Referencias técnicas

- Terraform:
  https://developer.hashicorp.com/terraform

- Terraform S3 Backend:
  https://developer.hashicorp.com/terraform/language/backend/s3

- AWS KMS:
  https://docs.aws.amazon.com/kms/

- Amazon S3:
  https://docs.aws.amazon.com/s3/

- Amazon Aurora:
  https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/

- AWS Secrets Manager:
  https://docs.aws.amazon.com/secretsmanager/

- AWS Well-Architected Framework:
  https://docs.aws.amazon.com/wellarchitected/