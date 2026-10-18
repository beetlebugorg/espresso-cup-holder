#!/usr/bin/env python3
"""Makes stl/silvia_cup_holder_cup.3mf for Cura from the two STL files of the cup piece.

The 3MF has one group with two objects:
  1. The cup piece (silvia_cup_holder_cup.stl), with one outer wall line.
  2. The core (silvia_cup_holder_core.stl): the inside of the cup piece, from
     the bed up to the cradle floor. Cura uses it as a cutting mesh with no
     walls and no top or bottom skin, so it prints as open infill from top to
     bottom, and water drains through it. The infill pattern and density come
     from the infill settings that you select in Cura.

Export the two STL files from silvia_cup_holder.scad into stl/ first (part = "cup"
and part = "core"). Then run from the top folder: python3 make_3mf.py
"""
import zipfile

# Per-object settings of the cup piece: one outer wall line
CUP_SETTINGS = {
    "wall_line_count": "1",
}

# Per-object settings of the core (Cura setting keys)
CORE_SETTINGS = {
    "cutting_mesh": "True",
    "wall_line_count": "0",
    "top_layers": "0",
    "bottom_layers": "0",
    "initial_bottom_layers": "0",
    "top_thickness": "0",
    "bottom_thickness": "0",
    "roofing_layer_count": "0",
    "flooring_layer_count": "0",
}
# The core has no infill pattern or density of its own. It uses the infill
# settings that you select in Cura (the print settings panel).


def read_stl(path):
    """Vertices and triangles of an ASCII STL, with shared vertices merged."""
    index, verts, tris, cur = {}, [], [], []
    with open(path) as f:
        for line in f:
            line = line.strip()
            if not line.startswith("vertex"):
                continue
            key = tuple(line.split()[1:4])
            if key not in index:
                index[key] = len(verts)
                verts.append(key)
            cur.append(index[key])
            if len(cur) == 3:
                if len(set(cur)) == 3:
                    tris.append(cur)
                cur = []
    return verts, tris


def mesh_xml(oid, name, path, settings=None):
    verts, tris = read_stl(path)
    out = ['  <object id="%d" name="%s" type="model">' % (oid, name)]
    if settings:
        out.append("   <metadatagroup>")
        for k, v in settings.items():
            out.append('    <metadata name="cura:%s" preserve="1" type="xs:string">%s</metadata>' % (k, v))
        out.append("   </metadatagroup>")
    out.append("   <mesh>\n    <vertices>")
    out += ['     <vertex x="%s" y="%s" z="%s" />' % v for v in verts]
    out.append("    </vertices>\n    <triangles>")
    out += ['     <triangle v1="%d" v2="%d" v3="%d" />' % tuple(t) for t in tris]
    out.append("    </triangles>\n   </mesh>\n  </object>")
    return "\n".join(out)


def main():
    model = "\n".join([
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">',
        " <resources>",
        mesh_xml(1, "cup", "stl/silvia_cup_holder_cup.stl", CUP_SETTINGS),
        mesh_xml(2, "core", "stl/silvia_cup_holder_core.stl", CORE_SETTINGS),
        '  <object id="3" name="cup_with_core" type="model">',
        "   <components>",
        '    <component objectid="1" />',
        '    <component objectid="2" />',
        "   </components>",
        "  </object>",
        " </resources>",
        " <build>",
        '  <item objectid="3" />',
        " </build>",
        "</model>",
    ])
    content_types = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml" />'
        '<Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml" />'
        "</Types>")
    rels = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Target="/3D/3dmodel.model" Id="rel0" '
        'Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel" />'
        "</Relationships>")
    with zipfile.ZipFile("stl/silvia_cup_holder_cup.3mf", "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", content_types)
        z.writestr("_rels/.rels", rels)
        z.writestr("3D/3dmodel.model", model)
    print("stl/silvia_cup_holder_cup.3mf")


if __name__ == "__main__":
    main()
