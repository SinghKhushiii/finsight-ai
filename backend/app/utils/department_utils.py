from app.utils.text_utils import clean_text, normalize_phrase


COST_CENTER_TO_DEPARTMENT = {
    "CC001": "Engineering",
    "CC002": "Sales",
    "CC003": "Product",
    "CC004": "Operations",
    "CC005": "Finance",
}

BUDGETS = {
    "CC001": 12000000.0,
    "CC002": 8000000.0,
    "CC003": 6000000.0,
    "CC004": 9000000.0,
    "CC005": 4000000.0,
}

DEPARTMENT_ALIASES = {
    "Engineering": [
        "engineering",
        "engg",
        "enginnering",
        "enginering",
        "it",
        "it dept",
        "i t",
        "infotech",
        "security",
        "qa",
        "data science",
        "devops",
        "dev ops",
        "engg team",
        "research",
    ],
    "Sales": [
        "sales",
        "business development",
        "customer success",
        "marketing",
        "mktg",
        "mktng",
        "marketting",
        "markting",
        "sls",
        "saless",
    ],
    "Product": ["product", "prod", "prodct", "product mgmt", "design", "desgn", "ux"],
    "Operations": ["operations", "operatons", "ops", "hr", "h r", "human resources"],
    "Finance": ["finance", "fin", "fiance", "finace", "legal", "legals"],
}

DEPARTMENT_LOOKUP = {
    normalize_phrase(alias): department
    for department, aliases in DEPARTMENT_ALIASES.items()
    for alias in aliases
}


def normalize_cost_center(value: object) -> str:
    return clean_text(value).upper().replace(" ", "")


def standardize_department(department_raw: object, cost_center: object) -> tuple[str | None, bool]:
    raw = normalize_phrase(department_raw)
    if raw in DEPARTMENT_LOOKUP:
        canonical = DEPARTMENT_LOOKUP[raw]
        return canonical, clean_text(department_raw) != canonical
    mapped = COST_CENTER_TO_DEPARTMENT.get(normalize_cost_center(cost_center))
    return (mapped, True) if mapped else (None, False)
