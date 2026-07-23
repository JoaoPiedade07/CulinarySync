from fastapi import FastAPI, UploadFile, File, Form
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from PIL import Image, ImageOps
from pathlib import Path
import io
import uuid
import os

from RecipeSuggestion.suggestion import load_recipes, recommend_recipes
from RecipeSuggestion.image_service import get_recipe_image
from RecipeSuggestion.interference import IngredientClassifier
import asyncio

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))

CORRECTION_DIR = Path(SCRIPT_DIR) / 'data' / 'user_correction'
CORRECTION_DIR.mkdir(parents=True, exist_ok=True)

app = FastAPI(title="CulinarySync API")

# Permite que a app iOS (fora do browser) faça pedidos sem bloqueios de CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# Carrega o dataset UMA VEZ ao arrancar o servidor (não a cada pedido)
df = load_recipes()

ingredient_classifier = IngredientClassifier()

class RecommendRequest(BaseModel):
    ingredients: list[str]
    top_n: int = 10


@app.post("/recommend")
async def recommend(request: RecommendRequest):
    results = recommend_recipes(df, request.ingredients, top_n=request.top_n)
    records = results.to_dict(orient="records")

    # Busca as imagens em paralelo (mais rápido que uma a uma)
    images = await asyncio.gather(
        *[get_recipe_image(r["name"]) for r in records]
    )
    for record, image_url in zip(records, images):
        record["image_url"] = image_url
    
    return records

@app.post("/identify-ingredient")
async def identify_ingredient(file: UploadFile = File(...)):
    image_bytes = await file.read()
    image = Image.open(io.BytesIO(image_bytes))
    image = ImageOps.exif_transpose(image)

    predictions = ingredient_classifier.predict(image, top_k=3)

    return {
        "predictions": [
            {"ingredient": name, "confidence": prob}
            for name, prob in predictions
        ]
    }

@app.post("/label-correction")
async def label_correction(file: UploadFile = File(...), label: str = Form(...)):
    label_clean = label.strip().lower()

    #Só aceita labels que já existem  nas classes conhecidas (feature momentanea)
    if label_clean not in ingredient_classifier.class_names:
        return {"status": "error", "message": f"'{label_clean}' não é uma classe conhecida"}
    
    label_dir = CORRECTION_DIR / label_clean
    label_dir.mkdir(parents=True, exist_ok=True)

    image_byte = await file.read()
    filename = f"{uuid.uuid4()}.jpg"

    with open(label_dir / filename, "wb") as f:
        f.write(image_byte)

    return {"status": "saved", "label": label_clean, "filename": filename}

@app.get("/known-ingredients")
def known_ingredients():
    return {"ingredients": ingredient_classifier.class_names}

@app.get("/health")
def health():
    return {"status": "ok"}