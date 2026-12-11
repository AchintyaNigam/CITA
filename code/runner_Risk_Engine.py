# CITA Deterministic Risk Engine
# Calculates a prioritisation score from the advisory,
# organisation assessment, and matching asset inventory.

# Scoring weights
RELEVANCE_POINTS = {
    "high": 15,
    "medium": 10,
    "low": 5,
    "uncertain": 0,
    "not_relevant": 0
}

APPLICABILITY_POINTS = {
    "affected": 30,
    "potentially_affected": 20
}

CRITICALITY_POINTS = {
    "critical": 20,
    "high": 15,
    "medium": 10,
    "low": 5
}

EXPOSURE_POINTS = {
    "internet_facing": 15,
    "internal": 5,
    "isolated": 0
}

KEV_POINTS = 20


def get_risk_level(score):
    if score >= 75:
        return "critical"
    elif score >= 50:
        return "high"
    elif score >= 25:
        return "medium"
    else:
        return "low"


results = []

for entry in _items:
    record = entry["json"]

    assessment = record["output"]
    assets = record.get("assets", [])

    relevance = assessment.get("relevance", "uncertain")
    applicability = assessment.get("applicability", "unknown")

    product = record.get("product", "").lower()

    # Find inventory assets matching the advisory product.
    matching_assets = []

    for asset in assets:
        technology = asset.get("technology", "").lower()

        if product and product in technology:
            matching_assets.append(asset)

    risk_score = None
    risk_level = None

    risk_factors = {
        "relevance": {
            "value": relevance,
            "points": RELEVANCE_POINTS.get(relevance, 0)
        },
        "applicability": {
            "value": applicability,
            "points": APPLICABILITY_POINTS.get(applicability, 0)
        },
        "kev_listed": {
            "value": record.get("source") == "CISA KEV",
            "points": KEV_POINTS if record.get("source") == "CISA KEV" else 0
        },
        "matched_assets": [
            {
                "asset_id": asset.get("asset_id"),
                "name": asset.get("name"),
                "criticality": asset.get("criticality"),
                "exposure": asset.get("exposure")
            }
            for asset in matching_assets
        ]
    }

    # Only calculate a score when applicability and
    # a matching organisational asset are established.
    if (
        applicability in APPLICABILITY_POINTS
        and relevance != "not_relevant"
        and matching_assets
    ):
        # Use the highest-priority matching asset.
        asset_scores = []

        for asset in matching_assets:
            criticality = asset.get("criticality", "").lower()
            exposure = asset.get("exposure", "").lower()

            asset_points = (
                CRITICALITY_POINTS.get(criticality, 0)
                + EXPOSURE_POINTS.get(exposure, 0)
            )

            asset_scores.append({
                "asset": asset,
                "points": asset_points
            })

        selected_asset = max(
            asset_scores,
            key=lambda item: item["points"]
        )

        asset = selected_asset["asset"]

        relevance_points = RELEVANCE_POINTS.get(relevance, 0)
        applicability_points = APPLICABILITY_POINTS[applicability]
        criticality_points = CRITICALITY_POINTS.get(
            asset.get("criticality", "").lower(), 0
        )
        exposure_points = EXPOSURE_POINTS.get(
            asset.get("exposure", "").lower(), 0
        )
        kev_points = (
            KEV_POINTS
            if record.get("source") == "CISA KEV"
            else 0
        )

        risk_score = (
            relevance_points
            + applicability_points
            + criticality_points
            + exposure_points
            + kev_points
        )

        risk_level = get_risk_level(risk_score)

        risk_factors["selected_asset"] = {
            "asset_id": asset.get("asset_id"),
            "name": asset.get("name"),
            "criticality_points": criticality_points,
            "exposure_points": exposure_points
        }

    else:
        risk_factors["calculation_status"] = (
            "Insufficient evidence for a numerical risk score"
        )

    # Preserve the original advisory and LLM assessment.
    record["risk_score"] = risk_score
    record["risk_level"] = risk_level
    record["risk_factors"] = risk_factors

    results.append({"json": record})

return results

