from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from RecipeSuggestion.suggestion import load_recipes, recommend_recipes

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


class RecommendRequest(BaseModel):
    ingredients: list[str]
    top_n: int = 10


@app.post("/recommend")
def recommend(request: RecommendRequest):
    results = recommend_recipes(df, request.ingredients, top_n=request.top_n)
    return results.to_dict(orient="records")


@app.get("/health")
def health():
    return {"status": "ok"}