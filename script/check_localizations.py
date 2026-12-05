#!/usr/bin/env python3
from pathlib import Path
import re
root=Path(__file__).resolve().parents[1]
# Swift string scanner preserves nested interpolation expressions.
def strings(text):
 i=0
 while i<len(text):
  if text[i]!='"': i+=1; continue
  start=i;i+=1
  while i<len(text):
   if text[i]=='\\':
    if i+1<len(text) and text[i+1]=='(':
     depth=1;i+=2
     while i<len(text) and depth:
      if text[i]=='"':
       i+=1
       while i<len(text):
        if text[i]=='\\':i+=2
        elif text[i]=='"':i+=1;break
        else:i+=1
      elif text[i]=='(':depth+=1;i+=1
      elif text[i]==')':depth-=1;i+=1
      else:i+=1
    else:i+=2
   elif text[i]=='"':i+=1;yield start,i,text[start:i];break
   else:i+=1

def key(literal):
 text=literal[1:-1];out='';i=0
 while i<len(text):
  if text[i:i+2]=='\\(':
   depth=1;i+=2
   while i<len(text) and depth:
    if text[i]=='"':
     i+=1
     while i<len(text):
      if text[i]=='\\':i+=2
      elif text[i]=='"':i+=1;break
      else:i+=1
    elif text[i]=='(':depth+=1;i+=1
    elif text[i]==')':depth-=1;i+=1
    else:i+=1
   out+='%@'
  elif text[i]=='\\' and i+1<len(text):
   out+= {'n':'\n','t':'\t','r':'\r','"':'"','\\':'\\'}.get(text[i+1],text[i+1]);i+=2
  else:out+=text[i];i+=1
 return out

import json
catalogs={}
for language in ["es", "en"]:
    entries={}
    for line in (root/f"Sources/BaelCore/Resources/{language}.lproj/Localizable.strings").read_text().splitlines():
        if not line.startswith('"'): continue
        k,v=line.rstrip(';').split(' = ',1)
        k,v=json.loads(k),json.loads(v)
        assert k not in entries, f"Duplicate key: {k}"
        assert k.count('%@')==v.count('%@'), f"Placeholder mismatch: {k}"
        entries[k]=v
    catalogs[language]=entries
assert catalogs['es'].keys()==catalogs['en'].keys(), 'Catalogs must have the same keys'
missing=set()
for p in (root/'Sources').rglob('*.swift'):
    source=p.read_text()
    for a,b,literal in strings(source):
        before=source[max(0,a-130):a]
        if before.endswith('BaelError.invalid(') or before.endswith('L10n.text(') or re.search(r'(?:self\.|model\.)?(status|error)\s*(?:: LocalizedMessage)?\s*=\s*$',before):
            value=key(literal)
            if value and value not in catalogs['en']: missing.add(value)
assert not missing, f"Missing messages: {sorted(missing)}"
print(f"Validated {len(catalogs['en'])} messages in Spanish and English, with matching placeholders.")
