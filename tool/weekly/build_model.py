"""Build the pinned, Apache-2.0 local Sentence-BERT model (no credentials).
Requires onnx, numpy. Source ONNX is the quantized DistilBERT transformer;
append the publisher's exact mean pooling + 512-dimensional Tanh projection.
"""
from pathlib import Path
import hashlib, json, struct, urllib.request
import numpy as np
import onnx
from onnx import helper, numpy_helper, TensorProto

root = Path(__file__).resolve().parents[2]
out = root / 'assets/models/weekly_bert'
manifest = json.loads((out / 'manifest.json').read_text())
model_path = out / 'model.onnx'
source_hash = '1724c10ba3b33b58afb6ce73bbf3e0528921bd4d4e1bf5a569b6d73f234e72bf'
assert hashlib.sha256(model_path.read_bytes()).hexdigest() == source_hash, 'Requires the original quantized ONNX'
revision = 'bfe45d0732ca50787611c0fe107ba278c7f3f889'
url = f'https://huggingface.co/sentence-transformers/distiluse-base-multilingual-cased-v2/resolve/{revision}/2_Dense/model.safetensors'
raw = urllib.request.urlopen(url, timeout=60).read()
length = struct.unpack('<Q', raw[:8])[0]
header = json.loads(raw[8:8+length]); body = raw[8+length:]
def tensor(name):
    t = header[name]
    assert t['dtype'] == 'F32'
    lo, hi = t['data_offsets']
    return np.frombuffer(body[lo:hi], dtype='<f4').reshape(t['shape'])
weight = tensor('linear.weight').T.copy(); bias = tensor('linear.bias').copy()
assert weight.shape == (768,512) and bias.shape == (512,)
model = onnx.load(str(model_path))
version = next(x.version for x in model.opset_import if x.domain == '')
assert version >= 11
model.graph.initializer.extend([
    numpy_helper.from_array(np.array([2], dtype=np.int64), 'atcha_unsqueeze_axes'),
    numpy_helper.from_array(np.array([1], dtype=np.int64), 'atcha_pool_axes'),
    numpy_helper.from_array(np.array(1e-9, dtype=np.float32), 'atcha_pool_min'),
    numpy_helper.from_array(weight, 'atcha_dense_weight'),
    numpy_helper.from_array(bias, 'atcha_dense_bias'),
])
nodes = [
    helper.make_node('Cast', ['attention_mask'], ['atcha_mask_f32'], to=TensorProto.FLOAT),
    (helper.make_node('Unsqueeze', ['atcha_mask_f32','atcha_unsqueeze_axes'], ['atcha_mask_3d']) if version>=13 else helper.make_node('Unsqueeze', ['atcha_mask_f32'], ['atcha_mask_3d'], axes=[2])),
    helper.make_node('Mul', ['last_hidden_state','atcha_mask_3d'], ['atcha_masked']),
]
# ReduceSum takes axes as an input starting at opset13.
nodes += [
    (helper.make_node('ReduceSum', ['atcha_masked','atcha_pool_axes'], ['atcha_sum'], keepdims=0) if version>=13 else helper.make_node('ReduceSum', ['atcha_masked'], ['atcha_sum'], axes=[1], keepdims=0)),
    (helper.make_node('ReduceSum', ['atcha_mask_3d','atcha_pool_axes'], ['atcha_count'], keepdims=0) if version>=13 else helper.make_node('ReduceSum', ['atcha_mask_3d'], ['atcha_count'], axes=[1], keepdims=0)),
    helper.make_node('Clip', ['atcha_count','atcha_pool_min'], ['atcha_count_safe']),
    helper.make_node('Div', ['atcha_sum','atcha_count_safe'], ['atcha_mean']),
    helper.make_node('MatMul', ['atcha_mean','atcha_dense_weight'], ['atcha_projected']),
    helper.make_node('Add', ['atcha_projected','atcha_dense_bias'], ['atcha_biased']),
    helper.make_node('Tanh', ['atcha_biased'], ['sentence_embedding']),
]
model.graph.node.extend(nodes)
del model.graph.output[:]
model.graph.output.append(helper.make_tensor_value_info('sentence_embedding',TensorProto.FLOAT,['batch_size',512]))
onnx.checker.check_model(model)
onnx.save(model, str(model_path))
manifest['model.onnx']['transformer_source_sha256'] = source_hash
manifest['model.onnx']['projection_source'] = url
manifest['model.onnx']['projection_source_sha256'] = hashlib.sha256(raw).hexdigest()
manifest['model.onnx']['sha256'] = hashlib.sha256(model_path.read_bytes()).hexdigest()
manifest['model.onnx']['bytes'] = model_path.stat().st_size
manifest['model.onnx']['pipeline'] = 'quantized DistilBERT + masked mean pooling + publisher Dense Tanh 512'
(out/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
print('Complete local Sentence-BERT:',model_path.stat().st_size,'bytes; output512; validated.')
