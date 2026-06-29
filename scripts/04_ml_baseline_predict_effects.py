import pandas as pd
from pathlib import Path
from sklearn.compose import ColumnTransformer
from sklearn.preprocessing import OneHotEncoder, StandardScaler
from sklearn.pipeline import Pipeline
from sklearn.impute import SimpleImputer
from sklearn.linear_model import Ridge
from sklearn.model_selection import GroupKFold, cross_val_predict
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score

out_dir = Path('results/tables')
out_dir.mkdir(parents=True, exist_ok=True)
df = pd.read_csv('data/processed/ml_feature_matrix.csv')
cat = [c for c in ['language_proficiency_label','valence_label','arousal_label','word_type_label','concreteness_label','task_label','language_type_label','language_background_label','publication_label','length_bin'] if c in df.columns]
num = [c for c in ['frequency','length_raw','otan','ptan','n'] if c in df.columns]
X = df[cat + num]
y = df['hedges_g']
groups = df['study_id'].astype(str)
pre = ColumnTransformer([
    ('num', Pipeline([('impute', SimpleImputer(strategy='median')), ('scale', StandardScaler())]), num),
    ('cat', Pipeline([('impute', SimpleImputer(strategy='most_frequent')), ('onehot', OneHotEncoder(handle_unknown='ignore'))]), cat),
])
model = Pipeline([('preprocess', pre), ('model', Ridge(alpha=1.0))])
pred = cross_val_predict(model, X, y, groups=groups, cv=GroupKFold(n_splits=5))
metrics = pd.DataFrame([
    {'model':'Ridge + one-hot features', 'metric':'MAE', 'value':mean_absolute_error(y, pred)},
    {'model':'Ridge + one-hot features', 'metric':'RMSE', 'value':mean_squared_error(y, pred) ** 0.5},
    {'model':'Ridge + one-hot features', 'metric':'R2', 'value':r2_score(y, pred)},
])
metrics.to_csv(out_dir / 'ml_baseline_metrics_from_script.csv', index=False)
print(metrics.to_string(index=False))
