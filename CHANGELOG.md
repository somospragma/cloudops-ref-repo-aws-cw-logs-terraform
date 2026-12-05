# Changelog

## [Unreleased]
### Changed
- `client` y `project` aceptan guiones internos: minúsculas, números y guiones, sin guion al inicio ni al final (se admite el guion doble interno). El largo máximo no cambia (10 y 15 caracteres). Es más estricto que `cloudwatch-alarms`, que sí admite guion al inicio y al final.

### Added
- Tests con `terraform test` y `mock_provider` en `tests/`: retrocompatibilidad con v1.0.0 y límites de la validación de `client` y `project`.

### Compatibilidad
- Sin cambios para consumidores existentes: la validación solo se relaja. Todo `client` y `project` que ya era válido sigue siéndolo y produce los mismos nombres y claves de `for_each`. No se renombra ni elimina nada, y no cambian `required_version` ni la versión mínima del provider.

## [1.0.0]
### Added
- Log groups de CloudWatch con retención obligatoria (por defecto 90 días), KMS opcional, clase de log y protección contra eliminación.
- Políticas de recursos de CloudWatch Logs (ámbito cuenta y región) opcionales, con condiciones `aws:SourceAccount` y `aws:SourceArn`.
