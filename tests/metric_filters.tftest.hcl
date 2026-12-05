# Metric filters opcionales: sobre un log group del módulo (log_group_key) o externo (log_group_name).

mock_provider "aws" {}

variables {
  client      = "pragma"
  project     = "myproject"
  environment = "dev"

  log_group_config = {
    "app" = {}
  }
}

run "filtros_propios_y_externos" {
  command = apply

  providers = {
    aws.project = aws
  }

  variables {
    metric_filter_config = {
      "errores" = {
        log_group_key = "app"
        pattern       = "ERROR"
        metric_transformation = {
          name      = "Errores"
          namespace = "pragma/app"
          value     = "1"
        }
      }
      "externo" = {
        name_override  = "nombre-exacto"
        log_group_name = "/aws/lambda/otra-funcion"
        pattern        = "\"GenerationYield\""
        metric_transformation = {
          name          = "GenerationYield"
          namespace     = "pragma/app"
          value         = "1"
          default_value = "0"
          unit          = "Count"
        }
      }
      "con-dimensiones" = {
        log_group_name = "/aws/lambda/otra-funcion"
        pattern        = "{ $.level = \"error\" }"
        metric_transformation = {
          name       = "ErroresPorTipo"
          namespace  = "pragma/app"
          value      = "$.count"
          dimensions = { Tipo = "$.type" }
        }
      }
    }
  }

  assert {
    condition     = aws_cloudwatch_log_metric_filter.this["errores"].name == "pragma-myproject-dev-mf-errores"
    error_message = "Nombre estándar del filtro incorrecto."
  }

  assert {
    condition     = aws_cloudwatch_log_metric_filter.this["errores"].log_group_name == "pragma-myproject-dev-lg-app"
    error_message = "log_group_key debe resolver al log group del módulo."
  }

  assert {
    condition     = aws_cloudwatch_log_metric_filter.this["externo"].name == "nombre-exacto" && aws_cloudwatch_log_metric_filter.this["externo"].log_group_name == "/aws/lambda/otra-funcion"
    error_message = "name_override o log_group_name externo incorrectos."
  }

  assert {
    condition     = aws_cloudwatch_log_metric_filter.this["externo"].metric_transformation[0].default_value == "0" && aws_cloudwatch_log_metric_filter.this["externo"].metric_transformation[0].unit == "Count"
    error_message = "metric_transformation incorrecta."
  }

  assert {
    condition     = aws_cloudwatch_log_metric_filter.this["con-dimensiones"].metric_transformation[0].dimensions["Tipo"] == "$.type"
    error_message = "dimensions incorrectas."
  }

  assert {
    condition     = jsonencode(output.metric_filter_names) == jsonencode({ "errores" = "pragma-myproject-dev-mf-errores", "externo" = "nombre-exacto", "con-dimensiones" = "pragma-myproject-dev-mf-con-dimensiones" })
    error_message = "Output metric_filter_names incorrecto."
  }
}

run "sin_filtros_por_defecto" {
  command = plan

  providers = {
    aws.project = aws
  }

  assert {
    condition     = length(aws_cloudwatch_log_metric_filter.this) == 0 && length(output.metric_filter_names) == 0
    error_message = "Sin metric_filter_config no debe crearse ningún filtro."
  }
}

run "log_group_key_inexistente" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    metric_filter_config = {
      "x" = {
        log_group_key = "no-existe"
        pattern       = "ERROR"
        metric_transformation = {
          name      = "X"
          namespace = "ns"
          value     = "1"
        }
      }
    }
  }

  expect_failures = [var.metric_filter_config]
}

run "ambos_log_group_rechazado" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    metric_filter_config = {
      "x" = {
        log_group_key  = "app"
        log_group_name = "/aws/lambda/f"
        pattern        = "ERROR"
        metric_transformation = {
          name      = "X"
          namespace = "ns"
          value     = "1"
        }
      }
    }
  }

  expect_failures = [var.metric_filter_config]
}

run "ninguno_log_group_rechazado" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    metric_filter_config = {
      "x" = {
        pattern = "ERROR"
        metric_transformation = {
          name      = "X"
          namespace = "ns"
          value     = "1"
        }
      }
    }
  }

  expect_failures = [var.metric_filter_config]
}

run "default_value_y_dimensions_rechazado" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    metric_filter_config = {
      "x" = {
        log_group_key = "app"
        pattern       = "ERROR"
        metric_transformation = {
          name          = "X"
          namespace     = "ns"
          value         = "1"
          default_value = "0"
          dimensions    = { A = "$.a" }
        }
      }
    }
  }

  expect_failures = [var.metric_filter_config]
}

run "log_group_name_vacio_rechazado" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    metric_filter_config = {
      "x" = {
        log_group_name = ""
        pattern        = "ERROR"
        metric_transformation = {
          name      = "X"
          namespace = "ns"
          value     = "1"
        }
      }
    }
  }

  expect_failures = [var.metric_filter_config]
}
