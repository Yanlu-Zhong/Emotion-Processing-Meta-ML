# LLM Prediction Example

A model can be given metadata from `data/processed/llm_eval_examples.jsonl` and asked:

> Given the following coded psycholinguistic metadata, predict whether emotion words are likely to be processed faster or slower than neutral control words. Explain which features matter most.

This creates a human-processing-grounded evaluation task for affective LLMs, without requiring models to access original study texts.
