# Process Flows

## 1. Visitor Pre-Registration Flow
1. Host enters visit details via web/app.
2. System validates required fields and checks for conflicts.
3. Optional NDA/Policy attachments pushed to visitor email.
4. Security receives watchlist task; decision stored.
5. Visitor receives confirmation with QR code and arrival instructions.

## 2. Lobby Check-In Flow
1. Visitor arrives and scans QR (or enters confirmation code).
2. System retrieves preregistration and prompts for missing info/photo/signature.
3. NDA acceptance captured; badge template selected by visit type.
4. Badge printed; system updates visitor status to "On-site".
5. Host notified; SOC dashboard refreshed.

## 3. Walk-In Registration Flow
1. Receptionist selects "Walk-in" on console.
2. Visitor details captured manually or via ID scan.
3. Host lookup performed; approval requested.
4. Once approved, process merges into standard check-in.

## 4. Host Notification & Escort Flow
1. Host receives push/email/SMS with visitor info and location.
2. Host acknowledges arrival within SLA (default 5 minutes).
3. If no response, auto-escalate to delegate or reception supervisor.
4. Escort process logged; visitor status set to "Escorted" if required by policy.

## 5. Check-Out Flow
1. Visitor scans badge QR or receptionist selects visitor to check out.
2. System records exit time, updates occupancy counts.
3. Optional feedback survey triggered via mobile.
4. Badge status revoked; audit log entry created.
5. Daily summary sent to facilities/security.

## 6. Incident Handling Flow
1. Security identifies anomaly (e.g., overstayed visitor).
2. Officer triggers incident workflow, capturing notes and evidence.
3. Notifications sent to relevant leaders; corrective actions tracked.
4. After resolution, incident linked to visitor record for compliance.

Process maps can be converted into BPMN diagrams in future iterations; for now the textual flows serve as the basis for UX storyboarding and system sequence diagrams.
