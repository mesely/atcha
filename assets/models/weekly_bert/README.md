# Atcha local Sentence-BERT

Multilingual **DistilUSE v2** (DistilBERT / Sentence-BERT), Apache-2.0.
The model and WordPiece tokenizer are bundled, including the publisher's
masked mean pooling and 512-dimensional Dense/Tanh projection. No token,
paid inference endpoint or model download is needed on the phone.

Sources/revisions/hashes are pinned in `manifest.json`. The quantized backbone
comes from Xenova; the projection weights come directly from Sentence Transformers.
`tool/weekly/build_model.py` records and verifies the exact construction.

Run on the native background queue, CPU, 2 intra-op / 1 inter-op threads,
maximum 128 tokens. Release the session after a batch of at most three pairs.
Only current-week, revealed answers from a mutually consenting connected couple
are fetched. Raw text never leaves Atcha for an inference provider; only an item
UUID and a bounded label are written back to Atcha's existing private database.

Cosine >=0.80: similar expressions; <=0.35: different expressions; otherwise
abstain. Short, negated, truncated, non-finite or insufficient input abstains.
These are conservative product heuristics, not calibrated Turkish entailment
or a relationship score. The UI says text similarity is an estimate and keeps
it separate from exact agreement on multiple-choice answers.

The app must be open for local inference. Weekly archive creation remains
server-side and snapshots only estimates available when the week closes.
No provider worker or global plaintext queue remains after migration 028.

Publisher: https://huggingface.co/sentence-transformers/distiluse-base-multilingual-cased-v2
ONNX export: https://huggingface.co/Xenova/distiluse-base-multilingual-cased-v2
