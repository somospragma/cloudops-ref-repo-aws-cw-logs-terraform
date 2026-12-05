# Retrocompatibilidad: con client y project sin guion (los únicos válidos en v1.0.0), el módulo produce
# los mismos nombres físicos, claves de for_each y atributos que en v1.0.0.
# Los valores esperados son literales calculados a partir del código de v1.0.0.

mock_provider "aws" {
  mock_resource "aws_cloudwatch_log_group" {
    defaults = {
      arn = "arn:aws:logs:us-east-1:123456789012:log-group:mock"
    }
  }
}

variables {
  client      = "pragma"
  project     = "sopp"
  environment = "dev"

  log_group_config = {
    "waf-regional" = {
      name_prefix       = "aws-waf-logs-"
      retention_in_days = 90
    }
    "app" = {
      retention_in_days = 30
    }
    "lambda" = {
      name_override   = "/aws/lambda/mi-funcion"
      additional_tags = { Team = "x" }
    }
  }

  resource_policy_config = {
    "waf" = {
      policy_name        = "pragma-sopp-dev-waf-logs"
      service_principals = ["delivery.logs.amazonaws.com"]
      log_group_keys     = ["waf-regional"]
      source_account_ids = ["123456789012"]
    }
  }
}

run "nombres_y_claves_sin_cambios" {
  command = apply

  providers = {
    aws.project = aws
  }

  assert {
    condition     = join(",", sort(keys(aws_cloudwatch_log_group.this))) == "app,lambda,waf-regional"
    error_message = "Las claves de for_each de los log groups cambiaron."
  }

  assert {
    condition     = aws_cloudwatch_log_group.this["waf-regional"].name == "aws-waf-logs-pragma-sopp-dev-lg-waf-regional"
    error_message = "Nombre con name_prefix distinto a v1.0.0."
  }

  assert {
    condition     = aws_cloudwatch_log_group.this["app"].name == "pragma-sopp-dev-lg-app"
    error_message = "Nombre estándar distinto a v1.0.0."
  }

  assert {
    condition     = aws_cloudwatch_log_group.this["lambda"].name == "/aws/lambda/mi-funcion"
    error_message = "name_override distinto a v1.0.0."
  }

  assert {
    condition     = aws_cloudwatch_log_group.this["waf-regional"].retention_in_days == 90 && aws_cloudwatch_log_group.this["app"].retention_in_days == 30
    error_message = "Retención distinta a v1.0.0."
  }

  assert {
    condition     = aws_cloudwatch_log_group.this["app"].log_group_class == "STANDARD" && aws_cloudwatch_log_group.this["app"].skip_destroy == false && aws_cloudwatch_log_group.this["app"].deletion_protection_enabled == false
    error_message = "Defaults de log group distintos a v1.0.0."
  }

  assert {
    condition     = jsonencode(aws_cloudwatch_log_group.this["lambda"].tags) == jsonencode({ Name = "/aws/lambda/mi-funcion", Team = "x" })
    error_message = "Tags distintos a v1.0.0."
  }

  assert {
    condition     = jsonencode(output.log_group_names) == jsonencode({ "app" = "pragma-sopp-dev-lg-app", "lambda" = "/aws/lambda/mi-funcion", "waf-regional" = "aws-waf-logs-pragma-sopp-dev-lg-waf-regional" })
    error_message = "Output log_group_names distinto a v1.0.0."
  }

  assert {
    condition     = join(",", keys(aws_cloudwatch_log_resource_policy.this)) == "waf" && jsonencode(output.resource_policy_names) == jsonencode({ "waf" = "pragma-sopp-dev-waf-logs" })
    error_message = "Política de recursos distinta a v1.0.0."
  }

  assert {
    condition     = aws_cloudwatch_log_resource_policy.this["waf"].policy_document == "{\"Statement\":[{\"Action\":[\"logs:CreateLogStream\",\"logs:PutLogEvents\"],\"Condition\":{\"StringEquals\":{\"aws:SourceAccount\":[\"123456789012\"]}},\"Effect\":\"Allow\",\"Principal\":{\"Service\":[\"delivery.logs.amazonaws.com\"]},\"Resource\":[\"arn:aws:logs:us-east-1:123456789012:log-group:mock:*\"],\"Sid\":\"AllowServiceDelivery\"}],\"Version\":\"2012-10-17\"}"
    error_message = "Documento de la política distinto a v1.0.0."
  }
}
