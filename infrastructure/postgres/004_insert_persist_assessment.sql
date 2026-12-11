INSERT INTO assessments (
    organisation_id,
    intelligence_item_id,
    relevance,
    applicability,
    relevance_reason,
    supporting_evidence,
    potential_impacts,
    missing_information,
    recommendations,
    review_status
)
VALUES (
    $1,
    $2,
    $3,
    $4,
    $5,
    $6::jsonb,
    $7::jsonb,
    $8::jsonb,
    $9::jsonb,
    'pending'
)
ON CONFLICT (organisation_id, intelligence_item_id)
DO UPDATE SET
    relevance = EXCLUDED.relevance,
    applicability = EXCLUDED.applicability,
    relevance_reason = EXCLUDED.relevance_reason,
    supporting_evidence = EXCLUDED.supporting_evidence,
    potential_impacts = EXCLUDED.potential_impacts,
    missing_information = EXCLUDED.missing_information,
    recommendations = EXCLUDED.recommendations,
    assessed_at = NOW()
RETURNING
    id AS assessment_id,
    organisation_id,
    intelligence_item_id,
    relevance,
    applicability,
    review_status;

