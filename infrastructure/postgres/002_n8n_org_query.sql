SELECT
    o.id AS organisation_id,
    o.name AS organisation_name,
    o.industry,
    o.business_context,

    COALESCE(
        jsonb_agg(
            jsonb_build_object(
                'asset_id', a.id,
                'name', a.name,
                'technology', a.technology,
                'version', a.version,
                'criticality', a.criticality,
                'exposure', a.exposure
            )
            ORDER BY a.name
        ) FILTER (WHERE a.id IS NOT NULL),
        '[]'::jsonb
    ) AS assets

FROM organisations o

LEFT JOIN assets a
    ON a.organisation_id = o.id

WHERE o.name = 'MediCore Health'

GROUP BY
    o.id,
    o.name,
    o.industry,
    o.business_context;
