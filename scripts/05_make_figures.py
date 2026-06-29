from pathlib import Path
import pandas as pd
import matplotlib.pyplot as plt

fig_dir = Path('results/figures')
fig_dir.mkdir(parents=True, exist_ok=True)
df = pd.read_csv('data/processed/emotion_word_meta_effect_sizes.csv')
plt.figure(figsize=(7,4))
df['hedges_g'].dropna().hist(bins=30)
plt.xlabel('Hedges g')
plt.ylabel('Effect-size rows')
plt.title('Distribution of emotion-word processing effect sizes')
plt.tight_layout()
plt.savefig(fig_dir / 'hedges_g_distribution_from_script.png', dpi=200)
plt.close()
print('Wrote figures to results/figures')
