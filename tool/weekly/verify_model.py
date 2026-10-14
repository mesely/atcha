"""Synthetic offline check of the actual bundled model; no user answers or token."""
from pathlib import Path
import json, hashlib
import numpy as np
import onnxruntime as ort
from tokenizers import Tokenizer
root=Path(__file__).resolve().parents[2]
assets=root/'assets/models/weekly_bert'
m=json.loads((assets/'manifest.json').read_text())
assert hashlib.sha256((assets/'model.onnx').read_bytes()).hexdigest()==m['model.onnx']['sha256']
s=ort.InferenceSession(str(assets/'model.onnx'),providers=['CPUExecutionProvider'])
t=Tokenizer.from_file(str(assets/'tokenizer.json'))
def embedding(text):
 ids=t.encode(text).ids
 assert len(ids)<=128
 out=s.run(['sentence_embedding'],{'input_ids':np.array([ids],dtype=np.int64),'attention_mask':np.ones((1,len(ids)),dtype=np.int64)})[0][0]
 assert out.shape==(512,) and np.all(np.isfinite(out))
 return out
samples=[
 ('Evde birlikte film izlemeyi severim.','Beraber evde film seyretmek hoşuma gidiyor.'),
 ('Evde birlikte film izlemeyi severim.','Yarın iş toplantısında bütçeyi konuşacağız.'),
 ('Evde birlikte film izlemeyi severim.','Evde birlikte film izlemeyi sevmiyorum.'),
]
results=[]
for a,b in samples:
 x,y=embedding(a),embedding(b)
 results.append(float(np.dot(x,y)/(np.linalg.norm(x)*np.linalg.norm(y))))
print('Synthetic Turkish cosine scores:',[round(x,4) for x in results])
assert results[0] > results[1] and results[0]>=.80 and results[1]<=.35
# Negation often embeds close: the app abstains instead of mistaking it for agreement.
print('Actual local512 model: Turkish paraphrase/unrelated distinction passed; negation requires the app abstention guard.')
