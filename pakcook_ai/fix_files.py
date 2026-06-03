import os
import ast

def fix_files(directory):
    for root, dirs, files in os.walk(directory):
        for file in files:
            if file.endswith('.dart'):
                filepath = os.path.join(root, file)
                with open(filepath, 'r', encoding='utf-8') as f:
                    content = f.read()
                
                s_content = content.strip()
                if s_content.startswith('"') and s_content.endswith('"') and '\\n' in s_content:
                    try:
                        decoded = ast.literal_eval(s_content)
                        if isinstance(decoded, str):
                            with open(filepath, 'w', encoding='utf-8') as f:
                                f.write(decoded)
                            print(f'Fixed {filepath}')
                    except Exception as e:
                        print(f'Failed to fix {filepath}: {e}')

if __name__ == '__main__':
    fix_files(r'c:\projects\PakCook-AI\pakcook_ai\lib')
