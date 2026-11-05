# Contributing to Traveling-v2

Thanks for helping! This is a small codebase — the fastest way in is to pick a `good first issue`.

## Ways to help

- **Bug reports** — include the request text, the city, and what the plan got wrong (screenshot of the map helps).
- **Prompt quality** — culture / guide prompts are the main lever on plan quality; a before/after example is worth a lot.
- **Providers** — AMap is hard-coded today; a provider interface for maps would be a great PR.
- **Docs / UI polish** — always welcome.

## Development setup

```bash
# web app
pip install -r MCP_map/requirements.txt
python -c "from MCP_map.app import app; app.run(port=5000)"

# orchestrator (CLI)
pip install -r orchestrator/requirements.txt
cd orchestrator && python main.py
```

Create `.env` from `.env.example` and fill `DEEPSEEK_API_KEY` + `AMAP_API_KEY`. **Never commit it.**

## Pull request checklist

1. One concern per PR; don't mix refactors with behaviour changes.
2. If you touch planning logic, include a sample request and the before/after itinerary (redact keys).
3. Keep prompts in `orchestrator/prompts.py` / `Multi-agent/tools/prompts.py` — don't inline new ones in agents.
4. CI must pass (`ruff` syntax + undefined-name checks).

## Commit messages

```
route: prefer shorter hops when two stops are equidistant
ui: keep map viewport after re-planning
```

## Security

`.env` is git-ignored. Never commit API keys. If a key leaks, rotate it in the provider console immediately.

## License

Contributions are licensed under the [MIT License](LICENSE).
