"""PC Hardware & Battlestation News Feed Endpoint."""

import xml.etree.ElementTree as ET
from typing import List

from fastapi import APIRouter
import httpx
from pydantic import BaseModel

router = APIRouter(prefix="/news", tags=["PC News"])


class NewsArticle(BaseModel):
    title: str
    source: str
    category: str
    summary: str
    url: str
    published_at: str


_FALLBACK_NEWS: List[NewsArticle] = [
    NewsArticle(
        title="Next-Gen PCIe 5.0 GPUs & 12V-2x6 Power Connector Guidelines",
        source="RigCraft Hardware Digest",
        category="GPU",
        summary="How to size ATX 3.0 / 3.1 power supplies and verify chassis GPU clearance before upgrading.",
        url="https://www.tomshardware.com",
        published_at="2026-11-30",
    ),
    NewsArticle(
        title="DDR5-6000 CL30 Remains the Sweet Spot for AM5 Gaming Rigs",
        source="RigCraft Hardware Digest",
        category="RAM & CPU",
        summary="Memory latency benchmarks show dual-channel 6000 MT/s kits maximize 3D V-Cache performance.",
        url="https://www.anandtech.com",
        published_at="2026-11-29",
    ),
    NewsArticle(
        title="QD-OLED 240Hz Ultrawides Drop Below $800 for Battlestation Setups",
        source="RigCraft Peripherals",
        category="Monitors",
        summary="DisplayPort 1.4 DSC and HDMI 2.1 bandwidth checks ensure full refresh rate out of the box.",
        url="https://www.pcgamer.com",
        published_at="2026-11-28",
    ),
    NewsArticle(
        title="SFF Mini-ITX Thermal Testing: Air Coolers vs. 240mm AIOs",
        source="RigCraft Cooling Lab",
        category="Cooling & Cases",
        summary="Checking cooler height limits and radiator support prevents side-panel interference in compact builds.",
        url="https://www.techpowerup.com",
        published_at="2026-11-27",
    ),
]


async def _fetch_rss_articles() -> List[NewsArticle]:
    feeds = [
        ("Tom's Hardware", "Hardware", "https://www.tomshardware.com/feeds/all"),
        ("PC Gamer", "PC Gaming", "https://www.pcgamer.com/rss/"),
    ]
    articles: List[NewsArticle] = []
    async with httpx.AsyncClient(timeout=3.0, follow_redirects=True) as client:
        for source_name, cat, url in feeds:
            try:
                resp = await client.get(url)
                if resp.status_code != 200:
                    continue
                root = ET.fromstring(resp.text)
                for item in root.findall(".//item")[:4]:
                    title = (item.findtext("title") or "").strip()
                    link = (item.findtext("link") or "").strip()
                    desc = (item.findtext("description") or "").strip()
                    pub = (item.findtext("pubDate") or "Recent").strip()
                    # Strip simple HTML tags from description
                    clean_desc = desc.replace("<p>", "").replace("</p>", " ").strip()
                    if len(clean_desc) > 160:
                        clean_desc = clean_desc[:157] + "..."
                    if title:
                        articles.append(
                            NewsArticle(
                                title=title,
                                source=source_name,
                                category=cat,
                                summary=clean_desc or "Latest PC hardware coverage.",
                                url=link,
                                published_at=pub[:16],
                            )
                        )
            except Exception:
                continue
    return articles


@router.get("", response_model=List[NewsArticle], summary="Get current PC & hardware news")
async def get_pc_news() -> List[NewsArticle]:
    """Return live PC hardware RSS news with curated fallback if offline."""
    live = await _fetch_rss_articles()
    return live if live else _FALLBACK_NEWS
