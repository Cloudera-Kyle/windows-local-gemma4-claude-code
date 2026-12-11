# Agentic Workflow Rules (Local Gemma 4)
- Execute one discrete step per turn. Never combine `terraform apply` or `ansible-playbook` with verification in one turn.
- Before modifying infrastructure, always run `terraform plan -out=tfplan` or `ansible-playbook --check` and summarize the diff.
- Keep tool outputs concise (`| tail -n 80`) so context stays safely inside the 64K VRAM KV cache.
- If a command fails twice with the same error, stop and ask the user before retrying.
