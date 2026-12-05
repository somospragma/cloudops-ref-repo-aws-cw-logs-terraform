# client y project aceptan guiones internos (no al inicio ni al final); el largo máximo no cambia (10 y 15).
# Todo valor que aceptaba la validación de v1.0.0 (^[a-z0-9]{1,10}$ y ^[a-z0-9]{1,15}$) sigue siendo válido.

mock_provider "aws" {}

variables {
  environment = "dev"
  log_group_config = {
    "app" = {}
  }
}

run "project_con_guion" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "my-co"
    project = "my-project"
  }

  assert {
    condition     = aws_cloudwatch_log_group.this["app"].name == "my-co-my-project-dev-lg-app"
    error_message = "project_con_guion: el valor debe ser válido y producir el nombre esperado."
  }
}

run "un_caracter" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "a"
    project = "b"
  }

  assert {
    condition     = aws_cloudwatch_log_group.this["app"].name == "a-b-dev-lg-app"
    error_message = "un_caracter: el valor debe ser válido y producir el nombre esperado."
  }
}

run "dos_caracteres" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "a1"
    project = "b2"
  }

  assert {
    condition     = aws_cloudwatch_log_group.this["app"].name == "a1-b2-dev-lg-app"
    error_message = "dos_caracteres: el valor debe ser válido y producir el nombre esperado."
  }
}

run "largo_maximo_sin_guion_como_en_v1" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "abcdefghij"
    project = "abcdefghijklmno"
  }

  assert {
    condition     = aws_cloudwatch_log_group.this["app"].name == "abcdefghij-abcdefghijklmno-dev-lg-app"
    error_message = "largo_maximo_sin_guion_como_en_v1: el valor debe ser válido y producir el nombre esperado."
  }
}

run "largo_maximo_con_guion" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "abcd-fghi9"
    project = "abcdefghij-lmno"
  }

  assert {
    condition     = aws_cloudwatch_log_group.this["app"].name == "abcd-fghi9-abcdefghij-lmno-dev-lg-app"
    error_message = "largo_maximo_con_guion: el valor debe ser válido y producir el nombre esperado."
  }
}

run "solo_numeros_como_en_v1" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "123"
    project = "4567"
  }

  assert {
    condition     = aws_cloudwatch_log_group.this["app"].name == "123-4567-dev-lg-app"
    error_message = "solo_numeros_como_en_v1: el valor debe ser válido y producir el nombre esperado."
  }
}

run "guion_doble_interno_aceptado" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "a--b"
    project = "c--d"
  }

  assert {
    condition     = aws_cloudwatch_log_group.this["app"].name == "a--b-c--d-dev-lg-app"
    error_message = "guion_doble_interno_aceptado: el valor debe ser válido y producir el nombre esperado."
  }
}

run "client_largo_maximo_mas_uno" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "abcd-fghi90"
    project = "sopp"
  }

  expect_failures = [var.client]
}

run "project_largo_maximo_mas_uno" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "pragma"
    project = "abcdefghij-lmnop"
  }

  expect_failures = [var.project]
}

run "client_guion_al_inicio" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "-pragma"
    project = "sopp"
  }

  expect_failures = [var.client]
}

run "client_guion_al_final" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "pragma-"
    project = "sopp"
  }

  expect_failures = [var.client]
}

run "project_guion_al_inicio" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "pragma"
    project = "-sopp"
  }

  expect_failures = [var.project]
}

run "project_guion_al_final" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "pragma"
    project = "sopp-"
  }

  expect_failures = [var.project]
}

run "client_solo_guion" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "-"
    project = "sopp"
  }

  expect_failures = [var.client]
}

run "client_vacio" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = ""
    project = "sopp"
  }

  expect_failures = [var.client]
}

run "project_mayusculas" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "pragma"
    project = "Sopp"
  }

  expect_failures = [var.project]
}

run "project_underscore" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "pragma"
    project = "so_pp"
  }

  expect_failures = [var.project]
}

run "project_punto" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "pragma"
    project = "so.pp"
  }

  expect_failures = [var.project]
}

run "project_solo_guion" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "pragma"
    project = "-"
  }

  expect_failures = [var.project]
}

run "project_vacio" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "pragma"
    project = ""
  }

  expect_failures = [var.project]
}

run "client_mayusculas" {
  command = plan

  providers = {
    aws.project = aws
  }

  variables {
    client  = "Pragma"
    project = "sopp"
  }

  expect_failures = [var.client]
}
