data "aws_iam_policy_document" "secret_access" {
  statement {
    sid    = "AllowAuthorizedRoles"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = var.allowed_principal_arns
    }

    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret"
    ]

    resources = [var.secret_arn]
  }
}
resource "aws_secretsmanager_secret_policy" "this" {
  secret_arn          = var.secret_arn
  policy              = data.aws_iam_policy_document.secret_access.json
  block_public_policy = true
}