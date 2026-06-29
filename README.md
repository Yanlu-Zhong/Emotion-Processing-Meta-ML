# Emotion Word Processing Meta-Analysis for AI/ML Workflows

This repository provides a public dataset and reproducible analysis workflow for **emotion-word processing across L1 and L2 speakers**, with a focus on connecting psycholinguistic meta-analysis to modern **AI, LLM evaluation, affective NLP, and machine-learning workflows**.

The dataset is based on the published meta-analysis:

> Zhong, Y., Liu, L., & Brehm, L. (2026). *The processing advantage of emotion words in L1 speakers and L2 speakers: A meta-analysis*. **Applied Psycholinguistics**. https://doi.org/10.1017/S0142716426100630

The project synthesizes **88 studies**, **391 effect sizes**, and response-time evidence from L1, advanced L2, and intermediate L2 speakers. It includes coded moderators for affective variables, linguistic variables, language proficiency, language background, task type, and effect-size statistics.

## Why this dataset is useful for AI / LLM / ML

Emotion-aware language models and LLM evaluation often rely on sentiment labels or text-only benchmarks. This repository adds a human-processing perspective: it links emotional word properties to observed behavioral processing advantages. It can support:

- **Affective NLP**: evaluating how valence, arousal, concreteness, and word type relate to human processing patterns.
- **LLM evaluation**: testing whether language models can predict when emotion words are processed faster or slower than neutral words.
- **Machine learning**: training baseline models to predict Hedges' g or processing-advantage direction from psycholinguistic metadata.
- **Cross-linguistic data science**: modeling how emotion-word effects vary by language type, language background, and L1/L2 proficiency.
- **Human-centered AI**: grounding emotion-sensitive language technology in behavioral evidence rather than sentiment labels alone.

## Repository structure

```text
emotion-word-processing-meta-ml/
├── data/
│   ├── raw/
│   │   └── coding_sheet_emotion.xlsx
│   ├── processed/
│   │   ├── emotion_word_meta_effect_sizes.csv
│   │   ├── emotion_word_meta_effect_sizes.jsonl
│   │   ├── ml_feature_matrix.csv
│   │   ├── llm_eval_examples.jsonl
│   │   └── study_level_summary.csv
│   └── schema/
│       └── data_dictionary.csv
├── src/emotion_meta_ml/
├── scripts/
├── R/
├── results/
├── docs/
├── examples/
└── tests/
```

## Data files

- `data/raw/coding_sheet_emotion.xlsx`: original public coding sheet.
- `data/processed/emotion_word_meta_effect_sizes.csv`: cleaned effect-size-level dataset.
- `data/processed/ml_feature_matrix.csv`: compact feature matrix for ML regression/classification.
- `data/processed/llm_eval_examples.jsonl`: JSONL examples for prompting or evaluating models on effect-direction prediction.
- `data/schema/data_dictionary.csv`: column-level documentation.

## Quick start

```bash
pip install -r requirements.txt
python scripts/run_all.py
pytest -q
```

Optional R reproduction:

```bash
Rscript R/fit_multilevel_meta_regression.R
```

## Main variables

The dataset includes emotional moderators such as valence, arousal, and emotion-word type; linguistic moderators such as concreteness, frequency, word length, and neighborhood size; task type; language type; language background; and language proficiency. The main outcome is **Hedges' g**, where positive values indicate a processing advantage for emotion words over neutral controls after sign alignment.

## Citation

Please cite the main paper when using this dataset:

```bibtex
@article{zhong2026emotionwords,
  title={The processing advantage of emotion words in L1 speakers and L2 speakers: A meta-analysis},
  author={Zhong, Yanlu and Liu, Lu and Brehm, Laurel},
  journal={Applied Psycholinguistics},
  year={2026},
  doi={10.1017/S0142716426100630},
  url={https://doi.org/10.1017/S0142716426100630}
}
```

A related resource on Chinese idiomatic emotional norms is:

> Zhong, Y., Shao, Y., & Yi, W. (2025). *Affective and non-affective psycholinguistic norms for 500 Chinese three-character idiomatic expressions*. **Behavior Research Methods, 57**, 116. https://doi.org/10.3758/s13428-025-02633-2

## License

Code is released under the MIT License. Data are released under CC BY 4.0; see `DATA_LICENSE.md`.
