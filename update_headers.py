import os
import subprocess
import re

def get_git_creation_date(filepath):
    try:
        cmd = f'git log --diff-filter=A --format=%cd --date=format:"%d/%m/%Y" -- "{filepath}"'
        output = subprocess.check_output(cmd, shell=True).decode('utf-8').strip()
        lines = output.splitlines()
        if lines:
            return lines[-1]
    except:
        pass
    return "28/02/2026"

def update_header(filepath):
    with open(filepath, 'r') as f:
        content = f.read()

    # Find where the imports or code actually start (after initial comments)
    # The standard Xcode header is usually the first 7-10 lines starting with //
    
    lines = content.splitlines()
    body_start_idx = 0
    for i, line in enumerate(lines):
        if not line.startswith('//') and line.strip() != '':
            body_start_idx = i
            break
            
    # Some files might just be empty or have no header.
    # We will strip all leading empty lines and comment lines until the code begins.
    code_lines = lines[body_start_idx:]
    
    filename = os.path.basename(filepath)
    creation_date = get_git_creation_date(filepath)
    
    # Check if the folder is under a StockX* module instead of just StockX
    # We can just put "StockX" as the project name everywhere as per prompt requirement
    
    header = f"//\n//  {filename}\n//  StockX\n//\n//  Created by Mohamed Nassar on {creation_date}.\n//\n\n"
    
    new_content = header + '\n'.join(code_lines)
    
    # Just to be safe, avoid rewriting if it already matches
    if content == new_content:
        return
        
    with open(filepath, 'w') as f:
        f.write(new_content)
        
    print(f"Updated {filename} with date {creation_date}")

def main():
    skip_dirs = ['.git', 'DerivedData', '.build', 'build']
    for root, dirs, files in os.walk('.'):
        dirs[:] = [d for d in dirs if d not in skip_dirs]
        for file in files:
            if file.endswith('.swift'):
                update_header(os.path.join(root, file))

if __name__ == '__main__':
    main()
