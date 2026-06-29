from pathlib import Path
import pandas as pd

out_dir = Path('results/tables')
out_dir.mkdir(parents=True, exist_ok=True)
df = pd.read_csv('data/processed/emotion_word_meta_effect_sizes.csv')
summary = pd.DataFrame([
    {'metric': 'effect_size_rows', 'value': len(df)},
    {'metric': 'unique_studies', 'value': df['study_id'].nunique()},
    {'metric': 'mean_hedges_g', 'value': df['hedges_g'].mean()},
    {'metric': 'median_hedges_g', 'value': df['hedges_g'].median()},
])
summary.to_csv(out_dir / 'dataset_summary_from_script.csv', index=False)
print(summary.to_string(index=False))
