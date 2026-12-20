# Resource registry and local service reuse

Read this reference before **installing dependencies, downloading models or large files, starting or stopping local services, generating or collecting image assets, or reading or writing `~/.reuseresource/`**.

See `<registry>/README.md` for templates and field definitions. If the local registry has not been initialized, use `templates/reuseresource/` in this repository.

## Discover and manage local services

When you need a capability, look for an existing local service first. Discovery is read-only. Leave other services' configurations and processes alone and limit probes to the local machine.

- **Common services and ports**
  - Images: ComfyUI (`127.0.0.1:8188`), SD WebUI / A1111 (`:7860`), local sd-bridge.
  - Local language models: Ollama (`:11434`), LM Studio (`:1234`), vLLM (`:8000`).
  - Speech: local ASR/TTS and Whisper.
  - Other: OCR, databases (`:5432`, `:3306`, `:6379`), browser automation (`:9222`), and LibreOffice.
- **Check health.** Use a read-only endpoint such as ComfyUI `/system_stats`, SD WebUI `/sdapi/v1/options`, or Ollama `/api/tags`. Verify process ownership before reuse.
- **Start or install.**
  - If installed but stopped, start it from its original directory with its existing startup method. Run it in the background and record the job ID. Keep the existing installation and model files.
  - Install only if no local copy exists. Before downloading, state what will be downloaded, its size, and how long it will take.
- **Clean up services you start.**
  - At startup, record the port, PID or job ID, and command.
  - Before finishing or handing off, verify the instance's identity, stop it, and confirm the port is free. Use `Get-NetTCPConnection -LocalPort <port>` or check `ss -lntp` for the port. Leave the service running when the user explicitly requests it.
  - Clean up even after interruption or failure. Scripts should use `try/finally`. Stop only instances you started. If a service cannot be stopped, report the port, PID, and manual stop command.
- **Register services that use a port.**
  - After successful startup, add an entry to `<registry>/services/` using the six fields in `<registry>/_service-template.md`: Port, Model, Service Name, Process Name, Service Type, and Service Path.
  - When a different service takes the same port, keep the previous entry. Append “Stopped. Replaced by `<new-file>`” and create `<port>-<new-service-name>.md` for the replacement.
  - In delivery notes, list any external service dependency, its address and port, and how it starts.

## Register dependencies, models, and assets

Check before installing, verify before reuse, download only if absent, then compute and record SHA256. Register reusable resources found or used during the task as described below.

### 1. Find and reuse resources

- Before installing a wheel, conda package, prebuilt binary, model weights, or other dependency, search `<registry>/python|native|models|images`. Filenames identify the package, as in `torch-2.5.1-cu121.md`.
- Match `Platform` and `Variant` against the Python version, architecture, and CUDA version. Treat a mismatch as a miss.
- **Verify integrity before reuse.** Use `Test-Path` and compare `Version`, `Size`, and `SHA256`.
  - If verification passes, use the entry's `Reuse` command for offline installation, such as `pip install --no-index --find-links <directory>`, or point to the existing installation. Avoid duplicate downloads, unnecessary reinstalls, overwriting older entries, and copying large files into the project.
  - If the file changed, is damaged, or has an uncertain origin, stop using it. Verify its origin and legitimacy independently before updating the record. Report the previous and new values. Keep the original baseline until verification succeeds.
- If the registry has no match, check the Hugging Face, pip, npm, and other local package caches. Download only after those checks find nothing suitable.
- Compute **SHA256 before registering a download**. Create one Markdown entry per package and version from `<registry>/_template.md`. If the registry is enabled, the task remains incomplete until registration is done.

### 2. Register discovered and used resources

- **Record discoveries.** Log reusable dependencies found along the way, even when unused, such as wheels, Hugging Face or Ollama caches, model weights, and offline packages. List new entries in the response with the filename, package, version, and platform. Skip and report entries that already match the package, version, and platform. Register only existing paths.
- **Keep read-only tasks read-only.** Mention discoveries in the response without writing to the registry.
- **Record resources used.** Before finishing, add a missing entry for resources the task actually used, except in read-only tasks. For existing entries, update only `Last Used`.

### 3. Write and coordinate registry updates

- **One writer.** During parallel work, only the main agent writes to `<registry>/`. Subagents report discoveries or proposed additions to the main agent.
- **Verify changes.** Fill missing fields, correct paths, and update the version, size, or status only after verifying the source's legitimacy. Report the old and new values.
- **Preserve entries.** Keep existing entry names and other agents' files in place. Mark invalid entries as `Status: Missing` or `Status: Duplicate`. For duplicate packages or ports, keep the valid entry and point the duplicate to it.
- **Document new categories.** Record a new category in `<registry>/README.md` before creating its directory.

### 4. Model entries require seven fields

In `<registry>/models/`, record these seven fields. Before downloading, match by type, architecture, and quantization to avoid duplicates.

1. Model
2. Model Type (Text, Image, Speech, Vision, Multimodal, or Embedding)
3. Architecture (for example, SDXL, SD1.5, Flux, Qwen-Image, Llama 3.x, GGUF, or ONNX)
4. Base Model (required for LoRA, adapters, and VAEs, or `None` for standalone models)
5. Quantization (for example, `Q4_K_M (GGUF)` or `fp16 (safetensors)`)
6. Size
7. Path (the weights file, or the directory containing the first shard for a sharded model)

### 5. Organize images and assets

- Before generating, search `<registry>/images/generated/` for an existing image with the same prompt and seed. Reuse it if found.
- Store generated images in `<registry>/images/generated/`, screenshots in `screenshots/`, and references in `refs/`. Use `<category>-<subject>-<yyyymmdd>-<nn>` and a same-named Markdown metadata file containing the prompt, model, and seed. See `<registry>/README.md` for the metadata format.
- When the project needs an image, copy it once into `assets/` and record the source. Keep images out of the project root, desktop, and downloads folder.

### 6. Record issues and verified fixes

- **Search before troubleshooting.** Run `scripts/check-resources.ps1 -Name <error-keyword>` or search `<registry>/issues/` directly. Prefer a verified fix if one matches.
- **Identify recordable issues automatically.** Record an issue when any of the following apply:
  - Caused by OS, shell, encoding, sandbox/permissions, dependency conflict, driver, or third-party tool behavior.
  - Required more than one debugging round to isolate the root cause, or produced a misleading error message.
  - Likely to recur in another project, on another host, or after a clean reinstall.
- **Exclude noise.** Do not record general Q&A or design discussions, one-off typos or syntax slips, or project-specific business-logic bugs with no reusable environment or tooling lesson.
- **Record verified fixes.** Save the original error, root cause, runnable fix, and verification method under `<registry>/issues/<short-description>-<keyword>.md`. Get the field format from `<registry>/README.md`. Only the main agent writes entries. Report findings without writing during read-only tasks.
- **Track recurrences and unresolved issues.** Append a recurrence note with the date and environment changes to the original entry. Record workarounds as `Status: Worked Around`, or use `Status: Unresolved` and state what is blocking the fix.

### 7. Tool-level guard (`gate-guard`)

On hosts where `gate-guard` is enabled, the plugin intercepts supported shell tool calls that look like installs or downloads (`pip install`, `npm i`, `pnpm add`, `git clone`, `docker pull`, `winget install`, `msiexec`, and similar) and refuses them unless `scripts/check-resources.ps1 -WriteStamp` ran within the last 15 minutes.

- Verify whether the guard is enabled and which entry points it covers before relying on it; the pre-action registry check applies regardless of tool coverage.
- If the guard reports a missing or expired stamp, run `scripts/check-resources.ps1 -WriteStamp` and retry. Never reroute the command through another tool to dodge the guard.
- If the registry is absent or the stamp cannot be written, report the blocker.
- Disable host-wide: set `DSH_GATE_GUARD_OFF=1` in the host process environment and restart it.
