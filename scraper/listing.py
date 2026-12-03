from decimal import Decimal
from typing import TypedDict


class Listing(TypedDict):
    listing: str
    price_usd: Decimal
    website_pid: str | None
    url: str | None
    image: str | None
    brand: str | None
