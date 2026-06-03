import json
import os

transcript_path = r'C:\Users\YOusuf Traders\.gemini\antigravity\brain\94fd8865-3722-41e9-9035-2179fa95cdbd\.system_generated\logs\transcript.jsonl'
files_state = {}

def apply_replacement(content, target, replacement, allow_multiple=False):
    if target not in content:
        print(f"Warning: target not found!")
        return content
    if allow_multiple:
        return content.replace(target, replacement)
    else:
        if content.count(target) > 1:
            print(f"Warning: multiple targets found but allow_multiple is false")
        return content.replace(target, replacement, 1)

with open(transcript_path, 'r', encoding='utf-8') as f:
    for line_num, line in enumerate(f):
        try:
            step = json.loads(line)
        except:
            continue
        
        if 'tool_calls' in step and step['tool_calls']:
            for tc in step['tool_calls']:
                # The format is {"name": "write_to_file", "args": {...}}
                tool_name = tc.get('name', '')
                if not tool_name:
                    # Also try the other schema format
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
                
                # Check for args encoded as strings
                if isinstance(args, str):
                    try:
                        args = json.loads(args)
                    except:
                        args = {}
                        
                # Some args might be string encoded internally.
                # Just get them.
                if tool_name == 'write_to_file':
                    target_file = args.get('TargetFile')
                    # Strip any potential quotes
                    if isinstance(target_file, str):
                        target_file = target_file.strip('"')
                        
                    if target_file and target_file.endswith('.dart') and 'pakcook_ai' in target_file:
                        content = args.get('CodeContent', '')
                        if isinstance(content, str):
                            content = content.strip('"')
                            # decode literal backslash n since json dumps strings twice sometimes
                            # but let's try direct assignment first, if it's already decoded json
                            content = content.encode('utf-8').decode('unicode_escape')
                        files_state[target_file] = content
                        
                elif tool_name == 'replace_file_content':
                    target_file = args.get('TargetFile')
                    if isinstance(target_file, str):
                        target_file = target_file.strip('"')
                        
                    if target_file and target_file in files_state:
                        target_content = args.get('TargetContent', '')
                        replacement = args.get('ReplacementContent', '')
                        allow_mult = args.get('AllowMultiple', False)
                        
                        if isinstance(target_content, str):
                            target_content = target_content.strip('"').encode('utf-8').decode('unicode_escape')
                        if isinstance(replacement, str):
                            replacement = replacement.strip('"').encode('utf-8').decode('unicode_escape')
                            
                        files_state[target_file] = apply_replacement(files_state[target_file], target_content, replacement, allow_mult)
                        
                elif tool_name == 'multi_replace_file_content':
                    target_file = args.get('TargetFile')
                    if isinstance(target_file, str):
                        target_file = target_file.strip('"')
                        
                    if target_file and target_file in files_state:
                        chunks = args.get('ReplacementChunks', [])
                        # Chunks might be json string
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
                                target_content = target_content.strip('"').encode('utf-8').decode('unicode_escape')
                            if isinstance(replacement, str):
                                replacement = replacement.strip('"').encode('utf-8').decode('unicode_escape')
                                
                            files_state[target_file] = apply_replacement(files_state[target_file], target_content, replacement, allow_mult)

# Now write out all files
for file_path, content in files_state.items():
    print(f"Restoring {file_path}")
    os.makedirs(os.path.dirname(file_path), exist_ok=True)
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)

print("Done restoring files.")
