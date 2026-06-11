from app.utils.text_utils import normalize_phrase


CATEGORY_RULES = [
    (
        "Cloud Infrastructure",
        ["aws", "ec2", "s3", "rds", "lambda", "cloudfront", "cloud", "hosting", "server", "database"],
    ),
    (
        "SaaS Subscriptions",
        ["zoom", "notion", "salesforce", "adobe", "slack", "license", "subscription", "saas", "crm"],
    ),
    (
        "Travel & Transport",
        ["uber ride", "cab", "taxi", "flight", "indigo", "hotel", "airport", "train", "bus"],
    ),
    (
        "Meals & Catering",
        ["swiggy", "zomato", "food", "lunch", "dinner", "catering", "meal", "snacks"],
    ),
    (
        "Hardware & Equipment",
        ["laptop", "keyboard", "monitor", "hardware", "equipment", "webcam", "headset", "device"],
    ),
    (
        "Finance & Banking",
        ["razorpay", "payment gateway", "bank charge", "settlement", "forex", "transaction fee"],
    ),
    (
        "Personal Expense",
        ["personal", "netflix", "gym", "grocery", "family", "home use", "clothing", "vacation"],
    ),
]


def classify_expense(vendor: object, description: object, notes: object, is_personal: bool = False) -> dict[str, object]:
    if is_personal:
        return {
            "category": "Personal Expense",
            "confidence": 0.99,
            "reasoning": "Personal-expense indicator detected in description or notes.",
        }
    corpus = normalize_phrase(f"{vendor} {description} {notes}")
    for category, keywords in CATEGORY_RULES:
        hit = next((keyword for keyword in keywords if keyword in corpus), None)
        if hit:
            return {
                "category": category,
                "confidence": 0.94,
                "reasoning": f"Rule matched finance keyword '{hit}'.",
            }
    return {
        "category": "Miscellaneous",
        "confidence": 0.55,
        "reasoning": "No deterministic finance category rule matched.",
    }
