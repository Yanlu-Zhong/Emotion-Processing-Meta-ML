import pandas as pd
from sklearn.dummy import DummyRegressor
from sklearn.metrics import mean_absolute_error

df = pd.read_csv('data/processed/ml_feature_matrix.csv')
X = df[['language_proficiency_label', 'valence_label', 'task_label']]
y = df['hedges_g']
model = DummyRegressor(strategy='mean').fit(X, y)
pred = model.predict(X)
print('Dummy MAE:', mean_absolute_error(y, pred))
