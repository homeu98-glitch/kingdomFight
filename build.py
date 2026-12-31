# 建置：把 vendor/three.module.js 以 ES module 字串內嵌進 src3d.tpl，
# 同時輸出 index.html 同 src3d.html（單檔、file:// 可直開、無 CORS 問題）
import json
import pathlib

d = pathlib.Path(__file__).parent
tpl = (d / 'src3d.tpl').read_text(encoding='utf-8')
three = (d / 'vendor' / 'three.module.js').read_text(encoding='utf-8')
src = json.dumps(three, ensure_ascii=False).replace('</', '<\\/')
out = tpl.replace('//__THREE_MODULE__', src, 1)
assert '__THREE_MODULE__' not in out, 'placeholder not replaced'
for name in ('index.html', 'src3d.html'):
    (d / name).write_text(out, encoding='utf-8')
    print('wrote', name, len(out.encode('utf-8')), 'bytes')
