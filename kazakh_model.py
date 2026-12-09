#!/usr/bin/env python3
"""Fetches the optional Kazakh speech model and puts it into the form Tynda's engine loads.

The app runs this when the user asks for "Accurate Kazakh" in the language menu:
    python kazakh_model.py <folder to create>

The model is openai/whisper-large-v3-turbo taught further on about 1,500 hours of Kazakh speech
(shyngys879/kazakh-whisper-large-v3-turbo, Apache-2.0). It is published in the Transformers layout;
mlx-whisper wants its own names for the same tensors, so they are renamed here. Only tensors are
read: nothing from the download is ever run. The file is checked against a fixed checksum first.
"""
import hashlib
import json
import os
import re
import shutil
import sys

# A plain download into one growing file, so that the app can show how far it is.
os.environ["HF_HUB_DISABLE_XET"] = "1"

import mlx.core as mx  # noqa: E402
from huggingface_hub import hf_hub_download, snapshot_download  # noqa: E402

REPO = "shyngys879/kazakh-whisper-large-v3-turbo"
REVISION = "dafae810c95496f66184605824be5a0a971d3c09"
SHA256 = "1571df4f1351566c056c65189ff9a98f19decff8e91a995749c837c72bda3584"
# The main model: its config and its table of alignment heads are the same for the Kazakh one.
BASE, BASE_REVISION = "mlx-community/whisper-large-v3-turbo", "a4aaeec0636e6fef84abdcbe3544cb2bf7e9f6fb"

NAMES = {"self_attn.q_proj": "attn.query", "self_attn.k_proj": "attn.key", "self_attn.v_proj": "attn.value",
         "self_attn.out_proj": "attn.out", "self_attn_layer_norm": "attn_ln",
         "encoder_attn.q_proj": "cross_attn.query", "encoder_attn.k_proj": "cross_attn.key",
         "encoder_attn.v_proj": "cross_attn.value", "encoder_attn.out_proj": "cross_attn.out",
         "encoder_attn_layer_norm": "cross_attn_ln", "fc1": "mlp1", "fc2": "mlp2", "final_layer_norm": "mlp_ln"}


def renamed(weights):
    out = {}
    for key, value in weights.items():
        key = key[6:] if key.startswith("model.") else key
        layer = re.match(r"(encoder|decoder)\.layers\.(\d+)\.(.+)\.(weight|bias)$", key)
        if layer:
            side, n, part, kind = layer.groups()
            key = f"{side}.blocks.{n}.{NAMES[part]}.{kind}"
        elif key.startswith("encoder.conv"):
            if key.endswith("weight"):
                value = value.transpose(0, 2, 1)  # (out, in, width) there, (out, width, in) here
        elif key.startswith("encoder.layer_norm."):
            key = key.replace("layer_norm", "ln_post")
        elif key.startswith("decoder.layer_norm."):
            key = key.replace("layer_norm", "ln")
        elif key == "decoder.embed_tokens.weight":
            key = "decoder.token_embedding.weight"
        elif key == "decoder.embed_positions.weight":
            key = "decoder.positional_embedding"
        else:
            continue  # the encoder's positions are computed, the output layer is the token table again
        out[key] = value.astype(mx.float16)
    return out


def main(target):
    part = target + ".part"   # the app watches this folder grow to show how far the download is
    shutil.rmtree(target, ignore_errors=True)
    os.makedirs(part, exist_ok=True)
    print("STAGE download", flush=True)
    source = hf_hub_download(REPO, "model.safetensors", revision=REVISION, local_dir=part)
    print("STAGE check", flush=True)
    digest = hashlib.sha256()
    with open(source, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 22), b""):
            digest.update(chunk)
    if digest.hexdigest() != SHA256:
        shutil.rmtree(part, ignore_errors=True)
        sys.exit("the downloaded model is not the one that was tried")
    print("STAGE convert", flush=True)
    try:
        base = snapshot_download(repo_id=BASE, revision=BASE_REVISION, local_files_only=True)
    except Exception:
        base = snapshot_download(repo_id=BASE, local_files_only=True)
    main_weights = mx.load(os.path.join(base, "weights.safetensors"))
    weights = renamed(mx.load(source))
    weights["alignment_heads"] = main_weights["alignment_heads"]
    if set(weights) != set(main_weights) or any(weights[k].shape != main_weights[k].shape for k in weights):
        shutil.rmtree(part, ignore_errors=True)
        sys.exit("the Kazakh model does not have the shape of the main one")
    built = os.path.join(part, "built")
    os.makedirs(built, exist_ok=True)
    mx.save_safetensors(os.path.join(built, "weights.safetensors"), weights)
    with open(os.path.join(base, "config.json")) as f:
        config = json.load(f)
    with open(os.path.join(built, "config.json"), "w") as f:
        json.dump(config, f)
    os.replace(built, target)
    shutil.rmtree(part, ignore_errors=True)
    print("STAGE done", flush=True)


if __name__ == "__main__":
    main(sys.argv[1])
