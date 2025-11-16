# Data Model Overview

## Core Entities
| Entity | Key Attributes | Notes |
| --- | --- | --- |
| Visitor | visitor_id (UUID), full_name, company, email, phone, visitor_type, photo_uri | `visitor_type` enum: Guest, Contractor, Vendor, VIP |
| Host | host_id, employee_id, name, department, contact_info, delegation_list | Synced from directory |
| Visit | visit_id, visitor_id, host_id, site_id, purpose, start_time, end_time, status, badge_id | Status lifecycle: Scheduled → Checked-In → Onsite → Checked-Out → Archived |
| Badge | badge_id, visit_id, badge_number, access_level, print_time, revoked_at | Supports temporary/permanent badges |
| Site | site_id, name, location, timezone, policies | Policy references data retention, NDA templates |
| NDA/Policy | document_id, version, locale, storage_uri, hash | Linked through `visit_policy_acceptance` table |
| Audit Log | log_id, actor_id, actor_type, action, entity_ref, payload, timestamp | Immutable, append-only |
| Notification | notification_id, channel, template_id, send_status, retry_count | Stored for traceability |
| Incident | incident_id, visit_id, severity, description, resolution, attachments | Optional link to compliance case |

## Relationships
- One **Visitor** may have many **Visits** across time.
- Each **Visit** is associated with exactly one **Host** and one **Site**.
- **Badge** has one-to-one relationship with **Visit** (per active visit) but retains history via soft delete.
- **Visit_Policy_Acceptance** join table records visitor agreement to specific documents.
- **Notification** entries relate to Visit or Incident through polymorphic key.

## Sample ERD Description
```
Visitor (1) —— (n) Visit (1) —— (1) Badge
                     │
                     ├—— Site (n) —— Policy
                     └—— Incident (0..n)
Host (1) —— (n) Visit
```
*Textual diagram only; implement full ERD in modeling tool.*

## Table Structure Highlights
### visitor
- `visitor_id UUID PK`
- `full_name VARCHAR(120)`
- `company VARCHAR(120)`
- `email CITEXT UNIQUE NULLABLE`
- `phone VARCHAR(32)`
- `visitor_type SMALLINT`
- `photo_uri TEXT`
- `created_at TIMESTAMPTZ`
- `updated_at TIMESTAMPTZ`

### visit
- `visit_id UUID PK`
- `visitor_id UUID FK -> visitor`
- `host_id UUID FK -> host`
- `site_id UUID FK -> site`
- `purpose TEXT`
- `start_time TIMESTAMPTZ`
- `end_time TIMESTAMPTZ`
- `status SMALLINT`
- `badge_id UUID FK -> badge`
- `nda_version VARCHAR(20)`
- `watchlist_status SMALLINT`
- `created_by UUID`
- `updated_at TIMESTAMPTZ`

### audit_log
- `log_id BIGSERIAL PK`
- `actor_id UUID`
- `actor_type VARCHAR(50)`
- `action VARCHAR(80)`
- `entity_name VARCHAR(80)`
- `entity_id UUID`
- `payload JSONB`
- `created_at TIMESTAMPTZ`
- `signature BYTEA`

## Physical Schema Decisions
- **Conventions**: snake_case table/column names, UUID primary keys (`uuid_generate_v4()`) except append-only logs which use `BIGSERIAL` for ingestion speed.
- **Enumerations**: PostgreSQL enums (`visitor_type_enum`, `visit_status_enum`, `watchlist_status_enum`, `incident_severity_enum`) enforce valid states across services.
- **Indexes**: Composite indexes cover primary query paths, e.g., `visit(site_id, start_time)` for dashboards, partial unique index on `visitor.email` to prevent duplicates without blocking null values.
- **Partitioning**: Future-proof by daily/weekly partitioning of `visit` and `audit_log` tables using native table partitioning once row counts exceed retention thresholds (>50M rows). Documented in backlog item `ARCH-DB-07`.
- **Auditing**: `audit_log` stores tamper-evident signatures; downstream pipelines replicate this table into cold storage for compliance retention.
- **Change Data Capture**: Logical replication slots on `visit` and `incident` tables publish into Kafka topics powering analytics and external integrations.

## ER Diagram (Mermaid)
```mermaid
erDiagram
    SITE ||--o{ HOST : houses
    SITE ||--o{ VISIT : occurs_at
    HOST ||--o{ VISIT : owns
    VISITOR ||--o{ VISIT : attends
    VISIT ||--|| BADGE : issues
    VISIT ||--o{ VISIT_POLICY_ACCEPTANCE : references
    VISIT ||--o{ NOTIFICATION : triggers
    VISIT ||--o{ INCIDENT : may_raise
    POLICY_DOCUMENT ||--o{ VISIT_POLICY_ACCEPTANCE : captured
    VISIT ||--o{ AUDIT_LOG : tracked
```
*Generate PNG/SVG assets for slide decks via `npx @mermaid-js/mermaid-cli -i docs/system-analysis/data-model.md -o docs/design/diagrams`.*

## Derived Views & Analytics
- **daily_visit_summary**: Aggregates visits per site/day with average dwell time.
- **host_response_time**: Measures duration between visitor check-in and host acknowledgment.
- **occupancy_snapshot**: Real-time count of onsite visitors per floor/zone.

## Data Governance Considerations
- Mask PII in lower environments via synthetic data scripts.
- Implement row-level security for multi-tenant separation.
- Track lineage of visitor data flowing into analytics warehouse with metadata tags.

## Migration Tooling
- Schema DDL lives in `database/migrations`; the initial baseline is `V1__core_schema.sql` and mirrors the entities above (visitor, visit, badge, policy, audit, notification, incident, etc.).
- `database/README.md` documents how to run Flyway commands locally and in CI/CD; point Flyway to `filesystem:./database/migrations` so documentation and code stay in sync.
- Engineering workflow: propose changes in a new migration file, update this document’s relevant sections, and link the Jira/ADO work item inside the SQL comments for traceability.
