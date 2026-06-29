REQUIRED_COLUMNS = {'effect_size_id', 'study_id', 'hedges_g', 'vg'}


def validate_effect_size_table(df):
    missing = REQUIRED_COLUMNS - set(df.columns)
    if missing:
        raise ValueError(f'Missing required columns: {sorted(missing)}')
    if df['effect_size_id'].duplicated().any():
        raise ValueError('effect_size_id must be unique.')
    if (df['vg'] <= 0).any():
        raise ValueError('All non-missing sampling variances must be positive.')
    return True
