import subprocess
import sys

for script in [
    'scripts/01_validate_dataset.py',
    'scripts/02_descriptive_stats.py',
    'scripts/03_build_ml_features.py',
    'scripts/04_ml_baseline_predict_effects.py',
    'scripts/05_make_figures.py',
]:
    print(f'Running {script}...')
    subprocess.check_call([sys.executable, script])
