import json
import os

transcript_path = r'C:\Users\YOusuf Traders\.gemini\antigravity\brain\6a47fe80-0705-4343-a645-39b41a947ad0\.system_generated\logs\transcript.jsonl'

with open(transcript_path, 'r', encoding='utf-8') as f:
    for line in f:
        try:
            step = json.loads(line)
        except Exception:
            continue
        
        if step.get('type') == 'VIEW_FILE' and step.get('status') == 'DONE':
            content = step.get('content', '')
            if 'The following code has been modified to include a line number' in content:
                # Find path
                path_start = content.find('File Path: `file:///') + len('File Path: `file:///')
                path_end = content.find('`', path_start)
                file_path = content[path_start:path_end]
                # fix slashes for windows
                file_path = file_path.replace('/', '\\')
                if 'c:\\' not in file_path.lower():
                    # assume it's C: drive
                    if file_path.lower().startswith('c:'):
                        file_path = 'C:' + file_path[2:]
                    else:
                        file_path = 'C:\\' + file_path
                
                # print(f"Found view file for {file_path}")
                marker = "remove the line number, colon, and leading space.\n"
                code_start = content.find(marker) + len(marker)
                code_end = content.find("\nThe above content shows the entire", code_start)
                if code_end == -1:
                    code_end = len(content)
                
                raw_lines = content[code_start:code_end].split('\n')
                clean_lines = []
                for rl in raw_lines:
                    if ': ' in rl:
                        parts = rl.split(': ', 1)
                        if parts[0].isdigit():
                            clean_lines.append(parts[1])
                        else:
                            clean_lines.append(rl)
                    else:
                        clean_lines.append(rl)
                
                code = '\n'.join(clean_lines)
                if 'pakcook_ai' in file_path and file_path.endswith('.dart'):
                    print(f"Recovering {file_path} (length {len(code)})")
                    os.makedirs(os.path.dirname(file_path), exist_ok=True)
                    with open(file_path, 'w', encoding='utf-8') as out:
                        out.write(code)

