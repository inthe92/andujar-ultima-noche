from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
root=Path(__file__).resolve().parents[1]
with ZipFile(root/'revision/Ultima-noche.zip','w',compression=ZIP_DEFLATED) as z:
 for f in root.rglob('*'):
  rel=f.relative_to(root)
  if rel.parts[0] in ('web','sitio','.godot') or f.name=='.DS_Store' or not f.is_file() or f.suffix in ('.zip','.pyc'):continue
  z.write(f,Path('Andujar-Noche')/rel)
