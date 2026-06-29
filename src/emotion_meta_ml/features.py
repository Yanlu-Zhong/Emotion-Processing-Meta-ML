import numpy as np
import pandas as pd

CATEGORICAL_FEATURES = [
    'language_proficiency_label', 'valence_label', 'arousal_label',
    'word_type_label', 'concreteness_label', 'task_label',
    'language_type_label', 'language_background_label', 'publication_label',
    'length_bin'
]
NUMERIC_FEATURES = ['frequency', 'length_raw', 'otan', 'ptan', 'n']


def add_ml_targets(df: pd.DataFrame) -> pd.DataFrame:
    out = df.copy()
    out['emotion_processing_advantage'] = (out['hedges_g'] > 0).astype(int)
    out['effect_direction'] = np.where(out['hedges_g'] > 0, 'emotion faster than neutral', 'emotion slower than neutral')
    return out
