import json
import os
import ast

transcript_path = r'C:\Users\YOusuf Traders\.gemini\antigravity\brain\94fd8865-3722-41e9-9035-2179fa95cdbd\.system_generated\logs\transcript.jsonl'
files_state = {}

def apply_replacement(content, target, replacement, allow_multiple=False):
    if target not in content:
        return content
    if allow_multiple:
        return content.replace(target, replacement)
    else:
        return content.replace(target, replacement, 1)

def unescape_code(content_str):
    if not isinstance(content_str, str):
        return content_str
        
    try:
        # Check if it starts and ends with double quotes
        if content_str.startswith('"') and content_str.endswith('"'):
            # The string might contain \' which is invalid JSON but valid Python.
            # Let's try ast.literal_eval since it's a python string literal format.
            try:
                return ast.literal_eval(content_str)
            except Exception:
                pass
                
            # Fallback: remove the outer quotes and decode unicode escapes
            c = content_str[1:-1]
            # Replace invalid \' with '
            c = c.replace("\\'", "'")
            return bytes(c, 'utf-8').decode('unicode_escape')
    except Exception:
        pass
        
    return content_str

with open(transcript_path, 'r', encoding='utf-8') as f:
    for line in f:
        try:
            step = json.loads(line)
        except:
            continue
            
        step_index = step.get('step_index', 0)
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
                    target_file = unescape_code(args.get('TargetFile'))
                    if target_file and target_file.endswith('.dart') and 'pakcook_ai' in target_file:
                        content = unescape_code(args.get('CodeContent', ''))
                        files_state[target_file] = content
                        
                elif tool_name in ['default_api:replace_file_content', 'replace_file_content']:
                    target_file = unescape_code(args.get('TargetFile'))
                    if target_file and target_file in files_state:
                        target_content = unescape_code(args.get('TargetContent', ''))
                        replacement = unescape_code(args.get('ReplacementContent', ''))
                        allow_mult = args.get('AllowMultiple', False)
                        files_state[target_file] = apply_replacement(files_state[target_file], target_content, replacement, allow_mult)
                        
                elif tool_name in ['default_api:multi_replace_file_content', 'multi_replace_file_content']:
                    target_file = unescape_code(args.get('TargetFile'))
                    if target_file and target_file in files_state:
                        chunks = args.get('ReplacementChunks', [])
                        if isinstance(chunks, str):
                            try:
                                chunks = json.loads(chunks)
                            except:
                                chunks = []
                        
                        for chunk in chunks:
                            target_content = unescape_code(chunk.get('TargetContent', ''))
                            replacement = unescape_code(chunk.get('ReplacementContent', ''))
                            allow_mult = chunk.get('AllowMultiple', False)
                            files_state[target_file] = apply_replacement(files_state[target_file], target_content, replacement, allow_mult)

for file_path, content in files_state.items():
    if not file_path: continue
    
    clean_path = file_path
    if 'c:\\' not in file_path.lower():
        clean_path = os.path.join(r'C:\projects\PakCook-AI\pakcook_ai', file_path.split('pakcook_ai\\')[-1] if 'pakcook_ai\\' in file_path else file_path)
    else:
        # replace any double backslashes
        clean_path = clean_path.replace('\\\\', '\\')
        
    os.makedirs(os.path.dirname(clean_path), exist_ok=True)
    with open(clean_path, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f'Restored {clean_path}')
