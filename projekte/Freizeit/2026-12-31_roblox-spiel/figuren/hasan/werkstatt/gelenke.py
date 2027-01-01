"""Gelenke der Figur: Name des unsichtbaren Kerns, Motor6D, Elternteil, Drehpunkt (Studs, glTF-Achsen).

Die ersten sechs heißen und liegen wie bei Choco-Alan, damit MonsterPosen und der Jumpscare unverändert passen.
Die übrigen bewegt `src/shared/HasanPosen.luau`. Ohne dieses Modul bleiben sie einfach in Ruhelage.
"""
from glieder import P
from kopf import KIEFER

KERNE = [
    # Kern, Gelenk, Eltern, Drehpunkt, Mitte und Größe des unsichtbaren Bauteils
    ("Torso", "RootJoint", "HumanoidRootPart", (0, 3.55, 0), (0, 4.9, -0.1), (1.1, 1.9, 0.8)),
    ("Head", "Neck", "Torso", (0, 6.12, 0.12), (0, 6.97, 0.1), (1, 1.5, 1)),
    ("LeftArm", "Left Shoulder", "Torso", P["SchulterL"], None, None),
    ("RightArm", "Right Shoulder", "Torso", P["SchulterR"], None, None),
    ("LeftLeg", "Left Hip", "Torso", P["HuefteL"], None, None),
    ("RightLeg", "Right Hip", "Torso", P["HuefteR"], None, None),
    ("Jaw", "Jaw", "Head", KIEFER, None, None),
    ("LeftForearm", "Left Elbow", "LeftArm", P["EllbogenL"], None, None),
    ("LeftHand", "Left Elbow 2", "LeftForearm", P["Ellbogen2L"], None, None),
    ("RightForearm", "Right Elbow", "RightArm", P["EllbogenR"], None, None),
    ("LeftShin", "Left Knee", "LeftLeg", P["KnieL"], None, None),
    ("RightShin", "Right Knee", "RightLeg", P["KnieR"], None, None),
    ("LeftFoot", "Left Ankle", "LeftShin", P["KnoechelL"], None, None),
    ("RightFoot", "Right Ankle", "RightShin", P["KnoechelR"], None, None),
    ("Coat", "Coat", "Torso", (0, 4.2, -0.2), None, None),
]
TEILE = dict(Kopf="Head", Glut="Head", Kiefer="Jaw", Rumpf="Torso", Trophaeen="Torso", Schoesse="Coat", ArmL1="LeftArm", ArmL2="LeftForearm", ArmL3="LeftHand", ArmR1="RightArm", ArmR2="RightForearm", BeinL1="LeftLeg", BeinL2="LeftShin", BeinR1="RightLeg", BeinR2="RightShin", FussL="LeftFoot", FussR="RightFoot")
