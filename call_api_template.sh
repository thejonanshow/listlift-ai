#!/bin/bash
PROMPT=$(cat /workspace/prompt.txt)
curl -s "https://api.groq.com/openai/v1/chat/completions" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer GROQ_API_KEY_PLACEHOLDER" \
  -d "{\"model\":\"llama-3.3-70b-versatile\",\"messages\":[{\"role\":\"user\",\"content\":$(echo "$PROMPT" | jq -Rs .)}],\"temperature\":0.1,\"max_tokens\":8000}"
