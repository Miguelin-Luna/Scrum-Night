## Purpose

Precisar el flujo del catálogo de las tres situaciones acordadas y de decisiones de práctica dentro de la capacidad existente. No crea una capacidad paralela de carga ni declara que el código actual ya satisfaga estos requisitos.

## MODIFIED Requirements

### Requirement: Paquete de situación

Una situación SHALL tener identidad estable, nombre, descripción, orden y uno o más casos de práctica. El sistema SHALL cargar en lote y validar los tres paquetes del recorrido actual antes de usarlos, ordenarlos según el contenido y presentar el paquete activo sin depender de textos o IDs codificados en la lógica.

#### Scenario: Cargar una situación

- **GIVEN** que existen los tres paquetes configurados para el recorrido actual
- **WHEN** comienza la práctica
- **THEN** el sistema carga y valida el catálogo completo antes de presentar un caso
- **AND** presenta las situaciones según su orden definido
- **AND** ante paquete ausente, inválido o cantidad distinta de tres informa el error y no inicia con catálogo incompleto.

### Requirement: Clasificación de responsabilidades del caso activo

Cada caso SHALL declarar una dimensión válida (D1, D2 o D3) y un identificador de responsabilidad válido (D1.1 a D3.4) consistente con la dimensión. El sistema SHALL rechazar el catálogo si algún caso tiene dimensión inválida o id_responsabilidad inconsistente con su dimensión.

#### Scenario: Caso con dimensión válida

- **GIVEN** un paquete de situación con casos
- **WHEN** el sistema carga y valida el paquete
- **THEN** cada caso con dimension en {D1, D2, D3} e id_responsabilidad con formato D[1-3].[1-4] consistente es aceptado

#### Scenario: Caso con dimensión inválida

- **GIVEN** un paquete de situación con un caso que tiene dimension "D9"
- **WHEN** el sistema carga y valida el paquete
- **THEN** el sistema rechaza el catálogo y reporta el error identificando el archivo y el caso

#### Scenario: Caso con id_responsabilidad inconsistente

- **GIVEN** un paquete de situación con un caso que tiene dimension "D2" e id_responsabilidad "D1.1"
- **WHEN** el sistema carga y valida el paquete
- **THEN** el sistema rechaza el catálogo y reporta la inconsistencia entre dimension e id_responsabilidad

### Requirement: Alternativas del caso activo

Cada caso SHALL presentar al menos dos alternativas pertenecientes al caso activo. La interfaz SHALL permitir seleccionar y confirmar una alternativa ofrecida por ese caso. Tras una confirmación guardada, SHALL impedir su sustitución durante esa situación, de acuerdo con D-01. El sistema SHALL persistir la respuesta vinculada a partida, caso y alternativa antes de presentar su consecuencia y explicación educativa.

#### Scenario: Confirmación de intervención

- **GIVEN** un caso activo con alternativas válidas
- **WHEN** el estudiante confirma una alternativa ofrecida por el caso
- **THEN** el sistema verifica su pertenencia al caso activo
- **AND** guarda la respuesta antes de presentarla como confirmada
- **AND** tras guardarla muestra la consecuencia definida y luego su explicación educativa
- **AND** no permite reemplazar la decisión confirmada.

#### Scenario: Fallo de persistencia

- **GIVEN** una alternativa seleccionada para el caso activo
- **WHEN** falla el guardado de la respuesta
- **THEN** el sistema no muestra la consecuencia como decisión confirmada ni avanza al caso siguiente
- **AND** informa que no hay respuesta persistida.

### Requirement: Trazabilidad de decisión mediante caso

El sistema SHALL permitir recuperar la dimensión y responsabilidad de una decisión registrada a través de la relación id_caso → CaseResource, sin almacenar duplicados en PlayerResponse.

#### Scenario: Recuperar trazabilidad de respuesta

- **GIVEN** una partida guardada con respuestas que contienen id_caso
- **WHEN** se recuperan las respuestas de la partida
- **THEN** la dimensión y responsabilidad de cada respuesta se obtienen buscando el caso correspondiente entre los paquetes de situación cargados

