import os
import sys

import torch
from PIL import Image, ImageOps
from pillow_heif import register_heif_opener
from torchvision import transforms

from .model import create_model, get_device

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))

register_heif_opener()

IMAGE_SIZE = 224
IMAGENET_MEAN = [0.485, 0.456, 0.406]
IMAGENET_STD = [0.229, 0.224, 0.225]

INFERENCE_TRANSFORM = transforms.Compose([
    transforms.Resize((IMAGE_SIZE, IMAGE_SIZE)),
    transforms.ToTensor(),
    transforms.Normalize(IMAGENET_MEAN, IMAGENET_STD),
])


def load_class_names(path: str | None = None) -> list[str]:
    if path is None:
        path = os.path.join(SCRIPT_DIR, "class_names.txt")

    with open(path, "r", encoding="utf-8") as file:
        return [line.strip() for line in file if line.strip()]


class IngredientClassifier:
    def __init__(self, model_path: str | None = None, class_names_path: str | None = None):
        if model_path is None:
            model_path = os.path.join(SCRIPT_DIR, "best_ingredient_model.pt")
        if class_names_path is None:
            class_names_path = os.path.join(SCRIPT_DIR, "class_names.txt")

        self.device = get_device()
        self.class_names = load_class_names(class_names_path)

        self.model = create_model(len(self.class_names))
        self.model.load_state_dict(
            torch.load(model_path, map_location=self.device, weights_only=True)
        )
        self.model.to(self.device)
        self.model.eval()

    def predict(self, image: Image.Image, top_k: int = 3) -> list[tuple[str, float]]:
        image = ImageOps.exif_transpose(image)
        image = image.convert("RGB")
        input_tensor = INFERENCE_TRANSFORM(image).unsqueeze(0).to(self.device)

        with torch.no_grad():
            outputs = self.model(input_tensor)
            probabilities = torch.softmax(outputs, dim=1)[0]

        top_probs, top_indices = torch.topk(probabilities, top_k)

        return [
            (self.class_names[idx.item()], prob.item())
            for prob, idx in zip(top_probs, top_indices)
        ]


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 inference.py path/to/image.jpg")
        sys.exit(1)

    classifier = IngredientClassifier()
    test_image = Image.open(sys.argv[1])
    predictions = classifier.predict(test_image)

    print("\nPredictions:")
    for ingredient, probability in predictions:
        print(f"    {ingredient}: {probability:.2%}")
