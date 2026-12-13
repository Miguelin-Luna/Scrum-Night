# Situaciones educativas y casos

## Purpose

Definir la estructura y comportamiento de las tres situaciones de práctica, sus fuentes, decisiones y retroalimentación, sin confundir el diseño previsto con el estado actual del juego.

## Requirements

### Requirement: Paquete de situación

Una situación SHALL tener una identidad estable, nombre, descripción, orden y uno o más casos de práctica. El orden define la secuencia narrativa; el contenido no debe depender de IDs usados como índices visuales.

#### Scenario: Cargar una situación
- **WHEN** el sistema carga un paquete de situación
- **THEN** valida los datos obligatorios y deja disponibles sus casos en el orden configurado
- **AND** informa el archivo y la ubicación de un dato estructural inválido.

### Requirement: Investigación de fuentes

Cada situación SHALL ofrecer las fuentes y conversaciones definidas para su contexto. El estudiante puede consultarlas en cualquier orden; la evidencia es contextual y no una puntuación de comprensión.

#### Scenario: Consulta libre
- **GIVEN** una situación activa con fuentes disponibles
- **WHEN** el estudiante selecciona una fuente o personaje
- **THEN** se muestra la información asociada sin imponer una secuencia de consulta
- **AND** no se exige consultar todas las fuentes para poder decidir.

### Requirement: Alternativas del caso activo

Cada caso SHALL presentar al menos dos alternativas que pertenezcan a ese caso. Las alternativas están disponibles desde el inicio de la situación; consultar fuentes no desbloquea ni bloquea opciones.

#### Scenario: Confirmación de intervención
- **WHEN** el estudiante confirma una alternativa
- **THEN** el sistema acepta únicamente una alternativa ofrecida por el caso activo
- **AND** registra el caso y la alternativa elegida antes de mostrar sus consecuencias.

### Requirement: Consecuencias y retroalimentación de práctica

Cada intervención confirmada SHALL producir consecuencias predefinidas y observables y, después, retroalimentación educativa relacionada con la Guía Scrum 2020. La retroalimentación no SHALL convertir la etiqueta `adecuacion` en una puntuación sin criterio aprobado.

#### Scenario: Observar una decisión
- **GIVEN** una alternativa confirmada y guardada
- **WHEN** se presentan sus consecuencias
- **THEN** el estudiante puede observar los efectos definidos para esa intervención
- **AND** antes de avanzar recibe su explicación educativa.

### Requirement: Contenido de las tres situaciones

El contenido SHALL mantener los contextos acordados en `docs/decisions.md`: S1 trata visibilidad del trabajo y actualización/adaptación del Sprint Backlog por Developers; S2 trata interpretaciones distintas de un PBI; S3 trata límites de rol y autogestión.

#### Scenario: Revisar el contenido
- **WHEN** se valida una situación
- **THEN** se comprueba que no atribuya al Scrum Master actualizar el Sprint Backlog, apropiarse del Product Backlog, asignar tareas a Developers o decidir cómo se organizan
- **AND** el contenido completo de S3 permanece pendiente de recuperar y validar antes de redactar diálogos u opciones.

## Contrato de datos y evidencia de validación

El cargador previsto actualmente recibe JSON UTF-8 versión `1.0` y lo convierte a recursos GDScript. La siguiente tabla distingue comprobaciones visibles en validadores de reglas del contrato que no están aplicadas; no es un JSON Schema formal.

| Entidad | Validación presente en código | Límites/gaps observados |
|---|---|---|
| Situación | Versión igual a `1.0`; ID de 2–64 caracteres que pasa la comprobación específica de `SituationResource`; nombre no vacío y máx. 120; descripción no vacía y máx. 2000; orden positivo; al menos un caso; IDs y órdenes de caso únicos dentro de esa situación. | El validador de ID no usa el mismo patrón que `CaseResource`/`AlternativeResource`; debe consolidarse. No valida unicidad de situación/orden global del catálogo ni tipos JSON estrictamente. |
| Caso | Solo `etapa=practica`; orden positivo; enunciado 1–4000; responsabilidad 1–120; al menos dos alternativas; IDs de alternativa únicos dentro del caso. | La duplicidad de ID de caso se revisa solo dentro de la situación. No se valida unicidad global. No impone `justificacion_requerida` en práctica. |
| Alternativa | ID con patrón de dominio; texto 1–1000; `adecuacion` no vacía; retroalimentación requerida y validada. | `adecuacion` es etiqueta opaca; no equivale a puntaje. |
| Retroalimentación | Consecuencia 1–1500 y explicación 1–3000, ambas no vacías. | Cita normativa, adecuación educativa y aprobación del texto requieren revisión separada. |
| Escenario opcional | Si no está vacío exige las cinco claves; valida tipo array de personajes/trabajos, IDs internos, roles `Product Owner`/`Developers`, estados `pendiente`/`en_progreso`/`terminado` y coincidencia de `escenario_id` del caso. | No se validan de forma uniforme los tipos/longitudes de todos los campos anidados ni el contrato respecto de modelos UML. |

El gestor carga **en bloque** todos los `.json` de `res://resources/situations`, ordena las situaciones por `orden` y los casos por su orden dentro de la lista resultante. En el inicio actual exige exactamente tres situaciones, acorde con el alcance de esta versión. No existe selección de paquete por ID. La carpeta está presente, pero no hay JSON en el árbol inspeccionado; el inicio no puede completar la carga en ese estado.

El parser rechaza JSON inválido o raíz no objeto y, ante errores de validación, informa archivo y mensajes. No rechaza explícitamente claves JSON desconocidas; algunas conversiones convierten valores con `str`, `int` y `bool`, por lo que la validación estricta de tipos sigue pendiente. La política futura para otros tamaños de catálogo no se deduce de esta implementación.

Siguen pendientes como decisiones de contrato: claves desconocidas, unicidad global de IDs, ámbito de los IDs, semántica de `adecuacion`, cardinalidades completas, validación de tipos/longitudes anidados, relación con modelos UML y si `PlayerResponse` requiere `id_situacion`. El código guarda respuesta con partida, caso, alternativa, momento y justificación; la relación con fase no se conserva en esa entidad. No agregar campos sin justificar el contrato.
