# Architecture

This describes the intended design. Only the database is in place so far.

```mermaid
flowchart TD
    PWA[Mobile PWA] -->|audio and photos over Tailscale| API[Local backend]
    API --> STT[faster-whisper on local GPU]
    STT -->|Hebrew transcript| CLI["claude -p (Claude Code CLI)"]
    CLI <-->|tool calls| MCP[MCP servers]
    API <--> DB[(PostgreSQL + pgvector)]
    MCP -->|proposed external action| GATE{Human confirmation gate}
    GATE -->|approved| EXT[Email, report or file change]
    GATE -->|rejected| STOP[Nothing is executed]
```

## Data flow

1. **Mobile PWA.** The user records audio or takes a photo. Items are queued on the device while offline and uploaded over Tailscale.
2. **Local backend.** Stores the file on disk and creates a `recordings` row.
3. **`faster-whisper`.** Transcribes the Hebrew audio on the local GPU. Raw audio does not leave the machine.
4. **`claude -p`.** The backend runs the Claude Code CLI non-interactively to turn the transcript into a summary, tasks and decisions as JSON. The backend validates that JSON before saving it.
5. **MCP servers.** The model reaches files, Outlook, media and reports only through `files-excel`, `outlook-comms`, `media-stt` and `reports-pdf`.
6. **Human confirmation gate.** Any action with an external effect is held as a proposal until the user approves it in the PWA.

## Boundaries

- **Privacy.** Step 4 sends transcript text to Anthropic's API. Everything before it is local. Replacing the CLI runner with a locally hosted model removes that transfer.
- **Enforcing the gate.** The backend and MCP servers must enforce approval in code. A prompt instruction is not enough, because transcripts and documents are untrusted input that could contain instructions.
- **Facts and interpretation.** `defects.fact_classification` records whether a standard reference is a `fact`, an `interpretation` or `unverified`. It defaults to `unverified`.
