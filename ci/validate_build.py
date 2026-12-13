#!/usr/bin/env python3
"""Static source/installer/Rojo tree validation. No network, no engine."""
import json
import re
from pathlib import Path
import sys
import xml.etree.ElementTree as ET
ROOT = Path(__file__).resolve().parents[1]
GROUPS = {"rs": ("src/shared", "ReplicatedStorage"), "ss": ("src/server", "ServerScriptService"), "sp": ("src/client", "StarterPlayer")}
SOURCE = {}
for key, (directory, service) in GROUPS.items():
    for p in sorted((ROOT / directory).glob("*.luau")):
        stem = p.name.removesuffix(".luau")
        cls = "Script" if stem.endswith(".server") else "LocalScript" if stem.endswith(".client") else "ModuleScript"
        name = stem.removesuffix(".server").removesuffix(".client")
        if (key, name) in SOURCE:
            raise ValueError("duplicate source name: " + name)
        SOURCE[key, name] = (cls, p.read_text(encoding="utf-8"))
installer = (ROOT / "tools/INSTALL_P10_ALPHA01.luau").read_text(encoding="utf-8")
entries = {}
pattern = r'\{parent = (\w+), class = "([^"]+)", name = "([^"]+)", source = \[(=*)\[\n([\s\S]*?)\]\4\]\},'
for m in re.finditer(pattern, installer):
    key, cls, name, _, source = m.groups()
    assert (key, name) not in entries, "duplicate installer entry"
    entries[key, name] = (cls, source)
assert SOURCE == entries, "installer does not match source exactly"
tree = json.loads((ROOT / "default.project.json").read_text())["tree"]
assert tree["$className"] == "DataModel"
assert tree["ReplicatedStorage"]["BreakReality"]["$path"] == "src/shared"
assert tree["ServerScriptService"]["BreakReality"]["$path"] == "src/server"
assert tree["StarterPlayer"]["StarterPlayerScripts"]["BreakReality"]["$path"] == "src/client"
assert tree["Workspace"]["$properties"] == {"StreamingEnabled": True, "StreamingMinRadius": 64, "StreamingTargetRadius": 256}
for (key, name), (cls, code) in SOURCE.items():
    for m in re.finditer(r'require\((script\.Parent|shared):WaitForChild\("([^"]+)"\)\)', code):
        group = key if m[1] == "script.Parent" else "rs"
        assert (group, m[2]) in SOURCE and SOURCE[group, m[2]][0] == "ModuleScript", f"{name}: unresolved module {m[2]}"
print(f"Static mapping/installer validation: {len(SOURCE)} source files.")
if len(sys.argv) == 2:
    xml = ET.parse(sys.argv[1]).getroot()
    def name(item):
        prop = item.find("Properties/string[@name='Name']")
        return prop.text if prop is not None else None
    def child(item, wanted):
        matches = [i for i in item.findall("Item") if name(i) == wanted]
        assert len(matches) == 1, f"missing/duplicate {wanted}"
        return matches[0]
    ws = child(xml, "Workspace")
    assert ws.findtext("Properties/bool[@name='StreamingEnabled']") == "true", "Streaming disabled in build"
    for key, (_, service) in GROUPS.items():
        group = child(xml, service)
        if key == "sp":
            group = child(group, "StarterPlayerScripts")
        folder = child(group, "BreakReality")
        for (k, n), (cls, source) in SOURCE.items():
            if k != key:
                continue
            item = child(folder, n)
            assert item.attrib.get("class") == cls, f"wrong class: {n}"
            # Roblox XML serializers may emit either string or ProtectedString.
            nodes = item.findall("Properties/*[@name='Source']")
            assert len(nodes) == 1, f"missing/duplicate Source: {n}"
            node = nodes[0]
            assert node.tag in ("string", "ProtectedString"), f"unexpected Source type: {n}: {node.tag}"
            actual = node.text or ""
            assert actual.rstrip() == source.rstrip(), (
                f"wrong source: {n} (tag={node.tag}, embedded={len(actual)}, expected={len(source)})"
            )
    print("RBXLX structure and embedded source validated; not executed.")
