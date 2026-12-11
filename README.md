# Local AI on Windows with Gemma 4, llama.cpp, and Claude Code

A native Windows 11 + lightweight WSL2 setup for running Google's **Gemma 4** locally on NVIDIA GPUs alongside an enterprise **Claude Code** gateway—complete with VRAM-to-disk KV cache tiering, isolated environment switching (`claude` vs. `claude-local`), and agentic guardrails for Terraform and Ansible.

## Repository Layout

- `scripts/install-claude-code.ps1` — Native Windows installer and `settings.json` merger for custom Claude Code gateways (no WSL required).
- `scripts/update-llama-cpp.ps1` — Downloads the latest `llama.cpp` CUDA 13 release + `cudart` runtime into versioned directories and updates the `C:\llm\llama-cpp\current` directory junction.
- `scripts/start-local-gemma.ps1` — Starts `llama-server.exe` on `127.0.0.1:11434` with Flash Attention, `q8_0` KV cache quantization, single-slot 64K context (`-np 1`), and disk KV cache persistence (`--slot-save-path`).
- `scripts/wslconfig.example` — Mirrored networking and memory-cap configuration (`%USERPROFILE%\.wslconfig`) for running Terraform and Ansible in WSL2 against Windows `llama-server.exe`.
- `agentic-guardrails/` — Step card (`CLAUDE.md`) and `PreToolUse` safety hooks (`settings.json`) to keep smaller local models on track during multi-step IaC workflows.
