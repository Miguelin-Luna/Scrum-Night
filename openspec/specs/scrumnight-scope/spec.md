# Alcance de ScrumNight

## Purpose

Delimitar la experiencia prevista del prototipo y distinguir su alcance educativo de la implementación presente en Godot.

## Requirements

### Requirement: Experiencia individual como Scrum Master

ScrumNight SHALL ofrecer una experiencia seria 2D, individual y local, en la que el estudiante interprete al Scrum Master dentro de un Sprint simulado. Product Owner y Developers pueden aparecer como personajes del contexto, pero no como roles jugables.

#### Scenario: Inicio del recorrido
- **WHEN** el estudiante inicia la experiencia
- **THEN** el juego presenta el rol de Scrum Master y el carácter simulado de la oficina
- **AND** no presenta el prototipo como herramienta para gestionar proyectos reales.

### Requirement: Tres situaciones en orden fijo

El recorrido SHALL incluir estas tres situaciones y en este orden: falta de visibilidad del trabajo; requisitos poco claros; confusión sobre responsabilidades y autogestión.

#### Scenario: Recorrido de práctica
- **GIVEN** que el participante completa una situación
- **WHEN** continúa
- **THEN** el juego presenta la siguiente situación definida en `docs/decisions.md`
- **AND** no incorpora una situación adicional sin decisión de alcance explícita.

### Requirement: Fundamento normativo

El contenido educativo SHALL fundamentarse principalmente en la Guía Scrum de noviembre de 2020 y distinguir las responsabilidades del Scrum Master, Product Owner y Developers.

#### Scenario: Uso de prácticas complementarias
- **WHEN** una explicación menciona tableros, historias de usuario, plantillas u otras prácticas
- **THEN** distingue esas prácticas de las obligaciones expresas de la Guía Scrum 2020.

### Requirement: Tono y entorno de investigación

La experiencia SHALL desarrollarse en una oficina de dos zonas conectadas —Zona de trabajo y Sala de reunión— con terror psicológico atmosférico e investigación mediante fuentes y conversaciones.

#### Scenario: Explorar una situación
- **GIVEN** una situación activa
- **WHEN** el estudiante investiga el entorno
- **THEN** puede consultar las fuentes y conversar con personajes según las decisiones de diseño de `docs/decisions.md`
- **AND** el tono no incorpora combate ni copia escenas, personajes o diálogos de obras de referencia.
