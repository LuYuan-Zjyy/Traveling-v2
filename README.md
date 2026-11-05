<div align="center">

<img src="assets/banner.svg" alt="Traveling-v2" width="100%"/>

# Traveling-v2

**A multi-agent travel planner that turns one sentence into a mapped, budget-aware itinerary.**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?logo=python&logoColor=white)](orchestrator/requirements.txt)
[![Flask](https://img.shields.io/badge/Flask-web%20app-000000?logo=flask&logoColor=white)](MCP_map/app.py)
[![Leaflet](https://img.shields.io/badge/Leaflet-maps-199900?logo=leaflet&logoColor=white)](MCP_map/static/app.js)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

[English](README.md) · [简体中文](README.zh-CN.md)

</div>

---

## Why

Asking an LLM for "3 days in Xi'an, ¥5000, culture and food" gives you paragraphs. A usable plan needs **real POIs, real travel times, a budget that adds up, and a map you can follow**.

Traveling-v2 splits that job across specialist agents instead of one prompt: an orchestrator parses the request, a data-collection agent pulls POIs / routes / weather from AMap, domain agents handle culture, budget, routing and narrative, and a quality-evaluation agent checks the assembled plan before anything reaches the map.

It also exports plans in the **TravelPlanner** and **TripTailor** benchmark formats, so the same system can be scored on public multi-constraint planning benchmarks instead of eyeballed.

## How it works

```mermaid
flowchart TB
    U["User request<br/>city · days · budget · interests"] --> W["Flask web UI<br/>MCP_map"]
    W --> O["Orchestrator<br/>intent → tasks → assembly"]

    subgraph Agents["Specialist agents"]
        D["Data collection<br/>POIs · weather"]
        C["Culture<br/>what to see and why"]
        B["Budget<br/>cost roll-up"]
        R["Route<br/>order + travel time"]
        G["Guide<br/>day-by-day narrative"]
        Q["Quality eval<br/>constraint & consistency checks"]
    end

    O --> D --> C --> B --> R --> G --> Q
    Q --> W

    D -.->|POI / routing / weather| M[("AMap Web Services")]
    C -.->|LLM| L[("DeepSeek")]
    B -.-> L
    G -.-> L

    O --> X["export_eval<br/>TravelPlanner / TripTailor JSON"]
```

Each agent has its own state, memory and prompt, and the orchestrator owns the plan context — so a failure in one stage is visible instead of silently corrupting the itinerary.

## Features

- **Intent to tasks** — parses free-form Chinese/English requests into city, days, budget and interests.
- **Grounded POIs** — every attraction / restaurant / hotel comes from AMap, not from the model's memory.
- **Budget you can audit** — per-day and total cost roll-up with per-category breakdown.
- **Route-aware ordering** — visit order respects travel time between stops instead of clustering by keyword.
- **Interactive map** — Leaflet view with markers, polylines and per-stop details.
- **Plan quality gate** — a dedicated evaluation agent checks completeness, budget and consistency before display.
- **Benchmark export** — emit TravelPlanner / TripTailor compatible JSON and score it with the official evaluators.

## Quickstart

**Requirements:** Python 3.10+, a DeepSeek API key, and an AMap **Web Service** key.

```bash
git clone https://github.com/LuYuan-Zjyy/Traveling-v2.git
cd Traveling-v2
cp .env.example .env          # fill DEEPSEEK_API_KEY + AMAP_API_KEY

pip install -r MCP_map/requirements.txt
python -c "from MCP_map.app import app; app.run(port=5000)"
```

Open <http://localhost:5000>, then try:

> 安庆市 3 天，预算 2000 元，喜欢文化和美食

Command-line planner:

```bash
cd orchestrator
pip install -r requirements.txt
python main.py
```

## Agents

| Agent | File | Responsibility |
| :-- | :-- | :-- |
| Orchestrator | `orchestrator/orchestrator.py` | Intent parsing, task graph, assembly |
| Data collection | `Multi-agent/agents/data_collection_agent.py` | POIs, weather, raw signals from AMap |
| Culture | `Multi-agent/agents/culture_agent.py` | What is worth seeing, and why |
| Budget | `Multi-agent/agents/budget_agent.py` | Cost model and budget compliance |
| Route | `Multi-agent/Route/route_planning_agent.py` | Stop ordering, travel time |
| Guide | `Multi-agent/agents/guide_agent.py` | Day-by-day narrative |
| Quality eval | `Multi-agent/agents/quality_eval_agent.py` | Completeness / consistency gate |

Shared infrastructure lives in `Multi-agent/core/` (agent state, memory, planning context) and `Multi-agent/tools/` (AMap, DeepSeek, search, result store).

## Benchmark export

Benchmark data is **not vendored** (it would add ~300 MB to every clone). Fetch it on demand:

```bash
bash scripts/fetch-benchmarks.sh        # Windows: .\scripts\fetch-benchmarks.ps1
```

Then export and score:

```bash
python -m orchestrator.export_eval --format triptailor
python -m orchestrator.export_eval --format travelplanner
```

Outputs land in `orchestrator/outputs/` and can be fed to the official `eval.py` of each benchmark.

## Project layout

```
MCP_map/         Flask app + Leaflet frontend (the product)
orchestrator/    Orchestrator, AMap/DeepSeek clients, prompts, plan store, benchmark export
Multi-agent/     Specialist agents, shared core (state/memory/context), knowledge base, tools
scripts/         fetch-benchmarks.{sh,ps1}
```

## Roadmap

- [ ] **Streaming plan generation** so the UI fills in day by day instead of waiting for the full plan.
- [ ] **Hotel search** integrated into the budget agent (currently POI-focused).
- [ ] **English prompt set** alongside the Chinese templates.
- [ ] **Deterministic replay** of a session for debugging (record AMap responses, replay offline).
- [ ] **Eval dashboard**: run the benchmark export and show constraint pass rates in the UI.

See [open issues](https://github.com/LuYuan-Zjyy/Traveling-v2/issues) — `good first issue` items are scoped for an afternoon.

## Contributing

Issues and PRs are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first, and please **never commit `.env` or API keys**.

## License

[MIT](LICENSE) © 2026 LuYuan-Zjyy
