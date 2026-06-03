import os

def robust_decode(filepath):
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read().strip()
        
        if content.startswith('"') and '\\n' in content:
            c = content[1:]
            if c.endswith('"'):
                c = c[:-1]
            c = c.replace('\\n', '\n')
            c = c.replace('\\"', '"')
            c = c.replace('\\\'', "'")
            
            with open(filepath, 'w', encoding='utf-8') as f:
                f.write(c)
            print(f"Manually decoded {filepath}")
    except Exception as e:
        print(f"Error on {filepath}: {e}")

if __name__ == '__main__':
    for root, dirs, files in os.walk(r'c:\projects\PakCook-AI\pakcook_ai\lib'):
        for file in files:
            if file.endswith('.dart'):
                robust_decode(os.path.join(root, file))
