resource "aws_db_subnet_group" "this" {
  name        = "${var.project_name}-${var.environment}-db-subnets"
  description = "Subnets privadas para Aurora PostgreSQL"
  subnet_ids  = var.private_subnet_ids

  tags = {
    Name = "${var.project_name}-${var.environment}-db-subnets"
  }
}
resource "aws_rds_cluster" "this" {
  cluster_identifier = "${var.project_name}-${var.environment}-aurora"

  engine          = "aurora-postgresql"
  engine_mode     = "provisioned"
  database_name   = var.database_name
  master_username = var.master_username

  port = 5432

  # Gestion segura de credenciales
  manage_master_user_password   = true
  master_user_secret_kms_key_id = var.kms_key_arn

  # Configuracion de red
  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.database_security_group_id]

  # Cifrado en reposo
  storage_encrypted = true
  kms_key_id        = var.kms_key_arn

  # Backups automatizados
  backup_retention_period = var.backup_retention_period
  preferred_backup_window = "03:00-04:00"

  # Ventana de mantenimiento
  preferred_maintenance_window = "sun:05:00-sun:06:00"

  # Monitoreo
  enabled_cloudwatch_logs_exports = ["postgresql"]

  database_insights_mode                = "standard"
  performance_insights_enabled          = true
  performance_insights_retention_period = 7
  performance_insights_kms_key_id       = var.kms_key_arn

  # Proteccion de datos
  deletion_protection       = var.deletion_protection
  skip_final_snapshot       = false
  final_snapshot_identifier = "${var.project_name}-${var.environment}-aurora-final"

  copy_tags_to_snapshot = true
  apply_immediately     = false

  tags = {
    Name               = "${var.project_name}-${var.environment}-aurora"
    DataClassification = "Confidential"
    Workload           = "Financial"
  }
}
resource "aws_rds_cluster_instance" "this" {
  count = var.instance_count

  identifier = "${var.project_name}-${var.environment}-aurora-${count.index + 1}"

  cluster_identifier = aws_rds_cluster.this.id

  engine         = aws_rds_cluster.this.engine
  engine_version = aws_rds_cluster.this.engine_version
  instance_class = var.instance_class

  db_subnet_group_name = aws_db_subnet_group.this.name
  publicly_accessible  = false

  promotion_tier = count.index

  auto_minor_version_upgrade = true
  apply_immediately          = false

  monitoring_interval = 60
  monitoring_role_arn = aws_iam_role.rds_monitoring.arn

  depends_on = [
    aws_iam_role_policy_attachment.rds_monitoring
  ]

  tags = {
    Name               = "${var.project_name}-${var.environment}-aurora-${count.index + 1}"
    DataClassification = "Confidential"
  }
}

data "aws_iam_policy_document" "rds_monitoring_assume_role" {
  statement {
    effect = "Allow"

    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["monitoring.rds.amazonaws.com"]
    }
  }
}
resource "aws_iam_role" "rds_monitoring" {
  name = "${var.project_name}-${var.environment}-rds-monitoring"

  assume_role_policy = data.aws_iam_policy_document.rds_monitoring_assume_role.json

  tags = {
    Name    = "${var.project_name}-${var.environment}-rds-monitoring"
    Purpose = "EnhancedMonitoring"
  }
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  role = aws_iam_role.rds_monitoring.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}