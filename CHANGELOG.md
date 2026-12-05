# Changelog

## [Unreleased]
### Added
- `metric_filter_config` (opcional): `aws_cloudwatch_log_metric_filter` sobre un log group del módulo (`log_group_key`) o externo (`log_group_name`, no vacío), con `name_override`, `pattern` y `metric_transformation` (`name`, `namespace`, `value`, `default_value`, `unit`, `dimensions`). Nombre por defecto: `<client>-<project>-<environment>-mf-<clave>`. Output `metric_filter_names`.
- Tests con `terraform test` y `mock_provider` para metric filters y para la retrocompatibilidad con v1.0.0.

### Changed
- README: la regla PC-IAC-023 pasa a "log groups, sus políticas de recursos y metric filters (sin alarmas ni roles IAM)".

### Compatibilidad
- Sin cambios para consumidores existentes: `metric_filter_config` tiene default `{}` y no crea recursos. No se renombra ni elimina ninguna variable, recurso ni output, y no cambian `required_version` ni la versión mínima del provider.

## [1.0.0]
### Added
- Log groups de CloudWatch con retención obligatoria (por defecto 90 días), KMS opcional, clase de log y protección contra eliminación.
- Políticas de recursos de CloudWatch Logs (ámbito cuenta y región) opcionales, con condiciones `aws:SourceAccount` y `aws:SourceArn`.
