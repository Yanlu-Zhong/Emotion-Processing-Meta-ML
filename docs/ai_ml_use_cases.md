# AI, LLM, and ML Use Cases

This meta-analytic dataset can be used beyond traditional psycholinguistic meta-analysis.

## 1. LLM prediction benchmark

The file `data/processed/llm_eval_examples.jsonl` converts each effect-size row into a structured prediction example. A model can be asked to predict whether emotion words should be processed faster or slower than neutral words given metadata such as language proficiency, valence, arousal, word type, concreteness, task type, and language type.

## 2. ML feature prediction

The file `data/processed/ml_feature_matrix.csv` supports supervised learning tasks:

- regression target: `hedges_g`
- classification target: `emotion_processing_advantage`
- grouped cross-validation unit: `study_id`

## 3. Emotion-aware NLP evaluation

The dataset provides behavioral evidence about when emotional word properties do or do not translate into processing advantages. This can be used to evaluate whether NLP models encode psychologically meaningful distinctions among valence, arousal, word type, and proficiency.

## 4. Human-centered affective language modeling

Unlike sentiment datasets that label text polarity alone, this dataset links emotional features to human response-time effects and therefore supports human-grounded evaluation of emotion-sensitive language systems.
