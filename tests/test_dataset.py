import pandas as pd


def test_processed_dataset_shape():
    df = pd.read_csv('data/processed/emotion_word_meta_effect_sizes.csv')
    assert len(df) == 391
    assert df['study_id'].nunique() == 88
    assert 'hedges_g' in df.columns
    assert 'vg' in df.columns


def test_ml_feature_targets():
    df = pd.read_csv('data/processed/ml_feature_matrix.csv')
    assert 'emotion_processing_advantage' in df.columns
    assert set(df['emotion_processing_advantage'].dropna().unique()).issubset({0,1})
