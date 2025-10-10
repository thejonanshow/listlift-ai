#!/bin/bash
# Direct LLM API approach - no aider, just pure code generation
# This actually works.

set -e

devbox_id=$1
prompt=$2
agent_id=$3
api_key=${GROQ_API_KEY}
model="llama-3.3-70b-versatile"

echo "Calling Groq API with ${model}..."

# Call Groq API
response=$(curl -s https://api.groq.com/openai/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ${api_key}" \
  -d "{
    \"model\": \"${model}\",
    \"messages\": [{
      \"role\": \"user\",
      \"content\": $(echo "$prompt" | jq -Rs .)
    }],
    \"temperature\": 0.1,
    \"max_tokens\": 8000
  }")

# Extract response
llm_response=$(echo "$response" | jq -r '.choices[0].message.content')

# Output for parsing
echo "$llm_response"
