import os
import torch
import numpy as np
from train import MonsterCNN

def quantize_to_int8(tensor):
    max_val = torch.max(torch.abs(tensor)).item()
    scale = 127.0 / max_val if max_val != 0 else 1.0
    q_tensor = torch.round(tensor * scale).clamp(-128, 127).to(torch.int8)
    return q_tensor.numpy(), scale

def save_hex_mem(array, filepath):
    flat = array.flatten()
    with open(filepath, "w") as f:
        for val in flat:
            # Konversi signed int8 ke 2-digit hex (two's complement)
            hex_val = format(int(val) & 0xFF, "02x")
            f.write(f"{hex_val}\n")

def main():
    model_path = "../../output/training_results/monster_cnn.pth"
    out_dir    = "../../verilog/fpga/rtl/weights"
    os.makedirs(out_dir, exist_ok=True)

    model = MonsterCNN(num_classes=5)
    model.load_state_dict(torch.load(model_path, map_location="cpu"))
    model.eval()

    for name, param in model.named_parameters():
        q_arr, scale = quantize_to_int8(param.data)
        clean_name = name.replace(".", "_")
        mem_file = os.path.join(out_dir, f"{clean_name}.mem")
        save_hex_mem(q_arr, mem_file)
        print(f"Exported {clean_name}.mem | Shape: {q_arr.shape} | Scale: {scale:.4f}")

    print(f"\nSemua bobot INT8 berhasil diekspor ke: {out_dir}")

if __name__ == "__main__":
    main()
