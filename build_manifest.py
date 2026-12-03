"""Собирает папку для загрузки на хостинг: files/*.dff|*.txd + manifest.json.
Запуск: python build_manifest.py <папка с машинами> <выходная папка> [версия]
"""
import hashlib, json, os, shutil, sys

src, out = sys.argv[1], sys.argv[2]
version = sys.argv[3] if len(sys.argv) > 3 else "1"
os.makedirs(os.path.join(out, "files"), exist_ok=True)
files, seen = [], {}
for root, _, names in os.walk(src):
    for n in sorted(names):
        if not n.lower().endswith((".dff", ".txd")):
            continue
        key = n.lower()
        if key in seen:
            sys.exit(f"Дубликат {n}: {seen[key]} и {root}")
        if len(n) > 23:
            sys.exit(f"Слишком длинное имя для gta3.img: {n}")
        seen[key] = root
        p = os.path.join(root, n)
        data = open(p, "rb").read()
        shutil.copyfile(p, os.path.join(out, "files", key))
        files.append({"name": key, "path": "files/" + key, "size": len(data),
                      "sha256": hashlib.sha256(data).hexdigest()})
json.dump({"version": version, "files": files}, open(os.path.join(out, "manifest.json"), "w"), indent=1)
print(f"Готово: {len(files)} файлов, {sum(f['size'] for f in files)/1e6:.1f} МБ")
