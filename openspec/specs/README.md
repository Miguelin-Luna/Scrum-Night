# Capacidades y requisitos vigentes de ScrumNight

Los `spec.md` de esta carpeta definen comportamiento objetivo del producto; no certifican qué está implementado. El estado técnico debe contrastarse con código, escenas, recursos y pruebas en `scrum-night-game/`, resumidos en `docs/source-register.md`.

| Capacidad | Contenido |
|---|---|
| `scrumnight-scope/spec.md` | Jugador, propósito, entorno, tres situaciones y límites educativos. |
| `situations-and-cases/spec.md` | Paquete de contenido, investigación, alternativas, consecuencias, feedback y límites del contrato. |
| `session-flow-and-persistence/spec.md` | Orden de sesión, decisión inmutable, persistencia y sesión incompleta. |
| `assessment-and-feedback/spec.md` | Cobertura, respuestas sin pistas, trazabilidad de evaluación y feedback de práctica. |

Las decisiones de diseño se registran en `../../docs/decisions.md`; los cambios propuestos están en `../changes/`. Un delta modifica los requisitos al aplicarse/sincronizarse según el flujo OpenSpec, pero su sola presencia no cambia el código ni prueba el comportamiento. No archivar hasta implementar y verificar según la propuesta del cambio.
