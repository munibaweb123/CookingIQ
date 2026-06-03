import json
import os

transcript_path = r'C:\Users\YOusuf Traders\.gemini\antigravity\brain\6a47fe80-0705-4343-a645-39b41a947ad0\.system_generated\logs\transcript.jsonl'

files_to_recover = {}
file_lengths = {}

with open(transcript_path, 'r', encoding='utf-8') as f:
    for line in f:
        try:
            step = json.loads(line)
        except Exception:
            continue
        
        if step.get('type') == 'VIEW_FILE' and step.get('status') == 'DONE':
            content = step.get('content', '')
            if 'File Path: `file:///c:/projects/PakCook-AI/pakcook_ai/lib/' in content:
                path_start = content.find('File Path: `file:///') + len('File Path: `file:///')
                path_end = content.find('`', path_start)
                file_path = content[path_start:path_end].replace('/', '\\')
                if file_path.lower().startswith('c:'):
                    file_path = 'C:' + file_path[2:]
                else:
                    file_path = 'C:\\' + file_path
                
                targets = [
                    'search_response.dart',
                    'firebase_options.dart',
                    'plan_provider.dart',
                    'ai_results_screen.dart',
                    'main.dart',
                    'app_theme.dart',
                    'api_service.dart',
                    'auth_provider.dart'
                ]
                
                if not any(t in file_path for t in targets):
                    continue
                    
                marker = "remove the line number, colon, and leading space.\n"
                code_start = content.find(marker)
                if code_start != -1:
                    code_start += len(marker)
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
                    
                    # keep the longest one to avoid truncated versions
                    if file_path not in file_lengths or len(code) > file_lengths[file_path]:
                        files_to_recover[file_path] = code
                        file_lengths[file_path] = len(code)

for path, code in files_to_recover.items():
    print(f"Recovering {path} length={len(code)}")
    with open(path, 'w', encoding='utf-8') as f:
        f.write(code)
