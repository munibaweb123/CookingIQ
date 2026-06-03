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
            
        step_index = step.get('step_index', 0)
        # Stop before the python script truncated the files (task 755 roughly index 750)
        if step_index > 740:
            break
            
        if 'tool_calls' in step and step['tool_calls']:
            for tc in step['tool_calls']:
                tool_name = tc.get('name', '')
                if not tool_name:
                    tool_name = tc.get('function', {}).get('name', '')
                
                if tool_name not in ['default_api:write_to_file', 'write_to_file', 'default_api:replace_file_content', 'replace_file_content', 'default_api:multi_replace_file_content', 'multi_replace_file_content']:
                    continue
                    
                args = tc.get('args', {})
                if not args and 'function' in tc:
                    try:
                        args = json.loads(tc['function'].get('arguments', '{}'))
                    except:
                        pass
                
                if tool_name in ['default_api:write_to_file', 'write_to_file']:
                    target_file = args.get('TargetFile')
                    if isinstance(target_file, str):
                        target_file = target_file.strip('"').encode('utf-8').decode('unicode_escape')
                        
                    if target_file and target_file.endswith('.dart') and 'pakcook_ai' in target_file:
                        content = args.get('CodeContent', '')
                        if isinstance(content, str):
                            if content.startswith('"') and content.endswith('"'):
                                try:
                                    content = json.loads(content)
                                except:
                                    content = content.strip('"').encode('utf-8').decode('unicode_escape')
                            else:
                                try:
                                    content = content.encode('utf-8').decode('unicode_escape')
                                except:
                                    pass
                        files_state[target_file] = content
                        
                elif tool_name in ['default_api:replace_file_content', 'replace_file_content']:
                    target_file = args.get('TargetFile')
                    if isinstance(target_file, str):
                        target_file = target_file.strip('"').encode('utf-8').decode('unicode_escape')
                        
                    if target_file and target_file in files_state:
                        target_content = args.get('TargetContent', '')
                        replacement = args.get('ReplacementContent', '')
                        allow_mult = args.get('AllowMultiple', False)
                        
                        if isinstance(target_content, str):
                            if target_content.startswith('"') and target_content.endswith('"'):
                                try:
                                    target_content = json.loads(target_content)
                                except:
                                    target_content = target_content.strip('"').encode('utf-8').decode('unicode_escape')
                        if isinstance(replacement, str):
                            if replacement.startswith('"') and replacement.endswith('"'):
                                try:
                                    replacement = json.loads(replacement)
                                except:
                                    replacement = replacement.strip('"').encode('utf-8').decode('unicode_escape')
                            
                        files_state[target_file] = apply_replacement(files_state[target_file], target_content, replacement, allow_mult)
                        
                elif tool_name in ['default_api:multi_replace_file_content', 'multi_replace_file_content']:
                    target_file = args.get('TargetFile')
                    if isinstance(target_file, str):
                        target_file = target_file.strip('"').encode('utf-8').decode('unicode_escape')
                        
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
                                if target_content.startswith('"') and target_content.endswith('"'):
                                    try:
                                        target_content = json.loads(target_content)
                                    except:
                                        target_content = target_content.strip('"').encode('utf-8').decode('unicode_escape')
                            if isinstance(replacement, str):
                                if replacement.startswith('"') and replacement.endswith('"'):
                                    try:
                                        replacement = json.loads(replacement)
                                    except:
                                        replacement = replacement.strip('"').encode('utf-8').decode('unicode_escape')
                                
                            files_state[target_file] = apply_replacement(files_state[target_file], target_content, replacement, allow_mult)

for file_path, content in files_state.items():
    print(f'Restoring {os.path.basename(file_path)} with length {len(content)}')
    # Ensure Windows paths are properly formatted for outputting
    if 'c:\\' in file_path.lower():
        clean_path = file_path
    else:
        clean_path = os.path.join(r'C:\projects\PakCook-AI\pakcook_ai', file_path.split('pakcook_ai\\')[-1])
        
    os.makedirs(os.path.dirname(clean_path), exist_ok=True)
    with open(clean_path, 'w', encoding='utf-8') as f:
        f.write(content)
