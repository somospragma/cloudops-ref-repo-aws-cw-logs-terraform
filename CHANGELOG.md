# Changelog

## [Unreleased]
## [1.1.0] - 2026-12-17
### Added
- Entregas de logs de servicios de AWS (vended logs) con `log_delivery_config`: fuente (`aws_cloudwatch_log_delivery_source`), destino (`aws_cloudwatch_log_delivery_destination`) y entrega (`aws_cloudwatch_log_delivery`) por entrada, con `region` opcional por entrega (CloudFront exige `us-east-1`).
- Outputs `delivery_source_arns`, `delivery_destination_arns` y `delivery_ids`.

## [1.0.0]
### Added
- Log groups de CloudWatch con retención obligatoria (por defecto 90 días), KMS opcional, clase de log y protección contra eliminación.
- Políticas de recursos de CloudWatch Logs (ámbito cuenta y región) opcionales, con condiciones `aws:SourceAccount` y `aws:SourceArn`.
