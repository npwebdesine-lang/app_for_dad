# SitePilot MCP

A local-first AI assistant for construction and project management. Record a site visit in Hebrew on your phone, and get back tasks, decisions and defects that you review before anything is sent.

> **Status:** early scaffold. The database schema and architecture are in place; the services described below are not implemented yet.

## Vision

Construction project managers make decisions on site, by voice, and between meetings. Those decisions end up scattered across recordings, photos, spreadsheets and email threads. SitePilot MCP turns them into structured, searchable project records.

The source material is sensitive: contracts, bills of quantities (BOQs), and recordings of meetings. So the project is built to be:

- **Local-first.** Files, audio, transcripts and the database stay on your own machine. Speech-to-text runs on your own GPU.
- **Free of cloud storage lock-in.** Records live in plain PostgreSQL and ordinary files.
- **Reachable from the field.** The mobile PWA connects to your machine over [Tailscale](https://tailscale.com), with no public endpoint.

### What leaves your machine

The default reasoning step uses the Claude Code CLI, which sends its prompt, including any transcript or document text in it, to Anthropic's API. Raw audio is not sent. Outlook and Dropbox integrations also contact their own services when used. If no text may leave the machine, use a locally hosted model for the reasoning step instead.

## Architecture

| Component | Role |
|---|---|
| Mobile PWA (`apps/pwa`) | Voice recording, photo capture, offline queue, approval screen |
| Backend (`backend`) | FastAPI or Node.js API and the Claude Code CLI runner (`claude -p`) |
| PostgreSQL + pgvector | Projects, tasks, defects, recordings, decisions and semantic memory |
| MCP servers (`mcp-servers`) | Four modular tool servers, listed below |

| MCP server | Responsibility |
|---|---|
| `files-excel` | Project files, BOQs and Excel workbooks |
| `outlook-comms` | Email and calendar through Outlook |
| `media-stt` | Audio handling and Hebrew transcription with `faster-whisper` |
| `reports-pdf` | PDF reports, such as defect reports with photos |

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for the data flow and [docs/SCHEMA.sql](docs/SCHEMA.sql) for the database schema.

## Design principles

1. **Human-in-the-Loop confirmation gate.** The assistant can draft an external action, such as sending an email or issuing a report. It runs only after a person approves it.
2. **Facts are separate from interpretation.** A reference to a regulation or standard is recorded as a verified fact, an interpretation, or unverified. Model output is never presented as a verified requirement by default.
3. **Model-agnostic MCP boundaries.** Capabilities sit behind MCP servers, so the model can be replaced without rewriting the integrations.

## Getting started

Only the database runs today. You need Docker with Compose.

```bash
cp .env.example .env    # then set POSTGRES_PASSWORD
docker compose up -d
```

PostgreSQL loads `docs/SCHEMA.sql` only when its volume is empty. After changing the schema, either apply the change by hand or recreate the volume with `docker compose down -v`, which **deletes all data**.

## Roadmap

- [ ] **Phase 1:** database, retrieval (RAG) and PWA recorder
- [ ] **Phase 2:** local `faster-whisper` pipeline from audio to JSON tasks and decisions
- [ ] **Phase 3:** field defects, photo capture and PDF reports
- [ ] **Phase 4:** Outlook, Excel and Dropbox MCP servers, plus proactive alerts with n8n

## License

[MIT](LICENSE)
