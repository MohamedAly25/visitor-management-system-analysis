# Business Requirements Specification

## Functional Requirements
1. **Visitor Pre-Registration**
   - Hosts submit visitor info (name, company, contact, visit purpose, date/time).
   - Optional bulk upload via CSV and calendar integration.
2. **Self-Service Check-In**
   - Kiosk/mobile flow with QR or confirmation code.
   - Capture photo, digital signature, NDA acceptance.
3. **Reception Desk Console**
   - Search upcoming/arrived visitors, override check-in, print badges.
   - Walk-in registration with ID scanning.
4. **Host Notification Workflow**
   - Multi-channel notifications (email, SMS, Teams/Slack) with accept/deny actions.
5. **Security Oversight**
   - Dashboard of on-site visitors, overdue check-outs, watchlist hits, incident logging.
6. **Check-Out and Compliance**
   - Auto prompts for check-out, forced checkout by security, visitor history retention.
7. **Reporting & Analytics**
   - Daily traffic, peak hours, host activity, contractor aging, export to CSV/PDF.
8. **Administration & Configuration**
   - Site-level settings, templates, badge layouts, data retention policies, role-based access.

## Non-Functional Requirements
| Category | Requirement |
| --- | --- |
| Availability | 99.9% uptime during business hours, graceful degradation offline |
| Performance | Check-in workflow completes < 2 seconds after QR scan under normal load |
| Scalability | Support 10K concurrent visitors across regions with auto-scaling |
| Security | SOC 2 Type II controls, TLS 1.2+, data encryption at rest (AES-256) |
| Privacy | GDPR-compliant consent, configurable retention (30-730 days) |
| Usability | Kiosk workflow accessible (WCAG 2.1 AA), multi-language support |
| Maintainability | Modular microservice/API-first architecture, CI/CD automated tests |
| Auditability | Immutable logs, signed NDAs stored with metadata, tamper detection |

## User Stories (Sample Backlog)
- As a **host**, I want to pre-register visitors from Outlook so they arrive pre-approved.
- As a **receptionist**, I want to look up visitors by name or host so I can resolve issues quickly.
- As a **security officer**, I want alerts when a visitor overstays their scheduled window so I can enforce policy.
- As a **visitor**, I want to check in with a QR code so I can skip manual forms.
- As a **compliance officer**, I want downloadable audit trails for a selected date range so I can respond to regulators.
- As an **IT admin**, I want SSO-enabled admin console so I enforce corporate identity policies.

## Priority Use Cases
1. **UC-01: Visitor Pre-Registration**
   - Actors: Host, System
   - Flow: Host submits visitor info → System validates data → Confirmation sent with QR → Security receives watchlist queue.
   - Alternate: Missing info triggers reminder; watchlist hit escalates to SOC.

2. **UC-02: Lobby Check-In**
   - Actors: Visitor, Receptionist, System
   - Flow: Visitor scans QR → System fetches preregistration → Visitor confirms details & signs NDA → Badge printed → Host notified.
   - Alternate: Walk-in registration requires manual approval.

3. **UC-03: Host Notification & Escort**
   - Actors: System, Host
   - Flow: System sends notification with visitor details → Host acknowledges → Status updates on lobby console.
   - Alternate: Host unreachable triggers escalation to delegate or reception.

4. **UC-04: Security Monitoring**
   - Actors: Security Officer
   - Flow: Officer views dashboard → Filters by site/time → Initiates investigation (e.g., overdue visitors) → Logs incident outcome.

5. **UC-05: Compliance Reporting**
   - Actors: Compliance Officer, System
   - Flow: Officer selects timeframe → System aggregates visit data, signed NDAs, incident logs → Export generated and access logged.

## Acceptance Criteria Highlights
- QR check-in must update visitor status and send host notification within 5 seconds.
- System must prevent duplicate active badges for the same visitor within a site.
- All visitor data fields configurable (mandatory/optional) per site.
- Audit log entries immutable and timestamped in UTC with actor identity.
- Mobile-responsive interface for lobby tablets and admin consoles.

## Dependencies
- Corporate directory (Azure AD/Entra ID) for employees/hosts.
- Email/SMS gateways for notifications.
- Badge printers (Zebra, Evolis) via driver/API integration.
- Optional hardware: ID scanners, cameras, kiosks.

## Open Questions
1. Required retention period variation per geography?
2. Need for contractor billing/cost allocation?
3. Integration depth with physical access control systems (PACS)?
4. Preferred cloud regions and data residency constraints?
