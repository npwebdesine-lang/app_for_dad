-- SitePilot MCP core schema (PostgreSQL 16 + pgvector)

CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE projects (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            TEXT NOT NULL,
    location        TEXT,
    client_name     TEXT,
    contractor_name TEXT,
    supervisor_name TEXT,
    contract_amount NUMERIC(14, 2) CHECK (contract_amount >= 0),
    status          TEXT NOT NULL DEFAULT 'active'
                    CHECK (status IN ('planning', 'active', 'on_hold', 'completed', 'cancelled')),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE tasks (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    project_id        UUID NOT NULL REFERENCES projects (id),
    title             TEXT NOT NULL,
    assignee          TEXT,
    due_date          DATE,
    priority          TEXT NOT NULL DEFAULT 'medium'
                      CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
    status            TEXT NOT NULL DEFAULT 'open'
                      CHECK (status IN ('open', 'in_progress', 'blocked', 'done', 'cancelled')),
    -- Defaults to TRUE so that skipping the confirmation gate is always explicit.
    requires_approval BOOLEAN NOT NULL DEFAULT TRUE,
    source_type       TEXT NOT NULL DEFAULT 'manual'
                      CHECK (source_type IN ('manual', 'recording', 'email', 'document')),
    created_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE defects (
    id                     UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    project_id             UUID NOT NULL REFERENCES projects (id),
    location_detail        TEXT,
    description            TEXT NOT NULL,
    standard_reference     TEXT,
    -- Whether standard_reference was verified against the source or is a reading of it.
    fact_classification    TEXT NOT NULL DEFAULT 'unverified'
                           CHECK (fact_classification IN ('fact', 'interpretation', 'unverified')),
    contractor_responsible TEXT,
    photo_path             TEXT,
    due_date               DATE,
    status                 TEXT NOT NULL DEFAULT 'open'
                           CHECK (status IN ('open', 'in_progress', 'fixed', 'verified', 'rejected')),
    created_at             TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE recordings (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    project_id     UUID NOT NULL REFERENCES projects (id),
    audio_path     TEXT NOT NULL,
    transcript     TEXT,
    summary        TEXT,
    decisions_json JSONB,
    -- The dimension must match the embedding model's output.
    embedding      VECTOR(1536),
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE decisions (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    project_id     UUID NOT NULL REFERENCES projects (id),
    decision_text  TEXT NOT NULL,
    decision_maker TEXT,
    basis_source   TEXT,
    implications   TEXT,
    executed       BOOLEAN NOT NULL DEFAULT FALSE,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX tasks_project_id_idx ON tasks (project_id);
CREATE INDEX defects_project_id_idx ON defects (project_id);
CREATE INDEX recordings_project_id_idx ON recordings (project_id);
CREATE INDEX decisions_project_id_idx ON decisions (project_id);
