from torchvision import datasets, transforms
from torch.utils.data import DataLoader
import os

script_dir = os.path.dirname(os.path.abspath(__file__))

data = os.path.join(script_dir, "..", "data", "images")
batch_size = 32
image_size = 224 

imagenet_mean = [0.485, 0.456, 0.406]
imagenet_std = [0.229, 0.224, 0.225]

train_transform = transforms.Compose([
    transforms.Resize((image_size, image_size)),
    transforms.RandomHorizontalFlip(),
    transforms.RandomRotation(15),
    transforms.ColorJitter(brightness=0.2, contrast=0.2),
    transforms.ToTensor(),
    transforms.Normalize(imagenet_mean, imagenet_std),
    transforms.RandomPerspective(distortion_scale=0.3, p=0.3),
    transforms.RandomResizedCrop(224, scale=(0.7, 1.0)),
    transforms.GaussianBlur(kernel_size=3, sigma=(0.1, 1.5)),
])

eval_transform = transforms.Compose([
    transforms.Resize((image_size, image_size)),
    transforms.ToTensor(),
    transforms.Normalize(imagenet_mean, imagenet_std),
])

def get_dataloaders():
    train_dataset = datasets.ImageFolder(f'{data}/train', transform=train_transform)
    val_dataset = datasets.ImageFolder(f'{data}/validation', transform=eval_transform)
    test_dataset = datasets.ImageFolder(f'{data}/test', transform=eval_transform)

    train_loader = DataLoader(train_dataset, batch_size=batch_size, shuffle=True, num_workers=2)
    val_loader = DataLoader(val_dataset, batch_size=batch_size, shuffle=False, num_workers=2)
    test_loader = DataLoader(test_dataset, batch_size=batch_size, shuffle=False, num_workers=2)

    return train_loader, val_loader, test_loader, train_dataset.classes

train_loader, val_loader, test_loader, class_names = get_dataloaders()

if __name__ == '__main__':
    print(f"Número de classes: {len(class_names)}")
    print(f"Classes: {class_names}")
    print(f"Imagens de treino: {len(train_loader.dataset)}")
    print(f"Imagens de validação: {len(val_loader.dataset)}")
    print(f"Imagens de teste: {len(test_loader.dataset)}")

    # Confirmar que um batch carrega bem
    images, labels = next(iter(train_loader))
    print(f"Shape de um batch de imagens: {images.shape}")  # esperado: [32, 3, 224, 224]
    print(f"Shape das labels: {labels.shape}")