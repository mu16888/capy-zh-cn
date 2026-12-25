import json, os

base = os.path.dirname(os.path.abspath(__file__))
root = os.path.dirname(base)
tpl = open(os.path.join(base, 'translator-template.js'), encoding='utf-8').read()
d = json.load(open(os.path.join(base, 'dict.json'), encoding='utf-8'))
blob = json.dumps(d, ensure_ascii=False, separators=(',', ':'))
out = tpl.replace('/*__DICT__*/', blob)
out_path = os.path.join(root, 'capy-zh-cn.js')
open(out_path, 'w', encoding='utf-8', newline='\n').write(out)
print('wrote', out_path, len(out), 'bytes,', len(d), 'entries')
