import json
import os
import re
from dataclasses import asdict, dataclass
from datetime import datetime, timezone
from typing import Dict, List

import requests
from bs4 import BeautifulSoup
from flask import Flask, jsonify

SET_OVERVIEW_URL = "https://www.set.or.th/en/market/index/set/overview"
USER_AGENT = (
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
    "AppleWebKit/537.36 (KHTML, like Gecko) "
    "Chrome/120.0.0.0 Safari/537.36"
)

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_DIR = os.path.join(BASE_DIR, "data")
CONFIG_DIR = os.path.join(BASE_DIR, "config")
HISTORY_PATH = os.path.join(DATA_DIR, "history.json")
BANNERS_PATH = os.path.join(CONFIG_DIR, "banners.json")

app = Flask(__name__)


@dataclass
class SetSnapshot:
    set_index: float
    set_value: float
    captured_at: str

    def to_dict(self) -> Dict[str, float]:
        return asdict(self)


@dataclass
class LotteryResult:
    snapshot: SetSnapshot
    result_2d: str
    result_3d: str

    def to_dict(self) -> Dict[str, object]:
        payload = asdict(self)
        payload["snapshot"] = self.snapshot.to_dict()
        return payload


def _load_history() -> List[Dict[str, object]]:
    if not os.path.exists(HISTORY_PATH):
        return []
    with open(HISTORY_PATH, "r", encoding="utf-8") as handle:
        return json.load(handle)


def _save_history(history: List[Dict[str, object]]) -> None:
    os.makedirs(DATA_DIR, exist_ok=True)
    with open(HISTORY_PATH, "w", encoding="utf-8") as handle:
        json.dump(history, handle, ensure_ascii=False, indent=2)


def _parse_numeric(text: str) -> float:
    cleaned = re.sub(r"[^0-9.-]", "", text)
    return float(cleaned) if cleaned else 0.0


def _extract_from_dom(dom: BeautifulSoup, label: str) -> float:
    label_node = dom.find(string=re.compile(label, re.IGNORECASE))
    if not label_node:
        return 0.0
    value_node = label_node.find_next("span")
    if not value_node:
        return 0.0
    return _parse_numeric(value_node.get_text(strip=True))


def scrape_set_index() -> SetSnapshot:
    response = requests.get(
        SET_OVERVIEW_URL,
        headers={"User-Agent": USER_AGENT},
        timeout=15,
    )
    response.raise_for_status()

    dom = BeautifulSoup(response.text, "html.parser")

    set_index = _extract_from_dom(dom, r"SET Index")
    set_value = _extract_from_dom(dom, r"Value")

    captured_at = datetime.now(timezone.utc).isoformat()
    return SetSnapshot(set_index=set_index, set_value=set_value, captured_at=captured_at)


def calculate_results(snapshot: SetSnapshot) -> LotteryResult:
    index_scaled = int(round(snapshot.set_index * 100))
    value_scaled = int(round(snapshot.set_value))

    result_2d = f"{index_scaled % 100:02d}"
    result_3d = f"{value_scaled % 1000:03d}"

    return LotteryResult(snapshot=snapshot, result_2d=result_2d, result_3d=result_3d)


def get_latest_result() -> LotteryResult:
    snapshot = scrape_set_index()
    result = calculate_results(snapshot)

    history = _load_history()
    history.append(result.to_dict())
    _save_history(history[-200:])
    return result


def load_banners() -> Dict[str, object]:
    if not os.path.exists(BANNERS_PATH):
        return {"banners": []}
    with open(BANNERS_PATH, "r", encoding="utf-8") as handle:
        return json.load(handle)


@app.get("/api/results")
def results() -> object:
    result = get_latest_result()
    return jsonify(result.to_dict())


@app.get("/api/history")
def history() -> object:
    return jsonify(_load_history())


@app.get("/api/banners")
def banners() -> object:
    return jsonify(load_banners())


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
