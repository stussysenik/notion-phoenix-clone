## Purpose

Allow users to compose page content as ordered blocks with basic Notion-like editing.

## ADDED Requirements

### Requirement: Page displays ordered blocks
The system SHALL display a page's blocks in persisted order. A new page SHALL have at least one editable block.

#### Scenario: View page blocks
- **WHEN** user opens a page
- **THEN** system renders its blocks in order

### Requirement: User can edit block content and type
The system SHALL allow users to update block text and change block type among supported MVP types: paragraph, heading, todo, and bulleted list.

#### Scenario: Edit block text
- **WHEN** user changes block text and commits the edit
- **THEN** system persists the updated text and shows it on reload

#### Scenario: Change block type
- **WHEN** user selects a different supported block type
- **THEN** system persists the type and renders the appropriate block presentation

### Requirement: User can add and remove blocks
The system SHALL allow users to add a new block after an existing block and remove a block, while keeping at least one block on a page.

#### Scenario: Add block
- **WHEN** user adds a block
- **THEN** system creates a new block adjacent to the selected position and focuses it for editing

#### Scenario: Remove last remaining block
- **WHEN** user attempts to remove the only block on a page
- **THEN** system keeps one editable empty block
