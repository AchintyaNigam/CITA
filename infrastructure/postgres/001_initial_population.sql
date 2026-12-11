BEGIN;

-- Create the organisations
INSERT INTO organisations (
    name,
    industry,
    business_context
)
VALUES
(
    'MediCore Health',
    'Healthcare',
    'Healthcare provider operating digital patient-record systems. Patient data confidentiality and clinical-system availability are essential to business operations.'
),
(
    'TechNova Solutions',
    'Technology Services',
    'Software development and consulting company. Operates development infrastructure and internal analytics systems.'
)
ON CONFLICT (name) DO NOTHING;


-- Register MediCore Health assets
INSERT INTO assets (
    organisation_id,
    name,
    technology,
    criticality,
    exposure
)
SELECT
    id,
    'Patient Records Database',
    'PostgreSQL',
    'critical',
    'internal'
FROM organisations
WHERE name = 'MediCore Health'
AND NOT EXISTS (
    SELECT 1 FROM assets
    WHERE organisation_id = organisations.id
    AND name = 'Patient Records Database'
);


INSERT INTO assets (
    organisation_id,
    name,
    technology,
    criticality,
    exposure
)
SELECT
    id,
    'Corporate Email and Communications',
    'Microsoft Exchange',
    'high',
    'internal'
FROM organisations
WHERE name = 'MediCore Health'
AND NOT EXISTS (
    SELECT 1 FROM assets
    WHERE organisation_id = organisations.id
    AND name = 'Corporate Email and Communications'
);


-- Register TechNova Solutions assets
INSERT INTO assets (
    organisation_id,
    name,
    technology,
    criticality,
    exposure
)
SELECT
    id,
    'Internal Analytics Database',
    'PostgreSQL',
    'medium',
    'internal'
FROM organisations
WHERE name = 'TechNova Solutions'
AND NOT EXISTS (
    SELECT 1 FROM assets
    WHERE organisation_id = organisations.id
    AND name = 'Internal Analytics Database'
);

COMMIT;
