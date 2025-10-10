# Call LLM API directly using curl (avoids Cloudflare blocking)
run_llm_direct() {
    local prompt=$1
    local agent_id=$2
    local devbox_id=$3

    log "$agent_id" "INFO" "Calling LLM API to generate code..."

    # Determine which API to use (Groq priority)
    if [ -n "${GROQ_API_KEY:-}" ]; then
        log "$agent_id" "INFO" "Using Groq API (llama-3.3-70b-versatile)"
        local api_url="https://api.groq.com/openai/v1/chat/completions"
        local model="llama-3.3-70b-versatile"
        local api_key="${GROQ_API_KEY}"
        local api_type="openai"
    elif [ -n "${OPENAI_API_KEY:-}" ]; then
        log "$agent_id" "INFO" "Using OpenAI API (gpt-4o-mini)"
        local api_url="https://api.openai.com/v1/chat/completions"
        local model="gpt-4o-mini"
        local api_key="${OPENAI_API_KEY}"
        local api_type="openai"
    else
        log "$agent_id" "ERROR" "No API key found. Set GROQ_API_KEY or OPENAI_API_KEY in .env"
        return 1
    fi

    # Write prompt to devbox
    write_file "$devbox_id" "/workspace/prompt.txt" "$prompt" "$agent_id"

    # Create curl script that calls the API
    local curl_script='#!/bin/bash
PROMPT=$(cat /workspace/prompt.txt)

curl -s "'"${api_url}"'" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer '"${api_key}"'" \
  -d @- <<EOF
{
  "model": "'"${model}"'",
  "messages": [{"role": "user", "content": $(echo "$PROMPT" | jq -R -s .)}],
  "temperature": 0.1,
  "max_tokens": 8000
}
EOF
'

    write_file "$devbox_id" "/workspace/call_api.sh" "$curl_script" "$agent_id"
    exec_cmd "$devbox_id" "chmod +x /workspace/call_api.sh" "" "$agent_id" > /dev/null

    # Call the API
    log "$agent_id" "INFO" "Calling API (this may take 1-5 minutes)..."
    local api_response=$(exec_cmd "$devbox_id" "bash /workspace/call_api.sh 2>&1" "" "$agent_id")
    local api_json=$(echo "$api_response" | jq -r '.stdout // empty')
    local api_stderr=$(echo "$api_response" | jq -r '.stderr // empty')

    # Check for errors in stderr
    if [ -n "$api_stderr" ] && echo "$api_stderr" | grep -qi "error"; then
        log "$agent_id" "ERROR" "API call failed: $api_stderr"
        return 1
    fi

    if [ -z "$api_json" ]; then
        log "$agent_id" "ERROR" "No response from API"
        return 1
    fi

    # Extract LLM output from OpenAI-format response
    local llm_output=$(echo "$api_json" | jq -r '.choices[0].message.content // empty')

    if [ -z "$llm_output" ]; then
        log "$agent_id" "ERROR" "Could not extract content from API response"
        log "$agent_id" "DEBUG" "Response: ${api_json:0:500}"
        return 1
    fi

    log "$agent_id" "INFO" "Received ${#llm_output} characters from LLM"
    
    # Save and return
    write_file "$devbox_id" "/workspace/LLM_RAW_OUTPUT.md" "$llm_output" "$agent_id"
    echo "$llm_output"
}
