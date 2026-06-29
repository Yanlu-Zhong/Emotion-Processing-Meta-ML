from pathlib import Path
import pandas as pd

src = Path('data/processed/emotion_word_meta_effect_sizes.csv')
df = pd.read_csv(src)
features = [c for c in [
    'effect_size_id','study_id','language_proficiency_label','valence_label','arousal_label',
    'word_type_label','concreteness_label','frequency','length_raw','length_bin','otan','ptan',
    'task_label','language_type_label','language_background_label','publication_label','n','hedges_g','vg',
    'emotion_processing_advantage','effect_direction'
] if c in df.columns]
out = df[features].copy()
out.to_csv('data/processed/ml_feature_matrix.csv', index=False)
print(f'Wrote ML feature matrix with {out.shape[0]} rows and {out.shape[1]} columns.')
