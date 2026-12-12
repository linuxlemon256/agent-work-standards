# Local resource registry

Record downloaded dependencies and their local paths, including wheels, conda packages, prebuilt binaries, and source archives. Check this registry before setting up an environment. Reusing a PyTorch and CUDA download, for example, can save more than 2 GB of traffic and half an hour.

## Directory layout

```text
~/.reuseresource/
|-- README.md      # This reference
|-- _template.md   # Dependency entry template
|-- python/        # torch-2.5.1-cu121.md, numpy-2.1.3.md
|-- native/        # cuda-12.1.md, ffmpeg-7.1.md
|-- models/        # Model weights. Record paths for large files
|-- images/        # Image assets
|-- services/      # Local services, ports, and start/stop commands
|-- projects/      # Reusable project skeletons and templates
|-- issues/        # Issues and verified fixes
|-- system-changes/ # High-impact host/system change filings and rollback records
`-- _backup/       # Review exemption recovery points. Keep timestamped entries for seven days
```

The registry categories are `python/`, `native/`, `models/`, `images/`, `services/`, `projects/`, `issues/`, and `system-changes/`. Document a new category here before creating it.

## Entry filenames

Use lowercase kebab-case in `<package>-<version>[-<variant>].md`.

- `torch-2.5.1-cu121.md`
- `torch-2.5.1-cpu.md`
- `ffmpeg-7.1.md`
- For the same package on multiple platforms, use entries such as `numpy-2.1.3-win64.md` and `numpy-2.1.3-linux64.md`.

## Dependency entry format

```markdown
# torch 2.5.1+cu121

- Package: torch
- Version: 2.5.1+cu121
- Variant: cu121
- Platform: cp311-win_amd64
- Path: <cache-dir>/wheels/torch-2.5.1+cu121-cp311-cp311-win_amd64.whl
- Install Location: <project>/.venv/Lib/site-packages/torch
- Size: 2.4 GB
- SHA256: 3f9c...e8a1
- Source: https://download.pytorch.org/whl/cu121
- Dependencies: torchvision 0.20.1+cu121, torchaudio 2.5.1+cu121
- License: BSD-3-Clause
- Recorded On: 2026-11-28
- Status: Available
- Reuse: pip install --no-index --find-links <cache-dir>/wheels torch==2.5.1+cu121
```

| Field | Required | Meaning |
|---|---|---|
| `Package` | Yes | Import name or official package name, such as `torch`, `numpy`, or `ffmpeg` |
| `Version` | Yes | Full version, including the local version suffix, such as `2.5.1+cu121` |
| `Platform` | Yes | Python tag or system architecture, such as `cp311-win_amd64`, `win64`, or `linux-x64` |
| `Path` | Yes | Absolute path to the downloaded wheel, tar, or zip |
| `Recorded On` | Yes | `YYYY-MM-DD`. Update when revising the entry |
| `Status` | Yes | `Available`, `Missing`, `Partially Missing`, or `Duplicate` |
| `Variant` | No | `cu121`, `cu124`, `cpu`, `mkl`, or `none` |
| `Install Location` | No | The venv or site-packages directory containing the installed package |
| `Size` | No | File size, used when deciding whether to download again |
| `SHA256` | If available | Checksum to detect incomplete or corrupt downloads. Required for new downloads |
| `Source` | No | Download URL or package index |
| `Dependencies` | No | Related packages and versions. Match torchvision to torch |
| `License` | No | Check before commercial use |
| `Recorded By` | No | Model name or session label. Older entries may omit it |
| `Reuse` | No | A runnable installation command |
| `Notes` | No | Revision history, limitations, or anomalies |
| `Last Used` | No | `YYYY-MM-DD`. Update when used to help identify the least recently used items |

### Write entries

1. Check for the package before downloading. Verify that the version and platform match the current environment.
2. Compute SHA256 after downloading and before registering or installing.
3. Use one entry per version and platform. Keep other versions in separate files.
4. Record `Path` for the downloaded artifact and `Install Location` for its installed directory.
5. Update `Status` when the backing file is removed.
6. Keep large files outside the project. Point `--find-links` at the registered local directory when installing.

### Look up dependencies before installing

1. Search by package name in `.reuseresource`. Use a filename filter such as `Get-ChildItem -Filter 'torch-*'`.
2. Compare `Platform` and `Variant` with `python -V`, the system architecture, and the CUDA version.
3. If they match, use the `Reuse` command and keep the existing download.
4. If they differ, check other variants before downloading.
5. After a new download, compute SHA256, register the artifact, then install.

### Reuse examples

```powershell
# Install a downloaded wheel offline
pip install --no-index --find-links <cache-dir>/wheels torch==2.5.1+cu121

# Install a source archive
pip install <cache-dir>/wheels/somepkg-1.2.3.tar.gz

# Install an offline conda package
conda install --offline <cache-dir>/conda/cudatoolkit-12.1.0.tar.bz2
```

### Final checks

- [ ] Checked `.reuseresource` before installing dependencies and avoided duplicate downloads for the same version and platform.
- [ ] Registered new downloads with `Path`, `SHA256`, and `Platform`.
- [ ] Confirmed that entries reflect the files on disk.

### Register reusable discoveries

Record a reusable dependency when you find it, even when this task does not use it. A read-only task reports discoveries without writing to the registry.

1. Create `<package>-<version>[-<variant>].md` and fill in the available fields.
2. If SHA256 is unavailable for a discovered artifact, record `Size` and `Path` and mark it unverified in `Notes`.
3. Skip an existing entry for the same package, version, and platform. Create a separate file for a different version and preserve the old one.
4. Record the path and leave the existing files in place.
5. List newly registered entries in the response, one line per package, version, platform, and path.
6. Register any unlisted resource the task used. For an existing entry, update only `Last Used`. Track a service's port and start/stop commands as service information.

## Image assets

```text
.reuseresource/
`-- images/
    |-- generated/    # Images generated by SD, scripts, or rendering
    |-- refs/         # Reference images and assets
    `-- screenshots/  # UI screenshots and rendered results
```

1. Save successful generation output under `images/generated/`. Keep generated files out of the project root, desktop, and downloads folder.
2. Use lowercase kebab-case in `<category>-<subject>-<yyyymmdd>-<nn>.<ext>`, such as `gen-sample-20261128-01.png`.
3. Add a matching Markdown metadata file for each image or batch. Use suffixes such as `-01` and `-02` for related images and consolidate shared metadata in one file.
4. When a project needs an image, copy it from the registry to `assets/` or reference its absolute path. Keep project images in the project unless explicitly identified as reusable assets.
5. Check `images/generated/` for the same prompt and seed before generating. Reuse the existing image if present.
6. Compress images larger than 10 MB and avoid keeping duplicate copies.

### Image metadata example

```markdown
# gen-sample-20261128-01

- Type: Generated
- Path: ~/.reuseresource/images/generated/gen-sample-20261128-01.png
- Dimensions: 832x1216
- Size: 1.2 MB
- Prompt: <full positive prompt>
- Negative Prompt: <negative prompt>
- Model: <model name>
- LoRA: None
- Sampling: DPM++ 2M, steps 22, cfg 7
- Seed: 1234567890
- Tool: sd_txt2img
- Recorded On: 2026-11-28
- Status: Available
- Notes: Example entry
```

Required fields are `Type`, `Path`, `Dimensions`, `Recorded On`, and `Status`. Generated images also need `Prompt`, `Model`, and `Seed` for reproducibility.

## Coordinate multiple agents

1. Fill missing fields, correct paths, and update the version, size, or status after verification. Report the previous and new values in the response. During parallel work, only the main agent writes to the registry.
2. Leave entries and other agents' files in place. Mark obsolete entries `Missing` or `Duplicate` and record the date.
3. Document new categories in this README before creating their directories.
4. For duplicate entries with the same package, version, and platform, keep the entry with the valid path. Mark the other `Status: Duplicate` and add a note pointing to the valid entry.
5. Older entries may omit fields such as `Recorded By` or `Last Used`. The checker also reads legacy Chinese field labels. Use the English fields in the current template for new entries.

## Update entries when reuse reveals changes

1. Check `Path` with `Test-Path` and compare `Size`, `Version`, and `SHA256`. A mismatch indicates a change. Verify the source independently before accepting a new baseline.
2. Update the affected `Version`, `Size`, `Path`, `Status`, and `Last Used` fields in place. Append a revision note with the model, date, and previous and new values.
3. For another agent's entry, append the revision note and update only `Status` and `Last Used`. Preserve prompts, parameters, and structure.
4. If a path no longer exists, search for the same name, read the project README, or ask the user. If found, update `Path` and note the old path. If it cannot be located, mark `Status: Missing`.
5. For a reusable skeleton in `projects/`, update its entry point, directory layout, and dependency list when the structure changes.
6. Describe changes explicitly in the response. For example, “Registry update: torch 2.5.1 to 2.6.0. Same path, size changed from 2.4 GB to 2.6 GB.”

## Service entries

Register local or built services that listen on a port using exactly six fields.

```markdown
# 8188-comfyui

- Port: 8188
- Model: <model-or-session>
- Service Name: comfyui
- Process Name: ComfyUI.exe
- Service Type: WebUI + HTTP API
- Service Path: <apps-dir>/ComfyUI/main.py
```

1. Name each entry `services/<port>-<service-name>.md`.
2. Register the service immediately after successful startup. If another service replaces it on the same port, retain the previous entry, append “Stopped. Replaced by `<new-file>`,” and create `<port>-<new-service-name>.md`.
3. Before startup, check `services/` for entries on the same port and identify the current owner.
4. Use the six fields shown. `Service Path` is the startup entry point, such as `main.py`, `start.ps1`, or an executable. The entry filename already identifies the registry location.
5. After shutdown, retain the entry and append a “Stopped” revision note. Verify the port and process before reuse.

## What to register

Register artifacts in these categories when they are likely to be reused.

| Source | Examples | Registry directory |
|---|---|---|
| Built | Scripts, reusable skeletons, local services, generated images | `projects/`, `services/`, `images/` |
| Downloaded | Wheels, conda packages, model weights, binaries, assets | `python/`, `native/`, `models/`, `images/` |
| Installed | Libraries in a venv, local tools | `python/` or `native/` with `Install Location` |
| Discovered | Reusable resources in the project, caches, or system | The directory for the resource type |

Record resources that could avoid a future build, installation, or download. Leave out one-off logs, temporary files, and disposable intermediate outputs.

## Model entries

Record local and downloaded weights for language, image, speech, vision, multimodal, and embedding models using seven fields.

```markdown
# qwen2.5-7b-instruct-q4km

- Model: qwen2.5-7b-instruct
- Model Type: Text
- Architecture: Llama 3.x / GGUF (llama.cpp)
- Base Model: None
- Quantization: Q4_K_M (GGUF)
- Size: 4.7 GB
- Path: <models-dir>/qwen2.5-7b-instruct-Q4_K_M.gguf
```

1. Use one file per model at `models/<model>-<quantization>.md` in lowercase kebab-case.
2. Use `Text`, `Image`, `Speech`, `Vision`, `Multimodal`, or `Embedding` for `Model Type`.
3. In `Architecture`, record the supported architecture or pipeline, such as `SD1.5`, `SDXL`, `Flux`, `Llama 3.x`, `GGUF (llama.cpp)`, or `ONNX Runtime`. If unsure, record the one you verified.
4. For a LoRA, adapter, VAE, text encoder, or other supplemental weights, `Base Model` must identify the required model or weights filename. Use `None` for a standalone model.
5. Include the format in `Quantization`, such as `Q4_K_M (GGUF)`, `fp16 (safetensors)`, `bf16`, or `int8 (ONNX)`.
6. Use actual size in GB to assess disk and VRAM requirements.
7. `Path` must identify the actual weights rather than a cache symlink. For sharded weights, use the directory containing the first shard.
8. Older model entries that use package, version, and platform fields remain valid. The checker recognizes both schemas.

## Issues and verified fixes

Record the original error text so later searches can find the issue by keyword.

```markdown
# PowerShell 5.1 fails to parse UTF-8 scripts without a BOM

- Issue: <original error and symptoms, including searchable keywords>
- Environment: <operating system, tool versions, and paths>
- Cause: <one-sentence root cause>
- Fix: <runnable command or specific steps>
- Verification: <how to confirm the fix>
- Status: <Fixed / Worked Around / Unresolved>
- Related Paths: <affected scripts, configuration, or files>
- Recorded By: <model or session label>
- Recorded On: YYYY-MM-DD
```

1. Use `<short-description>-<keyword>.md` in English kebab-case. Include the error keyword in the filename.
2. Copy the exact error text. Truncate unusually long output at 20 lines and indicate the truncation.
3. Provide a runnable command or specific steps in `Fix`.
4. If the issue recurs, append a recurrence note with the date and environment changes to the existing file.
5. Mark workarounds `Status: Worked Around` and record the steps. If it cannot be fixed, mark `Unresolved` and explain the blocker.
6. Search `issues/` before troubleshooting. `check-resources.ps1 -Name <error-keyword>` includes this lookup.

## System change records (`system-changes/`)

Record every high-impact host or system change (global PATH/env vars, Registry or `/etc/` edits, startup registrations, machine-level installs/uninstalls, permissions/ACL, or global symlinks) so the host stays auditable and reversible.

```markdown
# 20261212-193000-add-ffmpeg-to-path

- Date: 2026-12-12 19:30:00
- Recorded By: <model or session label>
- Category: PATH | Registry | Startup | System Config | Machine Install | Permissions | Other
- Operation: <exact action and commands run>
- Impact Scope: <affected PATH/env vars, Registry keys, services/tasks, or system paths>
- Before State: <original values or backup file path, e.g. reg export or _backup/ path>
- Rollback: <exact runnable commands to revert; explicitly list any irreversible parts>
- Status: Applied
```

1. Use `YYYYMMDD-HHMMSS-<short-topic>.md` in lowercase kebab-case.
2. Never delete or overwrite historical filings. When reverted, update `Status: Rolled Back` (or `Partially Reverted`) and append a rollback note with the date.
3. Include the filed record path in the delivery notes.
