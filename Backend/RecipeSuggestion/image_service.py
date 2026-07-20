import httpx
import os

UNSPLASH_ACCESS_KEY = os.environ.get("UNSPLASH_ACCESS_KEY", "")

# Cache simples em memória: nome da receita -> URL da imagem
_image_cache: dict[str, str | None] = {}


async def get_recipe_image(recipe_name: str) -> str | None:
    if recipe_name in _image_cache:
        return _image_cache[recipe_name]

    if not UNSPLASH_ACCESS_KEY:
        return None

    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            response = await client.get(
                "https://api.unsplash.com/search/photos",
                params={"query": f"{recipe_name} food", "per_page": 1},
                headers={"Authorization": f"Client-ID {UNSPLASH_ACCESS_KEY}"},
            )
            response.raise_for_status()
            data = response.json()
            results = data.get("results", [])
            image_url = results[0]["urls"]["small"] if results else None
        except (httpx.HTTPError, KeyError, IndexError):
            image_url = None

    _image_cache[recipe_name] = image_url
    return image_url