# 建置：把 vendor/three.module.js 以 ES module 字串內嵌進 src3d.tpl，
# supabase-js UMD 以經典 script 內嵌（掛 window.supabase），
# 同時輸出 index.html 同 src3d.html（單檔、file:// 可直開、無 CORS 問題）
import json
import datetime
import pathlib

d = pathlib.Path(__file__).parent
build_id = datetime.datetime.now().strftime('%Y%m%d%H%M%S')
tpl = (d / 'src3d.tpl').read_text(encoding='utf-8').replace('content="__BUILD_ID__"', 'content="' + build_id + '"')
three = (d / 'vendor' / 'three.module.js').read_text(encoding='utf-8')
src = json.dumps(three, ensure_ascii=False).replace('</', '<\\/')
out = tpl.replace('//__THREE_MODULE__', src, 1)
assert '__THREE_MODULE__' not in out, 'placeholder not replaced'

# supabase UMD 要直接執行：用 raw JS（只做 </script> 逃逸），唔好 json.dumps（會變純字串）
# 仲要 patch webpack「automatic publicPath」：inline script + file:// 下 currentScript.src 唔係 http，
# runtime 會 throw；改成預設 '/'（broadcast/presence 走 WebSocket，唔依賴 publicPath chunk）
supa = (d / 'vendor' / 'supabase.umd.js').read_text(encoding='utf-8')
PP = 'if(!e)throw new Error("Automatic publicPath is not supported in this browser");'
assert PP in supa, 'publicPath throw not found in UMD'
supa = supa.replace(PP, 'if(!e)e="/";', 1)
assert 'Automatic publicPath' not in supa
assert '//__SUPA_UMD__' in tpl, 'supa placeholder missing in template'
supa_raw = supa.replace('</', '<\\/')
out = out.replace('//__SUPA_UMD__', supa_raw, 1)
assert '__SUPA_UMD__' not in out and '!function(e,t)' in out[:200000], 'supa inline failed'
assert 'content="__BUILD_ID__"' not in out, 'build id placeholder missing'

for name in ('index.html', 'src3d.html'):
    (d / name).write_text(out, encoding='utf-8')
    print('wrote', name, len(out.encode('utf-8')), 'bytes')
