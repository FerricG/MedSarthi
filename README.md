# MedSarthi

> **Educational Prototype Notice:** MedSarthi is an educational healthcare-communication prototype built using **synthetic data only**. It is **not clinically validated**, does not diagnose, prescribe, or replace a qualified doctor, and must not be used for real clinical care.

**MedSarthi** bridges clinical consultations and everyday patient comprehension. It transforms doctor-provided prescriptions, instructions, and lab reports into plain-language, voice-narrated, accessibility-first explanations across **11 languages** (`English`, `हिन्दी`, `Hinglish`, `বাংলা`, `मराठी`, `தமிழ்`, `తెలుగు`, `ગુજરાતી`, `ಕನ್ನಡ`, `മലയാളം`, and `ਪੰਜਾਬੀ`)—while keeping original clinician records immutable and verified through a deterministic Safety Integrity Checker.

For the full product pitch and judge walkthrough, see [docs/presentation.md](docs/presentation.md).

---

## Key Capabilities

- **Two Patient Experiences:**
  - **Simple Guided Helper (`/patient/guided`)**: 6-card step-by-step workflow with an animated interactive female doctor narrator (`Dr. Sarthi`) speaking synchronously in the selected language, QR phone prescription upload, simple breakdowns, recorded Q&A, 24-hour review tracking, and star ratings.
  - **Detailed Patient Dashboard (`/patient/detailed`)**: Direct access to consultation instructions (`/patient/instructions`), fast KB-accelerated medication breakdowns (`/patient/medicines`), OCR report parsing (`/patient/reports`), clinical Q&A chat (`/patient/talk`), listen-only mode (`/patient/listen`), visit history (`/patient/history`), and accessibility settings (`/patient/settings`).
- **Doctor Workspace (`/doctor`):**
  - Manage consented patients, create consultations, draft AI-simplified patient summaries with **Side-by-Side Integrity Review**, upload & verify handwritten/PDF prescriptions via OCR, and review recorded patient audio.
- **Clinical Safety & Provenance Architecture:**
  - Strict 4-category provenance separation (*Doctor Provided*, *AI Simplified*, *General Education*, *What Is Unknown*).
  - **Safety Integrity Checker** enforcing no-tampering guarantees on dosages, frequencies, vitals, timings, allergies, negations, and LASA (look-alike/sound-alike) medication pairs.
  - Pre-LLM **PII Scrubber** and deterministic **Emergency Detector** escalation (`112` / `108`).
- **Resilient AI, Research & Visual Intelligence:**
  - **Primary -> Fallback LLM Routing**: `Groq` primary -> `OpenRouter` multi-model automatic failover (plus optional `Gemini` / `OpenAI`), with a grounded zero-key `DemoClinicalLLMProvider` fallback for offline prototype runs.
  - **3 Research Modes**: `Normal`, `Web Research`, and `Deep Research` with cited medical sources.
  - **Decision-Engine-Gated Visuals**: Generates Mermaid clinical flowcharts, dosage timelines, and curated SVG anatomical diagrams (`visual_engine.py`, `VisualArtifactViewer.tsx`) only when visual explanation adds value.
- **Offline-Capable OCR, QR Upload & Voice Accessibility:**
  - **Document OCR**: Local `PyMuPDF` + `RapidOCR` extraction with a `< 0.75` / `[UNREADABLE]` human-verification gate (`409 OCR_VERIFICATION_REQUIRED`).
  - **Phone-to-PC QR Upload**: Instant local/LAN/ngrok QR prescription transfer (`remote_upload.py` + `QrPhoneUploadPanel.tsx`).
  - **Voice Narration & Dictation**: `Mithi v2 Flash` TTS (`cuda` with `cpu` fallback) + browser Web Speech synthesis/dictation and microphone diagnostics (`MicrophoneDiagnosticModal.tsx`).
  - **WCAG Accessibility Controls**: High-contrast mode, adjustable font scaling, slower narration speed (`0.85x`), and synchronized whole-page language switching.

---

## Repository Structure

```text
Ai-thon/
├── backend/                          # FastAPI + SQLAlchemy 2.0 (async) + SQLite (WAL + FTS5)
│   ├── app/
│   │   ├── main.py                   # App factory registering 13 routers under /api + CORS + lifecycle warmup
│   │   ├── core/                     # config.py, database.py, deps.py, exceptions.py, security.py (Argon2id/JWT/CSRF)
│   │   ├── models/                   # 12 SQLAlchemy models (auth.py, clinical.py, knowledge.py)
│   │   ├── routes/                   # 13 API routers: health, auth, demo, patients, consent, explain, chat,
│   │   │                             #   documents, audio, doctor, knowledge, remote_upload, visuals (+ _helpers.py)
│   │   ├── schemas/                  # Pydantic v2 contracts (common.py, auth.py, patients.py, clinical.py)
│   │   ├── seeds/                    # seed_data.py, diagrams.json (synthetic multilingual KB + demo accounts)
│   │   └── services/
│   │       ├── ai/                   # base.py, llm_providers.py (Groq/OpenRouter/Gemini/OpenAI/Demo), registry.py,
│   │       │                         #   prompts.py, explanation_service.py, translation_service.py, chat_service.py
│   │       ├── knowledge/            # retriever.py (SQLite FTS5 multilingual KB + LASA confusable guard)
│   │       ├── media/                # ocr_service.py, audio_service.py, mithi_service.py, qr_upload_service.py
│   │       ├── notifications/        # notification_service.py (Email/SMS notification framework)
│   │       ├── research/             # research_service.py (Web & Deep clinical research synthesis)
│   │       ├── safety/               # emergency_detector.py, integrity_checker.py, pii_scrubber.py, provenance_validator.py
│   │       └── visual/               # decision_engine.py, visual_engine.py, visual_templates.py
│   ├── tests/                        # 6 test modules: phase1 smoke, safety unit, safety adversarial,
│   │                                 #   AI/media services, API integration, visual & research
│   ├── pyproject.toml
│   └── requirements.txt
├── frontend/                         # Next.js 15 App Router + React 19 + TypeScript + Tailwind CSS v4
│   ├── public/diagrams/              # Curated educational SVG anatomical/process diagrams
│   ├── src/
│   │   ├── app/
│   │   │   ├── page.tsx              # Landing page with language selector, walkthrough & 1-click demo launch
│   │   │   ├── login/, register/, onboarding/
│   │   │   ├── patient/              # Mode selector, guided/, detailed/, instructions/, medicines/,
│   │   │   │                         #   reports/, talk/, listen/, history/, settings/
│   │   │   └── doctor/               # Dashboard, patients/[id]/, consultations/new/, consultations/[id]/
│   │   ├── components/               # InteractiveNarrator, VisualArtifactViewer, QrPhoneUploadPanel, ReportsWorkspace,
│   │   │                             #   AudioPlayer, ProvenanceCards, VoiceInputButton, EmergencyAlert, doctor/*, etc.
│   │   ├── contexts/                 # AuthContext.tsx, AccessibilityContext.tsx, NavigationContext.tsx
│   │   ├── i18n/                     # en.json, hi.json, hi-Latn.json, I18nProvider.tsx (11-locale registry)
│   │   ├── lib/                      # api.ts, audioCapture.ts, clinicalAdvisory.ts
│   │   └── styles/globals.css        # WCAG AAA high-contrast & font-scale CSS variables
│   ├── .env.example
│   ├── next.config.ts
│   ├── package.json
│   └── tsconfig.json
├── docs/
│   └── presentation.md               # Project overview & step-by-step presenter guide
├── scripts/
│   ├── setup.ps1                     # First-time setup (venv, Python deps, npm deps, .env templates, DB seed)
│   ├── dev.ps1                       # Local development runner (uvicorn --reload + next dev)
│   └── start.ps1                     # Production runner (builds frontend + uvicorn + next start)
├── .env.example                      # Root backend & shared environment variable template
├── .gitattributes
├── .gitignore
└── package.json                      # Root convenience scripts
```

---

## Quick Start (Windows 11)

**Prerequisites:** Python `3.13` (`py -3.13`), Node.js `20+` (`npm.cmd`), PowerShell.

### Option A: Automated First-Time Setup
From the repository root:
```powershell
npm run setup
```
This creates `.env` and `frontend/.env.local` from templates (if missing), builds `backend/.venv`, installs backend & frontend dependencies, and seeds the local SQLite database.

### Option B: Manual Setup
1. **Environment Files:**
   - Copy `.env.example` to `.env` (safe zero-key defaults work out of the box).
   - Optionally copy `frontend/.env.example` to `frontend/.env.local` if running the API on a custom host/port.
2. **Backend Setup (`Python 3.13`):**
   ```powershell
   cd backend
   py -3.13 -m venv .venv
   .\.venv\Scripts\python.exe -m pip install -r requirements.txt
   .\.venv\Scripts\python.exe -m app.seeds.seed_data
   cd ..
   ```
3. **Frontend Setup (`Node.js`):**
   ```powershell
   cd frontend
   npm.cmd install
   npm.cmd run typecheck
   npm.cmd run build
   cd ..
   ```

---

## Running the Application

### Development Mode (Hot Reload)
```powershell
npm run dev
```
- **Frontend:** `http://localhost:3000`
- **Backend API:** `http://localhost:8000` (`http://localhost:8000/api/health`, Swagger docs: `http://localhost:8000/docs`)

### Production Mode (Prebuilt Next.js + Uvicorn)
Before deploying beyond `localhost`, set `APP_ENV=production`, `DEBUG=false`, `SYNTHETIC_PROTOTYPE_MODE=false`, `COOKIE_SECURE=true`, and a random 64+ character `JWT_SECRET_KEY` in `.env`:
```powershell
npm run start
```
To skip rebuilding Next.js on subsequent launches:
```powershell
powershell -ExecutionPolicy Bypass -File ./scripts/start.ps1 -SkipBuild
```

---

## Zero-Key Demo Mode vs. Cloud AI Providers

MedSarthi runs end-to-end **offline with zero external API keys** when `SYNTHETIC_PROTOTYPE_MODE=true`:
- **LLM Fallback (`DemoClinicalLLMProvider`)**: Uses deterministic explanations, translations, and Q&A grounded in the local SQLite FTS5 Knowledge Base and protected by the PII scrubber and Safety Integrity Checker.
- **Document OCR (`PyMuPDF` + `RapidOCR`)**: Runs locally and enforces the low-confidence `[UNREADABLE]` verification gate (`409 OCR_VERIFICATION_REQUIRED`).
- **Speech & Audio**: Uses local `Mithi v2 Flash` TTS (when model assets exist) paired with browser Web Speech API synthesis and voice dictation.

To enable cloud LLM generation with automatic failover:
1. Configure `GROQ_API_KEY` (primary) and `OPENROUTER_API_KEY` (automatic multi-model fallback) in `.env`.
2. Optionally configure `GEMINI_API_KEY`, `OPENAI_API_KEY`, `DEEPGRAM_API_KEY`, `GOOGLE_CLOUD_VISION_API_KEY`, `AZURE_DOC_INTEL_*`, or `NGROK_AUTHTOKEN`.
3. Keep privacy gates enabled (`LLM_ALLOW_UNPAID_TRAINING_TIER=false`, `GROQ_ZDR_VERIFIED=true` in production, `DEEPGRAM_MIP_OPT_OUT=true`).

---

## Synthetic Demo Accounts

> All demo accounts and clinical records are 100% synthetic. `POST /api/demo/login` also auto-seeds demo records on demand.

- **Demo Patient (`Ramesh Sharma`, age 64):** `ramesh.demo@medsarthi.local` / `DemoPatient#2026`
- **Demo Doctor (`Dr. Priya Mehta`):** `priya.doctor@medsarthi.local` / `DemoDoctor#2026`

---

## Verification & Checks

```powershell
# Frontend TypeScript check & production build
npm run typecheck
npm run build

# Backend test suites
npm run test:backend
```
