import torch
from PIL import Image, ImageOps
from torchvision import transforms
from pillow_heif import register_heif_opener
import os

from .model import create_model, get_device

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))

register_heif_opener()

image_size = 224
imagenet_mean = [0.485, 0.456, 0.406]
imagenet_std = [0.229, 0.224, 0.225]

interference_transform = transforms.Compose([
    transforms.Resize((image_size, image_size)),
    transforms.ToTensor(),
    transforms.Normalize(imagenet_mean, imagenet_std),
])

def load_class_names(path = 'class_names.txt'):
    if path is None:
        path = os.path.join(SCRIPT_DIR, "class_names.txt")
    with open(path, 'r') as f:
        return [line.strip() for line in f.readlines()]
    
class IngredientClassifier:
    def __init__(self, model_path = None, class_names_path = None):
        if model_path is None:
            model_path = os.path.join(SCRIPT_DIR, "best_ingredient_model.pt")
        if class_names_path is None:
            class_names_path = os.path.join(SCRIPT_DIR, "class_names.txt")

        self.device = get_device()
        self.class_names = load_class_names(class_names_path)

        self.model = create_model(len(self.class_names))
        self.model.load_state_dict(torch.load(model_path, map_location = self.device))
        self.model.to(self.device)
        self.model.eval() # modo de avaliação
    
    def predict(self, image: Image.Image, top_k: int = 3):
        image = ImageOps.exif_transpose(image)
        image = image.convert('RGB')
        input_tensor = interference_transform(image).unsqueeze(0).to(self.device)

        with torch.no_grad():
            outputs = self.model(input_tensor)
            probabilities = torch.softmax(outputs, dim = 1)[0]

        top_probs, top_indices = torch.topk(probabilities, top_k)

        results = [
            (self.class_names[idx.item()], prob.item())
            for prob, idx in zip(top_probs, top_indices)
        ]

        return results
    
if __name__ == '__main__':
    import sys

    if len(sys.argv) < 2:
        print("Uso: python3 interference.py caminho/para/imagem.jpg")
        sys.exit(1)
    
    classifier = IngredientClassifier()
    image = Image.open(sys.argv[1])

    predictions = classifier.predict(image)

    print('\nPrevisões:')
    for ingredient, prob in predictions: 
        print(f'    {ingredient}: {prob:.2%}')