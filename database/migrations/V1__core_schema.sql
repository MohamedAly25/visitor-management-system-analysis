-- Flyway Migration: Core schema for Visitor Management System
-- Run with: flyway migrate -configFiles ./flyway.conf.migration

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS citext;

-- Enumerations
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'visitor_type_enum') THEN
        CREATE TYPE visitor_type_enum AS ENUM ('guest', 'contractor', 'vendor', 'vip');
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'visit_status_enum') THEN
        CREATE TYPE visit_status_enum AS ENUM ('scheduled', 'checked_in', 'onsite', 'checked_out', 'archived');
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'watchlist_status_enum') THEN
        CREATE TYPE watchlist_status_enum AS ENUM ('pending', 'cleared', 'flagged');
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'incident_severity_enum') THEN
        CREATE TYPE incident_severity_enum AS ENUM ('low', 'medium', 'high', 'critical');
    END IF;
END$$;

-- Reference tables
CREATE TABLE IF NOT EXISTS site (
    site_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(120) NOT NULL,
    location VARCHAR(240) NOT NULL,
    timezone VARCHAR(64) NOT NULL,
    policies JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS host (
    host_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id VARCHAR(64) UNIQUE NOT NULL,
    full_name VARCHAR(120) NOT NULL,
    department VARCHAR(120),
    email CITEXT NOT NULL,
    phone VARCHAR(32),
    delegation_list JSONB DEFAULT '[]',
    site_id UUID REFERENCES site(site_id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS visitor (
    visitor_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    full_name VARCHAR(120) NOT NULL,
    company VARCHAR(120),
    email CITEXT,
    phone VARCHAR(32),
    visitor_type visitor_type_enum NOT NULL DEFAULT 'guest',
    photo_uri TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX IF NOT EXISTS visitor_email_idx ON visitor (email) WHERE email IS NOT NULL;

CREATE TABLE IF NOT EXISTS policy_document (
    document_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(120) NOT NULL,
    version VARCHAR(20) NOT NULL,
    locale VARCHAR(10) NOT NULL DEFAULT 'en-US',
    storage_uri TEXT NOT NULL,
    file_hash VARCHAR(128) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS badge (
    badge_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    badge_number VARCHAR(40) UNIQUE NOT NULL,
    access_level VARCHAR(40) NOT NULL,
    print_time TIMESTAMPTZ,
    revoked_at TIMESTAMPTZ,
    metadata JSONB DEFAULT '{}'
);

CREATE TABLE IF NOT EXISTS visit (
    visit_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    visitor_id UUID NOT NULL REFERENCES visitor(visitor_id),
    host_id UUID NOT NULL REFERENCES host(host_id),
    site_id UUID NOT NULL REFERENCES site(site_id),
    badge_id UUID REFERENCES badge(badge_id),
    purpose TEXT,
    start_time TIMESTAMPTZ NOT NULL,
    end_time TIMESTAMPTZ,
    status visit_status_enum NOT NULL DEFAULT 'scheduled',
    watchlist_status watchlist_status_enum NOT NULL DEFAULT 'pending',
    nda_version VARCHAR(20),
    created_by UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS visit_site_time_idx ON visit (site_id, start_time DESC);
CREATE INDEX IF NOT EXISTS visit_status_idx ON visit (status);

CREATE TABLE IF NOT EXISTS visit_policy_acceptance (
    visit_id UUID NOT NULL REFERENCES visit(visit_id) ON DELETE CASCADE,
    document_id UUID NOT NULL REFERENCES policy_document(document_id),
    accepted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    accepted_by INET,
    signature_uri TEXT,
    PRIMARY KEY (visit_id, document_id)
);

CREATE TABLE IF NOT EXISTS notification (
    notification_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    visit_id UUID REFERENCES visit(visit_id) ON DELETE SET NULL,
    incident_id UUID,
    channel VARCHAR(32) NOT NULL,
    template_id VARCHAR(64) NOT NULL,
    payload JSONB NOT NULL,
    send_status VARCHAR(32) NOT NULL,
    retry_count SMALLINT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS incident (
    incident_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    visit_id UUID REFERENCES visit(visit_id),
    severity incident_severity_enum NOT NULL,
    description TEXT,
    resolution TEXT,
    opened_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    closed_at TIMESTAMPTZ,
    attachments JSONB DEFAULT '[]'
);

CREATE TABLE IF NOT EXISTS audit_log (
    log_id BIGSERIAL PRIMARY KEY,
    actor_id UUID,
    actor_type VARCHAR(50) NOT NULL,
    action VARCHAR(80) NOT NULL,
    entity_name VARCHAR(80) NOT NULL,
    entity_id UUID,
    payload JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    signature BYTEA
);

CREATE INDEX IF NOT EXISTS audit_log_entity_idx ON audit_log (entity_name, entity_id);
CREATE INDEX IF NOT EXISTS audit_log_created_at_idx ON audit_log (created_at DESC);

-- Triggers for updated_at columns
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER site_set_updated_at BEFORE UPDATE ON site
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER host_set_updated_at BEFORE UPDATE ON host
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER visitor_set_updated_at BEFORE UPDATE ON visitor
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER visit_set_updated_at BEFORE UPDATE ON visit
FOR EACH ROW EXECUTE FUNCTION set_updated_at();
