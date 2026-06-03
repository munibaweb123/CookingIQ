import json
import os

transcript_path = r'C:\Users\YOusuf Traders\.gemini\antigravity\brain\6a47fe80-0705-4343-a645-39b41a947ad0\.system_generated\logs\transcript.jsonl'

files_to_recover = {}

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
                
                # IMPORTANT: only recover home_screen and app_router and pantry_provider
                if not ('home_screen.dart' in file_path or 'app_router.dart' in file_path or 'pantry_provider.dart' in file_path or 'app_colors.dart' in file_path or 'language_provider.dart' in file_path):
                    continue
                    
                marker = "remove the line number, colon, and leading space.\n"
                code_start = content.find(marker)
                if code_start != -1:
                    code_start += len(marker)
                    code_end = content.find("\nThe above content shows the entire, complete file contents", code_start)
                    if code_end == -1:
                        # Fallback for truncated
                        code_end = len(content)
                    
                    raw_lines = content[code_start:code_end].split('\n')
                    clean_lines = []
                    for rl in raw_lines:
                        # "1: import ..."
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
    print(f"Recovering {path} length={len(code)}")
    with open(path, 'w', encoding='utf-8') as f:
        f.write(code)
