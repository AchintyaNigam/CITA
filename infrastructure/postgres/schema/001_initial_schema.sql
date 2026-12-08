
BEGIN;

-- 1. Organisations
CREATE TABLE organisations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    name VARCHAR(200) NOT NULL UNIQUE,
    industry VARCHAR(100),
    business_context TEXT,

    created_at TIMESTAMPTZ DEFAULT NOW()
);


-- 2. Assets and technologies
CREATE TABLE assets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    organisation_id UUID NOT NULL
        REFERENCES organisations(id) ON DELETE CASCADE,

    name VARCHAR(200) NOT NULL,
    technology VARCHAR(200) NOT NULL,
    version VARCHAR(100),

    criticality VARCHAR(20) NOT NULL DEFAULT 'medium'
        CHECK (criticality IN ('low', 'medium', 'high', 'critical')),

    exposure VARCHAR(30) NOT NULL DEFAULT 'internal'
        CHECK (exposure IN ('internal', 'internet_facing', 'isolated')),

    created_at TIMESTAMPTZ DEFAULT NOW()
);


-- 3. Threat intelligence
CREATE TABLE intelligence_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    source VARCHAR(150) NOT NULL,
    external_id VARCHAR(200),

    title TEXT NOT NULL,
    advisory_text TEXT NOT NULL,
    source_url TEXT,

    published_at TIMESTAMPTZ,
    retrieved_at TIMESTAMPTZ DEFAULT NOW(),

    -- Original advisory extraction by the LLM
    extracted_data JSONB DEFAULT '{}'::JSONB,

    UNIQUE (source, external_id)
);


-- 4. Organisation-specific assessments
CREATE TABLE assessments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    organisation_id UUID NOT NULL
        REFERENCES organisations(id) ON DELETE CASCADE,

    intelligence_item_id UUID NOT NULL
        REFERENCES intelligence_items(id) ON DELETE CASCADE,

    -- LLM contextual analysis
    relevance VARCHAR(20) NOT NULL
        CHECK (relevance IN ('high', 'medium', 'low', 'not_relevant', 'uncertain')),

    relevance_reason TEXT,
    supporting_evidence JSONB DEFAULT '[]'::JSONB,
    potential_impacts JSONB DEFAULT '[]'::JSONB,
    missing_information JSONB DEFAULT '[]'::JSONB,

    -- Python risk engine output
    risk_score NUMERIC(5,2)
        CHECK (risk_score IS NULL OR risk_score BETWEEN 0 AND 100),

    risk_level VARCHAR(20)
        CHECK (risk_level IS NULL OR risk_level IN ('low', 'medium', 'high', 'critical')),

    risk_factors JSONB DEFAULT '{}'::JSONB,

    -- LLM-generated recommendations
    recommendations JSONB DEFAULT '[]'::JSONB,

    -- Human review
    review_status VARCHAR(20) DEFAULT 'pending'
        CHECK (review_status IN ('pending', 'approved', 'rejected')),

    reviewer_comments TEXT,

    assessed_at TIMESTAMPTZ DEFAULT NOW(),

    -- One current assessment per organisation and advisory
    UNIQUE (organisation_id, intelligence_item_id)
);


-- Useful lookup indexes
CREATE INDEX idx_assets_organisation
    ON assets (organisation_id);

CREATE INDEX idx_assessments_organisation
    ON assessments (organisation_id);

CREATE INDEX idx_assessments_review
    ON assessments (review_status);

COMMIT;
