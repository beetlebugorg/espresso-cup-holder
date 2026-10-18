"""Makes silvia_cup_holder.FCStd, the parametric FreeCAD model of the cup holder.

Run it as a macro in FreeCAD, or from a shell:
    freecadcmd -c "exec(open('/home/jcollins/Projects/rancillio/freecad/make_document.py').read())"

FreeCAD must find silvia_cup_holder_fc.py when it opens the document. Link
this folder into the FreeCAD Mod folder once:
    ln -s /home/jcollins/Projects/rancillio/freecad ~/.local/share/FreeCAD/v1-1/Mod/SilviaCupHolder
"""
import os
import sys

here = "/home/jcollins/Projects/rancillio/freecad"
if here not in sys.path:
    sys.path.insert(0, here)
import silvia_cup_holder_fc as holder

import FreeCAD as App

path = os.path.join(here, "silvia_cup_holder.FCStd")
for name, doc in list(App.listDocuments().items()):
    if doc.FileName == path:
        App.closeDocument(name)
doc = holder.make_document(path)
if App.GuiUp:
    import FreeCADGui as Gui
    Gui.activeDocument().activeView().viewIsometric()
    Gui.SendMsgToActiveView("ViewFit")
    doc.save()
print("silvia_cup_holder.FCStd")
