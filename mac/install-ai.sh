#!/bin/bash
# Instal·la la IA del Taller musical: separació d'instruments (Demucs) i anàlisi
# musical (Beat This! per als temps, lv-chordia per als acords, Basic Pitch per a les notes).
# Va en un entorn de Python a part (~/.practice-player-ai-venv), perquè PyTorch
# necessita Python 3.10-3.12 (en un Mac Intel, com a màxim 3.12).
set -e
VENV="$HOME/.practice-player-ai-venv"
ARCH="$(uname -m)"
DEMUCS_SRC="https://github.com/facebookresearch/demucs/archive/refs/tags/v4.0.1.zip"
PY_PKG="https://www.python.org/ftp/python/3.12.10/python-3.12.10-macos11.pkg"

echo "== IA del Taller musical: separació (Demucs), temps, acords i notes =="
echo "Mac: $ARCH"

# 1. Un Python compatible amb PyTorch
PY=""
for v in 3.12 3.11 3.10; do
  for c in "/Library/Frameworks/Python.framework/Versions/$v/bin/python3" "/opt/homebrew/bin/python$v" "/usr/local/bin/python$v" "$(command -v "python$v" 2>/dev/null)"; do
    if [ -n "$c" ] && [ -x "$c" ]; then PY="$c"; break 2; fi
  done
done
if [ -z "$PY" ]; then
  echo
  echo "Cal Python 3.12: PyTorch (la base de Demucs) encara no funciona amb la teva versió de Python."
  echo "Ara es baixarà l'instal·lador oficial de Python 3.12 i s'obrirà."
  echo "Instal·la'l (no esborra el Python que ja tens) i després torna a executar aquesta mateixa ordre."
  if curl -fL --progress-bar "$PY_PKG" -o /tmp/python-3.12.pkg; then
    open /tmp/python-3.12.pkg
  else
    open "https://www.python.org/downloads/macos/"
    echo "Baixa el 'macOS 64-bit universal2 installer' de Python 3.12."
  fi
  exit 1
fi
echo "Python per a la IA: $PY ($("$PY" -V))"

# 2. Entorn a part
if [ ! -x "$VENV/bin/python" ]; then
  echo "Creant l'entorn $VENV ..."
  "$PY" -m venv "$VENV"
fi
VPY="$VENV/bin/python"
"$VPY" -m pip install -q -U pip

# 3. PyTorch (uns 300-800 MB) i Demucs
echo "Instal·lant PyTorch (pot trigar uns minuts) ..."
if [ "$ARCH" = "x86_64" ]; then
  # Darrera versió de PyTorch per a Mac Intel
  "$VPY" -m pip install "torch==2.2.2" "torchaudio==2.2.2" "numpy<2"
else
  "$VPY" -m pip install "torch<2.9" "torchaudio<2.9" numpy
fi
# cap paquet de més avall no pot canviar la versió de PyTorch ni de numpy
CONS="$VENV/constraints.txt"
"$VPY" - "$CONS" <<'PYCODE'
import sys, torch, torchaudio, numpy
open(sys.argv[1], "w").write("torch==%s\ntorchaudio==%s\nnumpy==%s\n" % (torch.__version__.split("+")[0], torchaudio.__version__.split("+")[0], numpy.__version__))
PYCODE
echo "Instal·lant Demucs ..."
"$VPY" -m pip install -c "$CONS" certifi "demucs @ $DEMUCS_SRC"

# 3b. Anàlisi musical. Cada model va per separat: si un no s'instal·la, la resta funciona.
echo "Instal·lant l'anàlisi musical (temps, acords, notes) ..."
"$VPY" -m pip install -c "$CONS" soundfile librosa "setuptools<81" || echo "AVÍS: no s'han pogut instal·lar soundfile/librosa"
if [ "$ARCH" = "x86_64" ]; then ROT="rotary-embedding-torch<0.9"; ORT="onnxruntime<1.24"; else ROT="rotary-embedding-torch"; ORT="onnxruntime"; fi
"$VPY" -m pip install -c "$CONS" beat-this einops soxr "$ROT" || echo "AVÍS: Beat This! (temps) no s'ha instal·lat"
"$VPY" -m pip install -c "$CONS" lv-chordia h5py joblib pretty_midi pydub "audioop-lts; python_version >= '3.13'" || echo "AVÍS: lv-chordia (acords) no s'ha instal·lat"
# Basic Pitch sense les seves dependències (demanaria TensorFlow); fa servir el model ONNX que porta
"$VPY" -m pip install -c "$CONS" --no-deps basic-pitch \
  && "$VPY" -m pip install -c "$CONS" "$ORT" mir_eval pretty_midi "resampy<0.4.3" scikit-learn scipy \
  || echo "AVÍS: Basic Pitch (notes) no s'ha instal·lat"

# 4. Comprova-ho i baixa el model ara (uns 80 MB), perquè la primera separació no hagi d'esperar
echo "Baixant el model de separació ..."
"$VPY" - <<'PYCODE'
import os
try:
    import certifi
    os.environ.setdefault("SSL_CERT_FILE", certifi.where())
except Exception:
    pass
import torch
from demucs.pretrained import get_model
get_model("htdemucs_6s")
print("PyTorch", torch.__version__, "· model htdemucs_6s a punt")
PYCODE
echo "Baixant el model de temps (Beat This!, uns 80 MB) i comprovant l'anàlisi ..."
"$VPY" - <<'PYCODE'
import os, importlib.util as u
try:
    import certifi
    os.environ.setdefault("SSL_CERT_FILE", certifi.where())
except Exception:
    pass
if u.find_spec("beat_this"):
    try:
        from beat_this.inference import load_model
        load_model("final0")
        print("Temps (Beat This!): a punt")
    except Exception as e:
        print("AVÍS: no s'ha pogut baixar el model de Beat This! (es tornarà a provar en fer-lo servir):", e)
for mod, what in (("lv_chordia", "Acords (lv-chordia)"), ("basic_pitch", "Notes (Basic Pitch)")):
    try:
        __import__(mod)
        print(what + ": a punt")
    except Exception as e:
        print("AVÍS: " + what + " no funciona:", e)
PYCODE

echo
echo "Fet! Tanca el Taller musical i torna'l a obrir: al Practice Player sortirà la casella AI (separació)"
echo "i el metrònom trobarà els temps amb IA; a Pattern Practice, els patrons s'analitzaran amb IA (compassos, acords i notes)."
