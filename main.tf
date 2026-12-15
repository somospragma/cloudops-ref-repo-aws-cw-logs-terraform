# Recursos principales del módulo

resource "aws_cloudwatch_log_group" "this" {
  provider = aws.project
  for_each = var.log_group_config

  name                        = local.log_group_names[each.key]
  retention_in_days           = each.value.retention_in_days
  kms_key_id                  = each.value.kms_key_id
  log_group_class             = each.value.log_group_class
  deletion_protection_enabled = each.value.deletion_protection_enabled
  skip_destroy                = each.value.skip_destroy

  tags = merge(
    { Name = local.log_group_names[each.key] },
    each.value.additional_tags
  )
}

# Política de recursos (ámbito cuenta y región). Máximo 10 por región.
resource "aws_cloudwatch_log_resource_policy" "this" {
  provider = aws.project
  for_each = var.resource_policy_config

  policy_name     = each.value.policy_name
  policy_document = local.resource_policy_documents[each.key]
}
# Fuente de la entrega: el recurso que genera los logs (ej. la distribución de CloudFront).
resource "aws_cloudwatch_log_delivery_source" "this" {
  provider     = aws.project
  for_each     = var.log_delivery_config
  region       = each.value.region
  name         = local.delivery_source_names[each.key]
  log_type     = each.value.log_type
  resource_arn = each.value.source_resource_arn
  tags = merge(
    { Name = local.delivery_source_names[each.key] },
    each.value.additional_tags
  )
}
# Destino de la entrega: donde se guardan los logs (bucket de S3, log group o Firehose).
resource "aws_cloudwatch_log_delivery_destination" "this" {
  provider      = aws.project
  for_each      = var.log_delivery_config
  region        = each.value.region
  name          = local.delivery_destination_names[each.key]
  output_format = each.value.output_format
  delivery_destination_configuration {
    destination_resource_arn = each.value.destination_resource_arn
  }
  tags = merge(
    { Name = local.delivery_destination_names[each.key] },
    each.value.additional_tags
  )
}
# Entrega: une la fuente con el destino.
resource "aws_cloudwatch_log_delivery" "this" {
  provider                 = aws.project
  for_each                 = var.log_delivery_config
  region                   = each.value.region
  delivery_source_name     = aws_cloudwatch_log_delivery_source.this[each.key].name
  delivery_destination_arn = aws_cloudwatch_log_delivery_destination.this[each.key].arn
  field_delimiter          = each.value.field_delimiter
  record_fields            = each.value.record_fields
  dynamic "s3_delivery_configuration" {
    for_each = each.value.s3_suffix_path != null || each.value.s3_hive_compatible_path != null ? [1] : []
    content {
      suffix_path                 = each.value.s3_suffix_path
      enable_hive_compatible_path = each.value.s3_hive_compatible_path
    }
  }
  tags = merge(
    { Name = "${local.governance_prefix}-ld-${each.key}" },
    each.value.additional_tags
  )
}

