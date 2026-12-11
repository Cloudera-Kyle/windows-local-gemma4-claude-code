$ErrorActionPreference = "Stop"
$KvCacheDir = "C:\llm\kv-cache"
$ServerExe  = "C:\llm\llama-cpp\current\llama-server.exe"

New-Item -ItemType Directory -Path $KvCacheDir -Force | Out-Null

& $ServerExe `
  -hf ggml-org/gemma-4-E4B-it-GGUF:Q4_K_M `
  --alias "gemma4:e4b" `
  --host 127.0.0.1 `
  --port 11434 `
  -ngl 99 `
  -np 1 `
  -c 65536 `
  -fa on `
  --cache-type-k q8_0 `
  --cache-type-v q8_0 `
  --slot-save-path $KvCacheDir
