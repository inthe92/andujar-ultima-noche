# Notas de cambios

Cada archivo documenta un cambio. El nombre empieza por la fecha y termina con el tema. Así dos personas pueden escribir a la vez sin editar un índice común. Usa la [plantilla](PLANTILLA.md) para añadir una nota nueva.

## Al retomar el proyecto

1. Comprueba tu rama con `git status -sb`. Consulta las notas recientes con `git log -10 --oneline -- docs/cambios`.
2. Lee las notas que afecten a tu trabajo. Una nota puede describir cambios de otra rama. Si indica un commit, comprueba dónde está con `git branch -a --contains <commit>`.
3. Revisa los archivos afectados antes de combinar cambios, sobre todo las escenas editadas a mano y el formato de guardado.

Las primeras notas reconstruyen el trabajo del 21 de diciembre de 2026 a partir del historial. Las nuevas acompañan a su implementación. Para encontrar el commit que añadió una nota, usa `git log --diff-filter=A --oneline -- docs/cambios/nombre.md`.
