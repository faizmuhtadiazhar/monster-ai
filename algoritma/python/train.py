import os
import torch
import torch.nn as nn
import torch.optim as optim
from torchvision import datasets, transforms
from torch.utils.data import DataLoader

# 1. Arsitektur CNN Ringan (FPGA-Friendly)
class MonsterCNN(nn.Module):
    def __init__(self, num_classes=5):
        super(MonsterCNN, self).__init__()
        # Input: 3 x 32 x 32 (RGB)
        self.conv1 = nn.Conv2d(3, 8, kernel_size=3, padding=1)
        self.relu1 = nn.ReLU()
        self.pool1 = nn.MaxPool2d(2, 2) # -> 8 x 16 x 16

        self.conv2 = nn.Conv2d(8, 16, kernel_size=3, padding=1)
        self.relu2 = nn.ReLU()
        self.pool2 = nn.MaxPool2d(2, 2) # -> 16 x 8 x 8

        # Global Average Pooling -> 16 x 1 x 1 (hemat resource FPGA)
        self.gap = nn.AdaptiveAvgPool2d((1, 1))
        self.fc  = nn.Linear(16, num_classes)

    def forward(self, x):
        x = self.pool1(self.relu1(self.conv1(x)))
        x = self.pool2(self.relu2(self.conv2(x)))
        x = self.gap(x)
        x = x.view(x.size(0), -1)
        x = self.fc(x)
        return x

def main():
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    print(f"Menggunakan device: {device}")

    # 2. Preprocessing gambar ke 32x32
    transform = transforms.Compose([
        transforms.Resize((32, 32)),
        transforms.ToTensor(), # Normalisasi [0.0, 1.0]
    ])

    train_dir = "../../dataset/training"
    test_dir  = "../../dataset/test"

    train_data = datasets.ImageFolder(root=train_dir, transform=transform)
    test_data  = datasets.ImageFolder(root=test_dir, transform=transform)

    print("Urutan kelas:", train_data.class_to_idx)

    train_loader = DataLoader(train_data, batch_size=16, shuffle=True)
    test_loader  = DataLoader(test_data, batch_size=16, shuffle=False)

    # 3. Inisialisasi Model, Loss, dan Optimizer
    model = MonsterCNN(num_classes=len(train_data.classes)).to(device)
    criterion = nn.CrossEntropyLoss()
    optimizer = optim.Adam(model.parameters(), lr=0.001)

    # 4. Loop Training
    epochs = 20
    for epoch in range(epochs):
        model.train()
        running_loss = 0.0
        for images, labels in train_loader:
            images, labels = images.to(device), labels.to(device)
            optimizer.zero_grad()
            outputs = model(images)
            loss = criterion(outputs, labels)
            loss.backward()
            optimizer.step()
            running_loss += loss.item()

        # Evaluasi di data test
        model.eval()
        correct, total = 0, 0
        with torch.no_grad():
            for images, labels in test_loader:
                images, labels = images.to(device), labels.to(device)
                outputs = model(images)
                _, predicted = torch.max(outputs, 1)
                total += labels.size(0)
                correct += (predicted == labels).sum().item()

        acc = 100 * correct / total if total > 0 else 0
        print(f"Epoch [{epoch+1}/{epochs}] | Loss: {running_loss/len(train_loader):.4f} | Test Acc: {acc:.2f}%")

    # 5. Simpan Model
    os.makedirs("../../output/training_results", exist_ok=True)
    save_path = "../../output/training_results/monster_cnn.pth"
    torch.save(model.state_dict(), save_path)
    print(f"\nModel berhasil disimpan di: {save_path}")

if __name__ == "__main__":
    main()
