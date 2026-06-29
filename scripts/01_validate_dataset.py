from pathlib import Path
import pandas as pd
from emotion_meta_ml.validate import validate_effect_size_table

DATA = Path('data/processed/emotion_word_meta_effect_sizes.csv')
df = pd.read_csv(DATA)
validate_effect_size_table(df)
print(f'Validated {len(df)} effect-size rows from {df.study_id.nunique()} studies.')
