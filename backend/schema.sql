CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE TABLE IF NOT EXISTS incidents (
    ev_id TEXT PRIMARY KEY,
    ntsb_no TEXT,
    event_date DATE,
    city TEXT,
    state TEXT,
    country TEXT,
    aircraft_make TEXT,
    aircraft_model TEXT,
    registration TEXT,
    injury_level TEXT,
    probable_cause TEXT,
    summary_json JSONB,
    report_url TEXT,
    docket_url TEXT,
    pdf_cached BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_incidents_ntsb ON incidents (ntsb_no);
CREATE INDEX IF NOT EXISTS idx_incidents_reg ON incidents (registration);
CREATE INDEX IF NOT EXISTS idx_incidents_date ON incidents (event_date DESC);

CREATE TABLE IF NOT EXISTS report_chunks (
    id BIGSERIAL PRIMARY KEY,
    ev_id TEXT NOT NULL REFERENCES incidents(ev_id) ON DELETE CASCADE,
    section_name TEXT,
    page_number INT,
    content TEXT NOT NULL,
    embedding VECTOR(1024),
    fts TSVECTOR GENERATED ALWAYS AS (
        to_tsvector('english', coalesce(section_name, '') || ' ' || content)
    ) STORED
);

CREATE INDEX IF NOT EXISTS idx_chunks_ev_id ON report_chunks (ev_id);
CREATE INDEX IF NOT EXISTS idx_chunks_fts ON report_chunks USING gin (fts);
CREATE INDEX IF NOT EXISTS idx_chunks_embedding ON report_chunks USING hnsw (embedding vector_cosine_ops);
