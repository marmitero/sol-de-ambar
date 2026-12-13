"""Run from repository root with the licensed Unity package."""
from pathlib import Path
import sys, tarfile, subprocess, shutil
package=Path(sys.argv[1])
raw=Path("raw")
raw.mkdir(exist_ok=True)
with tarfile.open(package) as tar:
    for member in tar:
        if not member.name.endswith("/pathname"):continue
        name=Path(tar.extractfile(member).read().decode().strip()).name
        if name.startswith("SK_") and name.endswith(".fbx"):
            output=raw/name
        elif name.startswith("T_Starter_") and name.endswith("ColorMap.png"):
            output=Path("game")/name
        else:continue
        output.write_bytes(tar.extractfile(member.name[:-8]+"asset").read())
for i in range(1,5):
    assert Path(f"game/T_Starter_0{i}ColorMap.png").is_file()
for args in [["-P","build.py"],["hero.blend","-P","anim.py"]]:
    subprocess.run(["blender","-b","--python-exit-code","1",*args],check=True)
Path("game/hero.glb").replace("base.glb")
subprocess.run([sys.executable,"fix.py","base.glb","game/hero.glb"],check=True)
