# System Architecture

## Logical Architecture
- **Presentation Layer**
  - Web portal for admins/receptionists (React/Angular)
  - Self-service kiosk/mobile responsive UI
  - Host portal & notifications (Teams/Slack bots, email templates)
- **Application Layer**
  - API Gateway exposing REST/GraphQL endpoints
  - Services: Visitor, Host, Notification, Workflow, Reporting, Compliance
  - Background workers for scheduled jobs (reminders, data retention, analytics)
- **Data Layer**
  - Primary relational DB (PostgreSQL) for transactional data
  - Document store (S3/Azure Blob) for signed NDAs/photos
  - Caching layer (Redis) for session tokens and frequently accessed configs
  - Data warehouse/lake for analytics (Snowflake/Redshift/Azure Synapse)

## Component Responsibilities
| Component | Description |
| --- | --- |
| Visitor Service | CRUD for visitors, status transitions, badge lifecycle |
| Host Service | Employee directory sync, delegation rules |
| Notification Service | Manages email/SMS/Teams integrations, retries |
| Workflow Engine | Orchestrates approvals, escalations, SLAs |
| Security Service | Auth (OIDC), authorization (RBAC/ABAC), audit logging |
| Reporting Service | Aggregates data, exposes KPIs, exports |
| Integration Adapter | Connectors for calendar, HRIS, PACS, badge printers |

## Deployment View (Reference)
1. **Client Tier**: Browsers, kiosks, mobile devices.
2. **Edge Tier**: CDN, WAF, API Gateway (AWS API Gateway/Azure Front Door) enforcing throttling and IP allowlists.
3. **Application Tier**: Containerized microservices running on Kubernetes (EKS/AKS) or serverless functions for lighter workloads.
4. **Data Tier**: Managed PostgreSQL cluster (Aurora/ADF), Redis cache, object storage, analytics warehouse.
5. **Observability Stack**: Centralized logging (ELK), metrics (Prometheus/Grafana), tracing (OpenTelemetry).

## Sequence Snapshot: Visitor Check-In
1. Visitor kiosk calls `/checkin/validate` on API Gateway.
2. Gateway forwards to Visitor Service; data pulled from PostgreSQL.
3. Workflow Engine invoked to confirm prerequisites (NDA, approvals).
4. Visitor Service updates status, emits event to message bus (Kafka/Event Grid).
5. Notification Service consumes event, sends host alert.
6. Badge microservice sends print job to onsite printer via secure tunnel.
7. Audit log entry recorded via Security Service.

## Visual References
### Component Diagram (Mermaid)
```mermaid
flowchart LR
  subgraph Client Tier
    Browser[Admin/Reception Portal]
    Kiosk[Self-Service Kiosk]
    HostApp[Host Mobile/Teams]
  end

  subgraph Edge Tier
    CDN
    WAF
    APIGW[API Gateway]
  end

  subgraph Application Tier
    VisitorSvc[Visitor Service]
    HostSvc[Host Service]
    Workflow[Workflow Engine]
    Notify[Notification Service]
    SecuritySvc[Security Service]
    ReportingSvc[Reporting]
    Integration[Integration Adapter]
    BadgeSvc[Badge Connector]
  end

  subgraph Data Tier
    PG[(PostgreSQL)]
    Redis[(Redis Cache)]
    Blob[(Object Storage)]
    DW[(Analytics Warehouse)]
    Bus[(Kafka/Event Bus)]
  end

  Browser --> CDN --> WAF --> APIGW
  Kiosk --> APIGW
  HostApp --> Notify
  APIGW --> VisitorSvc
  APIGW --> HostSvc
  APIGW --> Workflow
  APIGW --> SecuritySvc
  VisitorSvc --> PG
  VisitorSvc --> Bus
  Workflow --> Bus
  Notify --> Bus
  Notify --> Integration
  Integration --> BadgeSvc
  SecuritySvc --> PG
  ReportingSvc --> DW
  VisitorSvc --> Redis
  Blob -. NDAs/photos .- VisitorSvc
```
*Export SVG/PNG assets using `npx @mermaid-js/mermaid-cli -i docs/system-analysis/architecture.md -o docs/design/diagrams` for executive reviews.*

### Sequence Diagram: Host Notification Loop
```mermaid
sequenceDiagram
  participant Visitor
  participant Kiosk
  participant APIGW as API Gateway
  participant VisitorSvc as Visitor Service
  participant Workflow
  participant Bus as Event Bus
  participant Notify as Notification Service
  participant Host

  Visitor->>Kiosk: Scan QR / enter code
  Kiosk->>APIGW: POST /checkin/validate
  APIGW->>VisitorSvc: Validate preregistration
  VisitorSvc->>Workflow: Confirm prerequisites
  Workflow-->>VisitorSvc: Approval result
  VisitorSvc->>VisitorSvc: Update status=checked_in
  VisitorSvc-->>Bus: Emit VisitCheckedIn event
  Bus-->>Notify: Deliver event
  Notify->>Host: Push notification (Teams/SMS/email)
  Host-->>Notify: Acknowledge arrival
  Notify-->>VisitorSvc: Update host_response timestamp
```
Include these diagrams (or exported images) within slide decks or Confluence pages for stakeholder walkthroughs.

## Technology Choices
- **Frontend**: React + TypeScript, Tailwind/Material UI, PWA support for kiosks.
- **Backend**: Node.js (NestJS) or .NET Web API; adopt Domain-Driven design for services.
- **Messaging**: Kafka/EventBridge for event-driven architecture.
- **Identity**: OAuth2/OIDC via Azure AD, SCIM for provisioning roles.
- **Infrastructure as Code**: Terraform/Bicep for consistent deployments.

## Availability & Resilience
- Multi-AZ deployments for critical services.
- Circuit breakers and retries via service mesh (Istio/Linkerd).
- Blue/green or canary releases through GitOps pipelines.
- Automated backups with point-in-time recovery for databases.

## Data Retention & Residency
- Configurable retention policies enforced by background jobs.
- Data partitioning per region/tenant; PII stored in region of origin.
- Tokenization for sensitive fields (e.g., ID numbers) when exported to analytics.
