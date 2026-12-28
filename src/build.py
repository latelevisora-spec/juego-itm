import base64,os,shutil
B="vendor/"
def leer(p):return open(p,encoding="utf-8").read().replace("</script","<\\/script")
logo="data:image/png;base64,"+base64.b64encode(open("assets/logo-itm-horizontal-blanco.png","rb").read()).decode()
s=open("src.html",encoding="utf-8").read()
s=s.replace("__SUPABASE__",leer(B+"supabase.js")).replace("__QRLIB__",leer(B+"qrcode.js")).replace("__CARTAS_ICON__",open("cartas_icon.js",encoding="utf-8").read()).replace("__LOGO__",logo)
a=open("admin_src.html",encoding="utf-8").read()
a=a.replace("__SUPABASE__",leer(B+"supabase.js")).replace("__XLSX__",leer(B+"xlsx.mini.min.js")).replace("__LOGO__",logo)
for t in (s,a):
    for k in ["__SUPABASE__","__QRLIB__","__CARTAS_ICON__","__LOGO__","__XLSX__"]: assert k not in t,k
os.makedirs("../admin",exist_ok=True)
open("../index.html","w",encoding="utf-8").write(s)
open("../admin/index.html","w",encoding="utf-8").write(a)
print("ok",len(s),len(a))
