import torch
import torch.nn as nn
from torchvision import models

def create_model(num_classes: int) -> nn.Module:
    #Carrega MobileNetV2 pré-treinado no ImageNet
    model = models.mobilenet_v2(weights=models.MobileNet_V2_Weights.DEFAULT)

    #Congela todas as camadas
    for param in list(model.parameters())[-20:]:
        param.requires_grad = True

    #Substitui o classificador final, por um novo
    #ajustando às classes de ingredientes
    num_features = model.classifier[1].in_features
    model.classifier[1] = nn.Linear(num_features, num_classes)

    return model

def get_device() -> torch.device:
    if torch.backends.mps.is_available():
        return torch.device('mps')
    elif torch.cuda.is_available():
        return torch.device("cuda")
    else:
        return torch.device("cpu")