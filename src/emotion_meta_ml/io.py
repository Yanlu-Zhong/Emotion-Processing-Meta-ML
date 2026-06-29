from pathlib import Path
import pandas as pd


def load_effect_sizes(path='data/processed/emotion_word_meta_effect_sizes.csv'):
    return pd.read_csv(path)


def load_ml_features(path='data/processed/ml_feature_matrix.csv'):
    return pd.read_csv(path)
