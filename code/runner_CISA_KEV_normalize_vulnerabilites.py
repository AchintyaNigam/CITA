# Get the incoming data from the HTTP Request node
input_data = _items[0]["json"]

# Extract catalogue metadata
catalogue_version = input_data["catalogVersion"]
catalogue_date = input_data["dateReleased"]

# Extract vulnerability records
vulnerabilities = input_data["vulnerabilities"]

# Prepare a list for the normalised records
normalised_records = []

seen_cves = set()

for vulnerability in vulnerabilities:

    cve_id = vulnerability["cveID"]

    # Skip duplicate CVE records
    if cve_id in seen_cves:
        continue

    seen_cves.add(cve_id)

    record = {
        "source": "CISA KEV",
        "catalogue_version": catalogue_version,
        "external_id": cve_id,
        "vendor": vulnerability["vendorProject"],
        "product": vulnerability["product"],
        "title": vulnerability["vulnerabilityName"],
        "description": vulnerability["shortDescription"],
        "required_action": vulnerability["requiredAction"],
        "date_added": vulnerability["dateAdded"],
        "due_date": vulnerability["dueDate"],
        "ransomware_use": vulnerability["knownRansomwareCampaignUse"],
        "forensic_triage": vulnerability["forensicTriage"],
        "cwes": vulnerability["cwes"],
        "notes": vulnerability["notes"]
    }

    normalised_records.append(record)

return [
    {
        "json": record
    }
    for record in normalised_records
]
