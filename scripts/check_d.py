#!/usr/bin/env python3
"""成员D自检脚本：在没有 DevEco Studio 的情况下，先把「编译期一定会报」的错挡掉。

检查项：
  1. import 的相对路径是否存在（含 .ets / index.ets 补全）
  2. 每个 @Entry 页面是否都注册在 main_pages.json
  3. RouterUtil.push('xxx') 的目标是否注册
  4. AppTheme.XXX 引用的常量是否在 AppTheme.ets 中定义（防手写拼错）
  5. @StorageLink('key') 的 key 是否有写入方（防止改完不刷新）
  6. 硬编码色值统计（视觉规范：只允许在 AppTheme.ets 中出现 #RRGGBB）

用法：python3 scripts/check_d.py
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ETS = ROOT / "entry" / "src" / "main" / "ets"
PAGES_JSON = ROOT / "entry" / "src" / "main" / "resources" / "base" / "profile" / "main_pages.json"

errors = []
warns = []


def read(path):
    return path.read_text(encoding="utf-8", errors="ignore")


def ets_files():
    return sorted(p for p in ETS.rglob("*.ets"))


IMPORT_RE = re.compile(r"import\s+(?:\{[^}]*\}|\w+)\s+from\s+['\"]([^'\"]+)['\"]")


def check_imports(files):
    for path in files:
        for target in IMPORT_RE.findall(read(path)):
            if not target.startswith("."):
                continue
            base = (path.parent / target).resolve()
            cands = [base, Path(str(base) + ".ets"), Path(str(base) + ".ts"),
                     base / "index.ets", base / "Index.ets"]
            if not any(c.exists() for c in cands):
                errors.append(f"{path.relative_to(ROOT)}: import 路径不存在 -> {target}")


def check_pages(files):
    try:
        pages = set(json.loads(read(PAGES_JSON)).get("src", []))
    except Exception as exc:  # noqa: BLE001
        errors.append(f"main_pages.json 解析失败: {exc}")
        return set()
    for path in files:
        body = read(path)
        if "@Entry" not in body:
            continue
        rel = path.relative_to(ETS).as_posix()
        rel = rel.rsplit(".", 1)[0]
        if rel not in pages:
            errors.append(f"{path.relative_to(ROOT)}: @Entry 页面未注册到 main_pages.json -> {rel}")
    return pages


ROUTE_RE = re.compile(r"RouterUtil\.(?:push|replace)\(\s*['\"]([^'\"]+)['\"]")


def check_routes(files, pages):
    if not pages:
        return
    for path in files:
        for target in ROUTE_RE.findall(read(path)):
            if target not in pages:
                errors.append(f"{path.relative_to(ROOT)}: 路由目标未注册 -> {target}")


THEME_DEF_RE = re.compile(r"static\s+readonly\s+(\w+)\s*:")
THEME_USE_RE = re.compile(r"\bAppTheme\.(\w+)")


def check_theme(files):
    theme_file = ETS / "common" / "theme" / "AppTheme.ets"
    if not theme_file.exists():
        errors.append("缺少 common/theme/AppTheme.ets")
        return
    defined = set(THEME_DEF_RE.findall(read(theme_file)))
    for path in files:
        if path == theme_file:
            continue
        for name in THEME_USE_RE.findall(read(path)):
            if name not in defined:
                errors.append(f"{path.relative_to(ROOT)}: AppTheme.{name} 未定义")


STORAGE_ANY_RE = re.compile(r"@Storage(?:Link|Prop)\w*\(\s*['\"](\w+)['\"]")
WRITER_RE = re.compile(r"(?:setOrCreate|persistProp)\s*(?:<[^>]*>)?\(\s*['\"](\w+)['\"]")
WRITER_CONST_RE = re.compile(r"(?:setOrCreate|persistProp)\s*(?:<[^>]*>)?\(\s*([A-Za-z_][\w.]*)\b")
CONST_RE = re.compile(r"(?:const|readonly)\s+([A-Za-z_]\w*)\s*(?::\s*string)?\s*=\s*['\"](\w+)['\"]")


def check_storage(files):
    bodies = {p: read(p) for p in files}
    # 常量名 -> key 字面量，用于识别 AppStorage.setOrCreate(AppConstants.CART_KEY, ...) 这类写法
    const_map = {}
    for body in bodies.values():
        for name, value in CONST_RE.findall(body):
            const_map[name] = value

    written = set()
    for body in bodies.values():
        written.update(WRITER_RE.findall(body))
        for name in WRITER_CONST_RE.findall(body):
            short = name.split(".")[-1]
            if short in const_map:
                written.add(const_map[short])

    keys = {}
    for path, body in bodies.items():
        for key in STORAGE_ANY_RE.findall(body):
            keys.setdefault(key, set()).add(path)
    for key, users in keys.items():
        if key not in written and len(users) < 2:
            warns.append(f"@StorageLink('{key}') 只出现在 "
                         f"{next(iter(users)).relative_to(ROOT)}，且没有 setOrCreate/persistProp 写入方")


HEX_RE = re.compile(r"'(#[0-9A-Fa-f]{3,8})'")


def check_hardcoded_colors(files):
    theme_file = ETS / "common" / "theme" / "AppTheme.ets"
    total = 0
    detail = []
    for path in files:
        if path == theme_file:
            continue
        hits = HEX_RE.findall(read(path))
        if hits:
            total += len(hits)
            detail.append(f"    {path.relative_to(ROOT)}: {len(hits)} 处 {sorted(set(hits))}")
    if total:
        warns.append(f"硬编码色值共 {total} 处（规范要求只引用 AppTheme）\n" + "\n".join(detail))


def main():
    files = ets_files()
    if not files:
        print("[check_d] 没有找到 .ets 文件，请确认在工程根目录运行")
        return 1
    check_imports(files)
    pages = check_pages(files)
    check_routes(files, pages)
    check_theme(files)
    check_storage(files)
    check_hardcoded_colors(files)

    entries = sum(1 for p in files if "@Entry" in read(p))
    print(f"[check_d] 扫描 {len(files)} 个 .ets 文件，{entries} 个页面，"
          f"{len(pages)} 个已注册路由")

    for w in warns:
        print(f"[warn]  {w}")
    if errors:
        for e in errors:
            print(f"[error] {e}")
        print(f"[check_d] 失败：{len(errors)} 个错误，{len(warns)} 个警告")
        return 1
    print(f"[check_d] 通过：0 个错误，{len(warns)} 个警告（警告不阻塞编译，仅供参考）")
    return 0


if __name__ == "__main__":
    sys.exit(main())
