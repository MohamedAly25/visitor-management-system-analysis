# System Requirements Specification (SRS)

## Overview
This document translates business requirements into implementable system requirements covering platforms, interfaces, service-level objectives, and compliance constraints.

## Functional Decomposition
| Module | Responsibilities | Key Interfaces |
| --- | --- | --- |
| Identity & Access | Authenticate users, enforce RBAC/ABAC | OIDC, SCIM, Azure AD Graph |
| Visitor Management | CRUD for visitors/visits, workflow orchestration | REST `/visitors`, `/visits`, message bus events |
| Notification Engine | Multi-channel delivery, template management | Email/SMS gateways, Teams/Slack webhooks |
| Device & Peripheral Control | Badge printers, kiosks, cameras | WebSocket secure tunnels, driver APIs |
| Reporting & Analytics | Aggregations, scheduled exports, dashboards | SQL/BI endpoints, CSV/PDF generator |
| Compliance Hub | NDA storage, audit logs, retention jobs | Object storage, audit API |

## Detailed System Requirements
1. **Authentication & Authorization**
   - Support OAuth2 authorization code flow with PKCE for SPAs.
   - Enforce MFA for privileged roles.
   - Provide API keys with IP restrictions for kiosks and hardware connectors.
2. **Workflow Engine**
   - Configurable states per visit type with SLA timers and escalation rules.
   - Scriptable actions (webhooks, email templates) triggered on state changes.
3. **Notifications**
   - Must retry failed messages up to 5 times with exponential backoff.
   - Provide delivery receipts and error codes via API.
4. **Reporting**
   - Allow ad-hoc queries via pre-approved SQL templates.
   - Exports larger than 5 MB delivered via signed URL rather than inline download.
5. **Localization**
   - UI copy and notifications translatable via i18n resource bundles.
   - Date/time formatting honors site timezone.
6. **Accessibility**
   - Kiosk interface includes audio guidance option and high-contrast theme.
7. **Integrations**
   - Provide sandbox environment with mock services, API docs (OpenAPI/Stoplight), and API keys distributed via developer portal.
8. **Monitoring & Telemetry**
   - Emit metrics for check-in duration, host response time, API latency, error rates.
   - Provide health endpoints per service for Kubernetes liveness/readiness probes.

## Non-Functional Targets
| Attribute | Requirement |
| --- | --- |
| Latency | P95 API responses < 300 ms for core CRUD operations |
| Throughput | Sustain 200 check-ins per minute per region during events |
| Scalability | Auto-scale pods based on CPU (60%) and queue depth |
| Observability | 100% trace sampling for security-sensitive endpoints, 10% elsewhere |
| Backup | Hourly incremental, daily full backups retained 35 days |
| Disaster Recovery | RTO 2 hours, RPO 15 minutes |

## Environment Matrix
| Environment | Purpose | Deployment Notes |
| --- | --- | --- |
| Dev | Feature development | Ephemeral namespaces per feature branch |
| QA/UAT | Integrated testing, stakeholder demos | Stable test data set, integrates with sandbox IdP |
| Staging | Pre-production performance & security testing | Mirrors production topology |
| Production | Live tenant workloads | Multi-region active-active |

## External Interface Requirements
- **Badge Printer Connector**: Lightweight agent (Node.js/.NET) installed on lobby PC, communicates via MQTT/WebSocket to receive print jobs.
- **Calendar Plugin**: Outlook add-in + Google Workspace add-on to surface pre-registration form; uses Graph API and Google Calendar API.
- **Mobile App**: Optional React Native host companion app leveraging same REST APIs with device-specific push notifications via Firebase/APNS.

## Data Migration & Import
- Bulk import CSV for existing visitor logs, with data validation and rollback support.
- Directory sync seeding host accounts; nightly delta sync to keep attributes current.

## Quality Attributes Validation
- Load testing scripts (k6/JMeter) part of CI pipeline to validate latency/throughput.
- Security scanning (SAST/DAST) enforced pre-release.
- Chaos experiments (pod kill, network latency) scheduled monthly to verify resilience.
