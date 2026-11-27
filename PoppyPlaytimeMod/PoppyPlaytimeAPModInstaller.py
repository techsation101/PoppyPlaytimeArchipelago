from pathlib import Path
import shutil

startLocation = Path(__file__).resolve().parent
pathToPoppy = Path(input("Insert the path to Poppy Playtime here: "))
pathToPoppy.mkdir(parents=True, exist_ok=True)

for file in startLocation.iterdir():
    if file.name == "PoppyPlaytimeAPModInstaller.py":
        continue
        
    if file.name == "CH1 Mod":
        pathToPoppyMods = pathToPoppy / "WindowsNoEditor/Poppy_Playtime/Binaries/Win64"
        pathToPoppyMods.mkdir(parents=True, exist_ok=True)
        
        for file in file.iterdir():
            destination = pathToPoppyMods / file.name
            
            if file.is_dir():
                shutil.copytree(file, destination, dirs_exist_ok=True)
            else:
                shutil.copy2(file, destination)