import soundfile

from ..infer.lib.infer_pack.onnx_inference import OnnxRVC

hop_size = 512
sampling_rate = 40000  # sample rate
f0_up_key = 0  # pitch shift
sid = 0  # character ID
f0_method = "dio"  # F0 extraction algorithm
model_path = "ShirohaRVC.onnx"  # full model path
vec_name = (
    "vec-256-layer-9"  # auto-expands to pretrained vec ONNX path
)
wav_path = "123.wav"  # input path or ByteIO instance
out_path = "out.wav"  # output pathByteIO

model = OnnxRVC(
    model_path, vec_path=vec_name, sr=sampling_rate, hop_size=hop_size, device="cuda"
)

audio = model.inference(wav_path, sid, f0_method=f0_method, f0_up_key=f0_up_key)

soundfile.write(out_path, audio, sampling_rate)
