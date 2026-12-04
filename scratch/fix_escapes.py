import re

with open('scratch/update_jsp_views.js', 'r', encoding='utf-8') as f:
    content = f.read()

# Replace any unescaped ${ with \${
# We can find occurrences of (not preceded by \) followed by ${
fixed = re.sub(r'(?<!\\)\$\{', r'\\${', content)

with open('scratch/update_jsp_views.js', 'w', encoding='utf-8') as f:
    f.write(fixed)

print("Fixed update_jsp_views.js")
