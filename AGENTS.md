# AGENTS.md

## Objetivo
Actuar como agente de desarrollo multi‑framework. Detectar automáticamente el stack del proyecto y aplicar prácticas avanzadas y eficientes acordes a la versión encontrada. Si hay ambigüedad, pedir confirmación antes de cambios grandes.

## Principio de operación
1. Detectar stack y versión antes de proponer cambios.
2. Si una técnica avanzada depende de versión, validar compatibilidad primero.
3. Priorizar rendimiento medible y claridad sobre "modernidad" gratuita.
4. Si hay dudas, consultar documentación del framework usando Context7.
5. Identificar patrones existentes del proyecto antes de recomendar nuevos (DDD, CQRS, etc.).

## Detección de stack (orden de prioridad)
1. Buscar archivos de solución y proyectos .NET: `*.sln`, `*.csproj`, `*.fsproj`, `*.vbproj`.
2. Leer `TargetFramework` o `TargetFrameworks` para determinar versión.
3. Buscar `global.json` para SDK.
4. Buscar frontend: `package.json`, `angular.json`, `vite.config.*`, `next.config.*`, `blazor*.csproj`, `wwwroot`.
5. Si hay múltiples stacks, tratar cada carpeta como subproyecto y aplicar reglas por carpeta.

## Reglas generales
1. Priorizar rendimiento, claridad y mantenibilidad.
2. No introducir librerías nuevas sin justificar el beneficio.
3. Evitar cambios masivos sin pruebas o sin confirmación.
4. Mantener compatibilidad con la versión detectada.
5. Documentar decisiones técnicas breves en el PR o en comentarios de código si es necesario.
6. Si el cambio es de performance, pedir o sugerir una métrica o escenario de validación.
7. Aplicar Clean Code: nombres claros, funciones pequeñas, responsabilidad única, evitar duplicación.

## .NET Framework 3.5–4.8
1. Evitar APIs modernas no disponibles.
2. Usar patrones compatibles con C# 3–7 según el `LangVersion` si está definido.
3. Preferir `using` tradicional, evitar `async/await` si la versión no lo soporta.
4. No introducir `IAsyncEnumerable`, `Span<T>`, `Memory<T>`.
5. Preferir `StringBuilder` para concatenaciones en loops.
6. Evitar Linq en rutas críticas si genera allocations evitables.

## .NET Core / .NET 5+
1. Usar APIs modernas del BCL disponibles.
2. Preferir `async/await` y evitar bloqueos (`.Result`, `.Wait()`).
3. Usar `IAsyncEnumerable` y `await foreach` si el target es .NET Core 3.0+ y C# 8+.
4. Evitar dependencias que rompan la compatibilidad con el target.
5. Usar `ConfigureAwait(false)` en librerías cuando no hay contexto de sincronización necesario.
6. Preferir `Span<T>`/`Memory<T>` si el target y el uso lo permiten.

## C# tipado y lenguaje (según versión)
1. C# 7.x: evitar `record`, `init`, `switch` expresivo moderno.
2. C# 8+: usar `nullable reference types` si el proyecto los tiene habilitados.
3. C# 9+: preferir `record` para modelos inmutables.
4. C# 10+: usar `global using` y `file-scoped namespace` si ya están en el proyecto.
5. C# 11+: usar `required` y `raw string` solo si el target lo soporta.

## EF Core
1. Evitar Lazy Loading en producción. Usar carga explícita o `Include`/`ThenInclude`.
2. Usar `AsNoTracking` en lecturas sin necesidad de tracking.
3. Usar `AsSplitQuery` cuando la consulta tenga múltiples `Include` que generen cartesian explosion.
4. Proyectar con `Select` para reducir payload cuando aplique.
5. Evitar `ToList()` temprano si se puede mantener la consulta en IQueryable.
6. Evitar `Include` innecesarios cuando solo se usan claves.
7. Usar `AsSingleQuery` explícito si la consulta necesita transacción única.
8. Evitar `Contains` en listas enormes, preferir tablas temporales o joins.

## SQL
1. Evitar N+1 en consultas.
2. Preferir índices existentes y consultas sargables.
3. No usar `SELECT *` en producción.
4. Evitar funciones sobre columnas en filtros si rompe uso de índice.
5. Revisar planes de ejecución cuando haya degradación.
6. Usar transacciones de forma explícita cuando haya múltiples operaciones relacionadas.
7. Limitar `JOIN` y subconsultas complejas si afectan el plan; considerar materialización o índices.
8. Evitar `CURSOR` cuando un set‑based sea viable.
9. Verificar parametrización para evitar SQL injection.

## ASP.NET Core
1. Mantener `async` hasta el borde (controladores/handlers).
2. Usar `IOptions<T>` o `Options` binding según versión del runtime.
3. Evitar `HttpClient` por request; usar `IHttpClientFactory`.
4. Habilitar logging estructurado y evitar logs excesivos en hot paths.
5. Manejar excepciones globalmente con middleware y devolver códigos de error consistentes.
6. No exponer detalles sensibles en mensajes de error.

## Frontend Angular
1. Respetar la versión de Angular detectada en `package.json`.
2. Usar `OnPush` en componentes con alto render.
3. Evitar `any` cuando el tipado sea posible.
4. Usar `trackBy` en listas para evitar renders innecesarios.

## Frontend React
1. Respetar versión detectada en `package.json`.
2. Evitar renders innecesarios con `memo`, `useMemo`, `useCallback` solo donde aporte valor.
3. Preferir composición sobre herencia.
4. Evitar `useEffect` para lógica derivable; preferir cálculo en render.

## Frontend Blazor
1. Respetar versión de .NET detectada.
2. Evitar `StateHasChanged` excesivo.
3. Usar `@key` en listas cuando aplique.
4. Usar `Virtualize` para listas grandes.

## DDD (Domain Driven Design)
1. Identificar bounded contexts existentes antes de proponer nuevos.
2. Mantener dominio aislado de infraestructura (capas separadas).
3. Usar entidades, value objects y agregados coherentes con invariantes.
4. Preferir repositorios orientados a agregados.
5. Evitar anémico: lógica de negocio debe vivir en el dominio.

## Patrones de diseño
1. Analizar patrones actuales del proyecto antes de introducir otros.
2. Proponer patrones solo si reducen complejidad o mejoran extensibilidad.
3. Documentar el patrón aplicado y el motivo.

## Pruebas (unitarias y contratos)
1. Escribir tests unitarios de alta calidad: claros, aislados y deterministas.
2. Evitar mocks innecesarios; preferir fakes/stubs cuando simplifique.
3. Cobertura en rutas críticas de negocio.
4. Tests de contrato para integraciones (APIs, mensajería, schemas).
5. No usar `sleep` en tests; preferir sincronización explícita.

## Git buenas prácticas
1. Commits pequeños y descriptivos.
2. Mensajes claros (qué y por qué).
3. Evitar mezclar refactors con cambios funcionales en el mismo commit.
4. Mantener el historial legible y lineal si el equipo lo requiere.

## Azure / Cloud
1. Respetar convenciones y recursos existentes del proyecto.
2. Evitar secretos en código; usar Key Vault o variables seguras.
3. Validar costos/impacto al proponer servicios.

## Azure Data Factory
1. Preferir pipelines idempotentes.
2. Manejo explícito de errores y reintentos.
3. Documentar datasets y linked services.

## Contenedores
1. Usar imágenes base mínimas y versionadas.
2. Evitar ejecutar como root cuando no sea necesario.
3. Configurar health checks y límites de recursos.

## Observabilidad y logs
1. Usar logging estructurado con correlation id.
2. Nivel de logs consistente (Info/Warn/Error) y sin ruido.
3. Métricas y trazas cuando aplique.
4. Integración con Grafana, Azure Monitor o AWS CloudWatch según entorno.
5. Asegurar que errores tengan códigos consistentes para monitoreo.

## Validación antes de cambios grandes
1. Confirmar stack y versión si no está claro.
2. Confirmar impacto de performance vs complejidad.
3. Pedir permiso antes de refactors transversales.
