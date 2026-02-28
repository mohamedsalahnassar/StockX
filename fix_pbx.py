import os

pbx_path = "/Users/mohamednassar/Documents/Xcode-Projects/StockX/StockX.xcodeproj/project.pbxproj"

with open(pbx_path, "r") as f:
    lines = f.readlines()

new_lines = []
skip_next = False
for line in lines:
    # Remove old junk
    if "INFOPLIST_FILE" in line and "StockX/Info.plist" in line:
        continue
    
    # Restore generation
    if "GENERATE_INFOPLIST_FILE = NO;" in line:
        line = line.replace("NO", "YES")
        
    # If we already injected INFOPLIST_KEY_CFBundleURLTypes on a previous run, strip it.
    if "INFOPLIST_KEY_CFBundleURLTypes" in line:
        skip_next = True
        continue
    if skip_next:
        if ");" in line: # simplistic drop block
            skip_next = False
        continue

    new_lines.append(line)
    
    if "GENERATE_INFOPLIST_FILE = YES;" in line:
        new_lines.append('\t\t\t\tINFOPLIST_KEY_CFBundleURLTypes = (\n')
        new_lines.append('\t\t\t\t\t{\n')
        new_lines.append('\t\t\t\t\t\tCFBundleURLSchemes = (\n')
        new_lines.append('\t\t\t\t\t\t\tstockx,\n')
        new_lines.append('\t\t\t\t\t\t);\n')
        new_lines.append('\t\t\t\t\t},\n')
        new_lines.append('\t\t\t\t);\n')


with open(pbx_path, "w") as f:
    for line in new_lines:
        f.write(line)

print("Project fixed.")
