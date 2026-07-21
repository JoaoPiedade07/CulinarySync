import torch
import torch.nn as nn
import torch.optim as optim
import warnings

from dataset import get_dataloaders
from model import create_model, get_device

#Apenas para fases de train, ignorar some warnings
warnings.filterwarnings("ignore", category=UserWarning, module="PIL")

EPOCHS = 25
LEARNING_RATE = 0.001

def evaluate_test(model, test_loader, device):
    model.eval()
    correct = 0
    total = 0
    with torch.no_grad():
        for images, labels in test_loader:
            images, labels = images.to(device), labels.to(device)
            outputs = model(images)
            _, predicted = torch.max(outputs, 1)
            total += labels.size(0)
            correct += (predicted == labels).sum().item()
    return correct / total

def train():
    device = get_device()
    print(f"A treinar em: {device}")

    train_loader, val_loader, test_loader, class_names = get_dataloaders()
    num_classes = len(class_names)

    model = create_model(num_classes).to(device)

    criterion = nn.CrossEntropyLoss()
    # Só passamos ao otimizador os parâmetros que têm requires_grad=True
    # (ou seja, só o classificador final)
    optimizer = optim.Adam(
        filter(lambda p: p.requires_grad, model.parameters()),
        lr=LEARNING_RATE,
    )

    scheduler = optim.lr_scheduler.StepLR(optimizer, step_size=7, gamma=0.5)

    best_val_accuracy = 0.0

    for epoch in range(EPOCHS):
        # --- Fase de treino ---
        model.train()
        running_loss = 0.0

        for images, labels in train_loader:
            images, labels = images.to(device), labels.to(device)

            optimizer.zero_grad()
            outputs = model(images)
            loss = criterion(outputs, labels)
            loss.backward()
            optimizer.step()

            running_loss += loss.item() * images.size(0)

        train_loss = running_loss / len(train_loader.dataset)

        # --- Fase de validação ---
        model.eval()
        correct = 0
        total = 0

        with torch.no_grad():
            for images, labels in val_loader:
                images, labels = images.to(device), labels.to(device)
                outputs = model(images)
                _, predicted = torch.max(outputs, 1)
                total += labels.size(0)
                correct += (predicted == labels).sum().item()

        val_accuracy = correct / total

        print(f"Época {epoch+1}/{EPOCHS} | Loss treino: {train_loss:.4f} | Accuracy validação: {val_accuracy:.2%}")

        # Guarda o melhor modelo até agora
        if val_accuracy > best_val_accuracy:
            best_val_accuracy = val_accuracy
            torch.save(model.state_dict(), "best_ingredient_model.pt")
            print(f"  → Novo melhor modelo guardado (accuracy: {val_accuracy:.2%})")

    scheduler.step()

    print(f"\nTreino concluído. Melhor accuracy de validação: {best_val_accuracy:.2%}")


    # Carrega o melhor modelo guardado (não o último, que pode ter piorado)
    model.load_state_dict(torch.load("best_ingredient_model.pt"))
    test_accuracy = evaluate_test(model, test_loader, device)
    print(f"Accuracy no conjunto de teste: {test_accuracy:.2%}")

    # Guarda também os nomes das classes (precisamos deles depois, na inferência)
    with open("class_names.txt", "w") as f:
        f.write("\n".join(class_names))


if __name__ == "__main__":
    train()