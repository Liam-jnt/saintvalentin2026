#!/usr/bin/env python3
"""Construit GooberGrab.rbxlx (fichier Roblox Studio) sans Rojo.

Usage : python3 build_place.py [chemin_de_sortie.rbxlx]
Puis : double-clic sur le fichier, ou Roblox Studio > File > Open.
"""
import itertools
import sys
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "src"
_ids = itertools.count(1)


def ref():
    return f"RBX{next(_ids):08X}"


def cdata(text):
    # "]]>" ne peut pas apparaître dans un bloc CDATA : on le coupe en deux blocs
    return "<![CDATA[" + text.replace("]]>", "]]]]><![CDATA[>") + "]]>"


def item(cls, name, children="", source=None):
    props = f'<string name="Name">{escape(name)}</string>'
    if source is not None:
        props += f'<ProtectedString name="Source">{cdata(source)}</ProtectedString>'
    return f'<Item class="{cls}" referent="{ref()}"><Properties>{props}</Properties>{children}</Item>'


def script_from_file(path):
    name = path.name
    if name.endswith(".server.luau"):
        return item("Script", name[: -len(".server.luau")], source=path.read_text(encoding="utf-8"))
    if name.endswith(".client.luau"):
        return item("LocalScript", name[: -len(".client.luau")], source=path.read_text(encoding="utf-8"))
    return item("ModuleScript", path.stem, source=path.read_text(encoding="utf-8"))


def folder(name, directory):
    kids = "".join(script_from_file(p) for p in sorted(directory.glob("*.luau")))
    return item("Folder", name, kids)


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "GooberGrab.rbxlx"
    body = "".join(
        [
            item("Workspace", "Workspace"),
            # Éclairage "Future" (le plus beau) : ne se règle pas par script
            '<Item class="Lighting" referent="' + ref() + '"><Properties>'
            '<string name="Name">Lighting</string>'
            '<token name="Technology">4</token>'
            '<bool name="GlobalShadows">true</bool>'
            "</Properties></Item>",
            item("ReplicatedStorage", "ReplicatedStorage", folder("Shared", SRC / "shared")),
            item("ServerScriptService", "ServerScriptService", folder("Server", SRC / "server")),
            item(
                "StarterPlayer",
                "StarterPlayer",
                item("StarterPlayerScripts", "StarterPlayerScripts", folder("Client", SRC / "client")),
            ),
        ]
    )
    xml = (
        '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" '
        'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
        'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">'
        + body
        + "</roblox>"
    )
    out.write_text(xml, encoding="utf-8")
    print(f"OK -> {out}")


if __name__ == "__main__":
    main()
