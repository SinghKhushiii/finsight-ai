from difflib import get_close_matches

from app.utils.text_utils import clean_text, normalize_phrase


VENDOR_ALIASES = {
    "Amazon Web Services": [
        "AWS",
        "amazon-web-services",
        "AMAZON WEB SERVICES INC",
        "Amazon Web Services India Pvt Ltd",
    ],
    "Uber": ["UBER INDIA", "uber-business", "Uber Technologies", "Uber Business"],
    "Swiggy": ["swiggy for business", "SWIGGY"],
    "Zoom": ["ZOOM VIDEO COMMUNICATIONS", "zoom.us"],
    "Notion": ["notion.so", "NOTION LABS"],
    "Salesforce": ["SALESFORCE INC", "salesforce.com"],
    "Adobe": ["ADOBE SYSTEMS", "adobe.com"],
    "Razorpay": ["RAZORPAY SOFTWARE PVT LTD"],
    "Flipkart": ["FLIPKART INTERNET PVT LTD"],
    "IndiGo": ["INDIGO AIRLINES", "InterGlobe Aviation", "Indigo Airlines"],
}

VENDOR_KEYWORDS = {
    "Amazon Web Services": ["aws", "ec2", "s3", "rds", "lambda", "cloudfront"],
    "Uber": ["uber", "cab", "ride"],
    "Swiggy": ["swiggy", "food", "lunch", "dinner", "catering"],
    "Zoom": ["zoom"],
    "Notion": ["notion"],
    "Salesforce": ["salesforce"],
    "Adobe": ["adobe"],
    "Razorpay": ["razorpay", "payment gateway", "settlement"],
    "Flipkart": ["flipkart"],
    "IndiGo": ["indigo", "flight", "airlines"],
}

ALIAS_LOOKUP = {
    normalize_phrase(alias): vendor
    for vendor, aliases in VENDOR_ALIASES.items()
    for alias in [vendor, *aliases]
}


def canonical_vendor(vendor_raw: object, description: object = "") -> tuple[str | None, bool]:
    raw = clean_text(vendor_raw)
    if raw:
        key = normalize_phrase(raw)
        if key in ALIAS_LOOKUP:
            return ALIAS_LOOKUP[key], False
        close = get_close_matches(key, list(ALIAS_LOOKUP), n=1, cutoff=0.84)
        return (ALIAS_LOOKUP[close[0]], False) if close else (raw, False)
    searchable = normalize_phrase(description)
    for vendor, keywords in VENDOR_KEYWORDS.items():
        if any(keyword in searchable for keyword in keywords):
            return vendor, True
    return None, False


def aliases_for_vendor(vendor_name: str) -> list[str]:
    return VENDOR_ALIASES.get(vendor_name, [])


def vendor_type(vendor_name: str) -> str:
    types = {
        "Amazon Web Services": "Cloud",
        "Uber": "Travel",
        "Swiggy": "Meals",
        "Zoom": "SaaS",
        "Notion": "SaaS",
        "Salesforce": "SaaS",
        "Adobe": "SaaS",
        "Razorpay": "Finance",
        "Flipkart": "Marketplace",
        "IndiGo": "Travel",
    }
    return types.get(vendor_name, "Unmapped")
