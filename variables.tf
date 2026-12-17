# Variables de entrada del módulo

###########################################
########## Variables de gobernanza ########
###########################################

variable "client" {
  type        = string
  description = "Nombre del cliente (minúsculas y números, máximo 10 caracteres)"

  validation {
    condition     = can(regex("^[a-z0-9]{1,10}$", var.client))
    error_message = "client debe ser alfanumérico en minúsculas, de 1 a 10 caracteres."
  }
}

variable "project" {
  type        = string
  description = "Nombre del proyecto (minúsculas y números, máximo 15 caracteres)"

  validation {
    condition     = can(regex("^[a-z0-9]{1,15}$", var.project))
    error_message = "project debe ser alfanumérico en minúsculas, de 1 a 15 caracteres."
  }
}

variable "environment" {
  type        = string
  description = "Entorno de despliegue (dev, qa, staging, pdn, prod)"

  validation {
    condition     = contains(["dev", "qa", "staging", "pdn", "prod"], var.environment)
    error_message = "environment debe ser uno de: dev, qa, staging, pdn, prod."
  }
}

###########################################
########## Log groups #####################
###########################################

variable "log_group_config" {
  type = map(object({
    name_override               = optional(string, "")
    name_prefix                 = optional(string, "")
    retention_in_days           = optional(number, 90)
    kms_key_id                  = optional(string, null)
    log_group_class             = optional(string, "STANDARD")
    deletion_protection_enabled = optional(bool, false)
    skip_destroy                = optional(bool, false)
    additional_tags             = optional(map(string), {})
  }))
  default     = {}
  description = <<EOF
    Mapa de log groups a crear. La clave identifica el log group dentro del módulo.

    - name_override: (opcional) nombre exacto del log group. Úsese cuando el servicio impone el nombre (ej. /aws/lambda/mi-funcion).
    - name_prefix: (opcional) texto que se antepone al nombre estándar. Para WAF debe ser "aws-waf-logs-".
    - retention_in_days: días de retención (por defecto 90). 0 (retención infinita) no está permitido.
    - kms_key_id: (opcional) ARN de la clave KMS para cifrar los logs. Si no se indica, se usa el cifrado por defecto de CloudWatch.
    - log_group_class: STANDARD, INFREQUENT_ACCESS o DELIVERY.
    - deletion_protection_enabled: (opcional) protege el log group contra eliminación.
    - skip_destroy: (opcional) si es true, al destruir solo se saca del estado y se conservan los logs.
    - additional_tags: (opcional) tags adicionales.
  EOF

  validation {
    condition = alltrue([
      for k, v in var.log_group_config :
      contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], v.retention_in_days)
    ])
    error_message = "retention_in_days debe ser un valor válido de CloudWatch Logs (1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653). 0 no está permitido."
  }

  validation {
    condition = alltrue([
      for k, v in var.log_group_config :
      contains(["STANDARD", "INFREQUENT_ACCESS", "DELIVERY"], v.log_group_class)
    ])
    error_message = "log_group_class debe ser STANDARD, INFREQUENT_ACCESS o DELIVERY."
  }

  validation {
    condition = alltrue([
      for k, v in var.log_group_config :
      v.kms_key_id == null ? true : can(regex("^arn:aws[a-z-]*:kms:[a-z0-9-]+:[0-9]{12}:key/", v.kms_key_id))
    ])
    error_message = "kms_key_id debe ser el ARN de una clave KMS (arn:aws:kms:<region>:<cuenta>:key/<id>)."
  }

  validation {
    condition = alltrue([
      for k, v in var.log_group_config :
      !(v.name_override != "" && v.name_prefix != "")
    ])
    error_message = "Use name_override o name_prefix, no ambos."
  }
}

###########################################
########## Políticas de recursos ##########
###########################################

variable "resource_policy_config" {
  type = map(object({
    policy_name        = string
    service_principals = list(string)
    log_group_keys     = list(string)
    actions            = optional(list(string), ["logs:CreateLogStream", "logs:PutLogEvents"])
    source_account_ids = optional(list(string), [])
    source_arn_pattern = optional(list(string), [])
  }))
  default     = {}
  description = <<EOF
    Mapa de políticas de recursos de CloudWatch Logs (ámbito cuenta/región) que permiten a un servicio escribir en los log groups.
    Hay un máximo de 10 por región y cuenta: si ya existe una equivalente, no la duplique.

    - policy_name: nombre de la política (único en la cuenta y región).
    - service_principals: servicios que escriben (ej. ["delivery.logs.amazonaws.com"]).
    - log_group_keys: claves de log_group_config sobre las que aplica.
    - actions: acciones permitidas (por defecto CreateLogStream y PutLogEvents).
    - source_account_ids: (recomendado) cuentas de origen permitidas (condición aws:SourceAccount).
    - source_arn_pattern: (opcional) patrones de ARN de origen permitidos (condición aws:SourceArn).
  EOF

  validation {
    condition = alltrue(flatten([
      for k, p in var.resource_policy_config : [
        for lk in p.log_group_keys : contains(keys(var.log_group_config), lk)
      ]
    ]))
    error_message = "Cada valor de log_group_keys debe existir como clave en log_group_config."
  }

  validation {
    condition = alltrue([
      for k, p in var.resource_policy_config :
      length(p.service_principals) > 0 && length(p.log_group_keys) > 0
    ])
    error_message = "service_principals y log_group_keys no pueden estar vacíos."
  }
}
###########################################
########## Entregas de logs (vended logs) #
###########################################
variable "log_delivery_config" {
  type = map(object({
    region                   = optional(string, null)
    log_type                 = string
    source_resource_arn      = string
    destination_resource_arn = string
    output_format            = optional(string, "json")
    field_delimiter          = optional(string, null)
    record_fields            = optional(list(string), null)
    s3_suffix_path           = optional(string, null)
    s3_hive_compatible_path  = optional(bool, null)
    additional_tags          = optional(map(string), {})
  }))
  default     = {}
  description = <<EOF
    Mapa de entregas de logs de servicios de AWS (vended logs): conecta el recurso que genera los logs con el destino donde se guardan. La clave identifica la entrega dentro del módulo.
    Cada entrada crea una fuente de entrega, un destino de entrega y la entrega que los une. El recurso de origen y el destino se reciben ya creados.
    - region: (opcional) región donde se crea la entrega. CloudFront exige us-east-1. Si no se indica, la del provider.
    - log_type: tipo de log del servicio de origen (ej. ACCESS_LOGS para CloudFront, WAF_LOGS para WAF).
    - source_resource_arn: ARN del recurso que genera los logs (ej. la distribución de CloudFront).
    - destination_resource_arn: ARN del destino: un bucket de S3 (admite prefijo: arn:aws:s3:::bucket/prefijo), un log group o un stream de Firehose.
    - output_format: json (por defecto), plain, w3c, raw o parquet.
    - field_delimiter: (opcional) separador de campos.
    - record_fields: (opcional) campos a entregar. Si no se indican, los que define el servicio.
    - s3_suffix_path: (opcional) sufijo de la ruta en S3.
    - s3_hive_compatible_path: (opcional) rutas compatibles con Hive en S3.
    - additional_tags: (opcional) tags adicionales.
  EOF
  validation {
    condition = alltrue([
      for k, v in var.log_delivery_config :
      can(regex("^[A-Z][A-Z_]*$", v.log_type))
    ])
    error_message = "log_type debe estar en mayúsculas con guiones bajos, por ejemplo ACCESS_LOGS o WAF_LOGS."
  }
  validation {
    condition = alltrue([
      for k, v in var.log_delivery_config :
      can(regex("^arn:aws[a-z-]*:", v.source_resource_arn)) && can(regex("^arn:aws[a-z-]*:(s3|logs|firehose):", v.destination_resource_arn))
    ])
    error_message = "source_resource_arn debe ser un ARN y destination_resource_arn el ARN de un bucket de S3, un log group o un stream de Firehose."
  }
  validation {
    condition = alltrue([
      for k, v in var.log_delivery_config :
      contains(["json", "plain", "w3c", "raw", "parquet"], v.output_format)
    ])
    error_message = "output_format debe ser json, plain, w3c, raw o parquet."
  }
  validation {
    condition = alltrue([
      for k, v in var.log_delivery_config :
      v.region == null ? true : can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]$", v.region))
    ])
    error_message = "region debe tener un formato válido, por ejemplo us-east-1."
  }
  validation {
    condition = alltrue([
      for k, v in var.log_delivery_config :
      can(regex("^[a-z0-9][a-z0-9-]*$", k))
    ])
    error_message = "Las claves de log_delivery_config deben usar solo minúsculas, números y guiones."
  }
}
