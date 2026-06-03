import json
import os

transcript_path = r'C:\Users\YOusuf Traders\.gemini\antigravity\brain\94fd8865-3722-41e9-9035-2179fa95cdbd\.system_generated\logs\transcript.jsonl'
files_state = {}

def apply_replacement(content, target, replacement, allow_multiple=False):
    if target not in content:
        return content
    if allow_multiple:
        return content.replace(target, replacement)
    else:
        return content.replace(target, replacement, 1)

with open(transcript_path, 'r', encoding='utf-8') as f:
    for line in f:
        try:
            step = json.loads(line)
        except:
            continue
            
        # Stop processing steps after the fatal python script was run at 2026-06-02T18:30:30Z
        created_at = step.get('created_at', '')
        if created_at > '2026-06-02T18:29:00Z':
            break
            
        if 'tool_calls' in step and step['tool_calls']:
            for tc in step['tool_calls']:
                tool_name = tc.get('name', '')
                if not tool_name:
                    tool_name = tc.get('function', {}).get('name', '')
                    args_str = tc.get('function', {}).get('arguments', '{}')
                    if isinstance(args_str, str):
                        try:
                            args = json.loads(args_str)
                        except:
                            args = {}
                    else:
                        args = args_str
                else:
                    args = tc.get('args', {})
                
                if isinstance(args, str):
                    try:
                        args = json.loads(args)
                    except:
                        args = {}
                        
                if tool_name == 'default_api:write_to_file':
                    target_file = args.get('TargetFile')
                    if isinstance(target_file, str):
                        target_file = target_file.strip('"')
                        
                    if target_file and target_file.endswith('.dart') and 'pakcook_ai' in target_file:
                        content = args.get('CodeContent', '')
                        if isinstance(content, str):
                            content = content.strip('"')
                            try:
                                content = content.encode('utf-8').decode('unicode_escape')
                            except:
                                pass
                        files_state[target_file] = content
                        
                elif tool_name == 'default_api:replace_file_content':
                    target_file = args.get('TargetFile')
                    if isinstance(target_file, str):
                        target_file = target_file.strip('"')
                        
                    if target_file and target_file in files_state:
                        target_content = args.get('TargetContent', '')
                        replacement = args.get('ReplacementContent', '')
                        allow_mult = args.get('AllowMultiple', False)
                        
                        if isinstance(target_content, str):
                            try:
                                target_content = target_content.strip('"').encode('utf-8').decode('unicode_escape')
                            except:
                                pass
                        if isinstance(replacement, str):
                            try:
                                replacement = replacement.strip('"').encode('utf-8').decode('unicode_escape')
                            except:
                                pass
                            
                        files_state[target_file] = apply_replacement(files_state[target_file], target_content, replacement, allow_mult)
                        
                elif tool_name == 'default_api:multi_replace_file_content':
                    target_file = args.get('TargetFile')
                    if isinstance(target_file, str):
                        target_file = target_file.strip('"')
                        
                    if target_file and target_file in files_state:
                        chunks = args.get('ReplacementChunks', [])
                        if isinstance(chunks, str):
                            try:
                                chunks = json.loads(chunks)
                            except:
                                chunks = []
                        
                        for chunk in chunks:
                            target_content = chunk.get('TargetContent', '')
                            replacement = chunk.get('ReplacementContent', '')
                            allow_mult = chunk.get('AllowMultiple', False)
                            
                            if isinstance(target_content, str):
                                try:
                                    target_content = target_content.strip('"').encode('utf-8').decode('unicode_escape')
                                except:
                                    pass
                            if isinstance(replacement, str):
                                try:
                                    replacement = replacement.strip('"').encode('utf-8').decode('unicode_escape')
                                except:
                                    pass
                                
                            files_state[target_file] = apply_replacement(files_state[target_file], target_content, replacement, allow_mult)

for file_path, content in files_state.items():
    print(f'Restoring {os.path.basename(file_path)}')
    os.makedirs(os.path.dirname(file_path), exist_ok=True)
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)
