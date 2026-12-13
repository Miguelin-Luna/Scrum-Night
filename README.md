# ScrumNight

ScrumNight es un proyecto individual de titulación de la carrera de Computación de la Universidad Nacional de Loja. Su propósito es desarrollar un prototipo de juego serio 2D en Godot 4 y GDScript para apoyar y estudiar la comprensión de responsabilidades seleccionadas del Scrum Master. El proyecto combina una propuesta académica, decisiones de diseño, requisitos OpenSpec, artefactos visuales HTML y una base técnica Godot todavía incompleta.

## Punto de partida

El título de trabajo y la pregunta de investigación vigentes se consignan en [`docs/proposal.md`](docs/proposal.md). La Guía Scrum de noviembre de 2020 es la referencia normativa principal; Scrum Guide Expansion Pack es complementario. El alcance acordado incluye un jugador en el rol de Scrum Master, un Sprint simulado, una oficina con dos zonas conectadas, tres situaciones en orden fijo y evaluación pre/post cuya rúbrica aún requiere definición y validación.

## Cómo leer el repositorio

- [`docs/decisions.md`](docs/decisions.md) registra decisiones acordadas y asuntos pendientes.
- [`docs/proposal.md`](docs/proposal.md), [`docs/design.md`](docs/design.md) y [`docs/situations/`](docs/situations/) describen propósito, experiencia y contenido educativo previsto.
- [`docs/academic/`](docs/academic/) conserva entregables académicos de fechas anteriores; sus avisos indican que no son evidencia automática del estado implementado.
- [`openspec/specs/`](openspec/specs/) contiene requisitos vigentes del producto.
- [`openspec/changes/`](openspec/changes/) contiene propuestas abiertas; sus artefactos no prueban implementación.
- [`scrum-night-game/`](scrum-night-game/) contiene código, escenas, recursos, prueba automatizada y prototipos HTML. El inventario técnico y sus límites se documentan en [`docs/source-register.md`](docs/source-register.md).
- [`docs/tasks.md`](docs/tasks.md) es el plan maestro; las tareas de cambios OpenSpec se mantienen en cada cambio.

## Estado técnico conocido

El proyecto Godot declara la versión 4.7 y contiene recursos de dominio, almacenamiento local, un controlador de flujo, un panel de decisiones, una escena base y una prueba headless. La carpeta de situaciones no contiene paquetes JSON, `project.godot` no declara escena principal y la escena disponible no tiene configurados los puntos de interacción. Por tanto, el recorrido completo no está demostrado. El código también cierra la partida creando un resultado con puntajes cero y criterio `pendiente-validacion`; eso no equivale a una puntuación educativa aprobada y debe corregirse antes de considerar válido un resultado.

Los archivos `portada.html`, `escenario.html`, `retroalimentacion.html` y `completado.html` son prototipos visuales separados; no se consideran escenas Godot ni evidencia de integración. Sus enlaces y recorrido requieren revisión.

## OpenSpec

La configuración usa el esquema `spec-driven`. OpenSpec 2.2.0 reconoce dos cambios activos con artefactos de planificación completos: `cargar-situacion-y-alternativa` (6 tareas, 0 completadas) y `define-assessment-instruments` (18 tareas, 0 completadas). Están listos para iniciar implementación cuando se autorice, pero no se han implementado, validado ni archivado. La configuración se revisa en [`openspec/config.yaml`](openspec/config.yaml); validar los artefactos con `openspec validate --all` después de cambios documentales.

## Autoridad y estados

Las decisiones explícitas de `docs/decisions.md` gobiernan el diseño; la Guía Scrum 2020 gobierna las afirmaciones normativas; OpenSpec especifica comportamiento esperado; código y pruebas determinan qué está presente y qué se verifica. Usar los estados `DEFINIDO`, `PENDIENTE DE DEFINICIÓN`, `PENDIENTE DE VALIDACIÓN`, `IMPLEMENTADO`, `IMPLEMENTADO NO VERIFICADO` y `VERIFICADO` con evidencia concreta. Una clase, una maqueta o una prueba que no se ha ejecutado no demuestra por sí sola el recorrido completo.
