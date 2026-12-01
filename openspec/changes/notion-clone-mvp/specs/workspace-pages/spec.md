## Purpose

Provide a navigable workspace where users can organize notes as nested pages.

## ADDED Requirements

### Requirement: User can create pages
The system SHALL allow users to create a page with a title. A page MAY be created at the workspace root or as a child of another page.

#### Scenario: Create root page
- **WHEN** user submits a new root page action
- **THEN** system creates a page with no parent and displays it in the sidebar

#### Scenario: Create child page
- **WHEN** user creates a page from an existing page context
- **THEN** system creates a page whose parent is that existing page and displays it nested under the parent

### Requirement: User can browse nested pages
The system SHALL display pages in a sidebar tree ordered predictably and SHALL allow selecting a page to view its content.

#### Scenario: Select page
- **WHEN** user clicks a page in the sidebar
- **THEN** system navigates to that page and shows its title and blocks

### Requirement: User can rename and delete pages
The system SHALL allow users to rename a page and delete a page. Deleting a page SHALL also remove its descendant pages.

#### Scenario: Rename page
- **WHEN** user changes a page title and commits the change
- **THEN** system persists the new title and updates sidebar and page header

#### Scenario: Delete page with children
- **WHEN** user deletes a page that has child pages
- **THEN** system removes that page and its descendants and navigates to a remaining page or empty workspace state
