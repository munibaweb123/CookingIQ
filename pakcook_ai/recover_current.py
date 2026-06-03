import json

transcript_path = r'C:\Users\YOusuf Traders\.gemini\antigravity\brain\6a47fe80-0705-4343-a645-39b41a947ad0\.system_generated\logs\transcript.jsonl'

files_to_recover = {}

with open(transcript_path, 'r', encoding='utf-8') as f:
    for line in f:
        try:
            step = json.loads(line)
        except Exception:
            continue
        
        # Look for the view_file tool calls outputs in the current transcript!
        if step.get('type') == 'TOOL_RESPONSE' and step.get('source') == 'SYSTEM':
            content = step.get('content', '')
            if 'File Path: `file:///c:/projects/PakCook-AI/pakcook_ai/lib/' in content:
                # This is a view_file output!
                path_start = content.find('File Path: `file:///') + len('File Path: `file:///')
                path_end = content.find('`', path_start)
                file_path = content[path_start:path_end].replace('/', '\\')
                
                # Extract the code
                # The code comes after "The following code has been modified to include a line number before every line... remove the line number, colon, and leading space.\n"
                marker = "remove the line number, colon, and leading space.\n"
                code_start = content.find(marker)
                if code_start != -1:
                    code_start += len(marker)
                    code_end = content.find("\nThe above content shows the entire, complete file contents", code_start)
                    if code_end == -1:
                        code_end = len(content)
                    
                    raw_lines = content[code_start:code_end].split('\n')
                    clean_lines = []
                    for rl in raw_lines:
                        # strip the "1: "
                        if ': ' in rl:
                            parts = rl.split(': ', 1)
                            if parts[0].isdigit():
                                clean_lines.append(parts[1])
                            else:
                                clean_lines.append(rl)
                        else:
                            clean_lines.append(rl)
                    
                    files_to_recover[file_path] = '\n'.join(clean_lines)

for path, code in files_to_recover.items():
    print(f"Recovering {path}")
    with open(path, 'w', encoding='utf-8') as f:
        f.write(code)
