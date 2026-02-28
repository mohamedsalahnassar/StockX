import os
import sys

pbx_path = "/Users/mohamednassar/Documents/Xcode-Projects/StockX/StockX.xcodeproj/project.pbxproj"

with open(pbx_path, "r") as f:
    lines = f.readlines()

new_lines = []
for line in lines:
    if "IPHONEOS_DEPLOYMENT_TARGET" in line:
        line = line.replace("26.4", "18.0")
    
    # Also inject INFOPLIST_FILE where GENERATE_INFOPLIST_FILE is
    if "GENERATE_INFOPLIST_FILE = YES;" in line:
        new_lines.append(line)
        new_lines.append('\t\t\t\tINFOPLIST_FILE = StockX/Info.plist;\n')
        continue
        
    new_lines.append(line)

with open(pbx_path, "w") as f:
    for line in new_lines:
        f.write(line)

print("Successfully injected Info.plist and updated Deployment Target.")
