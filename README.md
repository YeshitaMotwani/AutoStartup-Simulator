# AutoStartup Simulator

Multi-agent AI system that takes a one-line startup idea and autonomously produces a full startup package — market research, MVP spec, a live deployed landing page, a pitch deck, and a simulated adversarial investor Q&A — end to end, with zero human intervention.

Built with free-tier infrastructure (Groq, Tavily, Netlify, Render, and Vercel) and optional local Ollama fallback.

## Live Demo
- **Frontend (Vercel):** [https://auto-startup-simulator.vercel.app](https://auto-startup-simulator.vercel.app)
- **Backend API (Render):** [https://autostartup-simulator-backend.onrender.com](https://autostartup-simulator-backend.onrender.com)
- **Health Check:** [https://autostartup-simulator-backend.onrender.com/health](https://autostartup-simulator-backend.onrender.com/health)

> **Note:** The backend runs on Render's free tier, which spins down after inactivity. The very first request after a pause can take ~30–60 seconds to wake up before generation starts.

## Team
| Name | Role |
|---|---|
| Yeshita | Repo owner · Orchestration (LangGraph) · CEO-agent · Investor-agent |
| Lakshit | CTO-agent (codegen + self-fix loop) · CFO-agent · Deployment pipeline |
| Faiza | CMO-agent (market research, GTM, competitor scan) |
| Sakshi | Pitch-deck builder · Frontend UI · Tests · Docs |

## Architecture

```
Idea (1 line)
   -> CEO-agent (parses & validates idea)
   -> CMO-agent (market sizing, Tavily competitor scan, persona, GTM)
   -> [CTO-agent | CFO-agent] (parallel)
        - CTO-agent: MVP spec, tech stack, HTML/Tailwind codegen + Netlify deploy
        - CFO-agent: costs, revenue model, unit economics, funding ask (grounded in CMO data)
   -> CEO-agent (synthesizes final pitch narrative)
   -> Investor-agent (adversarial Q&A, up to 2 rebuttal rounds, confidence score)
   -> Output: live Netlify landing page + downloadable PPTX pitch deck + Q&A transcript
```

Full diagram: [`docs/architecture.md`](docs/architecture.md)
Per-agent details: [`docs/agent_roles.md`](docs/agent_roles.md)
Demo walkthrough: [`docs/demo_script.md`](docs/demo_script.md)
Final report: [`docs/FINAL_REPORT.md`](docs/FINAL_REPORT.md)

## Folder Structure

```
AutoStartup-Simulator/
├── backend/
│   ├── agents/          # ceo, cmo, cto, cfo, investor, schemas
│   ├── orchestration/   # LangGraph state machine
│   ├── tools/           # web_search, codegen, html_validator, deploy, deck_builder, screenshot
│   ├── models/          # Groq LLM client
│   ├── utils/           # logging utilities
│   ├── config.py
│   └── main.py          # FastAPI entrypoint (/generate, /generate/stream, /health, /decks)
├── frontend/            # React + Vite UI
├── data/                # templates, sample landing pages, question bank, backup output
├── tests/               # pytest suite (70+ mocked tests)
├── scripts/             # batch_test.py
├── configs/             # .env.example
├── docs/
├── Dockerfile           # FastAPI + Playwright Chromium image for Render
├── .dockerignore
├── requirements-cpu.txt
└── requirements-gpu.txt
```

## Setup

### If you have an NVIDIA GPU (local Ollama support)
```powershell
python -m venv venv
.\venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install torch --index-url [https://download.pytorch.org/whl/cu128](https://download.pytorch.org/whl/cu128)
pip install -r requirements-gpu.txt
playwright install chromium
python -c "import torch; print(torch.cuda.is_available(), torch.cuda.get_device_name(0))"
```

### If you have no GPU (CPU / Docker)
```powershell
python -m venv venv
.\venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements-cpu.txt
playwright install chromium
```
*(When `ollama` is not installed or unavailable, the CMO agent automatically falls back to Groq for persona generation.)*

### Environment variables
```powershell
copy configs\.env.example .env
notepad .env
```
Fill in:
- `GROQ_API_KEY` (free tier)
- `TAVILY_API_KEY` (free tier)
- `NETLIFY_API_TOKEN` (free tier — used for file-digest landing page deploys)

Optional deployment variables:
- Backend (`Render`): `ALLOWED_ORIGINS` (comma-separated frontend origins), `PUBLIC_BASE_URL`
- Frontend (`Vercel`): `VITE_API_URL` (live backend URL, no trailing slash)

## Running locally
Start the FastAPI backend (from repo root):
```powershell
uvicorn backend.main:app --reload --port 8000
```
In a second terminal, start the React + Vite frontend:
```powershell
cd frontend
npm install
npm run dev
```

## Testing
```powershell
pytest
```

## Contributing (fork-based workflow)

1. Fork this repo
2. Clone your fork, add this repo as `upstream`
3. Create a branch: `feature/<short-desc>`
4. Commit, push to your fork, open a PR against `main`
5. Yeshita reviews and merges

See [Quick Reference commands](docs/architecture.md) for the full git command list.

## Status

✅ Deployed & working end to end — FastAPI + Playwright backend live on Render (Docker), React + Vite frontend live on Vercel, all 5 agents (CEO/CMO/CTO/CFO/Investor) wired with fault isolation and Groq fallback, live landing-page deployment via Netlify's file-digest API, automated PPTX pitch deck generation with landing-page screenshots, and 70+ passing mocked tests.

## License

MIT