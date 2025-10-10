import re
import os
import sys

os.chdir("/workspace")

print("DEBUG: Reading LLM output...", file=sys.stderr)
with open("/workspace/LLM_RAW_OUTPUT.md", "r") as f:
    content = f.read()

print(f"DEBUG: Content length: {len(content)}", file=sys.stderr)

pattern = r"```([^\n]+)\n(.*?)```"
matches = re.findall(pattern, content, re.DOTALL)

print(f"DEBUG: Found {len(matches)} code blocks", file=sys.stderr)

if len(matches) == 0:
    print("ERROR: No code blocks found!", file=sys.stderr)
    print(f"First 500 chars: {content[:500]}", file=sys.stderr)
    sys.exit(0)

files_created = []
for filepath, code in matches:
    filepath = filepath.strip()
    print(f"DEBUG: Block filepath: [{filepath}]", file=sys.stderr)
    
    if filepath in ["typescript", "python", "javascript", "sql", "json", "bash", "sh", "markdown", "md", "ts", "js", "py"]:
        print(f"  SKIPPED: language-only", file=sys.stderr)
        continue
    
    if not filepath or "/" not in filepath:
        print(f"  SKIPPED: no path separator", file=sys.stderr)
        continue
    
    if filepath.startswith("/"):
        filepath = filepath[1:]
    
    dirpath = os.path.dirname(filepath)
    if dirpath:
        os.makedirs(dirpath, exist_ok=True)
    
    try:
        with open(filepath, "w") as f:
            f.write(code.rstrip() + "\n")
        files_created.append(filepath)
        print(f"Created: {filepath}")
    except Exception as e:
        print(f"Failed: {filepath}: {e}", file=sys.stderr)

print(f"\nTotal: {len(files_created)} files")
