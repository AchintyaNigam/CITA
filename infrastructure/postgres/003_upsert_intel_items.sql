INSERT INTO intelligence_items (
    source,
    external_id,
    title,
    advisory_text,
    source_url,
    published_at,
    extracted_data
)
VALUES (
    $1,
    $2,
    $3,
    $4,
    $5,
    NULL,
    $6::jsonb
)
ON CONFLICT (source, external_id)
DO UPDATE SET
    title = EXCLUDED.title,
    advisory_text = EXCLUDED.advisory_text,
    source_url = EXCLUDED.source_url,
    extracted_data = EXCLUDED.extracted_data,
    retrieved_at = NOW()
RETURNING
    id AS intelligence_item_id,
    source,
    external_id;

