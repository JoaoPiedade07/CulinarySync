from fastapi import FastAPI, UploadFile, File
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from PIL import Image, ImageOps
import io

from RecipeSuggestion.suggestion import load_recipes, recommend_recipes
from RecipeSuggestion.image_service import get_recipe_image
from RecipeSuggestion.interference import IngredientClassifier
import asyncio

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

@app.get("/health")
def health():
    return {"status": "ok"}