# ADR-003: Persistencia local de la biblioteca

- **Estado**: aceptado (Fase 0)
- **Fecha**: 2026-12-05
- **Decisión**: Drift ^2.35.4 + `drift_flutter` ^0.3.1

## Contexto

La biblioteca guarda las creaciones del usuario sin login ni backend. Cada creación tiene miniatura, duración, fecha, rutas de los archivos exportados y los parámetros de edición para poder reexportarla.

Consultas que necesitamos: listar por fecha, filtrar por tipo de exportación y borrar. También tenemos que poder migrar el esquema cuando agreguemos campos.

## Opciones evaluadas (2026-12-05)

| Opción | Versión | Pros | Contras |
|---|---|---|---|
| **Drift** | 2.35.4 (2026-11-08) | SQL tipado; migraciones versionadas y probables; base en memoria para tests; streams reactivos que encajan con Riverpod | Necesita generar código (`build_runner`) |
| Hive CE | 2.24.0 (2026-11-19) | Muy simple y rápido | Sin consultas ni índices; las migraciones son manuales |
| Isar | 3.1.0 (2023) / `isar_community` 3.4.1 | Rápido, con consultas | El original está abandonado; el fork comunitario es un riesgo a largo plazo |

## Decisión

Usar **Drift**.

- Los parámetros de edición (recorte, ventana de tiempo, audio, desfase) se guardan como JSON en una columna, serializados con `json_serializable`. Así el esquema se mantiene estable mientras el editor evoluciona.
- Los archivos pesados (MP4, WebP, miniaturas) viven en el directorio de documentos de la app. La base de datos solo guarda rutas relativas, porque en iOS el *container path* cambia entre instalaciones.
- `sqlite3_flutter_libs` está marcado como EOL. `drift_flutter` ya resuelve SQLite por su cuenta, así que no lo agregamos.

## Consecuencias

- Hay que correr `dart run build_runner build` al cambiar las tablas.
- Para borrar una creación: primero se borran sus archivos y después la fila. Si falla a mitad de camino, se limpia en el siguiente arranque.

## Actualización (2026-12-12)

Antes de publicar se quitaron `drift`, `drift_flutter` y `drift_dev` del `pubspec.yaml`: todavía no se usaban y agregaban SQLite nativo al binario. Creaciones, packs y ajustes viven en JSON (`creations/*/meta.json`, `packs.json`, `settings.json`). Esta decisión sigue en pie para cuando la colección necesite consultas; al retomarla, volver a agregar las dependencias.
